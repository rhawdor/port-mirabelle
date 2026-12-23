class_name Createur extends Node3D
static func studio(n: Node3D) -> void:
	var w := WorldEnvironment.new(); var e := Environment.new(); var ci := Sky.new(); var pm := ProceduralSkyMaterial.new(); pm.sky_top_color = Color(.62, .66, .72); pm.sky_horizon_color = Color(.85, .82, .78); pm.ground_horizon_color = Color(.6, .54, .48); pm.ground_bottom_color = Color(.32, .27, .23); pm.sun_angle_max = 0; ci.sky_material = pm
	e.background_mode = Environment.BG_COLOR; e.background_color = Color("5f7d6d"); e.sky = ci; e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; e.ambient_light_energy = .75; e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.tonemap_exposure = 1.15; e.ssao_enabled = true; e.ssao_radius = .12; e.ssao_intensity = .6; w.environment = e; n.add_child(w)
	if Mobile.leger(): e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.78, .74, .70); e.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED # sur ce moteur, la lumiere du ciel rend les vetements noirs
	for l: Array in [[Vector3(-.48, -.55, 0), 1.08, Color(1., .95, .88), true], [Vector3(-.12, .6, 0), .6, Color(.8, .88, 1.), false], [Vector3(-.5, 2.7, 0), .7, Color(1., .92, .82), false]]: var o := DirectionalLight3D.new(); o.rotation = l[0]; o.light_energy = l[1]; o.light_color = l[2]; o.shadow_enabled = l[3]; o.light_angular_distance = 3; o.directional_shadow_max_distance = 8; o.shadow_bias = .05; o.shadow_normal_bias = 3.; o.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; n.add_child(o)
static func chemin() -> String: # les controles n'ecrivent jamais sur le vrai personnage
	for a in OS.get_cmdline_user_args(): if a.begins_with("--p"): return "user://essai.json"
	return "user://personnage.json"
static var tours := 0
static func parcours(n: Node, texte: String) -> void: # controle : clique vraiment sur le bouton qui change d'ecran
	var hu: Humain = n.get("joueur") if n.get("joueur") else n.get("h"); tours += 1; print("ecran ", tours, " : ", n.name, ", tenue ", hu.p.tenue); await n.get_tree().create_timer(1.2, true, false, true).timeout
	if tours == 4: n.get_tree().quit(); return
	if n.name == "Createur": hu.p.tenue = "male_elegantsuit01"
	for b: Button in n.find_children("*", "Button", true, false):
		if b.text != texte: continue
		var c := n.get_viewport().get_screen_transform() * b.get_global_rect().get_center()
		for on: bool in [true, false]: var x := InputEventMouseButton.new(); x.button_index = MOUSE_BUTTON_LEFT; x.pressed = on; x.position = c; x.global_position = c; Input.parse_input_event(x)
		return
