class_name Amenager extends CanvasLayer
# Mode maison : meubles par rayon, murs, portes, fenetres, papiers peints et sols. Le jeu est en pause pendant qu'on y travaille
const MIEUX := {literie = ["Literie de marin", 210, "Dormir va un quart plus vite"], plomberie = ["Tuyaux neufs", 150, "Deux fois moins de pannes"], cuisiniere = ["Gazinière neuve", 240, "Plats plus nourrissants, jamais d’incendie"]}
const CONSTRUIRE := ["Murs", "Portes", "Fenêtres", "Papiers peints", "Sols"]; const MUR := 8; const RIDEAU := 12
const AIDES := {"Murs": "Choisis un outil, puis glisse sur le sol pour tracer.", "Portes": "Choisis une porte et clique sur un mur, ou clique sur une porte pour la modifier.", "Fenêtres": "Choisis une fenêtre et clique sur un mur, ou clique sur une fenêtre pour la modifier.", "Papiers peints": "Choisis un revêtement, puis clique sur un mur.", "Sols": "Choisis un sol, puis clique dans une pièce.", "Améliorations": "Des équipements installés une fois pour toutes."}
var salon: Node3D; var partie: Partie; var main := {}; var fantome: MeshInstance3D; var rot := 0.; var haut := 0.; var ok := false; var pourquoi := ""; var poses := {}; var sigs := {}; var cles := {}; var accroches := {}
var rayon := "Salon"; var outil := {}; var choisi := {}; var trace_ := Vector2.INF; var bout := Vector2.INF; var piece_ := true; var couleur := "blanc"; var tissu := ""; var passe := []; var futur := []; var lumieres := {}; var touche_ := false; var marque := ""; var surligne: MeshInstance3D; var grille: MeshInstance3D; var travaux := false
var ligne := HBoxContainer.new(); var onglets: Container = HFlowContainer.new(); var nuances := HBoxContainer.new(); var defil := Mobile.defileur(); var info := Label.new(); var vendre_: Button; var tourner_: Button; var portee_: Button; var poser_: Button; var visee := Vector2.ZERO; var glisse_ := false; var appui_ := Vector2.INF; var vue_: Button; var arriere_: Button; var avant_: Button; var argent := Label.new(); var vert := StandardMaterial3D.new(); var vues := {}; var vu := []; var passage := false
func _ready() -> void:
	layer = 3; visible = false; var p := PanelContainer.new(); p.theme = Style.theme(true); p.add_theme_stylebox_override("panel", Style.console(12)); add_child(p); p.anchor_right = 1; p.anchor_top = 1; p.anchor_bottom = 1; p.offset_left = 12 + Mobile.bord(); p.offset_right = -12 - Mobile.bord(); p.offset_bottom = -12; p.offset_top = -12; p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); p.add_child(v); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); v.add_child(h); argent.theme_type_variation = "Titre"; argent.add_theme_color_override("font_color", Style.MIRABELLE); h.add_child(argent)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL;  info.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; h.add_child(info); h.add_child(nuances); nuances.add_theme_constant_override("separation", 4)
	tourner_ = partie.touche("Tourner" if Mobile.actif() else "Tourner (T)", tourner); vendre_ = partie.touche("Vendre", vendre); portee_ = partie.touche("", func() -> void: piece_ = not piece_; dire()); arriere_ = partie.touche("Annuler", defaire); avant_ = partie.touche("Rétablir", refaire); vue_ = partie.touche("", func() -> void: salon.vue_murs = (salon.vue_murs + 1) % 3; dire())
	poser_ = partie.touche("Poser", poser_ici); poser_.theme_type_variation = "Actif"
	for b: Button in [poser_, tourner_, vendre_, portee_, arriere_, avant_, vue_, fini_()]: b.add_theme_font_size_override("font_size", 15); h.add_child(b)
	if Mobile.actif(): var so := Mobile.defileur(); so.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; so.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; onglets = HBoxContainer.new(); so.add_child(onglets); v.add_child(so) # une seule rangee, qui defile
	else: v.add_child(onglets)
	onglets.add_theme_constant_override("h_separation", 5); onglets.add_theme_constant_override("v_separation", 4)
	defil.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; defil.custom_minimum_size.y = 180; v.add_child(defil); ligne.add_theme_constant_override("separation", 6); defil.add_child(ligne); vert.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; vert.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; vert.cull_mode = BaseMaterial3D.CULL_DISABLED
	grille = MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Plan.TERRAIN.size; grille.mesh = pl; grille.position = Vector3(Plan.TERRAIN.get_center().x, .03, Plan.TERRAIN.get_center().y); grille.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; grille.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; grille.visible = false
	var sh := Shader.new(); sh.code = "shader_type spatial; render_mode unshaded, shadows_disabled, cull_disabled; varying vec3 q; void vertex() { q = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; } void fragment() { vec2 a = (q.xz - vec2(-3.68, -2.88)) / 1.; vec2 b = a * 5.; vec2 f = abs(fract(a - .5) - .5) / fwidth(a); vec2 g = abs(fract(b - .5) - .5) / fwidth(b); ALBEDO = vec3(.75, .9, 1.); ALPHA = max((1. - min(min(f.x, f.y), 1.)) * .5, (1. - min(min(g.x, g.y), 1.)) * .13); }"; var sm := ShaderMaterial.new(); sm.shader = sh; grille.material_override = sm; salon.add_child.call_deferred(grille)
# ---------- ouvrir, fermer, annuler ----------
func ouvrir() -> void:
	if partie.bloque() or visible or partie.en_ville(): return
	if not partie.feu.is_empty(): partie.toast("Éteins d’abord le feu !"); return
	if not partie.tout_annuler(): return
	salon.causerie.fermer(); partie.menu.visible = false; partie.vit(0); visible = true; passe.clear(); futur.clear(); travaux = false; aller_rayon(rayon)
func fermer() -> void:
	if not visible: return
	lacher(); outil = {}; choisi = {}; trace_ = Vector2.INF; surligner([], true); grille.visible = false; salon.vue_murs = 0; visible = false; salon.degager_gens(); salon.sons.placer()
	if travaux: partie.toast("La lumière s’installe…"); await get_tree().process_frame; await get_tree().process_frame; salon.cuire()
	var l := []; for o: Dictionary in salon.maison.objets.values(): if o.get("isole", false) and not l.has(o.nom): l.append(o.nom)
	if not l.is_empty(): partie.toast("Inaccessible : %s." % ", ".join(l.slice(0, 5)))
	partie.vit(1); partie.avancer_histoire(); partie.sauver()
func photo() -> String: var P := partie.P; return JSON.stringify({maison = P.maison, meubles = P.meubles, argent = P.argent, casse = P.casse, flaques = P.flaques, traces = P.traces, mieux = P.mieux}, "", true, true)
func noter(q := "") -> void: passe.append(photo() if q == "" else q); futur.clear(); travaux = true; if passe.size() > 60: passe.pop_front()
func revenir(q: String) -> void:
	var o: Dictionary = JSON.parse_string(q); o.argent = int(o.argent); for k: String in o: partie.P[k] = o[k]
	choisi = {}; travaux = true; salon.plan.D = partie.P.maison; salon.plan.construire(); installer(); partie.decors(); partie.son("page", -14.); remplir()
