class_name Systeme extends CanvasLayer
# Menu du jeu : sauvegardes, reglages de la camera, nouvelle partie
var salon: Node3D; var partie: Partie; var corps := VBoxContainer.new(); var avant := 1; const NB := 4
func _ready() -> void:
	layer = 5; visible = false; var v := ColorRect.new(); v.theme = Style.theme(); v.color = Color(.05, .04, .02, .5); v.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(v); var c := CenterContainer.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); v.add_child(c)
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Style.papier(26)); c.add_child(p); corps.add_theme_constant_override("separation", 9); corps.custom_minimum_size.x = 540; Mobile.defiler(corps, p)
static func fichier(n: int) -> String: return Createur.chemin().replace("personnage", "emplacement_%d" % n).replace("essai", "essai_emplacement_%d" % n)
func ouvrir() -> void:
	if not visible: avant = partie.vitesse; partie.vit(0); visible = true
	accueil()
func fermer() -> void: visible = false; partie.vit(maxi(1, avant))
func vider(t: String) -> void:
	for c in corps.get_children(): corps.remove_child(c); c.queue_free()
	var l := Label.new(); l.text = t; l.theme_type_variation = "Titre"; l.add_theme_font_size_override("font_size", 28); corps.add_child(l)
func texte(t: String) -> void: var l := Label.new(); l.text = t; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.add_theme_font_size_override("font_size", 15); l.theme_type_variation = "Pale"; corps.add_child(l)
func bouton(t: String, f: Callable) -> Button:
	var b := partie.touche(t, f); b.alignment = HORIZONTAL_ALIGNMENT_CENTER; b.add_theme_font_size_override("font_size", 17); b.custom_minimum_size.y = 42; if t in ["Reprendre", "Oui"]: b.theme_type_variation = "Actif"
	corps.add_child(b); return b
func accueil() -> void:
	vider("Menu"); texte("Ta partie s’enregistre aussi toute seule, et quand tu quittes."); bouton("Reprendre", fermer); bouton("Sauvegarder", emplacements.bind(true)); bouton("Charger une partie", emplacements.bind(false)); bouton("Difficulté : " + partie.defi.n().nom.to_lower(), difficulte); bouton("Volume des sons", volumes); bouton("Réglages de la caméra", reglages); bouton("Qualité graphique", qualites)
	bouton("Modifier le personnage", func() -> void: partie.sauver(); partir("res://createur.tscn")); bouton("Nouvelle partie", nouvelle); bouton("Menu principal", func() -> void: partie.sauver(); partir("res://titre.tscn"))
	if not OS.has_feature("ios"): bouton("Enregistrer et quitter", func() -> void: partie.sauver(); get_tree().quit())
static func lire(n: int) -> Dictionary:
	var f := fichier(n); var o: Variant = JSON.parse_string(FileAccess.get_file_as_string(f)) if FileAccess.file_exists(f) else null
	return o if o is Dictionary and o.get("partie") is Dictionary and o.get("personnage") is Dictionary else {}
static func resume(o: Dictionary) -> String:
	if o.is_empty(): return "Vide"
	var p: Dictionary = o.partie.get("p", {}); var t := float(p.get("t", 0)); var m := int(p.get("m", 0)); return "%s %02d:%02d, %d ƒ, %s\n%s" % [Partie.JOURS[int(t / 1440) % 7], int(t / 60) % 24, int(t) % 60, int(p.get("argent", 0)), Partie.MISSIONS[m].titre if m < Partie.MISSIONS.size() else "histoire à jour", str(o.get("date", "")).replace("T", " ").left(16)]
func emplacements(ecrire: bool) -> void:
	vider("Sauvegarder" if ecrire else "Charger une partie"); texte("Choisis un emplacement. Une sauvegarde existante sera remplacée après confirmation." if ecrire else "La partie en cours sera d’abord copiée dans « Secours ».")
	for n in range(1, NB + 1):
		if n == NB and ecrire: continue
		var o := lire(n); var b := bouton(("Secours" if n == NB else "Emplacement %d" % n) + " · " + resume(o), (func() -> void: ecrire_dans(n) if lire(n).is_empty() else confirmer("Remplacer l’emplacement %d ?" % n, ecrire_dans.bind(n), emplacements.bind(true))) if ecrire else charger.bind(n)); b.disabled = not ecrire and o.is_empty()
	bouton("Retour", accueil)
func copier(n: int) -> bool:
	partie.sauver(); var f := FileAccess.open(fichier(n), FileAccess.WRITE); if f == null: return false
	f.store_string(JSON.stringify({partie = salon.causerie.S, personnage = JSON.parse_string(FileAccess.get_file_as_string(Createur.chemin())), date = Time.get_datetime_string_from_system()})); f.close(); return not lire(n).is_empty()
func ecrire_dans(n: int) -> void: var ok := copier(n); emplacements(true); texte("Partie sauvegardée dans l’emplacement %d." % n if ok else "La sauvegarde a échoué : vérifie l’espace disque.")
func charger(n: int) -> void:
	if lire(n).is_empty(): return
	partie.sauver(); if echanger(n): partir("res://salon.tscn")
static func en_cours() -> String: # le fichier de la partie en cours, comme Causerie.fichier()
	var m := "".join(Array(OS.get_cmdline_user_args()).filter(func(a: String) -> bool: return a.begins_with("--moitie=")).map(func(a: String) -> String: return a.trim_prefix("--moitie=")))
	return Createur.chemin().replace("personnage", "partie").replace("essai", "partie_essai" + ("" if m == "" else "_" + m))
