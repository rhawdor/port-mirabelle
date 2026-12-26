extends "res://outils/essai_chapitre2.gd"
# controle : -- --pquotidien : difficulte, envies, vie a deux, travail, saisons, chat, pause en pleine discussion. Marche sans affichage
#            -- --pquotidien --vues=pluie|neige|automne|chat|dodo|etoiles|discussion|travail --sortie= : images
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(5); var v := option("vues"); if v != "": RenderingServer.render_loop_enabled = false
	await images_(3); await passer(); preparer(); await images_(2)
	if v != "": await vue(v); return
	get_tree().create_timer(150., true, false, true).timeout.connect(func() -> void: print("[RATE] trop long"); get_tree().quit(1))
	await difficulte(); await envies(); await couple(); await travail(); await ciel(); await minou(); await pause()
	print("RESULTAT ", "tout va bien" if rates == 0 else "%d rates" % rates); get_tree().quit(mini(rates, 1))
func plein(n := 80.) -> void: for k: String in P.P.b: P.P.b[k] = n
func difficulte() -> void:
	var vieille := P.P.duplicate(true); for k: String in ["defi", "envies", "foyer", "chat"]: vieille.erase(k)
	var q := Partie.new(); q.simule = true; q.lire(JSON.parse_string(JSON.stringify(vieille))); verifier("vieille sauvegarde", q.P.defi == 1 and q.P.envies.l == [] and q.P.foyer.avec == "" and q.P.chat.is_empty()); q.free()
	var p := []; var f := []; for d in 3: P.P.defi = d; p.append(P.perte("faim")); f.append(P.defi.facture())
	verifier("la faim presse de plus en plus", p[0] < p[1] and p[1] < p[2], p); verifier("les factures aussi", f[0] < f[1] and f[1] < f[2], f); P.P.defi = 1
	var f0 := P.defi.facture(); P.P.meubles.append({u = 9970, id = "lit_d", x = 0., z = 0., r = 0.}); verifier("posséder coûte", P.defi.facture() > f0, [f0, P.defi.facture()]); P.P.meubles.pop_back()
	plein(8.); verifier("au fond du trou, pas d’étude", P.trouver_action("biblio", "Étudier la cuisine").si != ""); verifier("mais on peut lire", P.trouver_action("biblio", "Lire un roman de gare").si == ""); verifier("et cuisiner", P.trouver_action("gaziniere", "Cuisiner un bon plat").si == ""); plein(); verifier("le moral revenu, on étudie", P.trouver_action("biblio", "Étudier la cuisine").si == "")
	P.systeme.ouvrir(); P.systeme.difficulte(); verifier("choix au menu", P.systeme.corps.get_child_count() == 9, P.systeme.corps.get_child_count()); P.systeme.fermer()
	P.rel().gus = 50; P.P.f.hier = P.rel().duplicate(); P.P.f.oubli = -1; P.defi.quotidien(); verifier("l’amitié s’use", P.rel().gus == 49, P.rel().gus)
