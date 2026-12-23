extends Node
# controle : -- --pessai --ptitre --sortie= --choix=Texte|Texte... : clique vraiment, d'un ecran a l'autre (« Echap » ouvre le menu du jeu)
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; var d := ""; var l: PackedStringArray = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sortie="): d = a.trim_prefix("--sortie=")
		if a.begins_with("--choix="): l = a.trim_prefix("--choix=").replace("_", " ").split("|")
	await pause(.8); await photo(d, 0); var k := 0
	for t: String in l:
		k += 1; var sc := get_tree().current_scene; var nom := sc.name
		if t == "Echap":
			while sc.partie.recit_ouvert: sc.partie.suite_recit()
			sc.partie.ouvrir_systeme()
		else:
			var b: Button = null; for x: Button in sc.find_children("*", "Button", true, false): if x.text.begins_with(t) and x.is_visible_in_tree(): b = x
			if b == null or b.disabled: print("INTROUVABLE ", t, " dans ", nom); break
			var c := b.get_viewport().get_screen_transform() * b.get_global_rect().get_center()
			for on: bool in [true, false]: var x := InputEventMouseButton.new(); x.button_index = MOUSE_BUTTON_LEFT; x.pressed = on; x.position = c; x.global_position = c; Input.parse_input_event(x); await get_tree().process_frame
		await pause(.5); while get_tree().current_scene == null: await get_tree().process_frame
		if get_tree().current_scene.name == "Titre" and get_tree().current_scene.part: while get_tree().current_scene == null or get_tree().current_scene.name == "Titre": await get_tree().process_frame
		await pause(1.2); sc = get_tree().current_scene; var s := ""
		if sc.name == "Salon": s = " argent %d, mission %s, jour %d, tenue %s" % [sc.partie.P.argent, sc.partie.mission(), sc.partie.jourN(), sc.joueur.p.tenue]
		print(nom, " > ", t, " > ", sc.name, s, " | en cours ", FileAccess.file_exists(Systeme.en_cours()), " | secours ", Systeme.resume(Systeme.lire(Systeme.NB)).get_slice("\n", 0)); await photo(d, k)
	print("parcours fini"); get_tree().quit()
func pause(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func photo(d: String, k: int) -> void: await get_tree().process_frame; RenderingServer.force_draw(false); get_viewport().get_texture().get_image().save_png("%s/t%d.png" % [d, k])
