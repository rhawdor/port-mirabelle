class_name EssaiGestes extends RefCounted
# Planche des gestes, sans la maison : -- --pgestes --sortie= [--tenues] ; quatre personnes par image, de face puis de trois quarts
const GESTES := ["", "agir", "lire", "cueillir", "laver", "taper", "porter", "lire_assis", "manger", "manger_debout", "telephoner"]
static func planche(s: Node3D) -> void:
	var sortie := "user://"; for a in OS.get_cmdline_user_args(): if a.begins_with("--sortie="): sortie = a.trim_prefix("--sortie=") + "/"
	Createur.studio(s); var cam := Camera3D.new(); s.add_child(cam); cam.fov = 17; cam.current = true; var tenues := "--tenues" in OS.get_cmdline_user_args(); var gens: Array[Humain] = []; var noms: Array = GESTES.duplicate() + ["assis"]
	if tenues: noms = ["nuit", "bain"]
	for k in noms.size():
		var h := Humain.new(); h.p = Humain.defaut(); if tenues: h.p = Habits.pour(h.p, noms[k])
		s.add_child(h); h.construire(); h.position = Vector3((k % 4) * .72 - 1.08, 0, -(k / 4) * 60.); gens.append(h)
		if tenues: continue
		h.geste = noms[k] if noms[k] != "assis" else ""; if noms[k] in ["assis", "taper", "lire_assis", "manger"]: h.siege = 0.; h.jouer("assis", 0.)
	await s.get_tree().process_frame
	for h in gens: # deux secondes de geste, sans les dessiner
		h.set_process(false); for k in 40: h._process(.05)
	var pages := ceili(noms.size() / 4.)
	for vue in 2:
		for h in gens: h.rotation.y = [.0, -.9][vue]
		for pg in pages:
			cam.position = Vector3(0, 1.25, 5.6 - pg * 60.); cam.look_at(Vector3(0, 1.02, -pg * 60.)); cam.far = 30.
			for k in 3: await s.get_tree().process_frame
			if DisplayServer.get_name() != "headless": s.get_viewport().get_texture().get_image().save_png("%s%s_%d_%d.png" % [sortie, "tenues" if tenues else "gestes", vue, pg])
	print("RESULTAT : planche faite"); s.get_tree().quit()