const TENUES := [["female_casualsuit01", "T-shirt et jean"], ["female_casualsuit02", "T-shirt et short"], ["female_elegantsuit01", "Chemisier et jupe"], ["female_sportsuit01", "Sport"], ["male_casualsuit01", "Chemise bleue"], ["male_casualsuit02", "Pull et jean"], ["male_casualsuit03", "Chemise rayée"], ["male_casualsuit04", "T-shirt ample"], ["male_casualsuit05", "Veste kaki"], ["male_casualsuit06", "T-shirt blanc"], ["male_elegantsuit01", "Costume"], ["male_worksuit01", "Salopette"]]
const COIFFURES := [["long01", "Longs"], ["bob01", "Mèche"], ["bob02", "Carré"], ["braid01", "Tresse"], ["ponytail01", "Queue"], ["afro01", "Afro"], ["short01", "Courts"], ["short02", "Peignés"], ["short03", "Frange"], ["short04", "Ras"], ["", "Aucun"]]
const CORPS := [["genre", "Silhouette", "féminine", "masculine"], ["age", "Âge", "", ""], ["taille", "Taille", "petite", "grande"], ["poids", "Corpulence", "mince", "ronde"], ["muscle", "Muscles", "peu", "beaucoup"], ["poitrine", "Buste", "menu", "fort"], ["t:torso-vshape-decr|torso-vshape-incr", "Carrure", "étroite", "large"], ["t:hip-scale-horiz-decr|hip-scale-horiz-incr", "Hanches", "étroites", "larges"]]
const VISAGE := [
	["t:head-fat-decr|head-fat-incr", "Joues", "creuses", "pleines"], ["t:r-eye-scale-decr,l-eye-scale-decr|r-eye-scale-incr,l-eye-scale-incr", "Yeux", "petits", "grands"], ["t:r-eye-corner2-down,l-eye-corner2-down|r-eye-corner2-up,l-eye-corner2-up", "Regard", "tombant", "en amande"], ["t:eyebrows-angle-down|eyebrows-angle-up", "Angle des sourcils", "bas", "haut"],
	["t:nose-scale-horiz-decr|nose-scale-horiz-incr", "Largeur du nez", "fin", "large"], ["t:nose-scale-depth-decr|nose-scale-depth-incr", "Longueur du nez", "court", "long"], ["t:nose-hump-decr|nose-hump-incr", "Arête du nez", "creuse", "bossue"], ["t:nose-point-down|nose-point-up", "Pointe du nez", "basse", "relevée"],
	["t:mouth-scale-horiz-decr|mouth-scale-horiz-incr", "Bouche", "étroite", "large"], ["t:mouth-lowerlip-volume-decr,mouth-upperlip-volume-decr|mouth-lowerlip-volume-incr,mouth-upperlip-volume-incr", "Lèvres", "fines", "pulpeuses"], ["t:chin-width-decr|chin-width-incr", "Mâchoire", "fine", "carrée"], ["t:chin-prominent-decr|chin-prominent-incr", "Menton", "effacé", "avancé"], ["t:r-cheek-bones-decr,l-cheek-bones-decr|r-cheek-bones-incr,l-cheek-bones-incr", "Pommettes", "plates", "hautes"], ["t:r-ear-wing-decr,l-ear-wing-decr|r-ear-wing-incr,l-ear-wing-incr", "Oreilles", "plaquées", "décollées"]]
const C_TIFS := ["#0b0808", "#2a170d", "#4a2814", "#7a4a22", "#b07a38", "#d9b36a", "#6e2410", "#a83a14", "#77736e", "#d8d4cc", "#2c4a7a", "#8a3a63"]
const C_YEUX := ["#3b1c0a", "#6b3f16", "#4a5a22", "#2f6b4a", "#2c5a8c", "#6a92b8", "#6e767c", "#1a0e08"]
const C_TENUE := ["#ffffff", "#7a1f24", "#b5562b", "#b8913a", "#3f6b3a", "#2a6a74", "#28407a", "#5b3a78", "#a8507a", "#3a3a40", "#8a7a68", "#cfc8bc"]
var h := Humain.new(); var cam := Camera3D.new(); var az := .25; var azV := .25; var zoom := 0.0; var zoomV := 0.0; var onglets := TabContainer.new(); var sale := false; var regl := {}; var choix: Array[Callable] = []; var fichier := chemin(); var photo := ""; var remplit := false
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--photo="): photo = a.trim_prefix("--photo=")
	Qualite.vue(get_viewport(), Qualite.niveau(reglages_())); studio(self); h.p = Humain.relire(fichier) if FileAccess.file_exists(fichier) else Galerie.personne("camille"); add_child(h); h.construire(); add_child(Sons.new()); add_child(cam); cam.fov = 28
	var so := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = .62; cy.bottom_radius = .66; cy.height = .06; cy.radial_segments = 96; so.mesh = cy; so.position.y = -.03; var ms := StandardMaterial3D.new(); ms.albedo_color = Color(.62, .56, .48); ms.roughness = .6; so.material_override = ms; add_child(so)
	interface(); Mobile.laisser_passer(onglets); rafraichir(); if photo != "": seance.call_deferred()
	if "--parcours" in OS.get_cmdline_user_args(): parcours(self, "Jouer")
