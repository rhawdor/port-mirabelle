class_name Foyer extends RefCounted
# Vivre a deux : la personne aimee s'installe, part travailler, participe, aide au menage, et te reproche ce qu'il faut
# P.foyer : avec (qui), ile (dans quelle maison), t (depuis quand), marie, faim et tendre (0 a 100), menage et paie (dernier jour)
const DIT := {
	gus = {emmenage = ["Gus, et si vous posiez vos outils ici pour de bon ?", "J’ai déjà rangé une clé de douze dans ton tiroir. Mardi dernier."], mariage = ["Gus, voulez-vous m’épouser ?", "Hm. Oui. Mais pas de cravate. J’en ai une, elle sert à tenir le pot d’échappement."], reproche = "On se croise plus souvent que des bateaux. Et eux, ils klaxonnent.", corvee = "C’était sale. Ça ne l’est plus. N’en parlons pas."},
	lila = {emmenage = ["Lila, tu viens vivre ici ? Il y a une prise pour ton micro.", "Une prise ? Deux prises ! J’arrive avec onze cartons et une antenne !"], mariage = ["Lila, tu veux m’épouser ?", "Oui ! On le fait en direct ? Bon, d’accord, en léger différé."], reproche = "Je parle toute la journée à des gens que je ne vois pas. Le soir, j’aimerais bien changer.", corvee = "J’ai rangé en chantant. Les voisins ont adoré. Enfin, ils ont tapé au mur en rythme."},
	regis = {emmenage = ["Régis, voulez-vous vous installer ici ? Sans loyer.", "Sans loyer ? Je n’ai jamais entendu une chose aussi romantique."], mariage = ["Régis, voulez-vous m’épouser ?", "J’ai relu la question trois fois. Il n’y a pas de petites lignes. Oui."], reproche = "Je constate une baisse de fréquentation de quarante pour cent. Je parle de nous.", corvee = "J’ai délégué le ménage. À moi-même. Je me trouve très compétent."}}
static func recenser(note: Callable) -> void:
	for id: String in DIT: var q: Dictionary = DIT[id]; for e: Array in [q.emmenage, q.mariage]: note.call("moi", e[0]); note.call(id, e[1])
	for id: String in DIT: note.call(id, DIT[id].reproche); note.call(id, DIT[id].corvee)
const BAGUE := 300
var partie: Partie; var P: Dictionary:
	get: return partie.P
var F: Dictionary:
	get: return partie.P.foyer
var R: Relations:
	get: return partie.relations
var au_lit: Voisin; var couche := false; var marche := 0.
func _init(p: Partie) -> void: partie = p
func avec() -> String: return F.avec
func habite(id: String) -> bool: return id != "" and F.avec == id
func ici() -> bool: return F.avec != "" and bool(F.ile) == partie.sur_ile() and not partie.en_ville() # dans cette maison-ci
func nom() -> String: return Voisin.QUI[F.avec].nom.get_slice(" ", 0)
# ---------- s'engager ----------
func boutons(c: Causerie) -> void: # dans « Changer de ton », pour le couple
	var id := c.v.id; if not DIT.has(id) or not R.couple(id) or partie.en_ville(): return
	if not habite(id):
		var non := "amitié 70" if partie.amis_(id) < 70 else ("c’est un peu tôt" if R.coeur(id) < 75 else ("il faut un lit" if not partie.salon.maison.objets.has("lit") else ("vous êtes en froid" if R.froid(id) else "")))
		c.bouton("Lui proposer d’emménager" + ("" if non == "" else " · " + non), proposer.bind(c, "emmenage"), non != "")
	else:
		if not F.marie:
			var non := "encore quelques jours de vie commune" if P.t - float(F.t) < 5760. else ("une bague, %d ƒ" % BAGUE if P.argent < BAGUE else ("vous êtes en froid" if R.froid(id) else ""))
			c.bouton("Demander sa main" + (" · bague à %d ƒ" % BAGUE if non == "" else " · " + non), proposer.bind(c, "mariage"), non != "")
		c.bouton("Reprendre chacun son toit", func() -> void: partir(); c.lien(-8); c.menu(c.texte.text))
func proposer(c: Causerie, quoi: String) -> void:
	var id := c.v.id; var e: Array = DIT[id][quoi]
	c.dire([["moi", e[0]], [id, e[1]]], func() -> void:
		if quoi == "mariage": F.marie = 1; P.argent -= BAGUE; partie.ajouter("fun", 60); partie.toast("Mariés ! Gus a pleuré. Il dit que c’est la sciure." if id != "gus" else "Mariés ! Gus a pleuré. Cette fois, il ne parle pas de sciure.", true)
		else: installer(id); partie.toast("%s s’installe chez toi, avec plus de cartons que prévu." % nom(), true)
		R.aimer(id, 20); partie.ajouter("social", 50); partie.son("mission", -8.); c.lien(8); partie.sauver(); c.menu(e[1]))
func installer(id: String) -> void: F.merge({avec = id, ile = int(partie.sur_ile()), t = P.t, marie = 0, faim = 70., tendre = 90., menage = partie.jourN(), paie = partie.jourN()}, true); if not partie.simule: partie.salon.visites.e(id).merge({motif = "foyer", fin = 1e12}, true)
func partir() -> void: # chacun chez soi : le couple peut continuer
	var id := avec(); if id == "": return
	reveiller(); partie.toast("%s refait ses cartons." % nom()); F.avec = ""; F.marie = 0; if not partie.simule and not partie.en_ville(): partie.salon.visites.e(id).fin = P.t + 5.
func moral() -> float: # rentrer chez soi et y trouver quelqu'un
	return 0. if F.avec == "" else ((8. if F.marie else 5.) if float(F.tendre) >= 40. else -6.)
