class_name Style extends RefCounted
# Habillage commun : couleurs, polices, cadres, icones et portraits. Vert bouteille, laiton, papier creme, mirabelle
const VERT := Color("1d362d"); const VERT_CLAIR := Color("2e5143"); const VERT_FOND := Color("12241d"); const LAITON := Color("b8924a"); const LAITON_CLAIR := Color("e3c27a"); const CREME := Color("f6ecd4"); const PAPIER := Color("fbf5e6"); const SABLE := Color("e6d5ae"); const ENCRE := Color("3a2a1c"); const ENCRE_PALE := Color("6a5139"); const MIRABELLE := Color("efa92f"); const ROUGE := Color("b8432f"); const FEUILLE := Color("55924f")
static var polices := {}; static var themes := {}; static var images := {}
static func police(titre := false, gras := false) -> Font:
	var k := "%s%s" % [titre, gras]
	if not polices.has(k):
		var f := SystemFont.new(); f.font_names = PackedStringArray(["Rockwell", "Georgia", "serif"] if titre else ["Avenir Next", "Avenir", "Segoe UI", "Helvetica Neue", "sans-serif"]); f.font_weight = (700 if gras else 400) if titre else (700 if gras else 500); f.generate_mipmaps = true; polices[k] = f
	return polices[k]