static func archiver() -> bool: # la partie en cours part dans « Secours »
	if not FileAccess.file_exists(en_cours()) or not FileAccess.file_exists(Createur.chemin()): return true
	var p: Variant = JSON.parse_string(FileAccess.get_file_as_string(en_cours())); var q: Variant = JSON.parse_string(FileAccess.get_file_as_string(Createur.chemin())); if not p is Dictionary or not q is Dictionary: return true
	var f := FileAccess.open(fichier(NB), FileAccess.WRITE); if f == null: return false
	f.store_string(JSON.stringify({partie = p, personnage = q, date = Time.get_datetime_string_from_system()})); f.close(); return not lire(NB).is_empty()
static func echanger(n: int) -> bool: # l'emplacement devient la partie en cours, qui est gardee dans « Secours »
	var o := lire(n); if o.is_empty() or not archiver(): return false
	FileAccess.open(Createur.chemin(), FileAccess.WRITE).store_string(JSON.stringify(o.personnage, "  ")); FileAccess.open(en_cours(), FileAccess.WRITE).store_string(JSON.stringify(o.partie)); return true
func partir(scene: String) -> void: partie.actif = false; Engine.time_scale = 1.; get_tree().change_scene_to_file(scene)
func confirmer(t: String, oui: Callable, non: Callable) -> void: vider(t); bouton("Oui", oui); bouton("Non", non)
func nouvelle() -> void:
	confirmer("Commencer une nouvelle partie ?", func() -> void: partie.sauver(); Createur.neuve = true; partir("res://createur.tscn"), accueil); texte("La partie en cours sera gardée dans « Secours ».")
func difficulte() -> void:
	vider("Difficulté"); texte("Tu peux en changer à tout moment.")
	for k in Defi.NIVEAUX.size():
		var b := bouton(Defi.NIVEAUX[k].nom, func() -> void: partie.P.defi = k; partie.sauver(); difficulte()); if k == int(partie.P.defi): b.theme_type_variation = "Actif"
		texte(Defi.NIVEAUX[k].dit)
	bouton("Retour", accueil)
func glissieres(l: Array, mx: float) -> void:
	for q: Array in l:
		var h := HBoxContainer.new(); corps.add_child(h); var t := Label.new(); t.text = q[1]; t.custom_minimum_size.x = 220; h.add_child(t); var s := HSlider.new(); s.min_value = q[2]; s.max_value = mx; s.step = .05; s.value = salon.sens[q[0]]; s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.size_flags_vertical = Control.SIZE_SHRINK_CENTER; s.focus_mode = Control.FOCUS_NONE; if Mobile.actif(): s.custom_minimum_size.y = 40
		h.add_child(s); var e := Label.new(); e.custom_minimum_size.x = 56; e.text = "%d %%" % roundi(s.value * 100); h.add_child(e)
		s.value_changed.connect(func(v: float) -> void: salon.sens[q[0]] = v; e.text = "%d %%" % roundi(v * 100); garder(); Sons.volumes(salon.sens))
func volumes() -> void:
	vider("Volume des sons"); glissieres(Sons.REGLABLES.keys().map(func(k: String) -> Array: return [k, Sons.REGLABLES[k], 0.]), 1.5)
	bouton("Voix des personnages : " + ("vraies phrases" if salon.sens.get("parlees", 1.) > .5 else "charabia"), func() -> void: salon.sens.parlees = 0. if salon.sens.get("parlees", 1.) > .5 else 1.; garder(); salon.sons.taire(); volumes())
	bouton("Tout couper", func() -> void: regler(0.)); bouton("Valeurs de départ", func() -> void: regler(1.)); bouton("Retour", accueil)
func regler(v: float) -> void:
	for k: String in Sons.REGLABLES: salon.sens[k] = v * (.8 if k == "musique" else 1.)
	garder(); Sons.volumes(salon.sens); volumes()
func reglages() -> void:
	vider("Réglages de la caméra"); glissieres([["deplacer", "Vitesse de déplacement", .2], ["tourner", "Vitesse de rotation", .2], ["zoomer", "Vitesse du zoom", .2]], 2.5)
	if not Mobile.actif(): bouton("Deux doigts sur le trackpad : " + ("zoomer" if salon.sens.doigts > .5 else "déplacer la vue"), func() -> void: salon.sens.doigts = 0. if salon.sens.doigts > .5 else 1.; garder(); reglages())
	bouton("Valeurs de départ", func() -> void: salon.sens.merge({deplacer = 1., tourner = 1., zoomer = 1., doigts = 0.}, true); garder(); reglages()); bouton("Retour", accueil)
func qualites() -> void:
	vider("Qualité graphique"); texte("Si le jeu rame ou s’arrête tout seul, choisis « Légère ».")
	var q := int(salon.sens.qualite)
	for n in Qualite.NOMS.size():
		var b := bouton(Qualite.NOMS[n] + (" (%s sur cet appareil)" % Qualite.NOMS[Qualite.auto()].to_lower() if n == 0 else ""), func() -> void: salon.sens.qualite = float(n); garder(); regler_image(); qualites())
		if n == q: b.theme_type_variation = "Actif"
	bouton("Retour", accueil)
func regler_image() -> void: Qualite.appliquer(salon); salon.cuire()
func garder() -> void: if Createur.chemin() == "user://personnage.json": FileAccess.open(salon.REGLAGES, FileAccess.WRITE).store_string(JSON.stringify(salon.sens))
func _unhandled_input(e: InputEvent) -> void:
	if visible and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE: get_viewport().set_input_as_handled(); fermer()
