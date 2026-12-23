extends "res://outils/essai_chapitre2.gd"
# controle : -- --pchapitre3 [--loyer|--brique] [--cavalier=gus|lila|regis] : joue tout le chapitre trois. Marche sans affichage (--headless)
#            -- --pchapitre3 --vues=bal|minuit|deux|basile|souvenirs|rayon --sortie= [--leger] : images
#            -- --pchapitre3 --jouer : prepare une partie d'essai au debut du chapitre et laisse jouer
func preparer() -> void: # la fin du chapitre deux
	super(); P.P.m = Partie.CH3; P.P.comp.cuisine = 400.; P.P.f.merge({carte = 1, bateau = 1, remis = 1, nuit_ile = 1, journal = 1, basile = 1, eclat = 1, prisme = 1, lentille = 1, montee = 1, annonce = 1, feu_ile = 1}, true)
	if "--loyer" in OS.get_cmdline_user_args() or "--brique" in OS.get_cmdline_user_args(): P.P.f.fin = "loi"
func a_l_heure(h: float) -> void: P.P.t = floorf(P.P.t / 1440.) * 1440. + h * 60.; s.suivre_heure()
func bouton(debut: String) -> Button:
	for x: Button in s.causerie.choix.get_children(): if x.text.begins_with(debut): return x
	return null
func traverser(ou: String) -> void:
	await faire("chemin", "Embarquer pour l’île" if ou == "ile" else "Prendre le bateau pour Port-Mirabelle")
	if P.recit_ouvert and not P.voyage: passer()
	await arrivee(); await images_(2); await passer()