static func reglages_() -> Dictionary: var o: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://reglages.json")) if FileAccess.file_exists("user://reglages.json") else null; return o if o is Dictionary else {}
func interface() -> void:
	var c := CanvasLayer.new(); add_child(c); var th: Theme = Style.theme().duplicate(); th.default_font_size = 15; th.set_constant("icon_max_width", "Button", 0); for k: String in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]: th.set_color("icon_%s_color" % k, "Button", Color.WHITE)
	var ra := Control.new(); ra.set_anchors_preset(Control.PRESET_FULL_RECT); ra.mouse_filter = Control.MOUSE_FILTER_IGNORE; ra.theme = th; c.add_child(ra)
	var pn := PanelContainer.new(); pn.add_theme_stylebox_override("panel", Style.papier(16)); ra.add_child(pn); pn.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE); pn.offset_left = -452; pn.offset_right = -18 - Mobile.bord(); pn.offset_top = 18; pn.offset_bottom = -18
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); pn.add_child(v); var ti := Label.new(); ti.text = "Ton personnage"; ti.theme_type_variation = "Titre"; ti.add_theme_font_size_override("font_size", 26); v.add_child(ti)
	onglets.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(onglets); onglets.tab_changed.connect(func(i: int) -> void: zoomV = [.55, .3, 1., 0., 1.][i])
	var pg := page("Personne"); titre(pg, "Choisis quelqu’un, puis ajuste son allure dans les autres onglets."); galerie(pg)
	pg = page("Allure"); var vh := HBoxContainer.new(); pg.add_child(vh)
	for d: Array in [["Visage proche", func() -> void: retenir(); h.p = Galerie.cousin(h.p); rafraichir(); zoomV = 1.], ["Revenir", revenir]]: var x := Button.new(); x.text = d[0]; x.focus_mode = Control.FOCUS_NONE; x.size_flags_horizontal = Control.SIZE_EXPAND_FILL; x.pressed.connect(d[1]); vh.add_child(x)
	for q: Array in [["Âge", "age", [["Jeune", .06], ["Adulte", .3], ["Mûr", .58], ["Âgé", .88]]], ["Taille", "taille", [["Petite", .36], ["Moyenne", .5], ["Grande", .64]]], ["Corpulence", "poids", [["Fine", .34], ["Moyenne", .47], ["Forte", .62], ["Ronde", .76]]], ["Muscles", "muscle", [["Peu", .4], ["Normal", .53], ["Athlétique", .72]]], ["Teint", "teint", [["Plus clair", -.35], ["Naturel", 0.], ["Hâlé", .2], ["Plus foncé", .4]]]]: titre(pg, q[0]); paliers(pg, q[1], q[2])
	titre(pg, "Couleur des yeux"); nuancier(pg, C_YEUX, "yeux")
	titre(pg, "Sourcils"); var so: Array = []; for i in 12: so.append(["eyebrow%03d" % (i + 1), ""])
	vignettes(pg, so, "sourcils", 4)
	pg = page("Cheveux"); titre(pg, "Couleur"); nuancier(pg, C_TIFS, "c_cheveux"); titre(pg, "Coupe"); vignettes(pg, COIFFURES, "cheveux", 3); titre(pg, "Chapeau"); vignettes(pg, [["", "Aucun"], ["fedora01", "Droit"], ["fedora_cocked", "Penché"]], "chapeau", 3)
	pg = page("Tenue"); titre(pg, "Couleur du haut (blanc : tissu d’origine)"); nuancier(pg, C_TENUE, "c_tenue"); titre(pg, "Couleur du bas"); nuancier(pg, C_TENUE, "c_bas"); titre(pg, "Vêtements"); vignettes(pg, TENUES, "tenue", 3); titre(pg, "Chaussures"); vignettes(pg, [["shoes01", ""], ["shoes02", ""], ["shoes03", ""], ["shoes04", ""], ["shoes05", ""], ["shoes06", ""]], "chaussures", 3)
	pg = page("Détails"); titre(pg, "Pour les curieux : des retouches légères, sans risque."); for q: Array in VISAGE + CORPS.slice(5): curseur(pg, q)
	var b := HBoxContainer.new(); v.add_child(b)
	for d: Array in ([["Menu", quitter_studio]] if neuve else []) + [["Au hasard", hasard], ["Annuler", revenir], ["Jouer", entrer]]: var x := Button.new(); x.text = d[0]; x.size_flags_horizontal = Control.SIZE_EXPAND_FILL; x.focus_mode = Control.FOCUS_NONE; x.pressed.connect(d[1]); b.add_child(x); x.custom_minimum_size.y = 42; if d[0] == "Jouer": x.theme_type_variation = "Actif"
	var ai := Label.new(); ai.text = "Glisser : tourner le personnage     Pincer : zoom" if Mobile.actif() else "Glisser : tourner le personnage     Molette : zoom"; ai.position = Vector2(22, 18); ai.add_theme_color_override("font_color", Style.CREME); ai.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .5)); ra.add_child(ai)