func defaire() -> void:
	if not main.is_empty(): lacher(); return
	if not passe.is_empty(): futur.append(photo()); revenir(passe.pop_back())
func refaire() -> void: lacher(); if not futur.is_empty(): passe.append(photo()); revenir(futur.pop_back())
# ---------- panneau ----------
func aller_rayon(r: String) -> void: lacher(); rayon = r; outil = {}; choisi = {}; trace_ = Vector2.INF; grille.visible = r == "Murs"; defil.scroll_horizontal = 0; remplir()
func remplir() -> void:
	for c: Node in ligne.get_children() + onglets.get_children(): c.get_parent().remove_child(c); c.queue_free()
	for r: String in Meubles.RAYONS + ["Améliorations"] + CONSTRUIRE:
		if r == "Trésors de l’île" and partie.P.m < Partie.CH2 or r == "Souvenirs du bal" and partie.P.m < Partie.CH3: continue # rien ne les annonce avant leur chapitre
		if r == "Salon" or r == "Murs": var l := Style.etiquette("Meubler" if r == "Salon" else "Construire", "Titre", 16); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; onglets.add_child(l)
		var b := partie.touche(r, aller_rayon.bind(r)); Mobile.laisser_passer(b); b.add_theme_font_size_override("font_size", 14); b.theme_type_variation = "Actif" if r == rayon else ("Travaux" if r in CONSTRUIRE else ""); onglets.add_child(b)
	var A: int = partie.P.argent
	match rayon:
		"Améliorations": for id: String in MIEUX: var q: Array = MIEUX[id]; var a: bool = partie.P.mieux.has(id); carte(q[0], "%d ƒ" % q[1], "installé" if a else q[2], null, ameliorer.bind(id), a or A < q[1])
		"Murs":
			carte("Tracer un mur", "%d ƒ le mètre" % MUR, "Glisse d’un point à l’autre", dessin("mur"), prendre_outil.bind({t = "mur"}), false, outil.get("t") == "mur"); carte("Pièce entière", "%d ƒ le mètre" % MUR, "Glisse d’un coin à l’autre", dessin("piece"), prendre_outil.bind({t = "piece"}), false, outil.get("t") == "piece"); carte("Abattre un mur", "gratuit", "Clique sur le mur", dessin("abattre"), prendre_outil.bind({t = "abattre"}), false, outil.get("t") == "abattre")
		"Portes": for k: String in Plan.PORTES: var q: Array = Plan.PORTES[k]; carte(q[0], "%d ƒ" % q[1], "", vue("p_" + k), prendre_ouverture.bind("p", k), A < q[1], outil.get("s") == k)
		"Fenêtres": for k: String in Plan.FENETRES: var q: Array = Plan.FENETRES[k]; carte(q[0], "%d ƒ" % q[1], "%d × %d cm" % [q[2] * 100, q[4] * 100], vue("f_" + k), prendre_ouverture.bind("f", k), A < q[1], outil.get("s") == k)
		"Papiers peints":
			var fam := ""; for k: String in Plan.PAPIERS:
				var q: Array = Plan.PAPIERS[k]; if q[2] != fam: fam = q[2]; titre(fam)
				carte(q[0], "%d ƒ le mètre" % q[1], "", echantillon(k), prendre_outil.bind({t = "papier", s = k}), false, outil.get("s") == k)
		"Sols": for k: String in Plan.SOLS: var q: Array = Plan.SOLS[k]; carte(q[0], "%d ƒ le m²" % q[1], "", salon.plan.mat_sol(k), prendre_outil.bind({t = "sol", s = k}), false, outil.get("s") == k)
		_: for id: String in Meubles.C:
			var q: Array = Meubles.C[id]; if q[5] != rayon: continue
			var b := Meubles.bloque(id, partie.P.m); if b != "": carte(q[0], "À débloquer", "« %s »" % b, vue(id), acheter.bind(id), true); continue
			carte(q[0], "%d ƒ" % q[1], Meubles.GAMME[id][2] if Meubles.GAMME.has(id) else Meubles.USAGE[id] if Meubles.USAGE.has(id) else "charme +%d" % q[3], vue(id), acheter.bind(id), A < q[1], main.get("id") == id)
	teintes(); dire()
func fini_() -> Button: var b := partie.touche("Terminer", fermer); b.theme_type_variation = "Actif"; return b
func titre(t: String) -> void: var l := Label.new(); l.text = t.replace(" ", "\n"); l.theme_type_variation = "Titre"; l.add_theme_font_size_override("font_size", 15); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; ligne.add_child(l)
func carte(nom: String, prix: String, note: String, img: Variant, f: Callable, non: bool, actif := false) -> void: # img : photo, matiere, ou deux matieres superposees
	var b := partie.touche("", f); b.disabled = non; b.custom_minimum_size = Vector2(118, 168); b.mouse_filter = Control.MOUSE_FILTER_PASS; ligne.add_child(b); b.theme = Style.theme(); b.tooltip_text = ("Termine la mission %s." % note if prix == "À débloquer" else "Il te manque de l’argent.") if non and note != "installé" else ""
	if actif: for e: String in ["normal", "hover"]: b.add_theme_stylebox_override(e, Style.cadre(Color("fff6dc"), Style.MIRABELLE, 6, 8, 4, 0))
	var v := VBoxContainer.new(); v.set_anchors_preset(Control.PRESET_FULL_RECT); v.offset_left = 6; v.offset_right = -6; v.offset_top = 6; v.offset_bottom = -4; v.add_theme_constant_override("separation", 1); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(v)
	if img is Texture2D: var i := TextureRect.new(); i.texture = img; i.custom_minimum_size = Vector2(90, 72); i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.mouse_filter = Control.MOUSE_FILTER_IGNORE; i.modulate.a = .4 if non else 1.; var fo := PanelContainer.new(); fo.add_theme_stylebox_override("panel", Style.rond(Color("c3d0bd"))); fo.mouse_filter = Control.MOUSE_FILTER_IGNORE; fo.add_child(i); v.add_child(fo)
	elif img: for m: StandardMaterial3D in (img if img is Array else [img]): var i2 := TextureRect.new(); i2.texture = m.albedo_texture; i2.modulate = m.albedo_color; i2.custom_minimum_size = Vector2(90, 72 / (img.size() if img is Array else 1)); i2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; i2.clip_contents = true; i2.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(i2)
	for q: Array in [[nom, 14, Style.ENCRE], [prix, 14, Color("a0520f")], [note, 12, Style.ENCRE_PALE]]:
		if q[0] == "": continue
		var l := Label.new(); l.text = Mobile.dit(q[0]); l.add_theme_font_size_override("font_size", q[1]); l.add_theme_color_override("font_color", q[2] if not non else Color("8c7a58")); l.add_theme_constant_override("line_spacing", -3); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(l)
