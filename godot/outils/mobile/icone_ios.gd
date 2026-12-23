extends SceneTree
# L'icone des iPhone : 1024 x 1024, sans transparence (dans la copie de travail)
func _init() -> void:
	var i := Image.load_from_file("res://icone.png"); i.convert(Image.FORMAT_RGBA8); i.resize(1024, 1024, Image.INTERPOLATE_LANCZOS)
	var f := Image.create(1024, 1024, false, Image.FORMAT_RGBA8); f.fill(Color("1d362d")); f.blend_rect(i, Rect2i(0, 0, 1024, 1024), Vector2i.ZERO); f.convert(Image.FORMAT_RGB8); quit(f.save_png("res://icone_ios.png"))