func page(n: String) -> VBoxContainer: var s := Mobile.defileur(); s.name = n; s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; onglets.add_child(s); var m := MarginContainer.new(); m.add_theme_constant_override("margin_right", 12); m.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.add_child(m); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); m.add_child(v); return v
func titre(p: Control, t: String) -> void: var l := Label.new(); l.text = t; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.theme_type_variation = "Pale"; p.add_child(l)
func curseur(p: Control, d: Array) -> void:
	var l := HBoxContainer.new(); p.add_child(l); var n := Label.new(); n.text = d[1]; n.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_child(n); var e := Label.new(); e.theme_type_variation = "Pale"; e.add_theme_font_size_override("font_size", 13); l.add_child(e)
	var s := HSlider.new(); var bi: bool = d[0].begins_with("t:") or d[0] == "teint"; s.min_value = -.5 if bi else .2; s.max_value = .5 if bi else .8; s.step = .01; s.focus_mode = Control.FOCUS_NONE; s.scrollable = false; s.custom_minimum_size.y = 34 if Mobile.actif() else 22; p.add_child(s); regl[d[0]] = s
	s.value_changed.connect(func(v: float) -> void:
		e.text = "%d ans" % roundi(22 + v * 53) if d[0] == "age" else ("%d %%" % roundi(v * 100) if d[2] == "" else (d[2] if v < s.min_value + (s.max_value - s.min_value) * .35 else (d[3] if v > s.min_value + (s.max_value - s.min_value) * .65 else "")))
		if remplit: return
		if d[0].begins_with("t:"): h.p.traits[d[0].substr(2)] = v
		elif d[0].begins_with("o"): h.p.origine[int(d[0].right(1))] = v
		else: h.p[d[0]] = v
		sale = true)
func nuancier(p: Control, cs: Array, cle: String) -> void:
	var g := HFlowContainer.new(); p.add_child(g); var libre := ColorPickerButton.new(); var bs := []
	for x: String in cs: var b := Button.new(); b.custom_minimum_size = Vector2.ONE * (40 if Mobile.actif() else 28); b.focus_mode = Control.FOCUS_NONE; bs.append([b, Color(x)]); g.add_child(b); b.pressed.connect(func() -> void: h.p[cle] = Color(x); sale = true; maj_choix())
	libre.custom_minimum_size = Vector2(64, 40 if Mobile.actif() else 28); libre.edit_alpha = false; libre.focus_mode = Control.FOCUS_NONE; libre.tooltip_text = "Autre couleur"; g.add_child(libre); libre.color_changed.connect(func(c: Color) -> void: h.p[cle] = c; sale = true; maj_choix())
	choix.append(func() -> void:
		libre.color = h.p[cle]
		for b: Array in bs: var st := StyleBoxFlat.new(); st.bg_color = b[1]; st.set_corner_radius_all(20); var on: bool = (b[1] as Color).is_equal_approx(h.p[cle]); st.set_border_width_all(3 if on else 1); st.border_color = Style.MIRABELLE if on else Color(Style.ENCRE, .5); for n in ["normal", "hover", "pressed"]: b[0].add_theme_stylebox_override(n, st))
func vignettes(p: Control, l: Array, cle: String, col: int) -> void:
	var g := GridContainer.new(); g.columns = col; g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 6); p.add_child(g); var bs := []
	for d: Array in l:
		var b := Button.new(); b.toggle_mode = true; b.focus_mode = Control.FOCUS_NONE; b.custom_minimum_size = Vector2(84 if col == 4 else 120, 64 if col == 4 else 122 if d[1] != "" else 96); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.text = d[1]; b.add_theme_font_size_override("font_size", 12); b.clip_text = true; b.expand_icon = true; b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		if d[0] != "": b.icon = Humain.image("v_%s.png" % d[0])
		bs.append([b, d[0]]); g.add_child(b); b.pressed.connect(func() -> void: h.p[cle] = d[0]; sale = true; maj_choix())
	choix.append(func() -> void: for b: Array in bs: b[0].set_pressed_no_signal(h.p[cle] == b[1]))