func echantillon(k: String) -> Variant: var q: Array = Plan.PAPIERS[k]; return [salon.plan.mat(q[4]), salon.M.faienceMur if q[5] == "faience" else salon.plan.mat(q[5])] if q[3] == "bande" else salon.plan.mat(k)
func dessin(k: String) -> Texture2D: # petits schemas des outils
	var i := Image.create(90, 78, false, Image.FORMAT_RGBA8); var c := Style.ENCRE; var l: Array = {mur = [Rect2i(12, 36, 66, 7)], piece = [Rect2i(14, 12, 62, 6), Rect2i(14, 60, 62, 6), Rect2i(14, 12, 6, 54), Rect2i(70, 12, 6, 54)], abattre = [Rect2i(8, 36, 26, 7), Rect2i(56, 36, 26, 7)]}[k]
	for r: Rect2i in l: i.fill_rect(r, c)
	if k == "abattre": for j in 26: for e in 4: i.set_pixel(32 + j + e, 27 + j, Color(1., .4, .3)); i.set_pixel(58 - j + e, 27 + j, Color(1., .4, .3))
	if k == "mur": for q: Vector2i in [Vector2i(8, 32), Vector2i(70, 32)]: i.fill_rect(Rect2i(q, Vector2i(14, 15)), Color(1., .8, .35))
	return ImageTexture.create_from_image(i)
func vue(id: String) -> Texture2D: # petite photo de l'objet
	if vues.has(id): return vues[id].get_texture()
	var s := SubViewport.new(); s.size = Vector2i(200, 170); s.own_world_3d = true; s.transparent_bg = true; s.msaa_3d = Viewport.MSAA_4X; s.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(s); vues[id] = s; var g: MeshInstance3D
	if Meubles.C.has(id): g = salon.meubles.modele(id, s)
	else:
		var o := Moule.new(5); var k := id.substr(2)
		if id.begins_with("f_"): var q: Array = Plan.FENETRES[k]; salon.plan.fenetre(o, q[2], q[3], q[4], salon.M.blanc, null)
		else:
			var q: Array = Plan.PORTES[k]; for x: float in [-1., 1.]: o.pave(salon.M.blanc, Vector3(x * (q[2] / 2 + .03), q[3] / 2, 0), Vector3(.1, q[3], .16), .006)
			o.pave(salon.M.blanc, Vector3(0, q[3] + .045, 0), Vector3(q[2] + .18, .1, .17), .006); var m: Material = salon.plan.peinture("canard" if k == "entree" else "blanc")
			if k == "double": for x: float in [-1., 1.]: var o2 := Moule.new(6); Porte.dessiner(o2, salon.M, q[2] / 2 - .02, q[3], k, m, -x); var n := o2.finir(s, false); n.position.x = x * q[2] / 2
			elif k != "arche": var o2 := Moule.new(6); Porte.dessiner(o2, salon.M, q[2] - .02, q[3], k, m, 1.); o2.finir(s, false).position.x = -q[2] / 2
		g = o.finir(s, false)
	var b := g.get_aabb(); var c := Camera3D.new(); s.add_child(c); c.fov = 24; var r := b.size.length() * .47; c.look_at_from_position(b.get_center() + Vector3(.55, .5 if Meubles.C.has(id) else .15, 1.).normalized() * r / sin(deg_to_rad(12.5)), b.get_center()); var l := DirectionalLight3D.new(); s.add_child(l); l.rotation = Vector3(-.8, .6, 0); l.light_energy = 1.5
	var w := WorldEnvironment.new(); var e := Environment.new(); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.75, .8, .9); e.ambient_light_energy = .7; e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.tonemap_exposure = 1.3; w.environment = e; s.add_child(w); return s.get_texture()
func teintes() -> void: # pastilles de couleur selon ce qu'on tient
	for c in nuances.get_children(): nuances.remove_child(c); c.queue_free()
	var o := ouverture(); var genre: String = o.get("t", outil.get("k", ""))
	if not main.is_empty() and not Meubles.nuancier(main.id).is_empty():
		pastille("Couleur d’origine", Color(Style.CREME, .12), main.get("c", "") == "", teindre.bind(""), "×"); var N := Meubles.nuancier(main.id); for k: String in N: pastille(N[k][0], N[k][1], main.get("c", "") == k, teindre.bind(k))
	elif genre != "":
		var c: String = o.get("c", couleur); var arche: bool = o.get("s", outil.get("s", "")) == "arche"; for k: String in Plan.COULEURS: pastille(Plan.COULEURS[k][0], Plan.COULEURS[k][1], c == k, peindre.bind("c", k))
		if genre == "f" and not arche: var x := VSeparator.new(); nuances.add_child(x); var r: String = o.get("r", tissu); for k: String in Plan.RIDEAUX: pastille("Rideaux : " + Plan.RIDEAUX[k][0] if k != "" else "Sans rideau", Plan.RIDEAUX[k][1], r == k, peindre.bind("r", k), "×" if k == "" else "≈")
func pastille(nom: String, c: Color, on: bool, f: Callable, t := "") -> void:
	var b := Button.new(); b.focus_mode = Control.FOCUS_NONE; b.custom_minimum_size = Vector2.ONE * (30 if Mobile.actif() else 25); b.tooltip_text = nom; b.text = t; b.pressed.connect(f); nuances.add_child(b); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; var q := StyleBoxFlat.new(); q.bg_color = c; q.set_corner_radius_all(18); q.set_border_width_all(3 if on else 1); q.border_color = Style.MIRABELLE if on else Color(Style.CREME, .6); for e: String in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(e, q)
func dire(t := "") -> void:
	argent.text = "%d ƒ" % partie.P.argent; var tenu := not main.is_empty(); var ouv := not ouverture().is_empty(); vendre_.visible = tenu and main.u > 0 and main.id != "radio" or ouv; tourner_.visible = tenu and Meubles.genre(main.id) != "mur"; arriere_.disabled = passe.is_empty() and not tenu; avant_.disabled = futur.is_empty(); portee_.visible = rayon == "Papiers peints"; portee_.text = "Toute la pièce" if piece_ else "Un seul mur"; vue_.text = ["Murs : coupés", "Murs : entiers", "Murs : baissés"][salon.vue_murs]
	if vendre_.visible: vendre_.text = "Retirer" if ouv else "Vendre (%d ƒ)" % Meubles.reprise(main)
	poser_.visible = Mobile.actif() and tenu; if poser_.visible: poser_.disabled = not ok
	if t != "": info.text = Mobile.dit(t)
	elif tenu and Mobile.actif(): info.text = "Glisse pour placer : " + Meubles.C[main.id][0] if ok else pourquoi
	elif tenu: info.text = (Meubles.C[main.id][0] + " : clique pour poser. Échap : reposer.") if ok else pourquoi
	elif ouv: info.text = "%s : couleur à droite, ou choisis un autre modèle." % (Plan.PORTES if ouverture().t == "p" else Plan.FENETRES)[ouverture().s][0]
	elif outil.is_empty(): info.text = Mobile.dit(AIDES.get(rayon, "Choisis un meuble, ou clique sur un meuble de la maison pour le déplacer ou le vendre."))
