extends Node
# controle : -- --pville [--etape=lieux|chez|retour] : sort dans chaque lieu, y fait tout ce qu'on peut y faire, puis rentre. Marche sans affichage (--headless)
#            -- --pville --vues=maison,maison_lit,maison_douche,maison_wc,maison_telephone,rue,carte,place,bistrot,gus,lila,regis ; place:21 : a 21 h --sortie= [--leger] : images
var rates := 0
var s: Node3D:
	get: return get_tree().current_scene as Node3D
var P: Partie:
	get: return s.partie
var V: Ville:
	get: return s.partie.ville
func option(n: String) -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--%s=" % n): return a.trim_prefix("--%s=" % n)
	return ""
func verifier(quoi: String, ok: bool, detail: Variant = "") -> void:
	if not ok: rates += 1
	print("%5.1f " % (Time.get_ticks_msec() / 1000.), "[ok]   " if ok else "[RATE] ", quoi, "" if ok and str(detail) == "" else "  " + str(detail))
func images_(n: int) -> void: for k in n: await get_tree().process_frame
func attendre(f: Callable, s_: float) -> bool:
	var t0 := Time.get_ticks_msec()
	while not f.call():
		if Time.get_ticks_msec() - t0 > s_ * 1000.: return false
		await get_tree().process_frame
	return true
func arrivee(vieux := 0) -> void: # le monde est rebati : on attend la nouvelle scene
	if vieux == 0: vieux = s.get_instance_id()
	if not await attendre(func() -> bool: return s != null and s.get_instance_id() != vieux and s.is_node_ready(), 40.): verifier("arrivee", false, [P.heure(), P.vitesse, P.act.get("nom", ""), P.act.get("etat", ""), P.file, s.chemin.size(), P.recit_ouvert, P.voyage]); return
	await images_(5); passer()
func passer() -> void:
	while P.recit_ouvert and not P.voyage: P.suite_recit()
func a_l_heure(jour: int, h: float) -> void: P.P.t = jour * 1440. + h * 60.
func aller(ou: String) -> void: V.partir(ou); await arrivee()
func remplir() -> void: for k: String in P.P.b: if k != "decor": P.P.b[k] = 60.
func faire(o: String, nom: String) -> bool: # l'action, sans les trajets a pied
	remplir(); var a := P.trouver_action(o, nom)
	if a.is_empty() or a.si != "" or not s.maison.objets.has(o) or s.maison.objets[o].get("isole", false): verifier(nom, false, "absente" if a.is_empty() else (a.si if a.si != "" else "inaccessible")); return false
	P.file.clear(); P.act = {}; P.enfiler(o, nom); P.lancer(); s.chemin = PackedVector2Array(); s.but = ""; P.arrive(); await images_(1)
	if P.occupe(): P.act.t = 999.; P.finir(true)
	else: # en plusieurs etapes : on laisse faire, en accelere
		P.vit(12); var fini := await attendre(func() -> bool: return P.act.is_empty(), 40.); P.vit(1); if not fini: verifier(nom, false, "ne finit pas"); P.act = {}; return false
	await images_(1); return true
func tout_faire(ou: String) -> void:
	var n := 0; for id: String in s.maison.objets.keys():
		if id in ["chemin", "portail", "cabine"] or not s.maison.objets.has(id): continue
		var o: Dictionary = s.maison.objets[id]; verifier("%s : on atteint %s" % [ou, o.nom], s.relie(o.acces) and not o.get("isole", false), "" if s.relie(o.acces) else o.acces) if not s.relie(o.acces) or o.get("isole", false) else null
		if id.begins_with("m_") and o.type == "chaise": continue
		for a: Dictionary in P.actions(id): if a.si == "": P.P.argent = 500; if await faire(id, a.nom): n += 1
		if P.voyage: return
	verifier("%s : %d actions faites" % [ou, n], n > 3); verifier("%s : pas de vaisselle oubliee" % ou, P.P.traces.is_empty(), P.P.traces.size())
func cliquer_bouton(debut: String) -> bool:
	for b: Button in s.causerie.choix.get_children(): if b.text.begins_with(debut) and not b.disabled: b.pressed.emit(); return true
	return false
