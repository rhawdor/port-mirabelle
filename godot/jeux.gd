class_name Jeux extends RefCounted
# Les meubles qui servent a plusieurs : un voisin present vient jouer, trinquer ou se chauffer avec toi. Et le potager, qui pousse
const DIT := { # quand il gagne, quand il perd, quand on trinque, devant le feu
	gus = {baby = ["Dix à trois. Et j’ai mal au dos, hein. Imagine sans.", "La table penche. Je l’ai su dès la première balle."], echecs = ["Échec et mat. Tu vois, je ne sers pas qu’aux fuites.", "Ton cheval triche. Un cheval, ça va tout droit."], verre = "À la tienne. C’est fort. C’est bien.", feu = "Un bon feu, ça évite d’avoir à causer."},
	lila = {baby = ["But ! Et la foule est en délire ! La foule, c’est moi.", "Chers auditeurs, c’est un drame. On n’en parlera pas à l’antenne."], echecs = ["Attends. J’ai gagné ? J’ai gagné ! Il faut que quelqu’un note la date !", "J’ai perdu ma reine au troisième coup. On était très proches."], verre = "Je lève mon verre à cette maison, et à ceux qui la réparent !", feu = "On dirait la radio, la nuit. Ça crépite, et on se sent moins seul."},
	regis = {baby = ["J’ai gagné. Ne vérifiez pas sous la table.", "Je demande l’arbitrage vidéo. Comment ça, il n’y en a pas ?"], echecs = ["Échec et mat. J’ai vendu vos tours, au passage.", "Je ne perds pas. Je réorganise mes pertes."], verre = "Un cru modeste, servi avec conviction. Santé.", feu = "C’est idiot, une cheminée. Restons encore un peu."},
	odette = {baby = ["Soixante-quinze ans, et le poignet est toujours là !", "Je t’ai laissé gagner. C’est ce que font les gens bien élevés."], echecs = ["Mat en six coups. Ton grand-oncle en tenait huit.", "Bien joué. Maintenant, remets les pièces, et on recommence."], verre = "À la santé des absents. Ils ne savent pas ce qu’ils ratent.", feu = "Regarde les flammes. Elles racontent toujours la même histoire, et je l’aime bien."},
	basile = {baby = ["Oh. J’ai marqué. Je regardais par la fenêtre.", "Belle partie. Mes joueurs avaient besoin de repos."], echecs = ["Mat. Trente ans de nuits au phare, ça laisse du temps pour apprendre.", "Perdu. C’est la première fois qu’on me parle pendant une partie. Ça change tout."], verre = "À la lumière. Et à ceux qui la laissent allumée.", feu = "Un feu qu’on regarde à deux. Au phare, j’étais seul à regarder le mien."}}
static func recenser(note: Callable) -> void:
	for id: String in DIT: var q: Dictionary = DIT[id]; for t: String in q.baby + q.echecs + [q.verre, q.feu]: note.call(id, t)
const NIVEAU := {baby = {gus = .55, lila = .5, regis = .35, odette = .5, basile = .7}, echecs = {gus = .55, lila = .65, regis = .5, odette = .35, basile = .25}} # tes chances au debut
const MUR := 2400. # minutes de jeu pour qu'un legume soit bon a cueillir
var partie: Partie; var P: Dictionary:
	get: return partie.P
var avec: Voisin; var place := Vector2.INF; var vise := Vector2.INF; var calme := 0.
func _init(p: Partie) -> void: partie = p
func invites() -> Array: # qui est la, pour de bon
	if partie.simule or partie.en_ville(): return []
	return partie.salon.voisins.values().filter(func(w: Voisin) -> bool: return not w.absent and not w.dehors() and partie.salon.visites.chez(w.id)).map(func(w: Voisin) -> String: return w.id)
func court(id: String) -> String: return Voisin.QUI[id].nom.get_slice(" ", 0)
func a_deux(texte: String, dur: float, b: Dictionary, plus: Callable) -> Array: # la meme action avec chacun des invites
	return invites().map(func(id: String) -> Dictionary: return partie.A(texte % court(id), dur, b, {avec = id, si = "vous êtes en froid" if partie.relations.froid(id) else ""}.merged(plus.call(id), true)))
