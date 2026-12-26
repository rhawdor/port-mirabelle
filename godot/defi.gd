class_name Defi extends RefCounted
# La difficulte : a quelle vitesse la vie te rattrape. P.defi : 0 tranquille, 1 corse, 2 impitoyable
const NIVEAUX := [ # usure : vitesse des besoins ; taxe : part de la valeur des meubles dans chaque facture ; seuil : moral sous lequel on refuse l'effort ; oubli : amitie perdue par jour sans se voir
	{nom = "Tranquille", dit = "Le temps de vivre. Les besoins baissent doucement, les factures aussi.", usure = 1., base = 82, taxe = 0., seuil = 0., oubli = 0},
	{nom = "Corsée", dit = "Les journées sont trop courtes, les factures suivent ton train de vie, et on n’étudie pas le moral dans les chaussettes.", usure = 1.2, base = 110, taxe = .03, seuil = 32., oubli = 1},
	{nom = "Impitoyable", dit = "Tout baisse vite, tout coûte cher, et les amis oublient. Pour les anciens de 2003.", usure = 1.25, base = 135, taxe = .045, seuil = 36., oubli = 2}]
const PART := {energie = .35, vessie = .5, decor = 0.} # l'energie suit moins : une journee doit tenir debout
var partie: Partie; var P: Dictionary:
	get: return partie.P
func _init(p: Partie) -> void: partie = p
func n() -> Dictionary: return NIVEAUX[clampi(int(P.defi), 0, 2)]
func usure(k: String) -> float: # les deux premieres missions apprennent a jouer : pas de pression
	return 1. if P.m < 2 else 1. + (float(n().usure) - 1.) * float(PART.get(k, 1.))
func facture() -> int: # plus on possede, plus on paie
	var v := 0; for m: Dictionary in P.meubles: if Meubles.C.has(m.id) and not m.has("v"): v += int(Meubles.C[m.id][1])
	return roundi((float(n().base) + v * float(n().taxe)) * partie.saisons.facture() * (1.25 if partie.foyer.avec() != "" else 1.) * (.7 if partie.envies.a("comptable") else 1.))
func refus(a: Dictionary) -> String: # au fond du trou, on ne progresse plus : il faut d'abord aller mieux
	if P.m < 2 or not a.has("comp") or a.nom.begins_with("Réparer") or a.nom.begins_with("Cuisiner"): return ""
	return "le moral est trop bas : mange, dors, amuse-toi" if partie.humeur() < float(n().seuil) else ""
func quotidien() -> void: # une amitie laissee de cote s'use
	var j := partie.jourN(); if int(P.f.get("oubli", -1)) == j or partie.heure() < 6.: return
	P.f.oubli = j; var hier: Dictionary = P.f.get("hier", {}); var R: Relations = partie.relations; if partie.simule: return
	for id: String in partie.rel():
		var a: int = partie.amis_(id); if hier.has(id) and a > 20 and a <= int(hier[id]) and not partie.salon.visites.loin(id) and not partie.foyer.habite(id): R.amitie(id, -int(n().oubli))
	P.f.hier = partie.rel().duplicate()