# ---------- la vie commune ----------
func cajoler(n: float) -> void: if F.avec != "": F.tendre = clampf(float(F.tendre) + n, 0., 100.)
func vivre(gm: float) -> void:
	if F.avec == "": return
	F.faim = maxf(0., float(F.faim) - .085 * gm); F.tendre = maxf(0., float(F.tendre) - .022 * gm)
	if not ici() or partie.simule or not partie.salon.visites.chez(avec()) or au_lit: return
	if float(F.faim) < 30.: F.faim = 95.; partie.etapes.salir(1); if P.argent >= 6: P.argent -= 6
	var j := partie.jourN(); var h := partie.heure()
	if h >= 18.5 and int(F.paie) != j: F.paie = j; if not partie.weekend(): partie.gagner(38 if F.marie else 28, "%s participe" % nom())
	if h >= 19.5 and int(F.menage) != j: F.menage = j; menage()
	if float(F.tendre) < 25. and R.libre("reproche"): R.attendre("reproche", 30.); R.aimer(avec(), -9); dire("reproche", {fache = .5}); partie.toast("%s se sent un peu %s à deux." % [nom(), "seule" if avec() in Visites.ELLE else "seul"])
	if R.coeur(avec()) < 20: R.separer(avec())
func menage() -> void: # une corvee par soir, la pire
	var fait := ""; if not P.flaques.is_empty(): P.flaques.erase(P.flaques.keys()[0]); fait = "a épongé"
	elif avec() == "gus" and not P.casse.is_empty(): P.casse.erase(P.casse.keys()[0]); fait = "a réparé ce qui était en panne"
	else:
		var l: Array = partie.etapes.sales(); if l.is_empty(): return
		for t: Dictionary in l.slice(0, 3): P.traces.erase(t)
		fait = "a fait la vaisselle"
	partie.decors(); partie.toast("%s %s." % [nom(), fait], true); dire("corvee", {sourire = .7})
func dire(quoi: String, e: Dictionary) -> void: partie.jeux.parler(avec(), DIT[avec()][quoi], e)
func suivre() -> void: # a chaque image : ses allees et venues
	if not ici() or partie.bloque() or partie.salon.visites.essai: reveiller(); return
	var S := partie.salon; var id := avec(); if not S.voisins.has(id): return
	var V: Visites = S.visites; var q := V.e(id); var w: Voisin = S.voisins[id]; var h := partie.heure(); var nuit := h >= 23. or h < 7.; var pris := V.pris(id) != ""
	if q.ou in ["", "passe"] and not pris: # il rentre ; la nuit, il est deja la
		if nuit: V.maintenant(id); q.motif = "foyer"; q.fin = 1e12
		else: V.envoyer(id, "foyer")
	if q.ou != "ici" or w.dehors(): return
	q.motif = "foyer"; q.fin = 1e12
	if pris and not w.occupe and w.place <= 0.: V.partir(id); return
	if nuit and S.maison.objets.has("lit") and au_lit == null and not w.occupe and not w.assise and w.place <= 0.: au_lit = w; couche = false; marche = 0.; w.arreter()
	if au_lit and (not nuit or not S.maison.objets.has("lit")): reveiller()
	if au_lit and couche: allonger(S.maison.objets.lit)
func aller_au_lit(dt: float) -> void: # a pied, comme tout le monde
	var w := au_lit; if couche: return
	if w.occupe: au_lit = null; return # tu viens de l'aborder
	var S := partie.salon; var p: Vector2 = S.maison.objets.lit.acces if S.maison.objets.has("lit") else w.ici(); marche += dt
	if w.ici().distance_to(p) < .7 or marche > 25.: couche = true; w.occupe = true; w.chemin = PackedVector2Array(); w.jouer("idle", 0.); return
	if w.chemin.is_empty(): w.chemin = S.trouver(w.ici(), p, w)
	w.marcher(dt)
func allonger(o: Dictionary) -> void: # de l'autre cote du lit
	var w := au_lit; w.basis = o.g.basis * Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP); w.position = o.g.transform * Vector3(.36, .62, w.sq.get_bone_global_pose(w.rang.tete).origin.y - .55); w.humeur = {cligne = 1.}; w.emotion = 1.; couette(true)
func couette(deux: bool) -> void: # la couette epouse qui dort dessous : toi, l'autre, ou les deux
	var o: Dictionary = partie.salon.maison.objets.get("lit", {}); if not o.has("plat"): return
	var toi: bool = partie.occupe() and partie.act.o == "lit" and partie.act.a.get("pose", "") == "couche"; var g: Node3D = o.plat.get_parent()
	for q: String in ["autre", "deux"]:
		var m: MeshInstance3D = g.get_node_or_null(NodePath(q)); var vu := deux and toi == (q == "deux")
		if m == null and vu: m = partie.salon.meubles.piece("lit/" + q, g.get_meta("teinte", ""), g); m.name = q; m.scale = o.plat.scale; m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		if m: m.visible = vu
	o.plat.visible = not deux and not toi; o.bosse.visible = not deux and toi
func reveiller() -> void:
	if au_lit == null or not is_instance_valid(au_lit): au_lit = null; return
	var w := au_lit; au_lit = null; if not couche: return
	couche = false; couette(false); if partie.salon.causerie.v != w: w.occupe = false
	w.basis = Basis(); var o: Dictionary = partie.salon.maison.objets.get("lit", {}); var p: Vector2 = partie.salon.refuge(o.acces if not o.is_empty() else Vector2(1., 1.)); w.position = Vector3(p.x, 0, p.y); w.humeur = Voisin.QUI[w.id].humeur.duplicate(); w.attente = 3.
