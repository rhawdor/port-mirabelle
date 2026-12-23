extends Node
# controle : -- --pchapitre2 [--don] : joue tout le chapitre deux, traversees comprises. Marche sans affichage (--headless)
#            -- --pchapitre2 --vues=maison|jardin|phare|deux|ponton|port|large|veranda|tresors|bains|rayon --sortie= [--leger] : images
#            -- --pchapitre2 --jouer : prepare une partie d'essai au debut du chapitre et laisse jouer
var rates := 0
var s: Node3D:
	get: return get_tree().current_scene as Node3D
var P: Partie:
	get: return s.partie
func option(n: String) -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--%s=" % n): return a.trim_prefix("--%s=" % n)
	return ""
func verifier(quoi: String, ok: bool, detail: Variant = "") -> void:
	if not ok: rates += 1
	print("[ok]   " if ok else "[RATE] ", quoi, "" if ok and str(detail) == "" else "  " + str(detail))
func images_(n: int) -> void: for k in n: await get_tree().process_frame
func passer() -> void:
	for k in 60:
		if not P.recit_ouvert or P.voyage: return
		P.suite_recit(); await get_tree().process_frame
func preparer() -> void: # la fin du chapitre un
	P.P.m = Partie.CH2; P.P.argent = 3000; P.P.t = 1440. * 21 + 600.; P.P.comp.mecanique = 600.
	P.P.f = {intro = 1, lettre = 1, mange = 1, douche = 1, embauche = 1, taxe = 1, promo = 1, achat = 1, radio = 1, message = 1, coffret = 1, cle = 1, phare = 1, antenne = 1, fin = "ami"}
	for q: String in P.rel(): P.rel()[q] = 60
	for k: String in P.P.b: P.P.b[k] = 80.
	s.inviter("odette"); s.visites.rentrer(s.voisins.odette)
func faire(o: String, nom: String) -> bool: # l'action, sans le trajet a pied
	for k: String in P.P.b: if k != "decor": P.P.b[k] = 80.
	var a := P.trouver_action(o, nom)
	if a.is_empty() or a.si != "" or not s.maison.objets.has(o) or s.maison.objets[o].get("isole", false): verifier(nom, false, a.get("si", "absente") if a.is_empty() or a.si != "" else "inaccessible"); return false
	P.file.clear(); P.act = {}; P.enfiler(o, nom); P.lancer(); s.chemin = PackedVector2Array(); s.but = ""; P.arrive(); await get_tree().process_frame
	if P.occupe(): P.act.t = 999.; P.finir(true)
	await get_tree().process_frame; return true
func parler(q: String, debut: String) -> bool:
	s.causerie.fermer(); s.visites.maintenant(q); s.causerie.S.vu[q] = 1; s.causerie.ouvrir(s.voisins[q]); await images_(2)
	var b: Button = null; for x: Button in s.causerie.choix.get_children(): if x.text.begins_with(debut): b = x
	if b == null or b.disabled: verifier(debut, false, s.causerie.choix.get_children().map(func(x: Button) -> String: return x.text)); s.causerie.fermer(); return false
	b.pressed.emit()
	for k in 30:
		await images_(2); if s.causerie.v == null: break
		var c: Array = s.causerie.choix.get_children().filter(func(x: Button) -> bool: return x.text == "Continuer"); if c.is_empty(): break
		c[0].pressed.emit()
	s.causerie.fermer(); await images_(2); return true
