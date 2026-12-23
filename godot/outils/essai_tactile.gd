extends Node
# controle : -- --mobile --pdoigts [--sortie=] : joue avec de vrais evenements tactiles et verifie le resultat
var p: Partie; var s: Node3D; var rates := 0; var T: Transform2D
func dit(n: String, ok: bool, q: Variant = "") -> void: print("%s  %s  %s" % ["ok   " if ok else "RATE ", n, q]); rates += 0 if ok else 1
func attendre(t := .25) -> void: await get_tree().create_timer(t, true, false, true).timeout; await get_tree().process_frame
func doigt(i: int, q: Vector2, bas: bool) -> void: var x := InputEventScreenTouch.new(); x.index = i; x.position = T * q; x.pressed = bas; Input.parse_input_event(x); await get_tree().process_frame
func glisse(i: int, q: Vector2, r: Vector2) -> void: var x := InputEventScreenDrag.new(); x.index = i; x.position = T * q; x.relative = T.basis_xform(r); Input.parse_input_event(x); await get_tree().process_frame
func taper(q: Vector2) -> void: await doigt(0, q, true); await doigt(0, q, false); await attendre()
func tirer(a: Vector2, b: Vector2) -> void:
	await doigt(0, a, true); var d := (b - a) / 8.
	for k in 8: await glisse(0, a + d * (k + 1), d)
	await doigt(0, b, false); await attendre()
func deux(a: Vector2, b: Vector2, a2: Vector2, b2: Vector2) -> void:
	await doigt(0, a, true); await doigt(1, b, true)
	for k in 8: await glisse(0, a.lerp(a2, (k + 1) / 8.), (a2 - a) / 8.); await glisse(1, b.lerp(b2, (k + 1) / 8.), (b2 - b) / 8.)
	await doigt(1, b2, false); await doigt(0, a2, false); await attendre()
func bouton(t: String) -> bool:
	for b: Button in p.find_children("*", "Button", true, false): if b.text.begins_with(t) and b.is_visible_in_tree() and not b.disabled: await taper(b.get_global_rect().get_center()); return true
	return false
func retour() -> void: get_tree().root.propagate_notification(NOTIFICATION_WM_GO_BACK_REQUEST); await attendre()
func _ready() -> void:
	p = get_parent(); s = p.salon; if DisplayServer.get_name() == "headless": get_tree().root.size = Vector2i(2340, 1080)
	Mobile.demarrer(self) # d'ordinaire l'ecran titre s'en charge
	await attendre(1.); T = get_viewport().get_screen_transform(); var e := get_viewport().get_visible_rect().size; var m := e * Vector2(.5, .35)
	await bouton("Continuer"); dit("le recit avance au doigt", p.recit_ouvert == false or p.pages.size() < 3); while p.recit_ouvert: p.suite_recit()
	p.vit(0); await attendre(); print("ecran ", e, " console ", p.jauges.get_global_rect()); dit("la console tient dans l'ecran", Rect2(Vector2.ZERO, e).encloses(p.jauges.get_global_rect()))
	var f: Vector2 = s.foyer; await tirer(m, m + Vector2(120, 0)); dit("un doigt deplace la vue", s.foyer.distance_to(f) > .3 and s.chemin.is_empty() and not p.menu.visible, s.foyer.distance_to(f))
	await doigt(0, m, true); await glisse(0, m + Vector2(17, 0), Vector2(17, 0)); dit("un doigt qui tremble ne deplace pas la vue", not s.glisse); await doigt(0, m, false); await attendre(); s.chemin = PackedVector2Array(); p.menu.visible = false; p.tout_annuler()
	await doigt(0, m, true); s.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_OUT); dit("l'application masquee oublie les doigts", s.doigts.is_empty() and s.appui == Vector2.INF); await doigt(0, m, false); await attendre(); s.chemin = PackedVector2Array(); p.menu.visible = false; p.tout_annuler()
	await liste_()
	var d: float = s.distV; await deux(m - Vector2(60, 0), m + Vector2(60, 0), m - Vector2(120, 0), m + Vector2(120, 0)); dit("ecarter rapproche", s.distV < d * .7, s.distV / d); dit("sans rien declencher", s.chemin.is_empty() and not p.menu.visible)
	d = s.distV; await deux(m - Vector2(120, 0), m + Vector2(120, 0), m - Vector2(60, 0), m + Vector2(60, 0)); dit("pincer eloigne", s.distV > d * 1.4, s.distV / d)
	var a: float = s.azV; await deux(m - Vector2(100, 0), m + Vector2(100, 0), m - Vector2(70, 70), m + Vector2(70, 70)); dit("pivoter tourne", absf(s.azV - a) > .5, rad_to_deg(s.azV - a)); dit("aucun doigt oublie", s.doigts.is_empty())
	s.recentrer(); await attendre(1.5); var o := ""; var q := Vector2.ZERO
	for x in range(1, 20): for y in range(1, 12): # un objet et un coin de sol, visibles a l'ecran
		var c := e * Vector2(x / 20., y / 18.); if o == "" and s.objet_sous(c) != "" and s.voisin_sous(c) == null and not p.cadre.get_global_rect().has_point(c): o = s.objet_sous(c); q = c
	await taper(q); dit("toucher un objet ouvre son menu", p.menu.visible, o); await retour(); dit("retour ferme le menu de l'objet", not p.menu.visible and not p.systeme.visible)
	var haut := ""; p.P.job = {}
	for k: String in s.maison.objets: p.ouvrir_menu(k, e / 2.); if p.menu.get_combined_minimum_size().y > e.y - 16.: haut += "%s %d " % [k, p.menu.get_combined_minimum_size().y]
	p.menu.visible = false; dit("tous les menus tiennent dans l'ecran", haut == "", haut)
	await retour(); dit("retour ouvre le menu", p.systeme.visible); await photo("d_menu"); await retour(); dit("retour le referme", not p.systeme.visible)
	p.P.argent = 500; p.P.f.lettre = 1; await bouton("Aménager"); dit("la maison s'amenage", p.amenager.visible); p.vit(0); var n: int = p.P.meubles.size()
	var g: Button = null; for b: Button in p.amenager.ligne.get_children().filter(func(x: Node) -> bool: return x is Button and not x.disabled): if g == null: g = b
	await taper(g.get_global_rect().get_center()); dit("toucher une carte prend le meuble", not p.amenager.main.is_empty(), p.amenager.main.get("id")); dit("rien n'est encore pose", p.P.meubles.size() == n)
	f = s.foyer; var v: Vector2 = p.amenager.visee; await tirer(m, m + Vector2(60, 20)); dit("glisser deplace le meuble, pas la vue", p.amenager.visee.distance_to(v) > 30. and s.foyer == f and p.P.meubles.size() == n)
	for x in range(2, 19): for y in range(1, 9): if not p.amenager.ok: p.amenager.visee = e * Vector2(x / 20., y / 18.); p.amenager.suivre(p.amenager.visee)
	p.amenager.dire(); await attendre(); await photo("d_poser"); dit("un endroit convient", p.amenager.ok, p.amenager.pourquoi); await bouton("Poser"); dit("Poser pose le meuble", p.P.meubles.size() == n + 1 and p.amenager.main.is_empty())
	await bouton("Annuler"); dit("Annuler le reprend", p.P.meubles.size() == n)
	await bouton("Chambre"); dit("changer de rayon", p.amenager.rayon == "Chambre", p.amenager.rayon); p.amenager.aller_rayon("Papiers peints"); await attendre(); var z: ScrollContainer = p.amenager.defil; z.scroll_horizontal = 0; var c := z.get_global_rect().get_center(); await tirer(c + Vector2(200, 0), c - Vector2(200, 0)); dit("les cartes defilent au doigt", z.scroll_horizontal > 50 and p.amenager.main.is_empty(), z.scroll_horizontal)
	var am: Amenager = p.amenager; am.aller_rayon("Fenêtres"); am.outil = {t = "ouverture", k = "f", s = Plan.FENETRES.keys()[0]}; am.remplir(); await attendre(); var large: Rect2 = am.nuances.get_global_rect(); dit("les pastilles tiennent dans l'ecran", am.info.size.x > 130. and am.nuances.get_child_count() > 5 and Rect2(Vector2.ZERO, e).encloses(large) and large.end.x <= e.x, [large, am.info.size.x]); await photo("d_pastilles"); am.outil = {}; am.remplir()
	await retour(); dit("retour quitte l'amenagement", not p.amenager.visible)
	var fi: String = s.causerie.fichier(); if FileAccess.file_exists(fi): DirAccess.remove_absolute(ProjectSettings.globalize_path(fi))
	p.actif = true; get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_PAUSED); dit("quitter l'application sauvegarde", FileAccess.file_exists(fi))
	await studio()
	print("doigts : ", "tout va bien" if rates == 0 else "%d rates" % rates); get_tree().quit(1 if rates else 0)