func envies() -> void:
	var V := P.envies; V.essai = false; P.P.t = 1440. * 22 + 480.; P.P.envies.l.clear(); V.avancer(); V.avancer(); V.avancer()
	verifier("un défi et deux envies", P.P.envies.l.size() == 3 and float(P.P.envies.l[0].fin) > 0., P.P.envies.l.map(V.texte)); var vus := {}
	for k in 300:
		var n: int = P.P.envies.l.size(); if n > 0: var e: Dictionary = P.P.envies.l[0]; vus[e.k] = 1; if V.texte(e) == "" or "%" in V.texte(e): verifier("texte de " + e.k, false, V.texte(e))
		P.P.envies.l.clear(); V.ajouter(k % 3 == 0)
	verifier("envies variées", vus.size() >= 9, vus.keys())
	P.P.envies.l = [{k = "acte", x = "Se rafraîchir", n = 0, pts = 2, fin = P.P.t + 600., base = 0, ok = 0}]; P.P.envies.pts = 0; P.P.envies.serie = 0; var a0: int = P.P.argent; P.P.envies.jour = P.jourN(); P.P.envies.repos = 1e12
	V.acte({nom = "Dormir", a = {}}); V.avancer(); verifier("pas encore", P.P.envies.l.size() == 1); await faire("lavabo", "Se rafraîchir"); V.avancer(); verifier("défi réussi", P.P.envies.pts == 2 and P.P.envies.serie == 1 and P.P.argent > a0, P.P.envies)
	P.P.envies.l = [{k = "gain", x = "", n = 60, pts = 1, fin = P.P.t + 5., base = 0, ok = 0}]; P.P.t += 10.; V.avancer(); verifier("défi manqué, série perdue", P.P.envies.l.is_empty() and P.P.envies.serie == 0)
	P.P.envies.l = [{k = "gain", x = "", n = 60, pts = 1, fin = 0., base = 0, ok = 0}]; P.gagner(70, "Essai"); V.avancer(); verifier("argent gagné", P.P.envies.l.is_empty())
	P.P.envies = JSON.parse_string(JSON.stringify(P.P.envies)); P.P.envies.pts = 60.; var v0 := P.perte("vessie"); for k: String in Envies.AVANTAGES: V.acheter(k)
	verifier("avantages acquis", P.P.envies.av.size() == Envies.AVANTAGES.size() and P.P.envies.pts == 0, P.P.envies); verifier("ils servent", P.perte("vessie") < v0); V.boutique(); verifier("boutique ouverte", P.carte.visible); (P.carte.choix.get_child(-1) as Button).pressed.emit(); verifier("boutique fermée", not P.carte.visible); P.P.envies.av.clear(); V.essai = true
func couple() -> void:
	var F := P.foyer; P.P.f.fin = "loi"; P.P.t = 1440. * 21 + 1260.; P.P.argent = 3000
	for id: String in Foyer.DIT:
		P.P.liens.couple = id; P.P.liens.coeur[id] = 90; P.rel()[id] = 80; P.P.liens.froid.clear(); s.visites.essai = false; s.visites.maintenant(id); s.causerie.S.vu[id] = 1; s.causerie.ouvrir(s.voisins[id]); await images_(2); P.relations.ouvrir()
		var b: Array = s.causerie.choix.get_children().filter(func(x: Button) -> bool: return x.text.begins_with("Lui proposer d’emménager")); verifier("proposer à " + id, b.size() == 1 and not b[0].disabled); if b.is_empty(): continue
		b[0].pressed.emit(); await derouler(); verifier("  s’installe", F.habite(id), P.P.foyer); s.causerie.fermer(); P.P.foyer.t = P.P.t - 9000.; s.visites.maintenant(id); s.causerie.ouvrir(s.voisins[id]); await images_(2); P.relations.ouvrir()
		b = s.causerie.choix.get_children().filter(func(x: Button) -> bool: return x.text.begins_with("Demander sa main")); verifier("  bague", b.size() == 1 and not b[0].disabled, b); if b.is_empty(): continue
		b[0].pressed.emit(); await derouler(); verifier("  mariés", int(P.P.foyer.marie) == 1 and "mariés" in P.relations.etat(id)); s.causerie.fermer()
		P.P.t = 1440. * 21 + 1430.; F.suivre(); Engine.time_scale = 6.; for k in 4000: await get_tree().process_frame; if F.couche: break
		verifier("  au lit la nuit", F.couche and F.au_lit == s.voisins[id]); Engine.time_scale = 1.; await images_(2); verifier("  sous la couette", not s.maison.objets.lit.plat.visible); P.P.t = 1440. * 22 + 425.; await images_(3); verifier("  debout le matin", F.au_lit == null and absf(s.voisins[id].basis.y.y - 1.) < .01)
		P.P.t = 1440. * 22 + (1080. if id == "lila" else 600.); await images_(3); verifier("  part travailler", s.visites.e(id).ou in ["part", ""], s.visites.e(id).ou); s.visites.rentrer(s.voisins[id]); P.P.t = 1440. * 22 + 1210.; await images_(3); verifier("  rentre", s.visites.e(id).ou in ["vient", "ici"], s.visites.e(id).ou); s.visites.maintenant(id)
		P.P.liens.jour.clear(); var a0: int = P.P.argent; P.P.foyer.paie = -1; P.P.foyer.menage = -1; P.P.traces.clear(); P.etapes.salir(3); F.vivre(1.); verifier("  participe et range", P.P.argent > a0 and P.etapes.sales().is_empty(), [a0, P.P.argent])
		P.P.foyer.tendre = 10.; var c0: int = P.relations.coeur(id); F.vivre(1.); verifier("  négligé, il le dit", P.relations.coeur(id) < c0); P.relations.separer(id); verifier("  séparation", F.avec() == "" and P.P.liens.couple == "")
		s.visites.rentrer(s.voisins[id]); P.P.t = 1440. * 21 + 1260.
	s.visites.essai = true