func _ready() -> void:
	await get_tree().create_timer(.6).timeout; var vues := option("vues"); if vues != "": await photos(vues); return
	passer(); P.vit(1); P.P.argent = 500; for q: String in P.rel(): P.rel()[q] = 50
	s.visites.V.imprevu = 1e12; s.visites.V.passant = 1e12
	var etape := option("etape"); if etape in ["", "lieux"]: await carte(); await lieux()
	if etape in ["", "chez"]: await chez_eux()
	if etape in ["", "retour"]: await retour()
	bilan()
func carte() -> void: # emplois du temps, puis la carte ouverte depuis la maison
	var troue := []; for q: String in ["gus", "lila", "regis"]:
		for j: String in ["0", "1"]: for c: Array in Ville.JOURNEES[q][int(j)]: if c[0] >= c[1] or not Ville.LIEUX.has(c[2]): troue.append([q, c])
		for m: Array in s.visites.EMPLOI[q]: # pris au travail : on le trouve bien sur son lieu de travail
			for j: int in m[0]: a_l_heure(j, (m[1] + m[2]) / 2.); if V.ou_est(q) != q: troue.append([q, j, m])
	verifier("la ville connait chaque voisin", Voisin.QUI.keys().all(func(q: String) -> bool: return Ville.JOURNEES.has(q) and Ville.CADEAU.has(q) and Ville.VERRE.has(q)))
	verifier("emplois du temps", troue.is_empty(), troue if troue.size() else "")
	# la carte, depuis la maison
	a_l_heure(8, 10.5); for q: String in s.voisins: s.visites.rentrer(s.voisins[q])
	P.P.traces = [{n = 3, k = "assiette", u = 0, lx = 0., lz = 0., x = 1., y = 0., z = 1.}]
	V.ouvrir(); await images_(2); verifier("la carte s’ouvre", V.visible and P.bloque() and V.plan_.get_child_count() == 6, V.plan_.get_child_count()); var t: float = P.P.t; await images_(10); verifier("le temps s’arrete devant la carte", P.P.t == t)
	var hors := V.plan_.get_children().filter(func(c: Control) -> bool: return not Rect2(Vector2.ZERO, V.plan_.size).grow(1.).encloses(c.get_rect())); verifier("les lieux tiennent dans la carte", hors.is_empty(), hors.size()); var dessus := 0
	for a: Control in V.plan_.get_children(): for b: Control in V.plan_.get_children(): if a.get_index() < b.get_index() and a.get_rect().intersects(b.get_rect()): dessus += 1
	verifier("aucun lieu n’en cache un autre", dessus == 0, dessus); verifier("le bistrot est ferme le matin", V.ferme("bistrot") != "", V.ferme("bistrot")); print("       ", Ville.LIEUX.keys().map(func(k: String) -> String: return k + " : " + V.etat(k)))
	P.P.comp.cuisine = 210.; P.tableau(); verifier("progression des competences", is_equal_approx(P.niveaux.cuisine[2].value, .5) and P.lignes_.cuisine[1].text == "Niveau 1 · 50 % vers le 2", P.lignes_.cuisine[1].text); s.distV = 14.; for k in 60: s.pousser(Vector2(.3, -.2)); s.cadrer(.2)
	verifier("la vue de loin se deplace jusqu’au bord", Vector2(s.vise.x, s.vise.z).distance_to(s.foyer) < .5, [s.vise, s.foyer]); s.recentrer()
	verifier("la console tient a l’ecran", P.jauges.get_combined_minimum_size().x <= 1450., P.jauges.get_combined_minimum_size().x)
	V.fermer(); verifier("la cabine", await faire("cabine", "Appeler un taxi") and V.visible); V.fermer(); verifier("les courses du taxi", P.actions("chemin").filter(func(a: Dictionary) -> bool: return a.has("cache")).size() == 5)
