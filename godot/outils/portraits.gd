extends SceneTree
# Photographie chaque personnage de la galerie ; -- --large=/dossier : grands portraits de controle
func _initialize() -> void:
	var large := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--large="): large = a.trim_prefix("--large=")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var vp := SubViewport.new(); vp.size = Vector2i(360, 440); vp.msaa_3d = Viewport.MSAA_4X; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp); var n := Node3D.new(); vp.add_child(n); Createur.studio(n); var cam := Camera3D.new(); n.add_child(cam); cam.fov = 24; cam.current = true
	for id: String in Galerie.GENS:
		var h := Humain.new(); h.p = Galerie.personne(id); n.add_child(h); h.construire(); h.humeur = {sourire = .7}; h.rotation.y = -.30; h.cligne = 9; await create_timer(.7).timeout
		h.regard = Vector2(.12, 0); h.tregard = 9; await create_timer(.25).timeout
		var y: float = (h.sq.global_transform * h.sq.get_bone_global_pose(h.rang.tete).origin).y + .05; cam.look_at_from_position(Vector3(0, y + .0, 1.0), Vector3(0, y - .015, 0)); await process_frame; await RenderingServer.frame_post_draw
		var i := vp.get_texture().get_image(); if large != "": i.save_png("%s/g_%s.png" % [large, id])
		i.resize(180, 220, Image.INTERPOLATE_LANCZOS); i.save_png("res://humains/tex/g_%s.png" % id); h.free()
	print("portraits faits"); quit()
