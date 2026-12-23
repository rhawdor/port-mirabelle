class_name Titre extends Systeme
# Ecran titre : continuer, nouvelle partie, charger, reglages. La maison ne se charge qu'apres le choix.
class Muet extends Node: # les pages de reglages parlent d'habitude a la partie en cours
	func taire() -> void: pass
class Cadre extends Node3D:
	const REGLAGES := "user://reglages.json"
	var sens := {deplacer = 1., tourner = 1., zoomer = 1., doigts = 0., musique = .8, effets = 1., voix = 1., ambiance = 1., parlees = 1., qualite = 0.}
	var sons := Muet.new()
var fond := TextureRect.new(); var part := false; var temps := 0.; var rac := Control.new()
func _ready() -> void:
	var args := OS.get_cmdline_user_args(); Engine.time_scale = 1.; Mobile.demarrer(self)
	if not "--ptitre" in args:
		for a in args: if a.begins_with("--p"): visible = false; set_process(false); get_tree().change_scene_to_file.call_deferred("res://salon.tscn"); return # les controles vont droit a la maison
	if "--pessai" in args: DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true); DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true)
	var ca := Cadre.new(); salon = ca; add_child(ca); ca.add_child(ca.sons)
	var o: Variant = JSON.parse_string(FileAccess.get_file_as_string(ca.REGLAGES)) if FileAccess.file_exists(ca.REGLAGES) else null
	if o is Dictionary:
		for k: String in ca.sens: if typeof(o.get(k)) == TYPE_FLOAT: ca.sens[k] = clampf(o[k], 0., 3.)
	Engine.max_fps = 60; Qualite.entrer(ca.sens, ca.REGLAGES)
	fond.texture = ImageTexture.create_from_image(Humain.cuite("titre") if Humain.cuite("titre") else Image.load_from_file("res://textures/titre.jpg")); fond.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; fond.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; fond.set_anchors_preset(Control.PRESET_FULL_RECT); fond.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(fond)
	var g := Gradient.new(); g.colors = PackedColorArray([Color(.04, .07, .06, .82), Color(.04, .07, .06, .45), Color(.04, .07, .06, 0.)]); g.offsets = PackedFloat32Array([0., .32, .62])
	var gt := GradientTexture2D.new(); gt.gradient = g; var om := TextureRect.new(); om.texture = gt; om.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; om.set_anchors_preset(Control.PRESET_FULL_RECT); om.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(om)
	rac.set_anchors_preset(Control.PRESET_FULL_RECT); rac.theme = Style.theme(); rac.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(rac)
	var m := MarginContainer.new(); m.set_anchors_preset(Control.PRESET_LEFT_WIDE); m.offset_left = 84; m.mouse_filter = Control.MOUSE_FILTER_IGNORE; rac.add_child(m)
	var v := VBoxContainer.new(); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 6); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; m.add_child(v)
	for q: Array in [["Port-Mirabelle", "Titre", 68, Style.CREME], ["Une maison, une lettre, un phare.", "", 21, Style.MIRABELLE]]:
		var l := Style.etiquette(q[0], q[1], q[2]); l.add_theme_color_override("font_color", q[3]); l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .55)); l.add_theme_constant_override("shadow_offset_y", 3); v.add_child(l)
	var vide := Control.new(); vide.custom_minimum_size.y = 22; v.add_child(vide)
	corps.add_theme_constant_override("separation", 9); corps.custom_minimum_size.x = 400; corps.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; Mobile.defiler(corps, v, 190.)
	Sons.volumes(salon.sens); var s := Sons.new(); add_child(s); Sons.volumes(salon.sens); s.tenir("mer", "mer", Vector3.INF, -24., "ambiance"); s.tenir("musique", "musique_fond", Vector3.INF, -20., "musique")
	accueil(); if "--ptitre" in args and not get_tree().root.has_node("Cliqueur"): var c: Node = (load("res://outils/cliqueur.gd") as GDScript).new(); c.name = "Cliqueur"; get_tree().root.add_child.call_deferred(c)
func _process(dt: float) -> void: # l'image respire doucement
	temps += dt; var e := 1.03 + .025 * sin(temps * .09); fond.pivot_offset = fond.size / 2; fond.scale = Vector2(e, e); fond.position.x = -fond.size.x * .008 * sin(temps * .06)
func bouton(t: String, f: Callable) -> Button:
	var b := Button.new(); b.text = t; b.focus_mode = Control.FOCUS_NONE; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", 19); b.custom_minimum_size.y = 50; b.pressed.connect(f); corps.add_child(b); return b
var a_l_accueil := false
func vider(t: String) -> void: super(t); a_l_accueil = t == ""; var l: Label = corps.get_child(0); l.add_theme_color_override("font_color", Style.CREME); l.visible = t != ""
func texte(t: String) -> void: super(t); (corps.get_child(-1) as Label).add_theme_color_override("font_color", Color(Style.CREME, .85))
func glissieres(l: Array, mx: float) -> void:
	super(l, mx); for x: Label in corps.find_children("*", "Label", true, false): x.add_theme_color_override("font_color", Style.CREME)
func partie_la() -> Dictionary: # la partie en cours, s'il y en a une
	var o: Variant = JSON.parse_string(FileAccess.get_file_as_string(en_cours())) if FileAccess.file_exists(en_cours()) else null
	return o if o is Dictionary and FileAccess.file_exists(Createur.chemin()) else {}
func accueil() -> void:
	vider(""); var o := partie_la(); var avant_ := not o.is_empty()
	if avant_: var b := bouton("Continuer\n" + resume({partie = o}).get_slice("\n", 0), partir.bind("res://salon.tscn")); b.theme_type_variation = "Actif"
	var n := bouton("Nouvelle partie", nouvelle); if not avant_: n.theme_type_variation = "Actif"
	bouton("Charger une partie", emplacements.bind(false)).disabled = range(1, NB + 1).all(func(k: int) -> bool: return lire(k).is_empty())
	bouton("Volume des sons", volumes); bouton("Réglages de la caméra", reglages); bouton("Qualité graphique", qualites)
	if not OS.has_feature("ios"): bouton("Quitter", func() -> void: get_tree().quit())
	if Qualite.baissee: texte("Le jeu ne s’était pas fermé normalement : la qualité graphique a été baissée d’un cran.")
func retour() -> void: # bouton retour d'Android : la page precedente, ou quitter
	if part: return
	if a_l_accueil: get_tree().quit()
	else: accueil()
func regler_image() -> void: pass # rien a refaire : la maison n'est pas chargee
func fermer() -> void: if not part: accueil()
func nouvelle() -> void:
	if partie_la().is_empty(): creer(); return
	confirmer("Nouvelle partie ?", creer, accueil); texte("Ta partie en cours sera gardée dans « Secours », à la place de ce qui s’y trouve.")
func creer() -> void: Createur.neuve = true; partir("res://createur.tscn")
func charger(n: int) -> void: if echanger(n): partir("res://salon.tscn")
func partir(scene: String) -> void:
	if part: return
	part = true; vider("Un instant…"); texte("On ouvre les volets." if scene.contains("salon") else "On prépare le miroir."); await get_tree().process_frame; await get_tree().process_frame; await get_tree().process_frame; get_tree().change_scene_to_file(scene)