func actions(id: String) -> Array:
	match id:
		"babyfoot": return a_deux("Défier %s au baby-foot", 30, {fun = 62, social = 30, energie = -5}, func(q: String) -> Dictionary: return {fin = verdict.bind("baby", q)}) + [partie.A("Jouer tout seul, des deux côtés", 20, {fun = 26, energie = -3}, {fin = func() -> void: progres("baby"); partie.toast("Tu as gagné. Tu as aussi perdu.")})]
		"echecs": return a_deux("Jouer aux échecs avec %s", 50, {fun = 46, social = 34, confort = 12}, func(q: String) -> Dictionary: return {pose = "assis", fin = verdict.bind("echecs", q)}) + [partie.A("Étudier une ouverture", 30, {fun = 20, confort = 10}, {pose = "assis", fin = progres.bind("echecs")})]
		"bar":
			var n := invites().size(); return [partie.A("Se servir un verre", 12, {fun = 24, confort = 8}, {cout = 3, pose = "debout"}), partie.A("Offrir une tournée", 20, {fun = 30, social = 20 + n * 14}, {cout = maxi(1, n) * 4, si = "" if n > 0 else "il n’y a personne à servir", fin = tournee})]
		"cheminee":
			if not partie.feu.is_empty(): return []
			return a_deux("Regarder le feu avec %s", 35, {confort = 60, social = 40, fun = 24}, func(q: String) -> Dictionary: return {pose = "debout", cout = 3, fin = flambee.bind(q)}) + [partie.A("Faire une flambée", 25, {confort = 76, fun = 18, energie = 6}, {pose = "debout", cout = 3, fin = flambee.bind("")})]
		"etabli": return [partie.A("Bricoler un objet à vendre", 90, {fun = 6, energie = -8, hygiene = -14}, {comp = ["mecanique", 1.], si = "" if P.f.get("etabli", 0) <= P.t else "un objet par jour", fin = fabriquer})]
		"potager": return potager(0)
	return []
func progres(jeu: String) -> void: P.f["main_" + jeu] = int(P.f.get("main_" + jeu, 0)) + 1 # a force de jouer, on joue mieux
func sympathie(id: String, cle: String, n: int) -> void: # une fois par jour, sinon il suffirait de recommencer
	if partie.relations.libre(cle + id): partie.relations.attendre(cle + id, 18.); partie.relations.amitie(id, n)
func parler(id: String, t: String, e: Dictionary) -> void:
	if partie.simule or not partie.salon.voisins.has(id): return
	var S := partie.salon; var w: Voisin = S.voisins[id]; w.ressentir(e, 8.); S.causerie.bulle(w, t, maxf(3., S.duree_voix(id, t) + .4)); if S.sons and S.causerie.v == null: S.sons.taire(); S.sons.parler(id, t, w.position + Vector3(0, 1.5, 0), -9.)
func verdict(jeu: String, id: String) -> void:
	var chance: float = clampf(NIVEAU[jeu][id] + minf(.25, int(P.f.get("main_" + jeu, 0)) * .03), .1, .9); var gagne := randf() < chance; progres(jeu); sympathie(id, jeu, 6)
	if gagne: partie.ajouter("fun", 8)
	partie.toast(("Tu bats %s !" if gagne else "%s l’emporte.") % court(id), gagne); parler(id, DIT[id][jeu][1 if gagne else 0], {surpris = .5, fache = .3} if gagne else {sourire = 1.})
func tournee() -> void:
	var l := invites(); if l.is_empty(): return
	for id: String in l: sympathie(id, "verre", 4)
	var q: String = l.pick_random(); parler(q, DIT[q].verre, {sourire = .9})
func flambee(id: String) -> void:
	P.f.chaud = P.t + 720. # l'hiver, la maison reste tiede jusqu'au lendemain
	if id != "":
		sympathie(id, "feu", 5); parler(id, DIT[id].feu, {sourire = .7})
		if partie.relations.coeur(id) > 0 and partie.relations.libre("braise" + id): partie.relations.attendre("braise" + id, 18.); partie.relations.aimer(id, 4)
	if P.feu.is_empty() and randf() < .025: partie.enflammer(partie.act_o) # une braise saute du foyer
func fabriquer() -> void:
	P.f.etabli = P.t + 1080; var n := partie.niv("mecanique")
	partie.gagner(22 + n * 13, [["Un tabouret à trois pieds. Il devait en avoir quatre", "Une boîte. Elle ferme presque"], ["Un nichoir vendu", "Un porte-manteau honnête"], ["Une lampe en bois flotté", "Un petit bateau qui flotte vraiment"]][clampi(n / 2, 0, 2)].pick_random())
# ---------- potager : P.f.pot_<u> = {t : plante le, eau : dernier jour arrose, soins : combien de fois} ----------
func stade(u: int) -> int: # 0 : terre nue, 3 : bon a cueillir
	if not P.f.has("pot_%d" % u): return 0
	var age: float = P.t - float(P.f["pot_%d" % u].t); return 3 if age >= MUR else (2 if age >= MUR * .4 else 1)