func lieux() -> void: # la place, le bistrot, une sauvegarde en ville
	var chez: Array = P.P.meubles.duplicate(true)
	V.choisir("place"); P.vit(12); await arrivee(); verifier("le taxi mene sur la place", V.ici() == "place", V.ici()); verifier("Lila y est le matin", not s.voisins.lila.absent and s.voisins.gus.absent)
	verifier("la maison attend", P.P.sortie.chez.meubles.size() == chez.size() and P.P.meubles.size() == Ville.MEUBLES.place.size()); verifier("Odette est a sa place dans l’histoire", not s.voisins.has("odette")); await tout_faire("place")
	verifier("petanque avec Lila une fois par jour", not V.neuf("boules_lila") and P.trouver_action("petanque", "Jouer à la pétanque avec Lila").si != ""); s.causerie.S.vu.lila = 1; var avant: int = P.rel().lila; s.causerie.ouvrir(s.voisins.lila); await images_(3); verifier("offrir la confiture", cliquer_bouton("Offrir un pot"), s.causerie.choix.get_children().map(func(x: Button) -> String: return x.text))
	verifier("le cadeau plait", await attendre(func() -> bool: return P.rel().lila > avant or cliquer_bouton("Continuer") and false, 30.), "%d → %d" % [avant, P.rel().lila]); s.causerie.fermer()
	a_l_heure(8, 12.2); P.vit(1); verifier("Lila s’en va a midi", await attendre(func() -> bool: return s.voisins.lila.absent, 60.))
	a_l_heure(8, 12.6); remplir(); await aller("bistrot"); verifier("au bistrot a midi", V.ici() == "bistrot" and not s.voisins.gus.absent and not s.voisins.regis.absent); verifier("la radio du bistrot", int(P.P.f.station) == 1); await tout_faire("bistrot")
	var chaises: Array = s.maison.objets.values().filter(func(o: Dictionary) -> bool: return o.get("type", "") == "chaise" and not o.isole); verifier("chaises atteignables", chaises.size() >= 7, chaises.size())
	s.causerie.S.vu.gus = 1; avant = P.rel().gus; s.causerie.ouvrir(s.voisins.gus); await images_(3); verifier("offrir un verre", cliquer_bouton("Offrir un verre")); await attendre(func() -> bool: return P.rel().gus > avant or cliquer_bouton("Continuer") and false, 30.); s.causerie.fermer(); verifier("le verre rapproche", P.rel().gus > avant)
	P.sauver(); var vieille := s.get_instance_id(); get_tree().reload_current_scene(); await arrivee(vieille); verifier("une partie sauvegardee en ville y reprend", V.ici() == "bistrot" and P.P.sortie.chez.meubles.size() == chez.size(), V.ici())
func chez_eux() -> void:
	for q: String in s.voisins: s.visites.rentrer(s.voisins[q])
	for q: Array in [["gus", 15.], ["lila", 15.], ["regis", 15.]]:
		a_l_heure(8, q[1]); remplir(); verifier("%s recoit" % q[0], V.ferme(q[0]) == "", V.ferme(q[0])); await aller(q[0]); verifier("%s est chez soi" % q[0], V.ici() == q[0] and not s.voisins[q[0]].absent); await tout_faire(q[0])
	a_l_heure(8, 17.5); await aller("lila"); verifier("Lila a l’antenne", await faire("antenne", "Passer à l’antenne avec Lila"))