func derouler() -> void:
	for k in 200:
		await get_tree().process_frame; var c: Array = s.causerie.choix.get_children().filter(func(x: Button) -> bool: return x.text == "Continuer")
		if c.is_empty(): return
		c[0].pressed.emit()
func travail() -> void:
	for m: String in Partie.METIERS:
		P.embaucher(m); P.P.argent = 500
		for k: String in Service.HISTOIRES[m] + Service.PARTOUT: for i: int in P.service.histoire(k)[2].size():
			P.service.lancer(k); (P.carte.choix.get_child(i) as Button).pressed.emit(); var t: String = P.carte.texte.text; if t == "" or "%" in t: verifier("suite de " + k, false, t)
			(P.carte.choix.get_child(0) as Button).pressed.emit(); if P.carte.visible: verifier("carte fermée", false, k)
	P.imprevus.essai = false; P.P.f.service = 0; P.act = {o = "portail", nom = "Travailler", etat = "faire", t = 200., a = P.A("Travailler", 400, {}, {pose = "absent"})}; P.service.suivre(); verifier("une décision au travail", P.carte.visible); P.carte.fermer(); P.service.suivre(); verifier("une seule par jour", not P.carte.visible); verifier("la suivante dans six jours au moins", int(P.P.f.service) >= P.jourN() + 6); verifier("les imprévus patientent", float(P.P.imprevu.prochain) >= P.P.t + 2880.); P.act = {}; P.imprevus.essai = true; P.P.job = {}
func ciel() -> void:
	var S := P.saisons; var n := [0, 0, 0, 0]; for j in 280: n[j / 7 % 4] += int(not S.heures(j).is_empty())
	verifier("il pleut surtout en automne", n[1] > n[0] and n[0] > 0 and n[2] > 0, n); P.P.meubles.append({u = 9982, id = "potager", x = 3.6, z = 4.2, r = 0.}); P.amenager.installer()
	for sa in 4:
		var jo := -1; for j in range(28 * 3 + sa * 7, 28 * 3 + sa * 7 + 7): if not S.heures(j).is_empty(): jo = j; break
		if jo < 0: for j in range(28 * 4 + sa * 7, 28 * 9): if j / 7 % 4 == sa and not S.heures(j).is_empty(): jo = j; break
		P.P.f.pot_9982 = {t = P.P.t, eau = -1, soins = 0}; P.P.t = jo * 1440. + 60.; await images_(3); verifier("%s : sec la nuit" % Saisons.NOMS[sa], S.gouttes == null); P.P.t = jo * 1440. + S.heures(jo)[0] * 60. + 5.; await images_(3)
		verifier("  il tombe quelque chose", S.gouttes != null and S.gouttes.multimesh.instance_count > 300); verifier("  le potager boit", (int(P.P.f.pot_9982.soins) == 1) == (sa != 2), P.P.f.pot_9982); verifier("  la goutte évite le salon", not S.dehors(Vector2(.5, .5)))
	P.P.t = 1440. * (28 * 3 + 15) + 700.; P.P.f.erase("chaud"); plein(); var c := P.perte("confort"); P.jeux.flambee(""); P.P.feu = {}; verifier("une flambée réchauffe", P.perte("confort") < c); verifier("l’hiver, rien ne pousse", P.trouver_action("mirabellier", "Cueillir et vendre les fruits").si != "")
	for id: String in Saisons.ANNIVERSAIRES:
		if not s.voisins.has(id): continue
		P.P.t = 1440. * (28 * 3 + int(Saisons.ANNIVERSAIRES[id])) + 700.; P.rel()[id] = 40; s.causerie.fermer(); s.visites.maintenant(id); s.causerie.S.vu[id] = 1; s.causerie.ouvrir(s.voisins[id]); await images_(2); s.causerie.menu("…")
		var b: Array = s.causerie.choix.get_children().filter(func(x: Button) -> bool: return x.text == "Lui souhaiter son anniversaire"); verifier("anniversaire de " + id, b.size() == 1); if b.is_empty(): continue
		b[0].pressed.emit(); await derouler(); verifier("  amitié en hausse", P.rel()[id] > 45, P.rel()[id]); s.causerie.fermer()
	P.P.t = 1440. * 21 + 600.; P.P.meubles.pop_back(); P.P.f.erase("pot_9982"); P.amenager.installer(); await images_(2)