static func cadre(c: Color, bord := LAITON, m := 12, r := 10, e := 2, ombre := 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.border_color = bord; s.set_border_width_all(e); s.set_corner_radius_all(r); s.set_content_margin_all(m); s.corner_detail = 10
	if ombre > 0: s.shadow_color = Color(.06, .04, .02, .32); s.shadow_size = ombre; s.shadow_offset = Vector2(0, 3)
	return s
static func console(m := 12) -> StyleBoxFlat: return cadre(Color(VERT, .97), LAITON, m, 14, 2, 12)
static func papier(m := 14) -> StyleBoxFlat: return cadre(Color(CREME, .985), LAITON, m, 12, 2, 12)
static func creux(c := VERT_FOND, m := 8) -> StyleBoxFlat: var s := cadre(c, Color(0, 0, 0, .25), m, 9, 1, 0); return s
static func bouton_(c: Color, bord: Color, bas := 3, mx := 11, my := 6, r := 8) -> StyleBoxFlat: # une touche en relief, plus epaisse en bas
	if Mobile.actif(): my += 3 # assez haut pour un doigt
	var s := cadre(c, bord, my, r, 1, 0); s.border_width_bottom = bas; s.content_margin_left = mx; s.content_margin_right = mx; return s
static func touches(t: Theme, type: String, n: Color, h: Color, p: Color, d: Color, bord: Color, txt: Color, txt_non: Color, txt_p: Color) -> void:
	if type != "Button": t.set_type_variation(type, "Button")
	t.set_stylebox("normal", type, bouton_(n, bord)); t.set_stylebox("hover", type, bouton_(h, MIRABELLE)); var q := bouton_(p, bord, 1); q.content_margin_top += 2; t.set_stylebox("pressed", type, q); t.set_stylebox("hover_pressed", type, q); t.set_stylebox("disabled", type, bouton_(d, Color(bord, .35), 1)); t.set_stylebox("focus", type, StyleBoxEmpty.new())
	t.set_color("font_color", type, txt); t.set_color("font_hover_color", type, txt); t.set_color("font_pressed_color", type, txt_p); t.set_color("font_hover_pressed_color", type, txt_p); t.set_color("font_focus_color", type, txt); t.set_color("font_disabled_color", type, txt_non)
	for k: String in ["icon_normal_color", "icon_hover_color", "icon_focus_color"]: t.set_color(k, type, txt)
	t.set_color("icon_pressed_color", type, txt_p); t.set_color("icon_hover_pressed_color", type, txt_p); t.set_color("icon_disabled_color", type, txt_non); t.set_constant("h_separation", type, 7); t.set_constant("icon_max_width", type, 20)
static func theme(sombre := false) -> Theme: # clair : papier creme et encre ; sombre : console verte
	if themes.has(sombre): return themes[sombre]
	var t := Theme.new(); themes[sombre] = t; t.default_font = police(); t.default_font_size = 16; var txt := CREME if sombre else ENCRE
	t.set_color("font_color", "Label", txt); t.set_constant("line_spacing", "Label", 1); t.set_type_variation("Titre", "Label"); t.set_font("font", "Titre", police(true, true)); t.set_font_size("font_size", "Titre", 21); t.set_color("font_color", "Titre", LAITON_CLAIR if sombre else Color("5a2f1a")); t.set_type_variation("Pale", "Label"); t.set_color("font_color", "Pale", Color("c5cfb8") if sombre else ENCRE_PALE); t.set_font_size("font_size", "Pale", 14)
	t.set_type_variation("Gras", "Label"); t.set_font("font", "Gras", police(false, true)); t.set_color("font_color", "Gras", txt)
	if sombre: touches(t, "Button", VERT_CLAIR, Color("3d6756"), MIRABELLE, Color("223b32"), Color("0e1c17"), CREME, Color("8a9a86"), ENCRE)
	else: touches(t, "Button", PAPIER, Color("fffaf0"), MIRABELLE, Color("ece0c4"), Color("c3a468"), ENCRE, Color("85724f"), ENCRE)
	touches(t, "Actif", MIRABELLE, Color("f6bb4d"), MIRABELLE, SABLE, Color("8f5d12"), ENCRE, ENCRE_PALE, ENCRE); touches(t, "Travaux", Color("6b4a26"), Color("83602f"), MIRABELLE, Color("3b2c18"), Color("2b1c0d"), CREME, Color("8a9a86"), ENCRE)
	t.set_stylebox("panel", "PanelContainer", console() if sombre else papier()); t.set_stylebox("panel", "TabContainer", StyleBoxEmpty.new())
	t.set_stylebox("background", "ProgressBar", rond(VERT_FOND if sombre else Color("d8c69d"))); t.set_stylebox("fill", "ProgressBar", rond(FEUILLE))
	var g := rond(VERT_FOND if sombre else Color("d8c69d")); g.content_margin_top = 4; g.content_margin_bottom = 4; t.set_stylebox("slider", "HSlider", g); var ga := rond(MIRABELLE); ga.content_margin_top = 4; ga.content_margin_bottom = 4; t.set_stylebox("grabber_area", "HSlider", ga); t.set_stylebox("grabber_area_highlight", "HSlider", ga); var b := icone("bille", Color.WHITE, 22); t.set_icon("grabber", "HSlider", b); t.set_icon("grabber_highlight", "HSlider", b)
	for k: String in ["HScrollBar", "VScrollBar"]:
		var f := rond(Color(0, 0, 0, .16)); f.set_content_margin_all(4); t.set_stylebox("scroll", k, f); t.set_stylebox("grabber", k, rond(LAITON)); t.set_stylebox("grabber_highlight", k, rond(MIRABELLE)); t.set_stylebox("grabber_pressed", k, rond(MIRABELLE))
	for k: String in ["tab_selected", "tab_unselected", "tab_hovered", "tab_focus"]: var s := bouton_({tab_selected = MIRABELLE, tab_hovered = Color("fffaf0")}.get(k, PAPIER), Color("c3a468"), 1); t.set_stylebox(k, "TabContainer", StyleBoxEmpty.new() if k == "tab_focus" else s)
	t.set_color("font_selected_color", "TabContainer", ENCRE); t.set_color("font_unselected_color", "TabContainer", ENCRE_PALE); t.set_color("font_hovered_color", "TabContainer", ENCRE); t.set_font_size("font_size", "TabContainer", 14)
	t.set_stylebox("panel", "TooltipPanel", cadre(PAPIER, LAITON, 8, 7, 1, 5)); t.set_color("font_color", "TooltipLabel", ENCRE); t.set_font_size("font_size", "TooltipLabel", 14); t.set_font("font", "TooltipLabel", police()); return t
static func rond(c: Color) -> StyleBoxFlat: var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(6); return s
static func jauge(v: float) -> Color: return ROUGE.lerp(MIRABELLE, clampf(v / 45., 0, 1)) if v < 45. else MIRABELLE.lerp(FEUILLE, clampf((v - 45.) / 25., 0, 1))
static func etiquette(t: String, type := "", taille := 0) -> Label: var l := Label.new(); l.text = t; l.theme_type_variation = type; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.add_theme_font_size_override("font_size", taille if taille > 0 else {"Titre": 21, "Pale": 14}.get(type, 16)); return l
# ---------- icones, dessinees sur une grille de 24 ----------
const DESSINS := { # traits ; « # » en tete : forme pleine
	faim = "M7 3v5.5a2.5 2.5 0 0 0 5 0V3M9.5 3v18M17.5 21V3c-2.2 1-3.4 4-3.4 7.5V13h3.4", energie = "#M20 14.6A8.6 8.6 0 1 1 9.6 4a7 7 0 0 0 10.4 10.6z", vessie = "M6 3h5v8H6zM5 11h14c0 4-2.2 6.4-5.5 7V21H8v-4.5C6.200 15.200 5 13.400 5 11z", hygiene = "M4.500 11.500a7.500 7.500 0 0 1 15 0zM12 4V2M8 15v2M12 15v2M16 15v2M8 20v1.500M12 20v1.500M16 20v1.500",
	confort = "M6 11V8a3 3 0 0 1 3-3h6a3 3 0 0 1 3 3v3M3.500 12.500a2 2 0 0 1 4 0V15h9v-2.500a2 2 0 0 1 4 0V18h-17zM6 18v2.500M18 18v2.500", fun = "M9 18V6l11-2.500V16M9 18a2.700 2.700 0 1 1-2.700-2.700A2.700 2.700 0 0 1 9 18zM20 16a2.700 2.700 0 1 1-2.700-2.700A2.700 2.700 0 0 1 20 16z", social = "M4 4.500h16v11.500h-9L6.500 20v-4H4zM8 9h8M8 12h5", decor = "M3.500 5h17v14h-17zM6 16.500l4-5.500 3 3.500 2-2 3 4M16 8.500v.1",
	maison = "M3 12l9-8 9 8M5.500 10v10h13V10M10 20v-5.500h4V20", menu = "M4 6h16M4 12h16M4 18h16", aide = "M12 21a9 9 0 1 0-9-9 9 9 0 0 0 9 9zM9.500 9.500a2.500 2.500 0 1 1 3.600 2.200c-.8.400-1.100.9-1.100 1.800M12 17v.1", suivre = "M12 19a7 7 0 1 0-7-7 7 7 0 0 0 7 7zM12 2v5M12 17v5M2 12h5M17 12h5", croix = "M6 6l12 12M18 6L6 18", plier = "M6 9l6 6 6-6", deplier = "M9 6l6 6-6 6",
	pause = "#M6 4h4.500v16H6zM13.500 4H18v16h-4.500z", v1 = "#M7 4l12 8-12 8z", v3 = "#M3 5l9 7-9 7zM12 5l9 7-9 7z", v12 = "#M1 6l7 6-7 6zM8.500 6l7 6-7 6zM16 6l7 6-7 6z", argent = "M12 21a9 9 0 1 0-9-9 9 9 0 0 0 9 9zM15 7.500c-2.500-.8-3.500.5-3.700 2.500l-.8 5c-.3 1.800-1.200 2.300-2.500 2M9 11.500h5", cle = "M14.500 9.500L5 19M14.500 9.500a4 4 0 0 0 5-5l-2.500 2.200-1.800-1.700L17.500 2.600a4 4 0 0 0-5 5z", livre = "M12 6c-2-1.500-5-2-8.500-2v14c3.500 0 6.500.5 8.500 2 2-1.500 5-2 8.500-2V4C17 4 14 4.500 12 6zM12 6v14", travail = "M3.500 8h17v11h-17zM9 8V5h6v3M3.500 13h17", tele = "M3.500 7.500h17v11h-17zM8 3l4 4.500L16 3M7 21h10", telephone = "M4 9c0-6 16-6 16 0v2h-5V8.500H9V11H4zM7 13h10l1.500 7h-13z",
	poisson = "M3 12c3-5 9-6 14-1l4-4v10l-4-4c-5 5-11 4-14-1zM7.500 11v.1",
	arbre = "M12 21v-8M12 13a5.500 5.500 0 1 0-5.500-5.500A5.500 5.500 0 0 0 12 13zM8 21h8", marche = "#M9 4c2 0 3 2.500 2.500 5.500L8 10C6 7 7 4 9 4zM7.800 11.500l3.400-.4c.5 2-2.900 2.800-3.400.4zM15 9c2 0 3 3 1 6l-3.500-.6C12 11.500 13 9 15 9zM12.300 16l3.400.5c-.5 2.400-3.900 1.500-3.400-.5z", ecrire = "M4 20l1-4.500L16 4.500l3.500 3.500L8.500 19zM14 6.500l3.500 3.500", feu = "M12 21a6.500 6.500 0 0 0 6.500-6.500C18.500 10 14 8 14 3c-3 1.500-4 4-4 6.500C9 9 8.500 8 8.500 7c-2 2-3 4.500-3 7.500A6.500 6.500 0 0 0 12 21z", coeur = "#M12 20.500S3 15 3 9a4.700 4.700 0 0 1 9-2 4.700 4.700 0 0 1 9 2c0 6-9 11.500-9 11.500z", rire = "M12 21a9 9 0 1 0-9-9 9 9 0 0 0 9 9zM8 9.500v.1M16 9.500v.1M7.500 13.500h9a4.500 4.500 0 0 1-9 0z", agir = "M12 3v4M12 17v4M3 12h4M17 12h4M6 6l2.500 2.500M15.500 15.500L18 18M18 6l-2.500 2.500M8.500 15.500L6 18", attention = "M12 4L2.500 20h19zM12 10v5M12 17.500v.1", etoile = "#M12 3l2.700 5.800 6.300.8-4.600 4.300 1.200 6.200L12 17l-5.600 3.100 1.200-6.200L3 9.600l6.300-.8z", hausse = "#M12 6l6 9H6z", bille = "#M12 21a9 9 0 1 0-9-9 9 9 0 0 0 9 9z", meuble = "M4 5h16v11H4zM4 10.500h16M12 7.800v.1M12 13.200v.1M6.500 16v3.500M17.500 16v3.500"}
static func icone(n: String, c := ENCRE, taille := 24) -> Texture2D:
	var k := "%s_%s_%d" % [n, c.to_html(), taille]; if images.has(k): return images[k]
	var d: String = DESSINS.get(n, DESSINS.agir); var plein := d.begins_with("#"); if n == "bille": c = MIRABELLE
	var svg := "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\"><path d=\"%s\" fill=\"%s\" stroke=\"%s\" stroke-width=\"%s\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/></svg>" % [d.trim_prefix("#"), "#" + c.to_html(false) if plein else "none", "#" + (Color("8f5d12") if n == "bille" else c).to_html(false), "1" if plein else "2"]
	var i := Image.new(); if i.load_svg_from_string(svg, taille * 3 / 24.) != OK: push_warning("icone " + n)
	i.generate_mipmaps(); var x := ImageTexture.create_from_image(i); x.set_size_override(Vector2i(taille, taille)); images[k] = x; return x
static func dessin(n: String, c := ENCRE, taille := 24) -> TextureRect: var t := TextureRect.new(); t.texture = icone(n, c, taille); t.custom_minimum_size = Vector2(taille, taille); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; t.size_flags_vertical = Control.SIZE_SHRINK_CENTER; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; return t
static func poser_icone(b: Button, n: String) -> Button: b.icon = icone(n, Color.WHITE, 20); b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; return b
const MOTS := [["caresser", "fun"], ["gamelle", "faim"], ["ficelle", "fun"], ["adopter", "fun"], ["baby-foot", "fun"], ["des deux côtés", "fun"], ["échecs", "bille"], ["ouverture", "bille"], ["un verre", "fun"], ["tournée", "social"], ["flambée", "feu"], ["le feu avec", "feu"], ["légumes", "arbre"], ["récolter", "arbre"], ["taxi", "telephone"], ["éteindre les fl", "feu"], ["pêche", "poisson"], ["tarte", "faim"], ["confiture", "faim"], ["mirabelles", "arbre"], ["quetsches", "arbre"], ["au bal", "fun"], ["danser", "fun"], ["déblayer", "cle"], ["répar", "cle"], ["bricol", "cle"], ["mécanique", "cle"], ["travail", "travail"], ["emploi", "travail"], ["démission", "travail"], ["postuler", "travail"], ["facture", "argent"], ["payer", "argent"], ["vendre", "argent"], ["cuisin", "faim"], ["manger", "faim"], ["grignot", "faim"], ["restes", "faim"], ["grillade", "faim"], ["plat", "faim"], ["télé", "tele"], ["appel", "telephone"], ["lire", "livre"], ["étudier", "livre"], ["roman", "livre"], ["lettre", "livre"], ["radio", "fun"], ["musique", "fun"], ["piano", "fun"], ["ondes", "fun"], ["fréquence", "fun"], ["écouter", "fun"], ["toilettes", "vessie"], ["douche", "hygiene"], ["laver", "hygiene"], ["vaisselle", "hygiene"], ["nettoy", "hygiene"], ["éponger", "hygiene"], ["débarras", "hygiene"], ["rafraîchir", "hygiene"], ["dormir", "energie"], ["sieste", "energie"], ["nuit", "energie"], ["détendre", "confort"], ["installer", "confort"], ["écrire", "ecrire"], ["article", "ecrire"], ["peindre", "decor"], ["assurance", "social"], ["parler", "social"], ["inviter", "social"], ["arroser", "arbre"], ["cueillir", "arbre"], ["creuser", "arbre"], ["fleur", "arbre"], ["marcher", "marche"], ["balade", "marche"], ["promen", "marche"], ["phare", "marche"], ["monter", "marche"], ["l’air", "arbre"]]
static func symbole(nom: String) -> String: # l'icone qui convient a une action
	var n := nom.to_lower(); for m: Array in MOTS: if m[0] in n: return m[1]
	return "agir"
# ---------- portrait : une photo refaite quand l'humeur change ----------
class Portrait extends TextureRect:
	var vp := SubViewport.new(); var h: Humain; var reste := 0.; var dernier := ""
	func _init(cote := 84) -> void:
		custom_minimum_size = Vector2(cote, cote); expand_mode = EXPAND_IGNORE_SIZE; stretch_mode = STRETCH_KEEP_ASPECT_COVERED; mouse_filter = MOUSE_FILTER_IGNORE; vp.size = Vector2i(256, 256); vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(vp); texture = vp.get_texture()
		var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = "shader_type canvas_item; void fragment() { float d = distance(UV, vec2(.5)) * 2.; vec4 t = texture(TEXTURE, UV); float w = fwidth(d); vec3 b = vec3(.72, .57, .29); COLOR = vec4(mix(t.rgb, b, smoothstep(.93 - w, .93, d)), 1. - smoothstep(1. - w * 1.5, 1., d)); }"; material = m
		var n := Node3D.new(); vp.add_child(n); Createur.studio(n); for w: Node in n.get_children(): if w is WorldEnvironment: w.environment.background_color = Color("7d9a86")
	func montrer(p: Dictionary, humeur: Dictionary, cle: String) -> void:
		if cle == dernier: return
		var neuf := h == null or dernier.get_slice("|", 0) != cle.get_slice("|", 0); dernier = cle
		if neuf: if h: h.queue_free()
		if neuf: h = Humain.new(); h.p = p; vp.add_child(h); h.construire(); h.rotation.y = -.28; var c := Camera3D.new(); h.add_child(c); c.fov = 26; c.top_level = true; c.current = true; cam = c
		h.humeur = humeur; h.process_mode = Node.PROCESS_MODE_INHERIT; reste = .8; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var cam: Camera3D
	func _process(dt: float) -> void:
		if reste <= 0. or h == null: return
		h.cligne = 9; h.regard = Vector2(.1, 0); h.tregard = 9; var y: float = (h.sq.global_transform * h.sq.get_bone_global_pose(h.rang.tete).origin).y + .055; cam.look_at_from_position(Vector3(0, y, 1.02), Vector3(0, y, 0)); reste -= maxf(dt, .016)
		if reste <= 0.: vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; h.process_mode = Node.PROCESS_MODE_DISABLED