func non(t: String) -> void: dire(t); partie.son("mal", -16.)
# ---------- meubles ----------
func pointeur() -> Vector2: return visee if Mobile.actif() else get_viewport().get_mouse_position()
func poser_ici() -> void: if not main.is_empty() and ok: poser(main.id, Vector2(fantome.position.x, fantome.position.z), rot)
func acheter(id: String) -> void: visee = get_viewport().get_visible_rect().size * Vector2(.5, .3); lacher(); main = {u = 0, id = id}; rot = 0.; montrer(); teintes()
func montrer() -> void:
	fantome = salon.meubles.modele(main.id, salon, main.get("c", "")); for q: Dictionary in main.get("dessus", []): var g: MeshInstance3D = salon.meubles.modele(q.m.id, fantome, q.m.get("c", "")); g.position = Vector3(q.p.x, Meubles.C[main.id][8], q.p.y); g.rotation.y = q.r
	for g: Node in [fantome] + fantome.find_children("*", "MeshInstance3D", true, false): g.material_overlay = vert; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	suivre(pointeur()); dire()
func oublier() -> void: if fantome: fantome.queue_free(); fantome = null
func lacher() -> void: # on repose ce qu'on tenait, sans rien acheter
	oublier(); var m := main; main = {}
	if not m.is_empty() and m.u > 0: partie.P.meubles.append(m.avant); for q: Dictionary in m.dessus: partie.P.meubles.append(q.m)
	if not m.is_empty() and m.u > 0: installer()
	if not m.is_empty(): teintes()
	dire()
func tourner() -> void: if not main.is_empty(): rot = wrapf(snappedf(rot, PI / 2) + PI / 2, 0, TAU); suivre(pointeur())
func teindre(k: String) -> void: main.c = "" if main.get("c", "") == k else k; oublier(); montrer(); teintes()
func vendre() -> void:
	if not ouverture().is_empty():
		var l := copie(); for w: Dictionary in l: if int(w.u) == choisi.u: w.o.remove_at(choisi.i)
		choisi = {}; changer(l, 0); return
	if main.is_empty() or main.u == 0 or main.id == "radio": return
	if not main.dessus.is_empty(): non("Retire d’abord ce qui est posé dessus."); return
	noter(main.photo); partie.P.argent += Meubles.reprise(main.avant); partie.son("argent", -13.); oublier(); var k: String = cles.get(main.u, ""); partie.P.casse.erase(k); partie.P.flaques.erase(k); main = {}; installer(); partie.decors(); remplir()
func ameliorer(id: String) -> void: noter(); partie.P.argent -= MIEUX[id][1]; partie.P.mieux[id] = 1; partie.P.f.achat = 1; partie.son("argent", -13.); partie.toast("%s : installé." % MIEUX[id][0], true); remplir()
func au_sol(s: Vector2, h0 := 0.) -> Vector2: var h: Variant = Plane(Vector3.UP, h0).intersects_ray(salon.cam.project_ray_origin(s), salon.cam.project_ray_normal(s)); return Vector2.INF if h == null else Vector2(h.x, h.z)
func suivre(s: Vector2) -> void:
	if fantome == null: return
	var g := Meubles.genre(main.id); var p := au_sol(s, 2.35 if g == "plafond" else 0.); haut = 0.
	if g == "mur":
		var v := viser(s); if v.is_empty(): fantome.visible = false; ok = false; pourquoi = "Vise un mur."; dire(); return
		var t: float = clampf(snappedf(v.t, .05), .12 + Meubles.C[main.id][2].x / 2, Plan.long(v.w) - .12 - Meubles.C[main.id][2].x / 2); haut = clampf(snappedf(v.y, .05), .4 + Meubles.C[main.id][8] / 2, 2.4 - Meubles.C[main.id][8] / 2); var n := Plan.normale(v.w) * (1. if v.c == 0 else -1.); p = Plan.A(v.w) + Plan.dir(v.w) * t + n * Plan.E / 2; rot = atan2(n.x, n.y)
	elif g == "pose":
		for m: Dictionary in partie.P.meubles: # on vise le plateau, pas le sol
			if Meubles.genre(m.id) != "" or Meubles.C[m.id].size() < 9: continue
			var q := au_sol(s, Meubles.C[m.id][8]); if Meubles.emprise(m.id, Vector2(m.x, m.z), m.r).grow(-.05).has_point(q): p = q; haut = Meubles.C[m.id][8]
	fantome.visible = p != Vector2.INF; if p == Vector2.INF: return
	if g != "mur": p = p.snapped(Vector2(.05, .05))
	fantome.position = Vector3(p.x, haut + .004 if g != "plafond" else 2.35, p.y); fantome.rotation.y = rot; pourquoi = refus(main.id, p, rot, haut); if pourquoi == "" and main.u == 0 and partie.P.argent < Meubles.C[main.id][1]: pourquoi = "Pas assez d’argent."
	ok = pourquoi == ""; vert.albedo_color = Color(.2, 1., .4, .28) if ok else Color(1., .15, .1, .42); dire()
func poser(id: String, p: Vector2, r: float) -> void:
	var neuf: bool = main.u == 0; noter("" if neuf else main.photo); if neuf: partie.P.argent -= Meubles.C[id][1]; partie.P.f.achat = 1; partie.P.uid = int(partie.P.uid) + 1; partie.son("argent", -13.)
	var m: Dictionary = {u = int(partie.P.uid), id = id} if neuf else main.avant.duplicate(); m.merge({x = p.x, z = p.y, r = r}, true); if main.get("c", "") != "": m.c = main.c
	else: m.erase("c")
	if Meubles.genre(id) == "mur": m.y = haut
	partie.P.meubles.append(m); for q: Dictionary in main.get("dessus", []): var n: Dictionary = q.m.duplicate(); var a := p + Meubles.tourner(q.p, r); n.merge({x = a.x, z = a.y, r = wrapf(r + q.r, 0, TAU)}, true); partie.P.meubles.append(n)
	partie.son("porte_ferme", -12.); oublier(); var encore: bool = neuf and Input.is_key_pressed(KEY_SHIFT); main = {}; installer(); partie.decors(); partie.avancer_histoire(); remplir(); if encore: acheter(id)
func prendre(m: Dictionary) -> void:
	var ph := photo(); var p := Vector2(m.x, m.z); var l := []
	if Meubles.genre(m.id) == "" and Meubles.C[m.id].size() > 8: for q: Dictionary in partie.P.meubles.duplicate(): if Meubles.genre(q.id) == "pose" and is_same(support(Vector2(q.x, q.z)), m): l.append({m = q, p = Meubles.tourner(Vector2(q.x, q.z) - p, -m.r), r = q.r - m.r})
	partie.P.meubles.erase(m); for q: Dictionary in l: partie.P.meubles.erase(q.m)
	main = {u = int(m.u), id = m.id, avant = m, c = m.get("c", ""), dessus = l, photo = ph}; if m.has("v"): main.v = 1
	rot = m.r; installer(); montrer(); teintes()
func support(p: Vector2) -> Dictionary: # le meuble dont le plateau est sous ce point
	for m: Dictionary in partie.P.meubles: if Meubles.genre(m.id) == "" and Meubles.C[m.id].size() > 8 and Meubles.emprise(m.id, Vector2(m.x, m.z), m.r).has_point(p): return m
	return {}