func retour() -> void:
	if P.en_ville(): await aller("")
	var chez: Array = P.P.meubles.duplicate(true); var murs: int = P.P.maison.murs.size(); P.P.f.station = 2; P.P.traces = [{n = 3, k = "assiette", u = 0, lx = 0., lz = 0., x = 1., y = 0., z = 1.}]; a_l_heure(8, 16.); await aller("lila")
	# elle vient a la maison, et tout y est reste en place
	s.causerie.S.vu.lila = 1; P.rel().lila = 100; a_l_heure(8, 16.); s.causerie.ouvrir(s.voisins.lila); await images_(3); verifier("la faire venir", cliquer_bouton("La faire venir")); verifier("c’est convenu", P.P.sortie.get("suit", "") == "lila")
	await aller(""); verifier("retour a la maison", not P.en_ville() and P.P.meubles.size() == chez.size() and P.P.maison.murs.size() == murs); verifier("meubles inchanges", P.P.meubles.map(func(m: Dictionary) -> Array: return [m.id, snappedf(m.x, .01), snappedf(m.z, .01)]) == chez.map(func(m: Dictionary) -> Array: return [m.id, snappedf(m.x, .01), snappedf(m.z, .01)]))
	verifier("assiette et radio aussi", P.P.traces.size() == 1 and int(P.P.f.station) == 2, [P.P.traces.size(), P.P.f.station]); verifier("Lila est en route", s.visites.e("lila").ou in ["vient", "porte", "ici"], s.visites.e("lila").ou); verifier("on ne va pas chez elle pendant ce temps", V.ferme("lila") != "", V.ferme("lila"))
	# fermeture, et travail depuis la ville
	a_l_heure(9, 22.9); s.visites.rentrer(s.voisins.lila); await aller("bistrot"); P.P.t = 9 * 1440. + 23.05 * 60.; remplir(); P.vit(12); await arrivee(); verifier("le bistrot ferme : on rentre", not P.en_ville())
	P.embaucher("bistrot"); a_l_heure(9, 14.6); await aller("place"); verifier("partir travailler depuis la ville", P.actions("chemin").any(func(a: Dictionary) -> bool: return a.nom == "Partir travailler") and not P.actions("portail").is_empty())
	V.rentrer(); P.vit(12); await arrivee(); verifier("bouton Rentrer", not P.en_ville())
func bilan() -> void: print("RESULTAT : ", "tout passe" if rates == 0 else "%d ratés" % rates); get_tree().quit(mini(rates, 1))
func attitude(id: String) -> void: # maison_lit, maison_douche, maison_wc, maison_telephone : le personnage a l'oeuvre
	s.reprendre("", ""); s.joueur.basis = Basis(); var o: Dictionary = s.maison.objets[id]; s.joueur.position = Vector3(o.acces.x, 0, o.acces.y); var t := Time.get_ticks_msec(); s.poser(id, {lit = "couche", douche = "laver", wc = "assis"}.get(id, "parler")); print("mise en tenue : %d ms" % (Time.get_ticks_msec() - t))
	if id == "wc": s.place = 0.; s.joueur.position = o.assise[0]; s.joueur.rotation.y = o.assise[1]; s.joueur.jouer("assis", 0.)
	for k in 40: s.joueur._process(.05)
	for m: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false): if m.get_aabb().size.y > 2. and m.get_aabb().size.y < 3.2 and m.global_position.z > o.acces.y - .2 and absf(m.global_position.x - o.acces.x) < 2.: m.visible = false # le mur devant
	s.foyer = Vector2(o.boite.get_center().x, o.boite.get_center().z)
func photos(vues: String) -> void: # le rendu ne tourne que pour l'image demandee
	RenderingServer.render_loop_enabled = false; passer(); P.vit(0); for q: String in s.voisins: s.visites.rentrer(s.voisins[q])
	for v in vues.split(","):
		if v == "carte": a_l_heure(8, 12.5); V.ouvrir()
		elif v.begins_with("maison") or v == "rue": V.fermer(); a_l_heure(8, 10.)
		else: a_l_heure(8, float({place = 10.5, bistrot = 12.5, gus = 15., lila = 15., regis = 15.}[v.get_slice(":", 0)])); await aller(v.get_slice(":", 0)); P.vit(0)
		if ":" in v: P.P.t = 8 * 1440. + float(v.get_slice(":", 1)) * 60.
		s.suivre = false; s.foyer = Vector2(1.6, -.8); s.distV = 13.; s.dist = 13.
		if v == "rue": s.foyer = Vector2(8.4, 7.2); s.joueur.position = Vector3(9.1, 0, 6.1)
		if v.begins_with("maison_"): attitude(v.trim_prefix("maison_"))
		if option("dist") != "": s.distV = float(option("dist")); s.dist = s.distV
		if option("az") != "": s.azV = float(option("az")); s.az = s.azV
		await images_(25); RenderingServer.render_loop_enabled = true; await images_(3); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/ville_%s.png" % [option("sortie"), v.replace(":", "_")]); RenderingServer.render_loop_enabled = false; print("image ", v)
	get_tree().quit()