func minou() -> void:
	P.P.argent = 500; verifier("adoption au téléphone", not P.trouver_action("telephone", "Adopter un chat").is_empty()); Chat.adopter(P); verifier("quatre candidats", P.carte.choix.get_child_count() == 5); (P.carte.choix.get_child(0) as Button).pressed.emit(); await images_(4)
	verifier("il est là", P.chat != null and s.maison.objets.has("chat") and P.P.chat.nom == "Florin"); Engine.time_scale = 6.; P.P.chat.faim = 20.; plein()
	for q: String in ["Caresser Florin", "Remplir la gamelle", "Agiter une ficelle"]: await faire("chat", q)
	verifier("nourri et content", float(P.P.chat.faim) > 80. and float(P.P.chat.lien) > 20., P.P.chat); var p0 := P.chat.position; P.chat.aller(s.refuge(Vector2(2.5, 1.))); for k in 600: await get_tree().process_frame; if P.chat.etat != "marche": break
	verifier("il se promène", P.chat.position.distance_to(p0) > .2 or P.chat.etat != "marche"); P.P.chat.faim = 5.; P.P.chat.betise = 0.; var v0: int = P.etapes.sales().size(); Chat.vivre(P, 1.); verifier("affamé, il casse", P.etapes.sales().size() > v0); P.P.chat.lien = 1.; P.P.chat.jeu = 0.; P.P.chat.betise = 0.; Chat.vivre(P, 1.); await images_(2); verifier("oublié, il s’en va", P.P.chat.is_empty() and P.chat == null and not s.maison.objets.has("chat")); Engine.time_scale = 1.
func pause() -> void: # l'appel de la vraie vie
	P.vit(1); s.visites.maintenant("gus"); s.causerie.S.vu.gus = 1; s.causerie.ouvrir(s.voisins.gus); await images_(3); verifier("bouton pause visible", s.causerie.pause_.is_visible_in_tree() and s.causerie.pause_.text == "Pause"); s.voix("gus", Foyer.DIT.gus.corvee); await images_(2)
	s.causerie.pause_.pressed.emit(); await images_(2); var t0: float = P.P.t; await images_(20); verifier("tout s’arrête", P.vitesse == 0 and P.P.t == t0 and not s.causerie.choix.visible, P.P.t - t0); verifier("la voix aussi", not is_instance_valid(s.sons.lu) or s.sons.lu.stream_paused); s.causerie.pause_.pressed.emit(); await images_(3); verifier("et reprend", P.vitesse == 1 and s.causerie.choix.visible)
	s.causerie.menu("…"); await get_tree().create_timer(2.).timeout; t0 = P.P.t; await get_tree().create_timer(1.5).timeout; verifier("choisir ne coûte rien", P.P.t == t0, P.P.t - t0); verifier("l’heure est affichée", s.causerie.montre.is_visible_in_tree() and s.causerie.montre.text == P.horloge.text)
	s.causerie.moi("…"); await get_tree().create_timer(2.5).timeout; verifier("une réplique coûte trois minutes", absf(P.P.t - t0 - Causerie.REPLIQUE) < .01, P.P.t - t0)
	t0 = P.P.t; s.causerie.moi("…"); s.causerie.fermer(); await get_tree().create_timer(2.).timeout; verifier("couper court ne fait rien gagner, et la journée repart", P.P.t - t0 > Causerie.REPLIQUE + 1., P.P.t - t0)