static func emprise(id: String, p: Vector2, r: float) -> Rect2: return Meubles.emprise(id, p, r)
func boite(m: Dictionary) -> AABB: var g: MeshInstance3D = poses.get(int(m.u)); return g.global_transform * g.get_aabb() if g else AABB()
func paroi(p: Vector2, r: float, ecart: float) -> Dictionary: # face de mur a laquelle un objet tourne le dos : {w, c, t}
	for w: Dictionary in salon.plan.D.murs:
		var d := Plan.dir(w); var t := (p - Plan.A(w)).dot(d); if t < .05 or t > Plan.long(w) - .05: continue
		for c in 2: var n := Plan.normale(w) * (1. if c == 0 else -1.); if n.dot(Vector2(sin(r), cos(r))) > .9 and absf((p - Plan.A(w)).dot(n) - Plan.E / 2 - ecart) < .05 + ecart * .3: return {w = w, c = c, t = t}
	return {}
func refus(id: String, p: Vector2, r: float, y := 0.) -> String: # pourquoi on ne peut pas poser ici ; vide si tout va bien
	var g := Meubles.genre(id); var e := Meubles.emprise(id, p, r); var pl: Plan = salon.plan; var t: Vector2 = Meubles.C[id][2]
	if g == "mur":
		var q := paroi(p, r, 0.); if q.is_empty(): return "Vise un mur."
		var h: float = Meubles.C[id][8] / 2; for o: Dictionary in q.w.o: var bas: float = 0. if o.t == "p" else Plan.FENETRES[o.s][3]; var top: float = Plan.PORTES[o.s][3] if o.t == "p" else bas + Plan.FENETRES[o.s][4]; if absf(o.p - q.t) < Plan.large(o) / 2 + t.x / 2 + .08 and y + h > bas - .08 and y - h < top + .1: return "Une ouverture gêne."
		for m: Dictionary in partie.P.meubles: if Meubles.genre(m.id) == "mur" and absf(wrapf(m.r - r, -PI, PI)) < .1: var a := (Vector2(m.x, m.z) - p); if absf(a.dot(Vector2(sin(r), cos(r)))) < .05 and a.length() < (t.x + Meubles.C[m.id][2].x) / 2 and absf(m.get("y", 1.6) - y) < h + Meubles.C[m.id][8] / 2: return "Il y a déjà quelque chose."
		return ""
	if not Plan.MARCHE.encloses(e): return "Trop loin de la maison."
	for w in pl.pleins: if w.grow(-.012).intersects(e): return "Un mur gêne."
	if g == "plafond": return "" if Plan.ou(pl.T, p) > 0 else "Il faut un plafond."
	if g == "pose":
		var sup := support(p); if sup.is_empty(): return "À poser sur un meuble."
		if not Meubles.emprise(sup.id, Vector2(sup.x, sup.z), sup.r).grow(.05).encloses(e.grow(-t.y * .2)): return "Ça dépasse."
		for m: Dictionary in partie.P.meubles: if Meubles.genre(m.id) == "pose" and Meubles.emprise(m.id, Vector2(m.x, m.z), m.r).intersects(e): return "Il y a déjà quelque chose."
		return ""
	if g == "plat": return ""
	for z in pl.degages: if z.intersects(e): return "Ça bloquerait la porte."
	for o: Rect2 in Maison.OBST + salon.encombre: if o.grow(-.012).intersects(e): return "Il y a déjà quelque chose."
	for q: Vector2 in salon.gens(null): if e.grow(.24).has_point(q): return "Quelqu’un se tient là."
	for o: Dictionary in salon.maison.objets.values(): if o.has("accs") and o.accs.all(func(a: Vector2) -> bool: return not salon.relie(a) or e.grow(.14).has_point(a)) and not o.isole: return "Ça bloquerait l’accès : %s." % o.nom
	var cle := [id, p, r, salon.grille_n]; if cle != vu: vu = cle; passage = salon.joignables(e, Meubles.acces(id, p, r) if sert(id) else [])
	return "" if passage else "Il faut garder un passage."
func sert(id: String) -> bool: return Meubles.role(id) != "" or not partie.meuble(id).is_empty()
func oter(u: int) -> void:
	if not poses.has(u): return
	if lumieres.has(u): salon.lampes.erase(lumieres[u]); lumieres.erase(u)
	poses[u].queue_free(); poses.erase(u); sigs.erase(u)
func installer() -> void: # met la maison en accord avec la liste des meubles, sans refaire ce qui n'a pas change
	var L: Array = partie.P.meubles.filter(func(m: Dictionary) -> bool: return Meubles.C.has(m.id)); L.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.u) + (0 if a.has("v") else 100000) < int(b.u) + (0 if b.has("v") else 100000))
	salon.encombre.clear(); accroches.clear(); for k: String in salon.maison.objets.keys(): if salon.maison.objets[k].has("type"): salon.maison.objets.erase(k)
	for w: Dictionary in salon.murs.values(): w.plus = []; w.erase("etat")
	var vus := {}; for m: Dictionary in L:
		var u := int(m.u); var sig: String = m.id + m.get("c", ""); vus[u] = 1; var p := Vector2(m.x, m.z); var g := Meubles.genre(m.id)
		if sigs.get(u) != sig:
			oter(u); poses[u] = salon.meubles.modele(m.id, salon, m.get("c", "")); sigs[u] = sig; if m.id == "potager": partie.jeux.garnir(m, poses[u])
			var l: OmniLight3D = salon.meubles.lumiere(m.id, poses[u])
			if l: lumieres[u] = l; salon.lampes.append(l); l.light_energy = l.get_meta("e") if salon.allume else 0.; l.visible = salon.allume
		var y := 0.; match g:
			"plat": y = .003 + .001 * (u % 5) if not m.has("v") else 0.
			"mur": y = m.get("y", 1.6)
			"plafond": y = 2.35
			"pose": var q := support(p); y = Meubles.C[q.id][8] if not q.is_empty() else 0.
			_: salon.encombre.append(Meubles.emprise(m.id, p, m.r))
		poses[u].position = Vector3(p.x, y, p.y); poses[u].rotation.y = m.r; poses[u].transparency = 0.
		if g == "mur" or m.id in Meubles.HAUTS:
			var q := paroi(p, m.r, 0. if g == "mur" else Meubles.C[m.id][2].y / 2); if not q.is_empty(): salon.accrocher("m%d" % int(q.w.u), poses[u]); accroches[u] = 1
	for u: int in poses.keys(): if not vus.has(u): oter(u)
	Qualite.ombres(salon)
	salon.preparer_chemins(); var pris := {}; var neuves := {}
	for m: Dictionary in L:
		if not sert(m.id): continue
		var u := int(m.u); var ro := Meubles.role(m.id); var k := ro if ro != "" and not pris.has(ro) else "m_%d" % u; pris[k] = 1; neuves[u] = k; decrire(k, m, poses[u])
	if main.is_empty(): # une panne suit son appareil
		for quoi: Dictionary in [partie.P.casse, partie.P.flaques]:
			var a := quoi.duplicate(); quoi.clear()
			for k: String in a:
				var suivi := k; for u: int in cles: if cles[u] == k and neuves.has(u): suivi = neuves[u]
				quoi[suivi] = a[k]
		cles = neuves
	salon.asseoir_encore(); partie.etapes.montrer()
