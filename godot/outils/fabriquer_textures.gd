extends SceneTree
# Dessine les matieres sur la carte graphique puis les range en PNG
const NOMS := ["parquet", "noyer", "toile", "papier", "platre", "tapis", "tableau", "herbe"]
const RELIEF := [3.0, 2.0, 1.6, 2.5, 2.0, 1.2, 2.0, 3.0]
func _initialize() -> void: faire()
func faire() -> void:
	var v := SubViewport.new(); v.size = Vector2i(2048, 2048); v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(v)
	var r := ColorRect.new(); r.size = Vector2(2048, 2048); var m := ShaderMaterial.new(); m.shader = load("res://outils/matieres.gdshader"); r.material = m; v.add_child(r)
	for i in NOMS.size():
		for p in 3:
			m.set_shader_parameter("quoi", i); m.set_shader_parameter("passe", p); m.set_shader_parameter("relief", RELIEF[i])
			for k in 3: await process_frame
			await RenderingServer.frame_post_draw
			v.get_texture().get_image().save_png("res://textures/%s_%s.png" % [NOMS[i], ["c", "n", "r"][p]])
	print("textures ok"); quit()