func alleger() -> void: # encore plus leger : ni reflets ni ombres
	super(); s.sonde.visible = false; s.gi.visible = false; for l: Light3D in s.find_children("*", "Light3D", true, false): l.shadow_enabled = false
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(11); if option("vues") != "": RenderingServer.render_loop_enabled = false # rien a dessiner avant la photo
	if "--leger" in OS.get_cmdline_user_args(): alleger()
	await images_(3); await passer()
	if option("vues") != "": await vues(); return
	preparer(); await images_(2)
	if "--jouer" in OS.get_cmdline_user_args(): return
	get_tree().create_timer(150., true, false, true).timeout.connect(func() -> void: print("[RATE] trop long, mission ", P.mission()); get_tree().quit(1))
	# --- textes : tout ce qu'un voisin doit avoir ---
	for id: String in Voisin.QUI:
		for q: Array in Causerie.SUJETS: verifier("%s : %s" % [id, q[0]], Dialogues.ECHANGES[id].get(q[0], []).size() > 0)
		verifier(id + " : le reste", [Dialogues.RELANCES, Dialogues.ADIEU, Dialogues.FINI, Dialogues.NOTE, Causerie.ENTREE, Causerie.SECRET, Visites.EMPLOI].all(func(d: Dictionary) -> bool: return d.has(id)) and Dialogues.ACCUEIL[id].size() == 4 and ResourceLoader.exists("res://sons/voix_%s.wav" % id) and P.rel().has(id))
	for m: Dictionary in Chapitre3.MISSIONS: P.P.m = Partie.MISSIONS.find(m); verifier("buts de « %s »" % m.id, P.faits().size() == m.buts.size() and not P.faits().has(true), P.faits())
	P.P.m = Partie.CH3
	for r: Array in Chapitre3.recits() + Chapitre3.MISSIONS.map(func(m: Dictionary) -> Array: return m.get("fin", [])): for p: Array in r: if p.size() > 2 and not s.PLANS.has(p[2]): verifier("plan " + str(p[2]), false)
	# --- le premier bateau ---
	mission("bateau_nord"); verifier("Basile n’est pas encore la", not s.voisins.has("basile")); verifier("repere sur le quai", P.cible() == "chemin", P.cible())
	a_l_heure(14.); verifier("pas de bateau l’apres-midi", P.trouver_action("chemin", "Attendre le premier bateau").si != ""); a_l_heure(8.)
	verifier("pas de canne a peche", P.trouver_action("chemin", "Pêcher au bout du quai").is_empty())
	await faire("chemin", "Attendre le premier bateau"); await passer(); verifier("Basile est la", s.voisins.has("basile") and s.visites.chez("basile")); verifier("repere vers Basile", P.but_() == "basile", P.but_())
	s.causerie.S.vu.erase("basile"); s.causerie.ouvrir(s.voisins.basile); await images_(2); verifier("il se presente", s.causerie.texte.text.begins_with("Basile Quetsch"), s.causerie.texte.text); s.causerie.fermer()
	await parler("basile", "Le retenir"); await passer(); mission("tarte")
	# --- la tarte, des deux cotes de l'eau ---
	verifier("repere sur le mirabellier", P.cible() == "mirabellier", P.cible()); verifier("pas de tarte sans fruits", P.trouver_action("gaziniere", "Cuire la tarte aux deux prunes").si != ""); P.P.f.cueilli = P.P.t + 2000.
	await faire("mirabellier", "Choisir des mirabelles pour la tarte"); verifier("repere vers l’ile", P.cible() == "chemin", P.cible())
	await traverser("ile"); verifier("Basile a survecu au bateau", s.voisins.has("basile")); verifier("repere sur le quetschier", P.cible() == "quetschier", P.cible()); await faire("quetschier", "Choisir des quetsches pour la tarte")
	P.P.casse.clear(); P.P.comp.cuisine = 100.; verifier("il faut la cuisine 2", P.trouver_action("gaziniere", "Cuire la tarte aux deux prunes").si != "" and P.but_() == "biblio", P.but_()); P.P.comp.cuisine = 400.; P.P.casse.erase("gaziniere"); verifier("repere sur la gaziniere", P.cible() == "gaziniere", P.cible()); await faire("gaziniere", "Cuire la tarte aux deux prunes"); verifier("tarte cuite", P.P.f.has("tarte"))
	for id: String in s.voisins: s.visites.rentrer(s.voisins[id])
	a_l_heure(15.); verifier("on attend Odette", P.but_() == "odette", P.but_()); s.visites.inviter("odette"); verifier("puis Basile, qui accepte meme au travail", P.but_() == "basile" and s.visites.refus("basile") == "", P.but_()); s.visites.inviter("basile"); verifier("Basile est en route", s.visites.present("basile")); s.visites.rentrer(s.voisins.basile)
	verifier("pas de tarte sans Basile", await bouton_grise("odette", "Servir la tarte")); s.visites.maintenant("basile"); await parler("odette", "Servir la tarte"); await passer(); mission("sacoche")
	# --- le sac postal ---
	verifier("repere vers Gus", P.but_() == "gus", P.but_()); await parler("gus", "Lui emprunter sa canne"); await passer(); verifier("repere sur le ponton", P.cible() == "chemin", P.cible())
	for k in 3: verifier("pas encore de sac", not P.P.f.has("sacoche")); await faire("chemin", "Pêcher au bout du ponton"); await passer()
	verifier("sac remonte a la troisieme prise", P.P.f.has("sacoche")); await parler("basile", "Lui remettre les lettres"); verifier("les lettres se lisent", P.recit_ouvert); await passer(); mission("quai"); verifier("repere vers le bateau", P.cible() == "chemin")
	await traverser("port")
	# --- le quai ---
	var argent: int = P.P.argent
	if "--loyer" in OS.get_cmdline_user_args(): P.rel().regis = 10; verifier("la brique demande de l’amitie", await bouton_grise("regis", "Lui parler de sa brique")); await parler("regis", "Louer le quai"); verifier("quai loue", P.P.argent == argent - Chapitre3.LOCATION, argent - P.P.argent)
	elif "--brique" in OS.get_cmdline_user_args(): await parler("regis", "Lui parler de sa brique"); verifier("quai offert", P.P.argent == argent)
	else: await parler("regis", "Lui demander le quai"); verifier("quai prete", P.P.argent == argent)
	P.P.b.energie = 10.; verifier("trop de fatigue pour deblayer", P.trouver_action("chemin", "Déblayer le quai (1 sur 3)").si != "")
	for k in 3: await faire("chemin", "Déblayer le quai (%d sur 3)" % (k + 1))
	await passer(); mission("orchestre")
	# --- les preparatifs ---
	verifier("repere vers Lila", P.but_() == "lila", P.but_()); await parler("lila", "Lui confier le micro"); P.rel().basile = 10; verifier("Basile attend un peu d’amitie", await bouton_grise("basile", "Lui demander un orchestre")); P.rel().basile = 30; await parler("basile", "Lui demander un orchestre"); await parler("gus", "Lui demander une leçon"); verifier("repere sur la gaziniere", P.but_() == "gaziniere", P.but_())
	for k in 3: P.P.casse.erase("gaziniere"); await faire("gaziniere", "Cuire de la confiture (%d sur 3)" % (k + 1))
	await passer(); mission("bal")
	# --- le bal ---
	var c := option("cavalier") if option("cavalier") != "" else "lila"; for q: String in ["gus", "lila", "regis"]: P.rel()[q] = 30
	P.rel().regis = 35; verifier("repere vers le meilleur ami", P.but_() == "regis", P.but_()); verifier("personne sans amitie", await bouton_grise(c, "Ouvrir le bal")); P.rel()[c] = 60; a_l_heure(21.); verifier("pas de bal sans personne", P.trouver_action("chemin", "Descendre au bal").si != ""); await parler(c, "Ouvrir le bal"); verifier("le bal s’ouvre avec " + c, P.P.f.cavalier == c)
	a_l_heure(15.); verifier("pas de bal en plein jour", P.trouver_action("chemin", "Descendre au bal").si != ""); a_l_heure(21.)
	s.visites.maintenant("gus"); var ou: Vector3 = s.voisins.gus.position; await faire("chemin", "Descendre au bal"); verifier("le recit commence", P.recit_ouvert); await images_(3); verifier("le quai est bati, tout le monde y est", s.bal_ != null and s.voisins.values().all(func(w: Voisin) -> bool: return w.visible and w.position.z < -100.) and s.joueur.position.z < -100.)
	P.sauver(); verifier("une sauvegarde pendant le bal garde la maison", P.P.pos[1] > -20., P.P.pos)
	for k in 30:
		if s.scene_ != "bal": break
		P.suite_recit(); await images_(2)
	await images_(2); verifier("chacun a repris sa place", s.bal_ == null and s.joueur.position.z > -20. and s.voisins.gus.position.distance_to(ou) < 2., s.voisins.gus.position); verifier("Odette et Basile ont danse", P.rt.text.contains("dînera"), P.rt.text)
	await passer(); await images_(3); verifier("chapitre fini", P.P.m == Partie.MISSIONS.size() and P.P.f.has("bal"), P.mission()); P.afficher(); verifier("titre final", P.titre.text == "Un samedi sur le quai", P.titre.text)
	# --- ce qui reste ensuite ---
	P.P.t = 1440. * 26 + 21. * 60.; verifier("on danse le samedi", P.jourN() % 7 == 5 and P.trouver_action("chemin", "Danser sur le quai").si == ""); await faire("chemin", "Danser sur le quai"); P.P.t += 1440.; verifier("mais pas le dimanche", P.trouver_action("chemin", "Danser sur le quai").si != "")
	P.P.casse.erase("gaziniere"); await faire("gaziniere", "Vendre de la confiture au marché"); P.P.casse.erase("gaziniere"); verifier("une fournee par jour", P.trouver_action("gaziniere", "Vendre de la confiture au marché").si != "")
	for q: Array in Chapitre3.PRISES: verifier("on peut pecher : " + q[0], [true, false].any(func(i: bool) -> bool: return [2., 12.].any(func(h: float) -> bool: return q in Chapitre3.prises(i, h))))
	P.P.f.poissons = {}; for q: Array in Chapitre3.PRISES.slice(0, 9): P.P.f.poissons[q[0]] = 1.
	P.P.f.poissons.erase("sardine"); P.P.f.poissons.lune = 1.; argent = P.P.argent; for k in 200: if not P.P.f.has("carnet"): P.pecher()
	verifier("carnet complet", P.P.f.has("carnet") and P.P.argent > argent + 300, P.P.f.poissons)
	verifier("Basile garde l’ile, Odette le port", s.visites.insulaire("basile") and not s.visites.insulaire("odette"))
	var l := du_rayon("Souvenirs du bal"); verifier("tout est en vente", l.size() == 7 and l.all(func(k: String) -> bool: return Meubles.bloque(k, P.P.m) == "" and Meubles.bloque(k, Partie.CH3) != "")); await tresors(l)
	P.sauver(); var lu: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(s.causerie.fichier())); var q := Partie.new(); q.lire(lu.p); verifier("sauvegarde relue", q.P.m == P.P.m and q.P.f.cavalier == c and q.P.f.poissons.size() == 10); q.free()
	var v := Partie.new(); v.lire({m = Partie.CH3, argent = 10, t = 900., f = {fin = "loi", feu_ile = 1}, meubles = [], deco = 1}); verifier("partie finie au chapitre deux : elle continue", v.mission() == "bateau_nord"); v.free()
	print("RESULTAT : ", "tout passe" if rates == 0 else "%d echec(s)" % rates); get_tree().quit(1 if rates else 0)