func maj_choix() -> void: for f in choix: f.call()
func rafraichir() -> void: # recopie le personnage dans les reglages
	remplit = true
	for k: String in regl:
		var s: HSlider = regl[k]; var v: float = h.p.traits.get(k.substr(2), 0.) if k.begins_with("t:") else (h.p.origine[int(k.right(1))] if k in ["o0", "o1", "o2"] else h.p[k]); s.set_value_no_signal(v); s.value_changed.emit(v)
	remplit = false; maj_choix(); sale = true
func hasard() -> void:
	retenir(); var ids := Galerie.GENS.keys(); var p := Galerie.cousin(Galerie.personne(ids.pick_random())); var f: bool = p.genre < .5
	p.age = [.06, .1, .2, .35, .55, .85].pick_random(); p.poids = randf_range(.36, .64); p.taille = randf_range(.4, .62); p.muscle = randf_range(.42, .66)
	p.cheveux = (["long01", "bob01", "bob02", "braid01", "ponytail01"] if f else ["short01", "short02", "short03", "short04"]).pick_random()
	if p.origine[0] + p.origine[1] < .6 or p.age > .5: p.c_cheveux = Color(C_TIFS[randi() % 7] if p.age < .5 else C_TIFS[8 + randi() % 2])
	p.tenue = TENUES[randi() % 4 if f else 4 + randi() % 8][0]; p.chaussures = "shoes0%d" % randi_range(1, 6); h.p = p; rafraichir()
var passe: Array[Dictionary] = []
func retenir() -> void: passe.append(h.p.duplicate(true)); if passe.size() > 40: passe.pop_front()
func revenir() -> void: if passe.size() > 0: h.p = passe.pop_back(); rafraichir()
func galerie(p: Control) -> void:
	var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 6); p.add_child(g)
	for id: String in Galerie.GENS:
		var b := Button.new(); b.text = Galerie.GENS[id][0]; b.focus_mode = Control.FOCUS_NONE; b.custom_minimum_size = Vector2(120, 168); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.expand_icon = true; b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		if Humain.existe("g_%s.png" % id): b.icon = Humain.image("g_%s.png" % id)
		g.add_child(b); b.pressed.connect(func() -> void: retenir(); h.p = Galerie.personne(id); rafraichir())
func paliers(p: Control, cle: String, l: Array) -> void:
	var g := HBoxContainer.new(); p.add_child(g); var bs := []
	for d: Array in l: var b := Button.new(); b.text = d[0]; b.toggle_mode = true; b.focus_mode = Control.FOCUS_NONE; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.add_theme_font_size_override("font_size", 13); g.add_child(b); bs.append([b, d[1]]); b.pressed.connect(func() -> void: retenir(); h.p[cle] = d[1]; sale = true; maj_choix())
	choix.append(func() -> void:
		var m := 9.; for b: Array in bs: m = minf(m, absf(b[1] - h.p[cle]))
		for b: Array in bs: b[0].set_pressed_no_signal(absf(b[1] - h.p[cle]) < m + .001))
static var neuve := false # on vient de « Nouvelle partie » : l'ancienne n'est remplacee qu'ici
func entrer() -> void:
	if neuve:
		if not Systeme.archiver(): OS.alert("La partie en cours n’a pas pu être gardée dans « Secours ». Vérifie l’espace disque.", "Port-Mirabelle"); return
		if FileAccess.file_exists(Systeme.en_cours()): DirAccess.remove_absolute(ProjectSettings.globalize_path(Systeme.en_cours()))
		neuve = false
	Humain.sauver(h.p, fichier); get_tree().change_scene_to_file("res://salon.tscn")