func decrire(k: String, m: Dictionary, g: MeshInstance3D) -> void: # comment on se sert de ce meuble
	var p := Vector2(m.x, m.z); var r: float = m.r; var b := g.global_transform * g.get_aabb(); var accs := Meubles.acces(m.id, p, r); var bons := accs.filter(func(a: Vector2) -> bool: return salon.relie(a)); var a: Vector2 = accs[0] if bons.is_empty() else bons[0]; var plus := {type = m.id, g = g, accs = accs, isole = bons.is_empty()}; var face := atan2(p.x - a.x, p.y - a.y)
	var au := func(x: float, z: float) -> Vector3: var q := p + Meubles.tourner(Vector2(x, z), r); return Vector3(q.x, 0, q.y)
	match Meubles.famille(m.id):
		"canape": plus.assise = [au.call(0, .04), r, -.06]
		"bergere", "fauteuil": plus.assise = [au.call(0, 0), r, -.05]
		"banc": plus.assise = [au.call(0, .02), r, -.05]
		"chaise": plus.assise = [au.call(0, 0), r, -.085]
		"wc": plus.assise = [au.call(0, .02), r, -.115]
		"bureau": plus.assise = [au.call(-.1, .34), r + PI, -.085]
		"hamac": plus.assise = [au.call(.05, -.02), r, -.04]
		"sabot": plus.assise = [au.call(-.34, 0) + Vector3(0, .2, 0), r + PI / 2, -.08]
		"bain": plus.assise = [au.call(0, -.38), r, .02]
		"piano": plus.assise = [au.call(0, .36), r + PI, -.02]
		"echecs": plus.assise = [au.call(-.62, 0), r + PI / 2, -.085]; plus.face_a_face = [au.call(.62, 0), r - PI / 2, -.085]; plus.vis_a_vis = [.58, -.58].map(func(z: float) -> Vector2: return p + Meubles.tourner(Vector2(.62, z), r))
		"lit": plus.merge({plat = g.get_meta("plat"), bosse = g.get_meta("bosse")})
		"douche": plus.merge({rideau = g.get_meta("rideau"), dedans = au.call(-.02, -.01) + Vector3(0, .1, 0)})
	salon.maison.objet(k, Meubles.C[m.id][0], b.get_center(), b.size, a, face, plus)
# ---------- murs, ouvertures, revetements ----------
func copie() -> Array: return partie.P.maison.murs.duplicate(true)
func ouverture() -> Dictionary: # celle qu'on est en train de modifier
	if choisi.is_empty(): return {}
	var w: Dictionary = salon.plan.mur(choisi.u); return w.o[choisi.i] if not w.is_empty() and choisi.i < w.o.size() else {}
func prendre_outil(o: Dictionary) -> void: lacher(); choisi = {}; outil = {} if outil == o else o; trace_ = Vector2.INF; remplir()
func prendre_ouverture(k: String, s: String) -> void:
	var o := ouverture(); if o.is_empty() or o.t != k: prendre_outil({t = "ouverture", k = k, s = s}); return
	var l := copie(); var prix: int = (Plan.PORTES if k == "p" else Plan.FENETRES)[s][1] if o.s != s else 0
	for w: Dictionary in l: if int(w.u) == choisi.u: var q: Dictionary = w.o[choisi.i]; q.s = s; q.p = caler(w, q); var n: String = salon.plan.place(w, q, choisi.i); if n != "": non(n); return
	changer(l, prix)
func peindre(quoi: String, v: String) -> void:
	if quoi == "c": couleur = v
	else: tissu = v
	if ouverture().is_empty(): teintes(); return
	var l := copie(); var prix := RIDEAU if quoi == "r" and v != "" and ouverture().r != v else 0; for w: Dictionary in l: if int(w.u) == choisi.u: w.o[choisi.i][quoi] = v
	changer(l, prix)
func caler(w: Dictionary, o: Dictionary) -> float: var m := Plan.large(o) / 2 + .23; return clampf(o.p, m, Plan.long(w) - m) if Plan.long(w) > m * 2 else Plan.long(w) / 2
func viser(s: Vector2) -> Dictionary: # face de mur visible sous la souris
	var o: Vector3 = salon.cam.project_ray_origin(s); var r: Vector3 = salon.cam.project_ray_normal(s); var mi := 1e9; var b := {}
	for w: Dictionary in salon.plan.D.murs:
		if salon.murs.get("m%d" % int(w.u), {}).get("etat", false): continue
		var n2 := Plan.normale(w); for c in 2:
			var n := Vector3(n2.x, 0, n2.y) * (1. if c == 0 else -1.); if n.dot(r) >= 0.: continue
			var a := Plan.A(w); var h: Variant = Plane(n, Vector3(a.x, 0, a.y) + n * Plan.E / 2).intersects_ray(o, r); if h == null: continue
			var t := (Vector2(h.x, h.z) - a).dot(Plan.dir(w)); if t < 0. or t > Plan.long(w) or h.y < 0. or h.y > Plan.H or o.distance_to(h) > mi: continue
			mi = o.distance_to(h); b = {w = w, c = c, t = t, y = h.y, d = mi}
	return b
func gene(l: Array) -> String: # un meuble empeche-t-il ces murs ou ces portes ?
	var boites := func(k: Array) -> Array:
		var a := []; var b := []
		for w: Dictionary in k: a.append(Plan.boite(w)); for o: Dictionary in w.o: if o.t == "p": b.append(Plan.tranche(w, o.p - Plan.large(o) / 2, o.p + Plan.large(o) / 2, .5))
		return [a, b]
	var av: Array = boites.call(partie.P.maison.murs); var ap: Array = boites.call(l)
	for m: Dictionary in partie.P.meubles:
		var g := Meubles.genre(m.id); if g not in ["", "plafond"]: continue
		var e := Meubles.emprise(m.id, Vector2(m.x, m.z), m.r).grow(-.015); for k in (2 if g == "" else 1): if ap[k].any(func(q: Rect2) -> bool: return q.intersects(e)) and not av[k].any(func(q: Rect2) -> bool: return q.intersects(e)): return "%s gêne : déplace d’abord ce meuble." % Meubles.C[m.id][0]
	return ""
func changer(l: Array, prix: int) -> bool:
	if prix > partie.P.argent: non("Pas assez d’argent : il faut %d ƒ." % prix); return false
	var g := gene(l); if g != "": non(g); return false
	var deja := {}; for m: Dictionary in partie.P.meubles: if Meubles.genre(m.id) == "mur" and devant_trou(m): deja[int(m.u)] = 1
	noter(); partie.P.argent -= prix; if prix > 0: partie.P.f.achat = 1; partie.son("argent", -13.)
	salon.plan.appliquer(l); salon.plan.construire(); var rendu := 0
	for m: Dictionary in partie.P.meubles.duplicate(): # un cadre sans mur, ou devant une nouvelle ouverture, repart au magasin
		var gn := Meubles.genre(m.id); if gn == "mur" and (paroi(Vector2(m.x, m.z), m.r, 0.).is_empty() or devant_trou(m) and not deja.has(int(m.u))) or gn == "plafond" and Plan.ou(salon.plan.T, Vector2(m.x, m.z)) == 0: partie.P.meubles.erase(m); var pr: int = Meubles.reprise(m) if m.has("v") else Meubles.C[m.id][1]; rendu += pr; partie.P.argent += pr
	partie.son("porte_ferme", -10.); installer(); partie.avancer_histoire(); remplir(); if rendu > 0: dire("Ce qui était accroché là a été repris : +%d ƒ." % rendu)
	return true
