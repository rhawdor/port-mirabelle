#!/usr/bin/env python3
"""Enregistre les repliques qui n'ont pas encore de voix (Qwen3-TTS VoiceDesign, sans carte graphique : environ 1 min par phrase).

  pip install qwen-tts faster-whisper librosa soundfile webrtcvad-wheels ; pip install --no-deps resemblyzer
  outils/voix.py liste.json modele/ oreille/ prises/     # reprend ou il en etait
  outils/voix.py --poser prises/                         # volume, .ogg, copie dans godot/voix/

liste.json : [[fichier sans extension, qui, texte, consigne de jeu en anglais], ...]
  fichier = <qui>_<16 premiers caracteres du md5 du texte> ; godot/outils/repliques.gd recense les textes du jeu
modele : Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign ; oreille : Systran/faster-whisper-base (relit chaque prise)
Le modele change parfois de voix d'une prise a l'autre : on compare donc le timbre et la hauteur aux voix deja dans le jeu.
"""
import json, sys, os, glob, re, subprocess, unicodedata, difflib
V = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "godot", "voix", "")
# les descriptions qui retombent le plus pres des voix du jeu : ne pas les reecrire sans comparer
QUI = {
    "gus": "An old French man of sixty-eight, deep gravelly low voice, slow, gruff but kind, a village handyman.",
    "lila": "A young French woman of twenty-five, bright, lively, warm radio host voice, quick and expressive.",
    "regis": "Middle-aged male, medium-low pitch, refined, condescending, controlled pace.",
    "odette": "A 75-year-old French woman with a thin, slightly trembling, mischievous voice. Lively grandmother.",
    "basile": "An 80-year-old French man with a soft, breathy, worn voice. Slow, gentle, shy former lighthouse keeper.",
    "homme": "A 30-year-old French man with a low, calm, natural voice. Friendly and simple.",
    "femme": "A 30-year-old French woman with a natural, clear, medium-pitched voice. Friendly and simple.",
}


def poser(prises):
    import numpy as np, soundfile as sf
    for a in sorted(glob.glob(os.path.join(prises, "*.wav"))):
        r = subprocess.run(["ffmpeg", "-hide_banner", "-i", a, "-af", "loudnorm=print_format=json", "-f", "null", "-"], capture_output=True, text=True).stderr
        i = float(json.loads(r[r.rindex("{"):])["input_i"]); w, sr = sf.read(a, dtype="float32")
        crete = float(np.abs(w).max()); g = min(10 ** ((-21. - i) / 20) if i > -60 else 1., .85 / max(crete, 1e-4)) # -21 LUFS : le volume des autres voix
        sf.write(V + os.path.basename(a)[:-4] + ".ogg", w * g, sr, format="OGG", subtype="VORBIS")


def dire(liste, modele, oreille, prises):
    import numpy as np, soundfile as sf, torch, librosa
    from qwen_tts import Qwen3TTSModel
    from faster_whisper import WhisperModel
    from resemblyzer import VoiceEncoder, preprocess_wav
    charger = torch.load; torch.load = lambda *a, **k: charger(*a, **{**k, "weights_only": False}); enc = VoiceEncoder("cpu", verbose=False); torch.load = charger # ancien format, livre avec le paquet
    os.makedirs(prises, exist_ok=True); L = json.load(open(liste))

    def hauteur(w, sr):
        f = librosa.yin(w, fmin=60, fmax=420, sr=sr, frame_length=2048); r = librosa.feature.rms(y=w, frame_length=2048, hop_length=512)[0][:len(f)]
        return float(np.median(f[:len(r)][r > r.max() * .25]))

    ref = {}
    for q in sorted({x[1] for x in L}):
        l = [sf.read(a, dtype="float32") for a in sorted(glob.glob(V + q + "_*.ogg"), key=os.path.getsize)[-22:]]
        e = [enc.embed_utterance(preprocess_wav(w, sr)) for w, sr in l]; m = np.mean(e, 0); m /= np.linalg.norm(m)
        ref[q] = (m, float(np.median([hauteur(w, sr) for w, sr in l])), float(np.mean([x @ m for x in e])))
    ouie = WhisperModel(oreille, device="cpu", compute_type="int8"); M = Qwen3TTSModel.from_pretrained(modele, device_map="cpu", dtype=torch.bfloat16)
    net = lambda t: re.sub(r"[^a-z0-9]", "", unicodedata.normalize("NFD", t.lower().replace("œ", "oe")).encode("ascii", "ignore").decode())

    def fidele(w, sr, t):
        s, _ = ouie.transcribe(librosa.resample(w, orig_sr=sr, target_sr=16000), language="fr", beam_size=2)
        return difflib.SequenceMatcher(None, net(t), net(" ".join(a.text for a in s))).ratio()

    for k, (f, q, t, c) in enumerate(L):
        sortie = os.path.join(prises, f)
        if os.path.exists(sortie + ".json"): continue
        best = None; fort = .5 if "ngry" in c or "Quarrel" in c else .35 # la colere monte la voix : on l'admet
        for tour in range(4):
            torch.manual_seed(1000 * tour + k)
            ws, sr = M.generate_voice_design(text=[t.replace("…", "...")] * 4, instruct=[QUI[q] + " " + c] * 4, language=["French"] * 4, max_new_tokens=int(50 + len(t) * 1.6))
            P = []
            for w in ws:
                w, _ = librosa.effects.trim(np.asarray(w, "float32"), top_db=38); d = len(w) / sr
                if d < .4: continue
                debit = len(t) / d; sim = float(enc.embed_utterance(preprocess_wav(w, sr)) @ ref[q][0]); ec = float(abs(np.log2(hauteur(w, sr) / ref[q][1])))
                P.append((sim - .35 * max(0, ec - fort + .1) - .05 * max(0, 7 - debit) - .05 * max(0, debit - 21), sim, debit, ec, w))
            P.sort(key=lambda p: -p[0])
            for n, sim, debit, ec, w in P[:3]:
                fi = fidele(w, sr, t); n -= 1.2 * max(0, .9 - fi)
                if best is None or n > best[0]: best = (n, sim, debit, ec, fi, w)
                if fi >= .88: break
            if best and best[1] >= ref[q][2] - .09 and best[3] < fort and best[4] >= .85 and 6 < best[2] < 22: break
        if best is None: print("RATE", f, t); continue
        n, sim, debit, ec, fi, w = best
        sf.write(sortie + ".wav", np.concatenate([np.zeros(int(sr * .03), "float32"), w, np.zeros(int(sr * .12), "float32")]), sr)
        json.dump(dict(qui=q, texte=t, note=n, timbre=sim, debit=debit, ecart=ec, fidele=fi), open(sortie + ".json", "w"), ensure_ascii=False)
        print("%d/%d %s note %.2f timbre %.2f fidele %.2f  %s" % (k + 1, len(L), q, n, sim, fi, t[:60]), flush=True) # sous .72, refaire


if __name__ == "__main__":
    if len(sys.argv) == 3 and sys.argv[1] == "--poser": poser(sys.argv[2])
    elif len(sys.argv) == 5: dire(*sys.argv[1:])
    else: sys.exit(__doc__)