func vue(v: String) -> void:
	P.P.argent = 800; P.P.f.erase("intro"); P.P.t = 1440. * 21 + 840.; s.visites.maintenant("lila"); var az := .5; var haut := .62; var d := 13.; if "--leger" in OS.get_cmdline_user_args(): alleger(); s.sonde.visible = false; s.gi.visible = false; for l: Light3D in s.find_children("*", "Light3D", true, false): l.shadow_enabled = false
	var ou := Vector2(1.6, 1.2)
	P.envies.essai = false; P.P.envies.pts = 9; P.P.traits = ["gourmand", "farceur"]; P.envies.avancer(); P.envies.avancer(); P.envies.avancer(); P.envies.essai = true
	match v:
		"pluie", "neige", "automne":
			var sa: int = {pluie = 3, neige = 2, automne = 1}[v]; var jo := 0; for j in range(28, 280): if j / 7 % 4 == sa and not P.saisons.heures(j).is_empty() and P.saisons.heures(j)[0] < 15.: jo = j; break
			P.P.t = jo * 1440. + P.saisons.heures(jo)[0] * 60. + 20.; P.saisons.gris = .85; ou = Vector2(2., 3.); d = 17.
		"chat":
			for k in 4: P.P.chat.clear(); P.chat = null; Chat.accueillir(P, k); P.chat.position = Vector3(1.2 + k * .55, 0, 1.4); P.chat.rotation.y = .5 - k * .15; P.chat.etat = ["assis", "marche", "dort", "assis"][k]; P.chat.attente = 1e9; P.chat.set_meta("vrai", 1); for x in 60: P.chat.bouger(.05)
			ou = Vector2(2., 1.4); d = 4.6; haut = .6; az = .1; P.visible = false; s.joueur_vise = Vector3(2., .1, 1.4); s.fige = true; s.visites.rentrer(s.voisins.lila); s.joueur.position = Vector3(3.6, 0, .6)
		"dodo": P.P.liens.couple = "lila"; P.P.liens.coeur.lila = 90; P.foyer.installer("lila"); s.visites.essai = false; P.P.t = 1440. * 21 + 1420.; s.visites.maintenant("lila"); var o: Dictionary = s.maison.objets.lit; ou = Vector2(o.g.position.x, o.g.position.z); d = 6.; haut = .9; await images_(3); P.foyer.marche = 99.; await images_(3); if "--deux" in OS.get_cmdline_user_args(): P.act = {o = "lit", nom = "Dormir", etat = "faire", t = 1., a = P.trouver_action("lit", "Dormir")}; s.poser("lit", "couche")
		"etoiles": P.envies.boutique()
		"travail": P.embaucher("bistrot"); P.service.lancer("critique")
		"discussion": s.causerie.S.vu.lila = 1; s.causerie.ouvrir(s.voisins.lila); await images_(40); if "--fige" in OS.get_cmdline_user_args(): P.vit(0)
	s.foyer = ou; s.suivre = false; s.azV = az; s.az = az; s.distV = d; s.dist = d; s.pente = haut; for k in 12: s.cadrer(1.)
	await images_(25);
	RenderingServer.render_loop_enabled = true; await images_(6); get_viewport().get_texture().get_image().save_png(option("sortie") + "/quotidien_%s.png" % v); get_tree().quit()