func devant_trou(m: Dictionary) -> bool:
	var l: Array = partie.P.meubles; partie.P.meubles = []; var n := refus(m.id, Vector2(m.x, m.z), m.r, m.get("y", 1.6)); partie.P.meubles = l; return n == "Une ouverture gêne."
func tracer(a: Vector2, b: Vector2) -> Array: # les murs que dessine le geste en cours
	if outil.t == "piece": return [[a, Vector2(b.x, a.y)], [Vector2(b.x, a.y), b], [Vector2(a.x, b.y), b], [a, Vector2(a.x, b.y)]] if absf(a.x - b.x) > .9 and absf(a.y - b.y) > .9 else []
	return [[a, b]] if a.distance_to(b) > .1 else []
func droit(a: Vector2, b: Vector2) -> Vector2: return b if outil.t == "piece" else (Vector2(b.x, a.y) if absf(b.x - a.x) > absf(b.y - a.y) else Vector2(a.x, b.y))
func devis(v: Dictionary) -> Array: # papier : [faces, prix]
	var f: Array = [[v.w, v.c]]; if piece_: f = salon.plan.faces(salon.plan.bord(v.w, v.c))
	var m := 0.; for q: Array in f: if q[0].f[q[1]] != outil.s: m += Plan.long(q[0])
	return [f, ceili(m * Plan.PAPIERS[outil.s][1])]
func futur_trou(v: Dictionary) -> Dictionary: var o := {t = outil.k, s = outil.s, p = snappedf(v.t, .1), c = couleur, r = tissu if outil.k == "f" else ""}; o.p = caler(v.w, o); return o
func cliquer(s: Vector2) -> void:
	visee = s
	if not main.is_empty() and Mobile.actif(): suivre(s); return # on ajuste, puis on touche « Poser »
	if not main.is_empty():
		suivre(s); if not ok: partie.son("mal", -16.); return
		poser(main.id, Vector2(fantome.position.x, fantome.position.z), rot); return
	var v := viser(s)
	match outil.get("t", ""):
		"mur", "piece": return
		"abattre":
			if v.is_empty(): return
			var r: Dictionary = salon.plan.demolir(int(v.w.u)); if r.has("non"): non(r.non)
			else: changer(r.murs, 0)
			return
		"ouverture":
			if v.is_empty(): non("Vise un mur."); return
			var o := futur_trou(v); var n: String = salon.plan.place(v.w, o); if n != "": non(n); return
			var l := copie(); for w: Dictionary in l: if int(w.u) == int(v.w.u): w.o.append(o)
			changer(l, (Plan.PORTES if o.t == "p" else Plan.FENETRES)[o.s][1] + (RIDEAU if o.r != "" else 0)); return
		"papier":
			if v.is_empty(): non("Vise un mur."); return
			var q := devis(v); if q[1] == 0: return
			var l := copie(); for f: Array in q[0]: for w: Dictionary in l: if int(w.u) == int(f[0].u): w.f[f[1]] = outil.s
			changer(l, q[1]); return
		"sol":
			var p := au_sol(s); var r := Plan.ou(salon.plan.T, p); if r <= 0: non("Clique dans une pièce fermée."); return
			var prix := ceili(Plan.aire(salon.plan.T, r) * Plan.SOLS[outil.s][1]); if salon.plan.sol_de(r) == outil.s: return
			if prix > partie.P.argent: non("Pas assez d’argent : il faut %d ƒ." % prix); return
			noter(); partie.P.argent -= prix; partie.P.f.achat = 1; partie.son("argent", -13.); var D: Dictionary = salon.plan.D; D.sols = D.sols.filter(func(q: Array) -> bool: return Plan.ou(salon.plan.T, Vector2(q[0], q[1])) != r); D.sols.append([p.x, p.y, outil.s]); salon.plan.construire(); installer(); remplir(); return
	var o: Vector3 = salon.cam.project_ray_origin(s); var r: Vector3 = salon.cam.project_ray_normal(s); var mi := 1e9; var b := {}
	for m: Dictionary in partie.P.meubles:
		if accroches.has(int(m.u)) and poses[int(m.u)].cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY: continue
		var bo := boite(m); if Meubles.genre(m.id) in ["mur", "pose"]: bo = bo.grow(.03)
		var h: Variant = bo.intersects_ray(o, r); if h == null: continue
		var d := o.distance_to(h) + (4. if Meubles.genre(m.id) == "plat" else 0.) - (.25 if Meubles.genre(m.id) == "pose" else 0.); if d < mi: mi = d; b = m
	if not v.is_empty() and (v.d < mi or rayon in CONSTRUIRE):
		choisi = {}; for i in v.w.o.size(): var q: Dictionary = v.w.o[i]; if absf(q.p - v.t) < Plan.large(q) / 2 + .06 and v.y < (Plan.PORTES[q.s][3] if q.t == "p" else Plan.FENETRES[q.s][3] + Plan.FENETRES[q.s][4]) + .1 and v.y > (0. if q.t == "p" else Plan.FENETRES[q.s][3] - .1): choisi = {u = int(v.w.u), i = i}; rayon = "Portes" if q.t == "p" else "Fenêtres"
		if not choisi.is_empty(): grille.visible = false; remplir(); return
	if not choisi.is_empty(): choisi = {}; remplir()
	if not b.is_empty() and rayon not in CONSTRUIRE: prendre(b)
func surligner(l: Array, bon: bool) -> void: # boites [centre, taille, angle] posees par-dessus la scene
	var k := str(l) + str(bon); if k == marque: return
	marque = k; if surligne: surligne.queue_free(); surligne = null
	if l.is_empty(): return
	var o := Moule.new(1); var m: StandardMaterial3D = vert.duplicate(); m.albedo_color = Color(.3, 1., .5, .34) if bon else Color(1., .2, .12, .42)
	for q: Array in l: o.pave(m, q[0], q[1], .001, 1, Basis(Vector3.UP, q[2]))
	surligne = o.finir(salon, false); surligne.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; surligne.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func bloc(w: Dictionary, t0: float, t1: float, y0: float, y1: float, e: float, ecart := 0.) -> Array: var n := Plan.normale(w); var c := Plan.A(w) + Plan.dir(w) * (t0 + t1) / 2 + n * ecart; return [Vector3(c.x, (y0 + y1) / 2, c.y), Vector3(t1 - t0, y1 - y0, e), atan2(n.x, n.y)]
