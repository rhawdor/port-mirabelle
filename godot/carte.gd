class_name Carte extends CanvasLayer
# Une carte au milieu de l'ecran : un titre, un texte, des choix. Le temps s'arrete tant qu'elle est la (Partie.bloque)
var voile := ColorRect.new(); var panneau := PanelContainer.new(); var titre := Label.new(); var texte := Label.new(); var choix := VBoxContainer.new()
func _init() -> void:
	layer = 4; visible = false; voile.theme = Style.theme(); voile.color = Color(.05, .04, .02, .5); voile.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(voile)
	var centre := CenterContainer.new(); centre.set_anchors_preset(Control.PRESET_FULL_RECT); voile.add_child(centre); panneau.add_theme_stylebox_override("panel", Style.papier(22)); centre.add_child(panneau)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); panneau.add_child(v); titre.theme_type_variation = "Titre"; titre.add_theme_font_size_override("font_size", 23); v.add_child(titre)
	texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; texte.custom_minimum_size.x = 600; texte.add_theme_font_size_override("font_size", 18); texte.add_theme_constant_override("line_spacing", 4); v.add_child(texte); choix.add_theme_constant_override("separation", 7); v.add_child(choix)
func montrer(t: String, quoi: String, l: Array) -> void: # l : [texte, effet, raison du refus ; vide si possible]
	titre.text = t; texte.text = quoi; for c: Node in choix.get_children(): choix.remove_child(c); c.queue_free()
	for q: Array in l:
		var non: String = q[2] if q.size() > 2 else ""; var b := Button.new(); b.text = q[0] + ("" if non == "" else " · " + non); b.disabled = non != ""; b.focus_mode = Control.FOCUS_NONE; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.custom_minimum_size.y = 40; b.add_theme_font_size_override("font_size", 16); if l.size() == 1: b.theme_type_variation = "Actif"
		b.pressed.connect(q[1]); choix.add_child(b)
	visible = true; panneau.reset_size()
func ajouter(c: Control) -> void: choix.add_child(c); choix.move_child(c, 0)
func fermer() -> void: visible = false