func quitter_studio() -> void: neuve = false; get_tree().change_scene_to_file("res://titre.tscn")
func _process(dt: float) -> void:
	if sale: sale = false; h.construire()
	var k := 1 - exp(-dt * 7); az = lerpf(az, azV, k); zoom = lerpf(zoom, zoomV, k); h.rotation.y = az; var ty := lerpf(h.hanche0 * .98, h.sq.get_bone_global_pose(h.rang.tete).origin.y + .04, zoom); var di := lerpf(4.6, 1.35, zoom) * h.hanche0 / .95; var vp := get_viewport().get_visible_rect().size; var dec := 470. / vp.x * di * tan(deg_to_rad(14)) * vp.x / vp.y; cam.look_at_from_position(Vector3(dec, ty + .08 * di, di), Vector3(dec, ty, 0))
var doigts := {}
func retour() -> void: # bouton retour d'Android
	if neuve or not FileAccess.file_exists(fichier): quitter_studio()
	else: entrer()
func _input(e: InputEvent) -> void: if e is InputEventScreenTouch and not e.pressed: doigts.erase(e.index) # leve au-dessus du panneau
func _notification(q: int) -> void: if q in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]: doigts.clear()
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed: doigts[e.index] = e.position
		else: doigts.erase(e.index)
		return
	if e is InputEventScreenDrag:
		if doigts.size() == 2 and doigts.has(e.index): var b: Vector2 = doigts.values()[1 if doigts.keys()[0] == e.index else 0]; zoomV = clampf(zoomV + (e.position.distance_to(b) - doigts[e.index].distance_to(b)) * .004, 0, 1.15)
		doigts[e.index] = e.position; return
	if doigts.size() > 1: return
	if e is InputEventMouseMotion and e.button_mask != 0: azV += e.relative.x * .006
	elif e is InputEventPanGesture: zoomV = clampf(zoomV - e.delta.y * .012, 0, 1.15); azV += e.delta.x * .012
	elif e is InputEventMagnifyGesture: zoomV = clampf(zoomV + (e.factor - 1) * 2, 0, 1.15)
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: zoomV = clampf(zoomV + (.05 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -.05), 0, 1.15)
func seance() -> void: # controle : -- --photo=/dossier (n'ecrit jamais sur le vrai personnage)
	var prise := func(n: String) -> void:
		h.cligne = 9; await get_tree().create_timer(1.).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [photo, n])
	var souris := func(q: Vector2, bas: bool) -> void: var x := InputEventMouseButton.new(); x.button_index = MOUSE_BUTTON_LEFT; x.pressed = bas; x.position = get_viewport().get_screen_transform() * q; x.global_position = x.position; Input.parse_input_event(x); await get_tree().process_frame; await get_tree().process_frame
	h.p = Humain.defaut(); rafraichir(); await prise.call("c1_corps"); for t: String in ["Karim", "Mei"]:
		for b: Button in onglets.find_children("*", "Button", true, false): if b.text == t: await souris.call(b.get_global_rect().get_center(), true); await souris.call(b.get_global_rect().get_center(), false); print("clic ", t, " -> tenue ", h.p.tenue, " coiffure ", h.p.cheveux); break
	onglets.current_tab = 1; await get_tree().create_timer(.3).timeout
	for t: String in ["Âgé", "Visage proche", "Annuler", "Annuler"]:
		for b: Button in find_children("*", "Button", true, false): if b.text == t and b.is_visible_in_tree(): await souris.call(b.get_global_rect().get_center(), true); await souris.call(b.get_global_rect().get_center(), false); print("clic ", t, " -> age ", h.p.age); break
	for i in 5: onglets.current_tab = i; await prise.call("c2_onglet%d" % i)
	seed(5); for i in 6: hasard(); zoomV = 1.; await prise.call("c3_hasard%d" % i)
	Humain.sauver(h.p, fichier); var q := Humain.relire(fichier); q.erase("c"); print("relecture identique=", JSON.stringify(q.traits) == JSON.stringify(h.p.traits) and q.tenue == h.p.tenue and (q.yeux as Color).is_equal_approx(h.p.yeux) and q.origine.size() == 3)
	var t0 := Time.get_ticks_usec(); for i in 20: h.construire()
	print("reconstruction ms ", (Time.get_ticks_usec() - t0) / 20000.); get_tree().quit()
