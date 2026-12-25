extends "res://outils/essai_chapitre2.gd"
# controle : -- --pvie : relations, caractere, imprevus, gammes de meubles, textes et voix. Marche sans affichage (--headless)
#            -- --pvie --vues=caractere|imprevu|fiche|ton|gammes|catalogue --sortie= [--leger] : images
func ouvrir_ton(id: String) -> void:
	s.causerie.fermer(); s.visites.maintenant(id); s.causerie.S.vu[id] = 1; s.causerie.ouvrir(s.voisins[id]); await images_(2); P.relations.ouvrir(); await images_(1)
func b_(debut: String) -> Button:
	for x: Button in s.causerie.choix.get_children(): if x.text.begins_with(debut): return x
	return null
func suivre_() -> void: # deroule les « Continuer »
	for k in 12:
		await images_(1); if s.causerie.v == null: return
		var c := b_("Continuer"); if c == null: return
		c.pressed.emit()
func ton(id: String, debut: String) -> void: # presse, puis attend que le menu revienne
	await ouvrir_ton(id); var b := b_(debut); if b == null or b.disabled: verifier(id + " : " + debut, false, s.causerie.choix.get_children().map(func(x: Button) -> String: return x.text)); return
	b.pressed.emit(); await suivre_()
	for k in 900:
		await get_tree().process_frame; if s.causerie.v == null or b_("Au revoir") != null: break
		if b_("Passer") != null: s.causerie.passe = true
	verifier(id + " : " + debut, s.causerie.v == null or b_("Au revoir") != null)
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(5); if option("vues") != "": RenderingServer.render_loop_enabled = false
	if "--leger" in OS.get_cmdline_user_args(): alleger()
	await images_(3); await passer(); preparer(); await images_(2)
	if option("vues") != "": await vues(); return
	get_tree().create_timer(170., true, false, true).timeout.connect(func() -> void: print("[RATE] trop long"); get_tree().quit(1))
	Engine.time_scale = 6.; var R := P.relations; var K := P.caractere
	# --- textes et voix ---
	var muets := []; var note := func(q: String, t: String) -> void: for w: String in (["homme", "femme"] if q == "moi" else [q]): if not s.sons.enregistree(w, t): muets.append(w + " : " + t)
	Tons.recenser(note); verifier("chaque replique a sa voix", muets.is_empty(), "%d sans voix, dont %s" % [muets.size(), muets.slice(0, 2)] if not muets.is_empty() else "")
	for a: String in Voisin.QUI:
		verifier("textes de " + a, Tons.TAQUINER.has(a) and Tons.VERITES.has(a) and Tons.FARCE.has(a) and Tons.PARDON.has(a) and Tons.FROID.has(a))
		for b: String in Voisin.QUI: if a < b: verifier("%s et %s" % [a, b], Tons.ENTRE.has(Tons.paire(a, b)) and Tons.AFFINITES.has(Tons.paire(a, b)))
	# --- une vieille sauvegarde se lit encore ---
	var vieille := P.P.duplicate(true); for k: String in ["traits", "liens", "imprevu"]: vieille.erase(k)
	var q := Partie.new(); q.simule = true; q.lire(JSON.parse_string(JSON.stringify(vieille))); verifier("vieille sauvegarde", q.P.traits == [] and q.P.liens.couple == "" and q.P.liens.entre == {}); q.free()
	# --- relations ---
	P.P.f.fin = "loi"; for id: String in P.rel(): P.rel()[id] = 40
	for id: String in ["gus", "lila", "regis"]: await ton(id, "Taquiner"); await ouvrir_ton(id); verifier("une taquinerie a la fois", b_("Taquiner").disabled)
	await ton("gus", "Faire une farce"); P.P.liens.froid.clear()
	var avant: int = P.rel().regis; await ton("regis", "Lui dire ses quatre vérités"); verifier("dispute : amitie en baisse", P.rel().regis < avant, P.rel().regis); verifier("il est fache", R.froid("regis")); verifier("il s’en va", s.visites.e("regis").ou != "ici", s.visites.e("regis").ou)
	verifier("fache, il ne vient plus", not s.visites.accord("regis")); s.causerie.fermer(); s.visites.maintenant("regis"); s.causerie.ouvrir(s.voisins.regis); await images_(2); verifier("accueil glacial", s.causerie.texte.text in Tons.FROID.regis, s.causerie.texte.text)
	for k in 12: if R.froid("regis"): P.P.liens.jour.clear(); await ton("regis", "Présenter tes excuses")
	verifier("reconcilies", not R.froid("regis"))
	P.P.comp.charisme = 1000.; P.P.liens.coeur.lila = 58; P.rel().lila = 60
	for k in 12: if R.coeur("lila") < 62: P.P.liens.jour.clear(); await ton("lila", "Flirter")
	await ton("lila", "Lui avouer"); verifier("en couple", R.couple("lila")); await ton("lila", "Un moment à deux")
	s.visites.maintenant("lila"); var c0: int = R.coeur("lila"); await ton("gus", "Flirter"); verifier("jalousie", R.coeur("lila") < c0 or R.froid("lila"), [c0, R.coeur("lila")])
	P.P.liens.couple = "lila"; P.P.liens.froid.clear(); await ton("lila", "Rompre"); verifier("rupture", P.P.liens.couple == "" and R.coeur("lila") == 0)
	await ouvrir_ton("odette"); verifier("Odette n’est pas a draguer", b_("Flirter") == null); s.causerie.fermer(); P.P.liens.froid.clear()
	verifier("ententes", R.affinite("gus", "regis") < 0 and R.affinite("regis", "gus") == R.affinite("gus", "regis"))
	var disputes := 0
	for k in 60: P.P.liens.jour.clear(); disputes += int(R.causette("gus", "regis")[1])
	verifier("Gus et Régis se disputent souvent", disputes > 10, disputes); P.P.liens.jour.clear(); disputes = 0
	for k in 60: P.P.liens.jour.clear(); disputes += int(R.causette("basile", "odette")[1])
	verifier("Basile et Odette, rarement", disputes < 10, disputes)
	var g: Voisin = s.voisins.gus; var l: Voisin = s.voisins.regis; for w: Voisin in [g, l]: s.visites.maintenant(w.id); w.lever_si(); w.arreter(); w.jouer("idle", 0.)
	g.position = Vector3(-.6, 0, 1.6); l.position = Vector3(.3, 0, 1.6); P.P.liens.jour.clear(); g.rejoindre("regis"); verifier("ils se parlent", g.ami == l and not g.repliques.is_empty())
	for k in 3000:
		if g.ami == null: break
		await get_tree().process_frame
	verifier("la causette finit", g.ami == null and not g.mene and not l.mene)
	# --- caractere ---
	K.ouvrir(); verifier("le temps s’arrete", P.bloque()); for t: String in ["maniaque", "gourmand", "farceur"]: K.basculer(t)
	verifier("deux traits, les derniers choisis", K.choisis == ["gourmand", "farceur"], K.choisis); K.valider(); verifier("choix garde", P.P.traits == ["gourmand", "farceur"] and not P.bloque(), K.texte())
	verifier("il a plus vite faim", P.perte("faim") > Partie.BESOINS.faim[1] and is_equal_approx(P.perte("vessie"), Partie.BESOINS.vessie[1]))
	for t: String in Caractere.TRAITS:
		P.P.traits = [t]; P.P.casse.clear(); var mien: Array = Caractere.ENVIES[t][-1]; P.P.f.erase("envie"); await faire(mien[0], mien[1])
		P.file.clear(); P.act = {}; P.P.casse.clear(); for x: String in P.P.b: P.P.b[x] = 80.
		K.envie(); verifier("envie : " + t, P.file.size() == 1, P.file); P.file.clear(); verifier("moral : " + t, is_finite(P.humeur()))
	P.P.traits = []
	# --- imprevus : chaque choix de chaque histoire ---
	for avec_nain: bool in [false, true]:
		if avec_nain: P.P.meubles.append({u = 9950, id = "gnome", x = 3., z = 4.4, r = 0.})
		for k: String in Imprevus.IDS:
			var n: int = P.imprevus.histoire(k)[2].size(); verifier("histoire : " + k, n >= 3 and P.imprevus.possible(k) in [true, false])
			for i in n:
				P.P.argent = 900; P.imprevus.lancer(k); var b: Button = P.carte.choix.get_child(i); if b.disabled: verifier("choix possible", false, b.text)
				b.pressed.emit(); var dit: String = P.carte.texte.text; if dit == "" or not P.carte.visible or "%" in dit: verifier("suite de " + k, false, dit)
				(P.carte.choix.get_child(0) as Button).pressed.emit(); if P.carte.visible: verifier("la carte se ferme", false)
	for i in 4: P.imprevus.montrer_dispute("gus", "regis"); (P.carte.choix.get_child(i) as Button).pressed.emit(); (P.carte.choix.get_child(0) as Button).pressed.emit(); verifier("dispute, choix %d" % i, not P.carte.visible)
	P.imprevus.essai = false; P.P.imprevu = {}; P.P.m = 5; P.P.feu = {}; P.recit_ouvert = false; P.P.t = 1440. * 30 + 660.; P.act = {}; s.causerie.fermer(); P.imprevus.suivre(); P.P.imprevu.prochain = 0.; P.imprevus.suivre(); verifier("il en arrive un tout seul", P.carte.visible, P.P.imprevu); verifier("le suivant attend au moins quatre jours", P.P.imprevu.prochain - P.P.t >= 5760.); P.carte.fermer(); P.imprevus.dispute("gus", "regis"); verifier("une dispute a trancher", P.carte.visible); P.carte.fermer(); P.imprevus.dispute("gus", "regis"); verifier("pas deux de suite", not P.carte.visible); P.carte.fermer(); P.imprevus.essai = true
	P.P.meubles = P.P.meubles.filter(func(m: Dictionary) -> bool: return m.u != 9950); P.P.casse.clear(); P.P.flaques.clear()
	# --- gammes ---
	for id: String in Meubles.GAMME: verifier("au catalogue : " + id, Meubles.C[id][5] == Meubles.C[Meubles.famille(id)][5] and Meubles.C[id][5] in Meubles.RAYONS and Meubles.C.has(id) and Meubles.C.has(Meubles.famille(id)) and Meubles.C[id][1] > Meubles.C[Meubles.famille(id)][1])
	for m0: Array in [["lit", "Dormir"], ["douche", "Prendre une douche"], ["canape", "Se détendre"]]: await faire(m0[0], m0[1])
	verifier("lit complet", s.maison.objets.lit.bosse != null and s.maison.objets.lit.plat != null)
	var base: Array = P.P.meubles.duplicate(true); P.P.argent = 9000
	for q2: Array in [["lit", "Dormir"], ["douche", "Prendre une douche"], ["gaziniere", "Cuisiner un bon plat"], ["frigo", "Grignoter des restes"], ["canape", "Se détendre"]]:
		var d0: float = P.trouver_action(q2[0], q2[1]).dur; var nour: float = P.trouver_action(q2[0], q2[1]).b.get("faim", 0.)
		for id: String in Meubles.GAMME: if Meubles.famille(id) == q2[0]:
			P.P.meubles = base.duplicate(true); for m: Dictionary in P.P.meubles: if m.id == q2[0]: m.id = id; m.u = 9960
			P.P.casse.clear(); P.amenager.installer(); verifier("remplace : " + id, P.modele(q2[0]) == id, P.modele(q2[0])); var a := P.trouver_action(q2[0], q2[1]); verifier("sert mieux : " + id, a.dur < d0 or a.b.get("faim", 0.) > nour, [d0, a.dur]); await faire(q2[0], q2[1]); P.recit_ouvert = false; P.P.feu = {}
			if q2[0] == "gaziniere": P.etapes.tout_poser(Vector2.ZERO); P.file.clear(); P.act = {}
	P.P.meubles = base; P.amenager.installer()
	print("RESULTAT ", "tout va bien" if rates == 0 else "%d rates" % rates); get_tree().quit(mini(rates, 1))