func du_rayon(r: String) -> Array: return Meubles.DEBLOQUE.keys().filter(func(k: String) -> bool: return Meubles.C[k][5] == r)
func tresors(l_: Array) -> void: # chaque meuble special se pose, se laisse atteindre et sert vraiment
	verifier("rien avant l’heure", l_.all(func(k: String) -> bool: return Meubles.bloque(k, Partie.CH2) != "")); verifier("un meuble ordinaire n’est jamais bloque", Meubles.bloque("piano", 0) == "")
	for id: String in l_:
		var garde: Array = P.P.meubles.duplicate(true); var mis := false
		for k in 1500:
			var p := Vector2(randf_range(-4.9, 9.), randf_range(-5.7, 5.8)).snapped(Vector2(.05, .05)); var r := randi() % 4 * PI / 2; var y := 0.
			if Meubles.genre(id) == "mur": p = Vector2(7.9, -1.28 + .08); r = 0.; y = 1.6; if k: p.x = 4.2
			if Meubles.genre(id) == "mur" and not P.sur_ile(): p = Vector2(randf_range(-3.4, 8.4), -2.8)
			if P.amenager.refus(id, p, r, y) != "": continue
			P.P.meubles.append({u = 9900, id = id, x = p.x, z = p.y, r = r, y = y} if y > 0. else {u = 9900, id = id, x = p.x, z = p.y, r = r}); P.amenager.installer(); mis = true; break
		verifier("poser : " + id, mis)
		var o: String = "m_9900" if s.maison.objets.has("m_9900") else ""; for q: String in s.maison.objets: if s.maison.objets[q].get("type", "") == id and o == "": o = q
		if mis and Meubles.genre(id) == "":
			var l: Array = P.actions(o); verifier("servir : " + id, not l.is_empty() and s.maison.objets.has(o)); if not l.is_empty() and l[0].si == "" and id != "fresnel": await faire(o, l[0].nom)
		P.P.meubles = garde; P.amenager.installer()
	P.recit_ouvert = false
func bouton_grise(q: String, debut: String) -> bool:
	s.visites.maintenant(q); s.causerie.S.vu[q] = 1; s.causerie.ouvrir(s.voisins[q]); await images_(2); var r := false
	for x: Button in s.causerie.choix.get_children(): if x.text.begins_with(debut): r = x.disabled
	s.causerie.fermer(); return r
func arrivee() -> void: # attend que l'autre maison soit prete
	var avant := s
	for k in 4000:
		await get_tree().process_frame
		if get_tree().current_scene != null and not is_same(get_tree().current_scene, avant) and s.get("cam") != null and s.is_node_ready(): break
	await images_(4); s.fige = false