func vues() -> void:
	var v := option("vues"); preparer(); P.P.m = Partie.CH3 + 6; P.P.f.merge({venu = 1, bal = 1, cavalier = option("cavalier") if option("cavalier") != "" else "lila"}); s.inviter("basile"); for w: Voisin in s.voisins.values(): s.visites.maintenant(w.id)
	a_l_heure(22. if v in ["bal", "minuit", "deux"] else 14.); await images_(2); s.suivre = false; print("pret")
	match v:
		"bal", "minuit": P.recit(Chapitre3.OUVERTURE if v == "bal" else Chapitre3.MINUIT)
		"deux": P.recit(Chapitre3.LETTRES.slice(-1))
		"basile": s.fige = true; P.visible = false; var w: Voisin = s.voisins.basile; w.position = Vector3(2.2, 0, 4.4); w.rotation.y = .2; w.jouer("idle", 0.); for x: Voisin in s.voisins.values(): x.visible = x == w
		"souvenirs":
			P.visible = false; s.fige = true; for w: Voisin in s.voisins.values(): w.visible = false
			var k := 0; for id: String in ["confiturier", "gramophone", "emetteur", "phares"]: P.P.meubles.append({u = 9900 + k, id = id, x = 2.7 + k * 1.3, z = 3.9, r = 0.}); k += 1
			P.P.meubles += [{u = 9910, id = "piste", x = 5., z = 5.3, r = 0.}, {u = 9911, id = "poisson", x = 1.35, z = 3.02 + .0, r = 0., y = 1.5}, {u = 9912, id = "lampions", x = 4.6, z = 4.6, r = 0.}]; P.amenager.installer()
		"rayon": P.afficher(); P.amenager.ouvrir(); P.amenager.aller_rayon("Souvenirs du bal")
	if v in ["souvenirs", "basile"]: var f := Vector2(4.6, 4.2) if v == "souvenirs" else Vector2(2.2, 4.2); s.foyer = f; s.joueur_vise = Vector3(f.x, .5, f.y); s.azV = .1; s.az = .1; s.distV = 8. if v == "souvenirs" else 4.6; s.dist = s.distV; s.inclin = .12; for k in 12: s.cadrer(1.)
	var fin := Time.get_ticks_msec() + 2500; while Time.get_ticks_msec() < fin: await images_(1)
	RenderingServer.render_loop_enabled = true; await images_(3); RenderingServer.force_draw(false); s.get_viewport().get_texture().get_image().save_png("%s/c3_%s.png" % [option("sortie"), v]); print("image ", v); get_tree().quit()
