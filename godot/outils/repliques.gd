extends SceneTree
# Recense tout ce qui se dit dans le jeu : -s res://outils/repliques.gd -- fichier.json (les lignes ecrites dans partie.gd sont lues par voix.py)
const NOMS := {"Toi": "moi", "Gus": "gus", "Lila": "lila", "Régis Vautour": "regis", "Odette": "odette", "Basile": "basile"}
var o := []
func note(q: String, t: String) -> void: if not [q, t] in o: o.append([q, t])
func choix(id: String, l: Array) -> void: for c: Array in l: note("moi", c[0]); note(id, c[2])
func pages(l: Array, id := "") -> void:
	for p: Array in l:
		if p[0] != "": note(NOMS.get(p[0], p[0]), p[1])
		elif p[1].begins_with("«") or p[1].begins_with("Krr"): note("odette", p[1])
		if p.size() > 2 and p[2] is Array: for c: Array in p[2]: note(id, c[2])
func _init() -> void:
	for id: String in Dialogues.ECHANGES:
		for s: String in Dialogues.ECHANGES[id]: for e: Array in Dialogues.ECHANGES[id][s]: note("moi", e[0]); note(id, e[1]); choix(id, e[2])
		for q: Array in Dialogues.RELANCES[id]: note(id, q[0]); choix(id, q[1])
		for l: Array in Dialogues.ACCUEIL[id]: for t: String in l: note(id, t)
		for t: String in Dialogues.ADIEU[id] + Dialogues.FINI[id]: note(id, t)
		for t: String in Dialogues.NOTE.get(id, {}).values(): note(id, t)
		pages(Causerie.ENTREE[id], id); pages(Causerie.SECRET[id][1], id); note(id, Causerie.CONFIE.get(id, "Voilà. Tu sais tout ce que je sais."))
	for l: Array in [Partie.LETTRE, Partie.INTRO, Histoire.MESSAGE, Histoire.COFFRET, Histoire.CLE, Histoire.PHARE, Histoire.ANTENNE, Histoire.REGIS_LOI, Histoire.REGIS_AMI, Histoire.EPILOGUE.loi, Histoire.EPILOGUE.ami] + Chapitre2.recits() + Chapitre3.recits(): pages(l)
	for m: Dictionary in Partie.MISSIONS: pages(m.get("fin", []))
	for q: String in Ville.CADEAU: note(q, Ville.CADEAU[q][0]); note(q, Ville.VERRE[q]); if Ville.CAFE.has(q): note(q, Ville.CAFE[q]) # ce qu'on se dit en ville
	for l: String in ["Tiens, c’est pour toi.", "Tenez, c’est pour vous.", "Je t’offre un verre ?", "Je vous offre un verre ?", "Avec plaisir."]: note("moi", l)
	Tons.recenser(note); Jeux.recenser(note); Foyer.recenser(note); Saisons.recenser(note)
	note("moi", "Regarde-toi. Tu es formidable. Enfin, tu es là.")
	FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE).store_string(JSON.stringify(o)); quit()