func isoles() -> Array: return s.maison.objets.keys().filter(func(k: String) -> bool: return s.maison.objets[k].get("isole", false))
func mission(id: String) -> void: verifier("mission « %s »" % id, P.mission() == id, "" if P.mission() == id else "en fait : %s %s" % [P.mission(), P.faits()])
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(7); if "--leger" in OS.get_cmdline_user_args(): alleger()
	await images_(3); await passer()
	if option("vues") != "": await vues(); return
	preparer(); await images_(2)
	if "--jouer" in OS.get_cmdline_user_args(): return
	get_tree().create_timer(150., true, false, true).timeout.connect(func() -> void: print("[RATE] trop long, mission ", P.mission()); get_tree().quit(1))
	# --- a Port-Mirabelle ---
	mission("carte"); verifier("repere sur la boite aux lettres", P.cible() == "boite", P.cible()); verifier("Odette est partie", s.visites.refus("odette") != "" and s.visites.loin("odette"))
	verifier("pas encore de bateau", P.trouver_action("chemin", "Embarquer pour l’île").is_empty())
	await faire("boite", "Lire la carte postale"); await passer(); mission("traversee"); verifier("repere vers Gus", P.but_() == "gus", P.but_())
	await parler("gus", "Lui demander un bateau"); verifier("bateau obtenu", P.P.f.has("bateau")); verifier("repere vers le quai", P.cible() == "chemin")
	P.P.meubles.append({u = 777, id = "gnome", x = 4.4, z = 4.2, r = 0.}); P.amenager.installer(); P.P.casse.lavabo = 1; P.P.mieux.literie = 1
	var port := JSON.stringify([P.P.maison, P.P.meubles]); var argent: int = P.P.argent
	await faire("chemin", "Embarquer pour l’île"); verifier("recit de la traversee", P.recit_ouvert); var ancienne := s; passer(); await arrivee(); verifier("nouvelle scene", not is_same(s, ancienne))
	# --- sur l'ile ---
	verifier("on est sur l’île", P.sur_ile()); verifier("cinq pieces", s.plan.T.n - 1 == 5, s.plan.T.n - 1); verifier("tout est accessible", isoles().is_empty(), isoles())
	verifier("meubles de l’île", P.P.meubles.size() == Ile.MEUBLES.size(), P.P.meubles.size()); verifier("argent garde", P.P.argent == argent, P.P.argent); verifier("Odette attend dans le jardin", s.visites.chez("odette") and s.voisins.odette.visible)
	for m: Dictionary in P.P.meubles.duplicate(): # chaque meuble tient a sa place d'apres les regles de l'editeur
		if Meubles.genre(m.id) == "pose": continue
		P.P.meubles.erase(m); P.amenager.installer(); var non: String = P.amenager.refus(m.id, Vector2(m.x, m.z), m.r, m.get("y", 0.)); P.P.meubles.append(m); P.amenager.installer()
		if non != "": verifier("place de : " + m.id, false, non)
	verifier("pannes d’arrivee", P.P.casse.has("douche") and P.P.casse.has("gaziniere") and P.P.flaques.has("douche"), P.P.casse); verifier("ameliorations restees au port", P.P.mieux.is_empty())
	for k in 200: await get_tree().process_frame; if P.mission() == "refuge": break
	await passer(); mission("refuge"); verifier("repere sur la panne", P.cible() in ["douche", "gaziniere"], P.cible())
	var de: Vector2 = Maison.PORTAIL; for o: String in ["lit", "douche", "biblio", "boite", "quetschier", "phare_ile"]: var l: PackedVector2Array = s.trouver(de, s.maison.objets[o].acces, s.joueur); verifier("a pied du portail : " + o, not l.is_empty() and l[-1].distance_to(s.maison.objets[o].acces) < .3)
	verifier("la porte d’entree est trouvee par les visiteurs", s.visites.seuil()[1].distance_to(Vector2(1., 1.32)) < .1, s.visites.seuil())
	await faire("flaque_douche", "Éponger"); await faire("douche", "Faire venir Gus"); verifier("une seule panne ne suffit pas", not P.faits()[0]); await faire("gaziniere", "Faire venir Gus"); P.avancer_histoire(); verifier("tout remarche", P.faits()[0], P.P.casse)
	verifier("le Cadre du port ne suit pas", P.P.b.decor < 72., P.P.b.decor); await faire("lit", "Dormir"); verifier("premiere nuit", P.faits()[1]); verifier("Cadre de depart modeste", P.ordre() <= 61., P.ordre())
	for q: Array in [["malle", Vector2(7.8, .2), 0.], ["fleurs", Vector2(8.1, 2.7), 0.], ["plante", Vector2(2.1, -5.5), 0.]]: var non: String = P.amenager.refus(q[0], q[1], q[2]); P.amenager.main = {u = 0, id = q[0]}; P.amenager.poser(q[0], q[1], q[2]); if non != "": print("       (", q[0], " : ", non, ")")
	verifier("Cadre atteignable avec trois achats", P.ordre() >= 72., P.ordre()); P.P.b.decor = P.ordre(); P.avancer_histoire(); await passer(); mission("journal")
	# --- aller-retour : chaque maison garde son etat ---
	var ile := JSON.stringify([P.P.maison, P.P.meubles]); await faire("chemin", "Prendre le bateau pour Port-Mirabelle"); await arrivee(); verifier("retour au port", not P.sur_ile())
	var plat := func(x: String) -> String: return JSON.stringify(JSON.parse_string(x))
	verifier("maison d’Odette intacte", plat.call(JSON.stringify([P.P.maison, P.P.meubles])) == plat.call(port)); verifier("panne et literie du port gardees", P.P.casse.has("lavabo") and P.P.mieux.has("literie"), [P.P.casse, P.P.mieux]); verifier("repere vers le bateau", P.cible() == "chemin", P.cible())
	await faire("chemin", "Embarquer pour l’île"); await arrivee(); verifier("maison de l’île intacte", P.sur_ile() and plat.call(JSON.stringify([P.P.maison, P.P.meubles])) == plat.call(ile)); mission("journal")
	# --- la suite de l'histoire ---
	await faire("biblio", "Chercher le journal du gardien"); await passer(); verifier("repere vers Odette", P.but_() == "odette"); await parler("odette", "Lui montrer le journal"); await passer(); mission("lentille")
	verifier("Gus attend les deux morceaux", await bouton_grise("gus", "Lui confier les morceaux")); await faire("quetschier", "Creuser entre les racines"); await passer(); argent = P.P.argent
	if "--don" in OS.get_cmdline_user_args(): await parler("regis", "Lui parler du phare"); verifier("prisme offert", P.P.f.has("prisme") and P.P.argent == argent, P.P.argent)
	else: P.rel().regis = 10; verifier("Regis refuse sans amitie", await bouton_grise("regis", "Lui parler du phare")); await parler("regis", "Racheter"); verifier("prisme paye", P.P.f.has("prisme") and P.P.argent == argent - Chapitre2.PRIX, argent - P.P.argent)
	await parler("gus", "Lui confier les morceaux"); await passer(); mission("feu")
	P.P.comp.mecanique = 300.; verifier("il faut la mecanique 3", P.trouver_action("phare_ile", "Monter la lentille").si != ""); P.P.comp.mecanique = 600.; await faire("phare_ile", "Monter la lentille"); verifier("on ne rallume pas sans Lila", P.trouver_action("phare_ile", "Allumer le phare").si != "")
	await parler("lila", "Lui demander d’ouvrir"); P.P.t = floorf(P.P.t / 1440.) * 1440. + 12. * 60.; verifier("pas en plein jour", P.trouver_action("phare_ile", "Allumer le phare").si != ""); P.P.t += 10. * 60.; s.suivre_heure()
	await faire("phare_ile", "Allumer le phare"); await passer(); await images_(3); verifier("chapitre fini", P.P.m == Partie.CH3 and P.P.f.has("feu_ile"), P.mission()); verifier("le phare tourne", s.phare_ile[1].visible)
	verifier("tous les tresors sont en vente a la fin", du_rayon("Trésors de l’île").all(func(k: String) -> bool: return Meubles.bloque(k, P.P.m) == "")); await tresors(du_rayon("Trésors de l’île"))
	P.sauver(); var lu: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(s.causerie.fichier())); var q := Partie.new(); q.lire(lu.p); verifier("sauvegarde relue", q.sur_ile() and q.P.m == P.P.m and q.P.ailleurs.meubles.size() == P.P.ailleurs.meubles.size()); q.free()
	var v := Partie.new(); v.lire({m = 12, argent = 10, t = 900., f = {fin = "loi"}, meubles = [], deco = 1}); verifier("ancienne partie terminee : elle continue au chapitre deux", v.mission() == "carte" and not v.sur_ile() and v.P.ailleurs.is_empty()); v.free()
	print("RESULTAT : ", "tout passe" if rates == 0 else "%d echec(s)" % rates); get_tree().quit(1 if rates else 0)
