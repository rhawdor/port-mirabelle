extends SceneTree
# controle : -s res://outils/essai_equilibre.gd : un joueur raisonnable vit 28 jours a chaque difficulte, sans scene (-- 0, 1 ou 2 : une seule, pour les lancer ensemble). Donne le temps libre, le moral, l'argent et la carriere
const TRAJET := 9. # minutes perdues a marcher et a hesiter entre deux actions
func _init() -> void:
	var seul := OS.get_cmdline_user_args(); for d in 3: if seul.is_empty() or str(d) in seul: for traits: Array in [[], ["gourmand", "fetard"]]:
		var tot := {}; for g in 10: var r := vie(d, traits, g); for k: String in r: tot[k] = tot.get(k, 0.) + float(r[k]) / 10.
		var s := []; for k: String in tot: s.append("%s %.1f" % [k, tot[k]])
		print("%-12s %-22s %s" % [Defi.NIVEAUX[d].nom, traits, ", ".join(s)])
	quit()
func vie(d: int, traits: Array, graine: int) -> Dictionary:
	seed(graine * 101 + 7); var p := Partie.new(); p.simule = true; p.P.defi = d; p.P.traits = traits; p.P.m = Partie.MISSIONS.size(); p.P.f.amities = {gus = 60, lila = 60, regis = 60}; p.P.t = 1440. + 420.; p.P.argent = 150; p.P.f.merge({lettre = 1, mange = 1, douche = 1}); for k: String in p.P.b: p.P.b[k] = 70.
	p.embaucher("port"); p.envies.essai = false; var fin: float = p.P.t + 1440. * 28.; var libre := 0.; var moral := 0.; var n := 0; var refus := 0; var bas := 0; var achats := 0
	while p.P.t < fin:
		if p.P.job.is_empty(): p.embaucher("port")
		var c := choix(p); var a := p.trouver_action(c[0], c[1]); var ok: bool = not a.is_empty() and a.si == "" and a.cout <= p.P.argent
		if not ok: refus += 1; attendre(p, 10.); continue
		attendre(p, TRAJET); n += 1; moral += p.humeur(); bas += int(p.humeur() < 34.); if c[2]: libre += a.dur
		p.act = {o = c[0], nom = c[1], etat = "aller"}; p.arrive(); var g := 0
		while p.occupe() and g < 900: g += 1; p.vivre(2.); if p.occupe(): p.faire(2.)
		p.act = {}; p.file.clear(); p.envies.verif = -1e9; p.envies.avancer()
		for k: String in ["memoire", "vessie", "estomac", "sommeil", "patron"]: if not p.envies.a(k) and int(p.P.envies.pts) >= Envies.AVANTAGES[k][1]: p.P.envies.pts = int(p.P.envies.pts) - int(Envies.AVANTAGES[k][1]); p.P.envies.av.append(k)
		if p.P.argent > 700: var q: String = ["lit_b", "canape_b", "tele_b", "frigo_b", "gaziniere_b", "douche_b"][achats % 6]; p.P.argent -= int(Meubles.C[q][1]); achats += 1; p.P.meubles.append({u = 9000 + achats, id = q, x = 0., z = 0., r = 0.})
	var o := {"libre/jour (min)": libre / 28., "moral": moral / n, "part au fond (%)": 100. * bas / n, "argent": p.P.argent, "achats": achats, "rang": p.P.job.get("rang", 0), "etoiles": p.P.envies.total, "avantages": p.P.envies.av.size(), "drames": p.journal.filter(func(x: Array) -> bool: return "vanouis" in x[0] or "Panne sèche" in x[0] or "Trop tard" in x[0] or "huissier" in x[0]).size(), "renvois": p.journal.filter(func(x: Array) -> bool: return "renvoi" in x[0]).size()}
	p.free(); return o
func attendre(p: Partie, m: float) -> void: p.vivre(m)
func choix(p: Partie) -> Array: # [objet, action, temps libre ?] : l'urgence, le travail, le lit, puis progresser
	var b: Dictionary = p.P.b; var h := p.heure()
	if not p.P.facture.is_empty() and p.P.argent >= int(p.P.facture.montant): return ["boite", "Payer les factures (%d ƒ)" % p.P.facture.montant, false]
	if p.P.casse.size() > 0: return [p.P.casse.keys()[0], "Faire venir Gus" if p.P.argent > 55 and p.niv("mecanique") < 2 else "Réparer", false]
	if not p.feu.is_empty(): return ["feu", "Éteindre les flammes", false]
	if b.vessie < 35.: return ["wc", "Utiliser les toilettes", false]
	if not p.weekend() and int(p.P.job.jour) != p.jourN() and h >= 6. and h < 7.9 and p.humeur() >= 24.: return ["portail", "Travailler", false]
	if b.faim < 40.: return ["gaziniere", "Cuisiner un bon plat", false] if p.P.argent >= 14 else ["frigo", "Grignoter des restes", false]
	if h >= 22.5 or h < 5. and b.energie < 85. or b.energie < 14.: return ["lit", "Dormir", false]
	if b.hygiene < 35.: return ["douche", "Prendre une douche", false]
	if b.social < 30.: return ["telephone", "Appeler un proche", false]
	if b.fun < 35.: return ["biblio", "Lire un roman de gare", false]
	if b.confort < 25.: return ["canape", "Se détendre", false]
	if p.defi.refus({comp = 1, nom = "x"}) != "": return ["biblio", "Lire un roman de gare", false] if b.fun < 70. else ["canape", "Se détendre", false]
	if p.P.f.get("article", 0) <= p.P.t and randf() < .5: return ["bureau", "Écrire un article", true]
	return ["biblio", ["Étudier la mécanique", "Étudier la cuisine"].pick_random(), true]