func survoler(s: Vector2) -> void: # ce que ferait un clic ici
	if get_viewport().gui_get_hovered_control() != null and trace_ == Vector2.INF: surligner([], true); return
	var o := ouverture(); if not o.is_empty(): var w: Dictionary = salon.plan.mur(choisi.u); var y: float = 0. if o.t == "p" else Plan.FENETRES[o.s][3]; surligner([bloc(w, o.p - Plan.large(o) / 2, o.p + Plan.large(o) / 2, y, y + (Plan.PORTES[o.s][3] if o.t == "p" else Plan.FENETRES[o.s][4]), .22)], true); return
	var v := viser(s) if outil.get("t", "") in ["ouverture", "abattre", "papier"] else {}
	match outil.get("t", ""):
		"mur", "piece":
			var p := au_sol(s); if p == Vector2.INF: return
			p = Plan.aimanter(partie.P.maison.murs, p); if trace_ == Vector2.INF: surligner([[Vector3(p.x, 1.35, p.y), Vector3(.18, 2.7, .18), 0.]], true); dire("Appuie et glisse pour tracer."); return
			bout = droit(trace_, p); var l := tracer(trace_, bout); if l.is_empty(): surligner([[Vector3(trace_.x, 1.35, trace_.y), Vector3(.18, 2.7, .18), 0.]], true); return
			var r: Dictionary = salon.plan.ajouter(l); var n: String = r.get("non", ""); var prix := ceili(r.get("m", 0.) * MUR); if n == "": n = gene(r.murs)
			if n == "" and prix > partie.P.argent: n = "Pas assez d’argent : %d ƒ." % prix
			var d := bout - trace_; surligner(l.map(func(q: Array) -> Array: var e: Vector2 = q[1] - q[0]; var c: Vector2 = (q[0] + q[1]) / 2; return [Vector3(c.x, 1.36, c.y), Vector3(absf(e.x) + .17, 2.72, absf(e.y) + .17), 0.]), n == ""); dire(n if n != "" else ("%.1f m sur %.1f m : %d ƒ" % [absf(d.x), absf(d.y), prix] if outil.t == "piece" else "%.1f m : %d ƒ" % [d.length(), prix]))
		"abattre":
			if v.is_empty(): surligner([], true); dire("Clique sur un mur pour l’abattre."); return
			var r: Dictionary = salon.plan.demolir(int(v.w.u)); surligner([bloc(v.w, 0., Plan.long(v.w), 0., Plan.H, .19)], false); dire(r.get("non", "Abattre ce mur : %.1f m." % Plan.long(v.w)))
		"ouverture":
			if v.is_empty(): surligner([], true); dire("Vise un mur."); return
			var q := futur_trou(v); var n: String = salon.plan.place(v.w, q); var y: float = 0. if q.t == "p" else Plan.FENETRES[q.s][3]; surligner([bloc(v.w, q.p - Plan.large(q) / 2, q.p + Plan.large(q) / 2, y, y + (Plan.PORTES[q.s][3] if q.t == "p" else Plan.FENETRES[q.s][4]), .2)], n == ""); dire(n if n != "" else "%s : %d ƒ" % [(Plan.PORTES if q.t == "p" else Plan.FENETRES)[q.s][0], (Plan.PORTES if q.t == "p" else Plan.FENETRES)[q.s][1] + (RIDEAU if q.r != "" else 0)])
		"papier":
			if v.is_empty(): surligner([], true); dire("Vise un mur."); return
			var q := devis(v); surligner(q[0].map(func(f: Array) -> Array: return bloc(f[0], .02, Plan.long(f[0]) - .02, .16, 2.55, .012, (Plan.E / 2 + .012) * (1. if f[1] == 0 else -1.))), q[1] <= partie.P.argent); dire("%s : %s" % [Plan.PAPIERS[outil.s][0], "%d ƒ" % q[1] if q[1] > 0 else "déjà posé"])
		"sol":
			var p := au_sol(s); var r := Plan.ou(salon.plan.T, p) if p != Vector2.INF else 0; if r <= 0: surligner([], true); dire("Vise le sol d’une pièce fermée."); return
			surligner(Plan.rects(salon.plan.T, r, "cel").map(func(q: Rect2) -> Array: return [Vector3(q.get_center().x, .03, q.get_center().y), Vector3(q.size.x, .01, q.size.y), 0.]), true); dire("%s : %.1f m², %d ƒ" % [Plan.SOLS[outil.s][0], Plan.aire(salon.plan.T, r), ceili(Plan.aire(salon.plan.T, r) * Plan.SOLS[outil.s][1])])
		_: surligner([], true)
func _process(_dt: float) -> void:
	if visible:
		if fantome: suivre(pointeur()); surligner([], true)
		else: survoler(pointeur())
	var c: Vector3 = salon.cam.global_position; var v: Vector3 = salon.vise
	for u: int in poses: # un meuble haut entre la camera et la scene s'efface
		var g: MeshInstance3D = poses[u]; if accroches.has(u) or g.get_aabb().size.y < 1.13 or g.position.y > .1: continue
		var b := g.global_transform * g.get_aabb(); var devant: bool = not visible and (b.grow(.15).has_point(c) or [.35, .8, v.y].any(func(y: float) -> bool: return b.grow(.12).intersects_segment(c, c.lerp(Vector3(v.x, y, v.z), .82)) != null)); g.transparency = move_toward(g.transparency, .82 if devant else 0., .08)
func _unhandled_input(e: InputEvent) -> void: # tracer un mur : appuyer, glisser, relacher
	if visible and Mobile.actif() and salon.doigts.size() < 2 and glisser_meuble(e): get_viewport().set_input_as_handled(); return
	if not visible or outil.get("t", "") not in ["mur", "piece"] or not e is InputEventMouseButton or e.button_index != MOUSE_BUTTON_LEFT: return
	get_viewport().set_input_as_handled()
	var p := au_sol(e.position)
	if e.pressed:
		if p != Vector2.INF: trace_ = Plan.aimanter(partie.P.maison.murs, p); bout = trace_
	elif trace_ != Vector2.INF:
		if p != Vector2.INF: bout = droit(trace_, Plan.aimanter(partie.P.maison.murs, p))
		var l := tracer(trace_, bout); trace_ = Vector2.INF; if l.is_empty(): return
		var r: Dictionary = salon.plan.ajouter(l); if r.has("non"): non(r.non)
		else: changer(r.murs, ceili(r.m * MUR))
func glisser_meuble(e: InputEvent) -> bool: # au doigt, le meuble suit le mouvement sans etre cache par le doigt
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		var fini: bool = glisse_ and not e.pressed; glisse_ = false; appui_ = e.position if e.pressed else Vector2.INF
		if e.pressed and fantome == null: visee = e.position
		return fini
	if not e is InputEventMouseMotion or not e.button_mask & MOUSE_BUTTON_MASK_LEFT: return false
	if fantome == null: visee = e.position; return false
	if appui_ == Vector2.INF: return false
	if not glisse_ and e.position.distance_to(appui_) > Mobile.seuil(): glisse_ = true
	if glisse_: visee += e.relative
	return true
func _input(e: InputEvent) -> void:
	if not visible or not e is InputEventKey or not e.pressed or e.echo: return
	var cmd: bool = e.is_command_or_control_pressed()
	if e.keycode == KEY_Z and cmd: (refaire if e.shift_pressed else defaire).call()
	elif cmd: return
	elif e.keycode == KEY_T: tourner()
	elif e.keycode in [KEY_DELETE, KEY_BACKSPACE]: vendre()
	elif e.keycode == KEY_ESCAPE:
		if trace_ != Vector2.INF: trace_ = Vector2.INF
		elif not main.is_empty(): lacher()
		elif not outil.is_empty() or not choisi.is_empty(): outil = {}; choisi = {}; remplir()
		else: fermer()
	else: return
	get_viewport().set_input_as_handled()
