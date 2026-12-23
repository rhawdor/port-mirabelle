class_name Mobile extends Node
# Telephones et tablettes : taille de l'interface, encoche, bouton retour. Rien ne change sur ordinateur
# controle : -- --mobile : pour l'essayer depuis un ordinateur (avec --rendering-method mobile pour l'image)
static var essai := "--mobile" in OS.get_cmdline_user_args()
const LARGEUR := 1240. # ce qu'il faut a la console du bas
static func actif() -> bool: return essai or OS.has_feature("mobile")
static func tactile() -> bool: return actif() or DisplayServer.is_touchscreen_available() # aussi un PC a ecran tactile
static func seuil() -> float: # un doigt pose n'est jamais immobile : il ne glisse qu'au-dela de 2 mm
	var w: Window = (Engine.get_main_loop() as SceneTree).root; var ppp := 440 if essai else DisplayServer.screen_get_dpi(w.current_screen)
	return clampf(ppp * .08 / maxf(.01, w.get_screen_transform().get_scale().x), 14., 30.)
static func leger() -> bool: return RenderingServer.get_current_rendering_method() != "forward_plus" # moteur sans VoxelGI, SSR, SSAO ni SSIL
static func demarrer(n: Node) -> void:
	if not actif() or n.get_tree().root.has_node("Mobile"): return
	var m := Mobile.new(); m.name = "Mobile"; m.process_mode = Node.PROCESS_MODE_ALWAYS; n.get_tree().quit_on_go_back = false
	regler(n.get_tree().root); n.get_tree().root.size_changed.connect(regler.bind(n.get_tree().root)); n.get_tree().root.add_child.call_deferred(m)
static func regler(w: Window) -> void: # textes et boutons plus grands, tant que la console tient en largeur
	var t := Vector2(w.size); if t.x < 1. or t.y < 1.: return
	var f := clampf(t.x / minf(t.x / 1440., t.y / 900.) / LARGEUR, 1., 1.5); if not is_equal_approx(f, w.content_scale_factor): w.content_scale_factor = f
static func bord() -> float: # largeur de l'encoche, de part et d'autre, en unites de l'interface
	if not OS.has_feature("mobile"): return 0.
	var w: Window = (Engine.get_main_loop() as SceneTree).root; var s := DisplayServer.get_display_safe_area(); var t := DisplayServer.screen_get_size()
	return maxf(0., maxf(s.position.x, t.x - s.end.x)) / maxf(.01, w.get_screen_transform().get_scale().x)
static func survole() -> bool: return not actif() or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) # sans souris, les noms ne s'affichent que sous le doigt
static func dit(t: String) -> String: # les consignes, sans souris
	if not actif(): return t
	for q: Array in [["lique sur ", "ouche "], ["lique dans ", "ouche "], ["lique vite sur ", "ouche vite "]]: t = t.replace("C" + q[0], "T" + q[1]).replace("c" + q[0], "t" + q[1])
	return t
static func defiler(corps: Control, ou: Control, marge := 90.) -> void: # le contenu defile s'il est plus haut que l'ecran
	if not actif(): ou.add_child(corps); return
	var s := defileur(); s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; s.size_flags_horizontal = corps.size_flags_horizontal; ou.add_child(s); s.add_child(corps); corps.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var f := func() -> void: s.custom_minimum_size = Vector2(corps.get_combined_minimum_size().x + 14., minf(corps.get_combined_minimum_size().y, s.get_viewport_rect().size.y - marge))
	corps.minimum_size_changed.connect(f); f.call(); corps.child_entered_tree.connect(func(c: Node) -> void: laisser_passer.call_deferred(c); s.scroll_vertical = 0)
static func laisser_passer(n: Node) -> void: # un doigt qui glisse sur un bouton fait defiler la liste
	if not tactile() or not is_instance_valid(n): return
	for b: Node in [n] + n.find_children("*", "BaseButton", true, false): if b is BaseButton: b.mouse_filter = Control.MOUSE_FILTER_PASS
class Defileur extends ScrollContainer: # le defilement au doigt de Godot depend de l'horloge du jeu : en pause, il divise par zero
	var numero := -1; var depart := Vector2.ZERO; var tire := false; var elan := 0.; var tic := 0
	var curseur: Slider; var valeur := 0.; var regle := false # curseur sous le doigt, sa valeur d'avant ; regle : le geste est pour lui
	func en_long() -> bool: return horizontal_scroll_mode != SCROLL_MODE_DISABLED
	func _gui_input(e: InputEvent) -> void: if e is InputEventScreenTouch or e is InputEventScreenDrag: accept_event()
	func avancer(d: float) -> void:
		if en_long(): scroll_horizontal += roundi(d)
		else: scroll_vertical += roundi(d)
	func lacher() -> void:
		if is_instance_valid(curseur): curseur.editable = true
		numero = -1; curseur = null; regle = false; if tire: tire = false; propagate_notification(NOTIFICATION_SCROLL_END)
	func _notification(q: int) -> void: # appel, autre application, panneau ferme : le doigt ne sera peut-etre jamais releve
		if q in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_EXIT_TREE] or q == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree(): lacher(); elan = 0.
	func _input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.device == InputEvent.DEVICE_ID_EMULATION and e.button_index == MOUSE_BUTTON_LEFT: # arrive avant le doigt, et avant que le curseur ne saute sous lui
			if is_instance_valid(curseur): curseur.editable = true
			curseur = null; if not e.pressed or not is_visible_in_tree() or not get_global_rect().has_point(e.position): return
			for s: Slider in find_children("*", "Slider", true, false): if s.editable and s.is_visible_in_tree() and s.get_global_rect().has_point(e.position): curseur = s; valeur = s.value
		elif e is InputEventScreenTouch:
			if e.pressed and (numero < 0 or numero == e.index) and is_visible_in_tree() and get_global_rect().has_point(e.position): numero = e.index; depart = e.position; tire = false; regle = false; elan = 0.
			elif not e.pressed and e.index == numero:
				lacher(); if Time.get_ticks_msec() - tic > 80: elan = 0.
		elif e is InputEventScreenDrag and e.index == numero:
			var v: Vector2 = e.position - depart
			if not tire and not regle and v.length() > Mobile.seuil():
				if (absf(v.x) > absf(v.y)) != en_long(): regle = curseur != null
				else:
					tire = true; propagate_notification(NOTIFICATION_SCROLL_BEGIN) # le bouton sous le doigt n'est plus presse
					if is_instance_valid(curseur): curseur.value = valeur; curseur.editable = false # on voulait defiler, pas regler
			if tire: var d: float = -(e.relative.x if en_long() else e.relative.y); avancer(d); elan = lerpf(elan, d, .5); tic = Time.get_ticks_msec()
	func _process(_dt: float) -> void: # sur sa lancee
		if numero < 0 and absf(elan) > .5: avancer(elan); elan *= .93
static func defileur() -> ScrollContainer: return Defileur.new() if tactile() else ScrollContainer.new()
func _notification(q: int) -> void: # le bouton retour fait ce que fait Echap
	if q != NOTIFICATION_WM_GO_BACK_REQUEST or not is_inside_tree(): return
	var s := get_tree().current_scene; if s and s.has_method("retour"): s.retour(); return
	for on: bool in [true, false]: var x := InputEventKey.new(); x.keycode = KEY_ESCAPE; x.physical_keycode = KEY_ESCAPE; x.pressed = on; Input.parse_input_event(x)