func potager(u: int) -> Array:
	var k := "pot_%d" % u; var s := stade(u)
	if s == 0: return [partie.A("Planter des légumes", 30, {fun = 14, hygiene = -10, energie = -4}, {cout = 6, pose = "cueillir", fin = func() -> void: P.f[k] = {t = P.t, eau = -1, soins = 0}; garnir_tout(); partie.toast("C’est planté. Arrosé chaque jour, ce sera meilleur.")})]
	if s < 3: return [partie.A("Arroser les légumes", 10, {fun = 12}, {pose = "porter", outil = "arrosoir", si = "déjà arrosé aujourd’hui" if int(P.f[k].eau) == partie.jourN() else "", fin = func() -> void: P.f[k].eau = partie.jourN(); P.f[k].soins = int(P.f[k].soins) + 1})]
	var n := mini(3, int(P.f[k].soins))
	return [partie.A("Récolter pour la cuisine", 25, {fun = 22, hygiene = -8}, {pose = "cueillir", fin = func() -> void: P.f.erase(k); P.f.legumes = int(P.f.get("legumes", 0)) + 1 + n; garnir_tout(); partie.toast("%d paniers de légumes. Tes prochains plats seront meilleurs." % (1 + n) if n > 0 else "Un panier de légumes. Avec un peu d’eau, il y en aurait eu plus.", true)}), partie.A("Récolter et vendre", 30, {fun = 10, hygiene = -8}, {pose = "cueillir", fin = func() -> void: P.f.erase(k); garnir_tout(); partie.gagner(14 + n * 10, "Légumes vendus")})]
func garnir(m: Dictionary, g: MeshInstance3D) -> void: # ce qui pousse dans ce bac
	var s := stade(int(m.u)); if g.get_meta("stade", 0) == s: return
	g.set_meta("stade", s); var v := g.get_node_or_null("pousse"); if v: g.remove_child(v); v.queue_free()
	if s > 0: partie.salon.meubles.piece("potager/%d" % s, "", g).name = "pousse"
func garnir_tout() -> void:
	if partie.simule or partie.en_ville(): return
	for m: Dictionary in P.meubles: if m.id == "potager" and partie.amenager.poses.has(int(m.u)): garnir(m, partie.amenager.poses[int(m.u)])
# ---------- celui qui joue avec toi ----------
func suivre(dt: float) -> void: # a chaque image
	calme -= dt; if calme <= 0.: calme = 3.; garnir_tout()
	var a: Dictionary = partie.act.get("a", {}); var id: String = a.get("avec", "") if partie.occupe() else ""; if avec and not is_instance_valid(avec): avec = null
	if avec and (avec.id != id or partie.salon.causerie.v == avec): lacher()
	if id == "" or partie.salon.causerie.v != null: return
	if avec == null: prendre(id, partie.act.o); return
	var w := avec; if w.clip in Voisin.UNE or w.assise: return
	if w.chemin.size() > 0: w.marcher(dt); return
	var o: Dictionary = partie.salon.maison.objets.get(partie.act.o, {}); if o.is_empty(): return
	if o.has("face_a_face") and w.ici().distance_to(place) < .5: # l'autre tabouret
		var q: Array = o.face_a_face; w.position = q[0] + Vector3(sin(q[1]), 0, cos(q[1])) * (.06 + .45 * w.hanche0 / .92); w.rotation.y = q[1]; w.face = q[1]; w.jouer("assis", 0.); w.assise = true; w.bas = 1.; w.siege = q[2]; return
	var c: Vector3 = o.boite.get_center(); w.vers_point(Vector2(c.x, c.z)); w.tourner(dt); if w.clip != "idle": w.jouer("idle", .3)
	w.geste = "agir" if a.pose == "agir" and w.ici().distance_to(place) < .5 else ""
func prendre(id: String, k: String) -> void:
	var S := partie.salon; var w: Voisin = S.voisins.get(id); var o: Dictionary = S.maison.objets.get(k, {}); if w == null or o.is_empty(): return
	w.lever_si(); w.arreter(); w.occupe = true; avec = w; var moi := Vector2(S.joueur.position.x, S.joueur.position.z); place = w.ici()
	var l: Array = o.get("vis_a_vis", o.accs).filter(func(p: Vector2) -> bool: return S.relie(p) and p.distance_to(moi) > .5); if l.is_empty(): return # pas la place : il commente de loin
	l.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.distance_to(moi) > q.distance_to(moi)); place = l[0]; w.chemin = S.trouver(w.ici(), place, w)
func lacher() -> void:
	var w := avec; avec = null; w.geste = ""; if w.assise: w.lever_si(); w.siege = 0.; w.bas = 0.
	if partie.salon.causerie.v == w: return # la conversation s'en occupe
	w.chemin = PackedVector2Array(); w.occupe = false; w.attente = randf_range(4, 9); if w.clip == "marche": w.jouer("idle", .3)