func vues() -> void:
	var v := option("vues"); P.P.argent = 4000; P.P.t = 1440. * 21 + 840.; s.suivre_heure(); for id: String in ["gus", "lila", "regis"]: s.visites.maintenant(id)
	P.P.liens.coeur.lila = 45; P.P.liens.froid.regis = P.P.t + 900.; P.P.traits = ["gourmand", "farceur"]
	match v:
		"caractere": P.caractere.ouvrir()
		"imprevu": P.imprevus.lancer("raton")
		"fiche": P.fiche.visible = true
		"ton": await ouvrir_ton("lila")
		"catalogue": P.amenager.ouvrir(); P.amenager.aller_rayon(option("rayon") if option("rayon") != "" else "Cuisine")
		"gammes":
			P.visible = false; s.fige = true; s.suivre = false; for w: Voisin in s.voisins.values(): w.visible = false
			P.P.meubles += [{u = 9970, id = "lit_b", x = -3.6, z = 4.3, r = 0.}, {u = 9971, id = "lit_d", x = -1.2, z = 4.3, r = 0.}, {u = 9972, id = "douche_b", x = .8, z = 4., r = 0.}, {u = 9973, id = "douche_d", x = 2., z = 4., r = 0.}, {u = 9974, id = "gaziniere_b", x = 3.2, z = 4., r = 0.}, {u = 9975, id = "gaziniere_d", x = 4.4, z = 4., r = 0.}, {u = 9976, id = "frigo_b", x = 5.6, z = 4., r = 0.}, {u = 9977, id = "tele_b", x = 7., z = 4., r = 0.}, {u = 9978, id = "canape_b", x = 5.4, z = 5.6, r = 0.}]; P.amenager.installer()
			var f := Vector2(1.8, 4.4); s.foyer = f; s.joueur_vise = Vector3(f.x, .5, f.y); s.azV = .1; s.az = .1; s.distV = 10.5; s.dist = 10.5; s.inclin = .2; for k in 12: s.cadrer(1.)
	var fin := Time.get_ticks_msec() + 2500; while Time.get_ticks_msec() < fin: await images_(1)
	RenderingServer.render_loop_enabled = true; await images_(3); RenderingServer.force_draw(false); s.get_viewport().get_texture().get_image().save_png("%s/vie_%s.png" % [option("sortie"), v]); print("image ", v); get_tree().quit()