func alleger() -> void: # rendu sans carte graphique : on coupe les effets couteux
	var e: Environment = s.env; e.ssao_enabled = false; e.ssil_enabled = false; e.ssr_enabled = false; e.glow_enabled = false; s.get_viewport().msaa_3d = Viewport.MSAA_DISABLED; print("leger ", Time.get_ticks_msec())
func vues() -> void:
	var v := option("vues"); if v != "port" and not P.sur_ile(): preparer(); P.P.m = Partie.CH2 + 2; P.P.f.merge({carte = 1, bateau = 1}); P.P.t = 1440. * 21 + 15. * 60.; if v == "deux": P.P.f.feu_ile = 1; P.voyager("ile"); await arrivee(); await passer()
	if v == "port" and P.sur_ile(): P.voyager("port"); await arrivee(); await passer()
	if v == "deux" and not P.P.f.has("feu_ile"): P.P.f.feu_ile = 1
	P.vit(0); s.fige = true; s.suivre = false; print("pret ", Time.get_ticks_msec())
	var l: Array = {maison = [["maison", Vector2(1.6, -.4), .5, 13., 15.]], jardin = [["jardin", Vector2(1., 3.4), .72, 10., 15.]], phare = [["phare", Vector2(-1., -3.), .75, 15.9, 15.]], deux = [["ile", null, 0., 0., 22.], ["deux", null, 0., 0., 22.]], port = [["port", Vector2(2.4, 1.), .72, 13., 15.]], ponton = [["ponton", null, 0., 0., 17.]], veranda = [["veranda", Vector2(-.2, -4.6), .3, 9., 15.], ["maison", Vector2(2., -1.), .5, 16.5, 15.]], tresors = [["tresors", Vector2(4.6, 3.2), .1, 8.5, 15.], ["tresors_2", Vector2(7.8, 3.2), .1, 8., 15.]], bains = [["sabot", Vector2(6., 1.6), .5, 5.5, 15.], ["bain", Vector2(6., 4.), .5, 6., 15.], ["hamac", Vector2(8.5, 3.6), .5, 5.5, 15.]], rayon = [["rayon", Vector2(2., -1.), .5, 16., 15.]], large = [["large", Vector2(12., 7.), -.9, 15., 15.]]}[v]
	if v == "tresors": # toute la collection alignee dans le jardin
		var k := 0; for id: String in du_rayon("Trésors de l’île"): P.P.meubles.append({u = 9900 + k, id = id, x = 3.6 + (k % 4) * 1.75, z = 1.5 + (k / 4) * 1.75, r = 0.}.merged({y = 1.4} if id == "barometre" else {})); k += 1
		P.P.maison.murs = P.P.maison.murs.filter(func(w: Dictionary) -> bool: return maxf(w.a[1], w.b[1]) < 1.4); s.plan.construire(); P.amenager.installer()
	if v == "bains": # quelqu'un s'en sert
		P.P.meubles = P.P.meubles.filter(func(m: Dictionary) -> bool: return Meubles.genre(m.id) == "mur") + [{u = 9901, id = "sabot", x = 6., z = 1.6, r = 0.}, {u = 9902, id = "bain", x = 6., z = 4., r = 0.}, {u = 9903, id = "hamac", x = 8.5, z = 3.6, r = 0.}]
		P.P.maison.murs = P.P.maison.murs.filter(func(w: Dictionary) -> bool: return maxf(w.a[1], w.b[1]) < 1.4); s.plan.construire(); P.amenager.installer()
	if v == "rayon": P.P.m = Partie.CH2 + 4; P.afficher(); P.amenager.ouvrir(); P.amenager.aller_rayon("Trésors de l’île")
	for w: Voisin in s.voisins.values(): w.visible = w.visible and v != "ponton"
	for q: Array in l:
		if v == "bains":
			s.reprendre("", "assis"); s.poser("m_990%d" % (l.find(q) + 1), "assis"); s.joueur.visible = true; RenderingServer.render_loop_enabled = false; P.vit(1); var fin := Time.get_ticks_msec() + 6500
			while Time.get_ticks_msec() < fin: await images_(1)
			P.vit(0); RenderingServer.render_loop_enabled = true
		P.P.t = floorf(P.P.t / 1440.) * 1440. + q[4] * 60.; s.suivre_heure(); if q[1] == null: s.scene_ = q[0]; P.visible = false
		else: s.foyer = q[1]; s.joueur_vise = Vector3(q[1].x, 0, q[1].y); s.azV = q[2]; s.az = q[2]; s.distV = q[3]; s.dist = q[3]; s.inclin = .1 if v == "phare" else .25; for k in 12: s.cadrer(1.)
		s.suivre_heure(); await images_(4); RenderingServer.force_draw(false); s.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [option("sortie"), q[0]]); print("image ", q[0], " ", Time.get_ticks_msec())
	get_tree().quit()
