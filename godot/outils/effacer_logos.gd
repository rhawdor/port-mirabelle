extends SceneTree # recouvre les logos des T-shirts avec le tissu voisin ; a lancer apres preparer_humains.py
func _initialize() -> void:
	for t: Array in [["female_casualsuit01", 1385, 308, 290, 278, -960, 0, 1932.], ["female_casualsuit02", 352, 76, 86, 78, -245, 0, 500.], ["male_casualsuit02", 246, 50, 68, 68, 0, 71, 500.], ["male_casualsuit04", 246, 48, 68, 68, 0, 70, 500.], ["male_casualsuit06", 98, 56, 50, 28, 0, 34, 500.], ["male_casualsuit06", 222, 60, 90, 42, 0, 45, 500.], ["male_casualsuit06", 366, 78, 12, 12, 0, 16, 500.]]:
		var f := ProjectSettings.globalize_path("res://humains/tex/%s_d.png" % t[0]); var m := Image.load_from_file(f); m.convert(Image.FORMAT_RGBA8); var k: float = 2048. / t[7]; var r := Rect2i(int(t[1] * k), int(t[2] * k), int(t[3] * k), int(t[4] * k)).grow(26); var s := m.get_region(Rect2i(r.position + Vector2i(int(t[5] * k), int(t[6] * k)), r.size)); var b := 24.
		for x in r.size.x:
			for y in r.size.y: var q := r.position + Vector2i(x, y); m.set_pixelv(q, m.get_pixelv(q).lerp(s.get_pixel(x, y), clampf(minf(minf(x, y), minf(r.size.x - x, r.size.y - y)) / b, 0, 1)))
		m.save_png(f)
	quit()
