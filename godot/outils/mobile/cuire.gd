extends SceneTree
# Prepare les images pour les telephones : 1024 au plus, format ETC2 et niveaux de detail deja calcules
# usage : godot --headless --path COPIE_DU_JEU -s res://outils/mobile/cuire.gd (dans une copie : voir construire_apk.sh)
const MAX := 1024
func _init() -> void:
	DirAccess.make_dir_recursive_absolute("res://cuit"); var l := []
	for d: String in ["res://humains/tex/", "res://textures/"]: for n in DirAccess.get_files_at(d): if n.get_extension() in ["png", "jpg"]: l.append([d + n, n.get_basename(), d.contains("humains")])
	var ratees := []; var verrou := Mutex.new()
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(func(k: int) -> void: if not cuire(l[k]): verrou.lock(); ratees.append(l[k][1]); verrou.unlock(), l.size()))
	print("images preparees : ", l.size() - ratees.size(), " sur ", l.size(), " ", ratees); quit(0 if ratees.is_empty() else 1)
func cuire(q: Array) -> bool:
	var i := Image.load_from_file(ProjectSettings.globalize_path(q[0])); if i == null: return false
	var moy := .5; var mini: Image
	if q[2]: # memes mesures que Humain.decoder, avant de reduire
		mini = i.duplicate(); mini.convert(Image.FORMAT_RGBA8); mini.resize(128, 128, Image.INTERPOLATE_BILINEAR); var s := 0.; var w := 0.
		for x in 128: for y in 128: var c := mini.get_pixel(x, y).srgb_to_linear(); s += c.get_luminance() * c.a; w += c.a
		moy = clampf(s / maxf(w, 1), .02, 1)
	var relief: bool = q[1].ends_with("_n"); var g := maxi(i.get_width(), i.get_height())
	if q[1] == "titre": i.convert(Image.FORMAT_RGB8) # une seule image, plein ecran : on la garde nette
	elif g > MAX: i.resize(i.get_width() * MAX / g, i.get_height() * MAX / g, Image.INTERPOLATE_LANCZOS)
	i.generate_mipmaps(relief)
	if q[1] != "titre" and i.get_width() % 4 == 0 and i.get_height() % 4 == 0 and i.compress(Image.COMPRESS_ETC2, Image.COMPRESS_SOURCE_NORMAL if relief else Image.COMPRESS_SOURCE_GENERIC) != OK: return false
	if q[2]: i.set_meta("moy", moy); i.set_meta("mini", mini)
	return ResourceSaver.save(i, "res://cuit/%s.res" % q[1], ResourceSaver.FLAG_COMPRESS) == OK
