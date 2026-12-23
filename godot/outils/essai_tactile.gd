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
	await attendre(1.); T = get_viewport().get_screen_transform(); var e := get_viewport().get_visible_rect().size; var m := e * Vector2(.5, .35)
	await bouton("Continuer"); dit("le recit avance au doigt", p.recit_ouvert == false or p.pages.size() < 3); while p.recit_ouvert: p.suite_recit()
	p.vit(0); await attendre(); print("ecran ", e, " console ", p.jauges.get_global_rect()); dit("la console tient dans l'ecran", Rect2(Vector2.ZERO, e).encloses(p.jauges.get_global_rect()))
	var f: Vector2 = s.foyer; await tirer(m, m + Vector2(120, 0)); dit("un doigt deplace la vue", s.foyer.distance_to(f) > .3 and s.chemin.is_empty() and not p.menu.visible, s.foyer.distance_to(f))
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
	f = s.foyer; var v: Vector2 = p.amenager.visee; await tirer(m, m + Vector2(60, 20)); dit("glisser deplace le meuble, pas la vue", p.amenager.visee.distance_to(v) > 40. and s.foyer == f and p.P.meubles.size() == n)
	for x in range(2, 19): for y in range(1, 9): if not p.amenager.ok: p.amenager.visee = e * Vector2(x / 20., y / 18.); p.amenager.suivre(p.amenager.visee)
	p.amenager.dire(); await attendre(); await photo("d_poser"); dit("un endroit convient", p.amenager.ok, p.amenager.pourquoi); await bouton("Poser"); dit("Poser pose le meuble", p.P.meubles.size() == n + 1 and p.amenager.main.is_empty())
	await bouton("Annuler"); dit("Annuler le reprend", p.P.meubles.size() == n)
	await bouton("Chambre"); dit("changer de rayon", p.amenager.rayon == "Chambre", p.amenager.rayon); p.amenager.aller_rayon("Papiers peints"); await attendre(); var z: ScrollContainer = p.amenager.defil; z.scroll_horizontal = 0; var c := z.get_global_rect().get_center(); await tirer(c + Vector2(200, 0), c - Vector2(200, 0)); dit("les cartes defilent au doigt", z.scroll_horizontal > 50 and p.amenager.main.is_empty(), z.scroll_horizontal)
	await retour(); dit("retour quitte l'amenagement", not p.amenager.visible)
	var fi: String = s.causerie.fichier(); if FileAccess.file_exists(fi): DirAccess.remove_absolute(ProjectSettings.globalize_path(fi))
	p.actif = true; get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_PAUSED); dit("quitter l'application sauvegarde", FileAccess.file_exists(fi))
	print("doigts : ", "tout va bien" if rates == 0 else "%d rates" % rates); get_tree().quit(1 if rates else 0)
func photo(n: String) -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--sortie="): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [a.trim_prefix("--sortie="), n])