func liste_() -> void: # une liste avec des curseurs, comme dans le createur et les reglages
	var c := CanvasLayer.new(); c.layer = 50; add_child(c); var l := Mobile.defileur(); l.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; l.position = Vector2(100, 100); l.size = Vector2(400, 300); c.add_child(l); var v := VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_child(v); var cs := []
	for k in 30: var h := HSlider.new(); h.custom_minimum_size.y = 40; h.value = 10; h.scrollable = false; v.add_child(h); cs.append(h)
	await attendre(); var a: Vector2 = cs[5].get_global_rect().get_center(); await tirer(a, a - Vector2(0, 160)); dit("defiler sur un curseur ne le change pas", l.scroll_vertical > 80 and cs.all(func(h: HSlider) -> bool: return h.value == 10. and h.editable), [l.scroll_vertical, cs[5].value])
	await attendre(.6); l.scroll_vertical = 0; await attendre(); a = cs[3].get_global_rect().get_center(); await tirer(a, a + Vector2(120, 60)); dit("tirer un curseur le regle sans defiler", cs[3].value > 60. and l.scroll_vertical == 0, [l.scroll_vertical, cs[3].value])
	await doigt(0, a, true); l.visible = false; l.visible = true; await attendre(); await doigt(1, a, true); for k in 8: await glisse(1, a - Vector2(0, 20 * (k + 1)), Vector2(0, -20))
	await doigt(1, a - Vector2(0, 160), false); await doigt(0, a, false); dit("la liste repart apres une interruption", l.scroll_vertical > 80, l.scroll_vertical); c.queue_free(); await attendre()
func studio() -> void: # le createur de personnage
	var c: Node = (load("res://createur.tscn") as PackedScene).instantiate(); add_child(c); await attendre(1.); var e := get_viewport().get_visible_rect().size; var a := e * Vector2(.3, .5); var b := Vector2(e.x - 200., e.y * .5)
	await tirer(a, b); dit("un doigt leve sur le panneau est oublie", c.doigts.is_empty(), c.doigts); var az: float = c.azV; await tirer(a, a + Vector2(150, 0)); dit("le personnage tourne encore", absf(c.azV - az) > .5, c.azV - az); c.onglets.current_tab = 2; await attendre(1.); await photo("d_studio")
func photo(n: String) -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--sortie="): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [a.trim_prefix("--sortie="), n])
