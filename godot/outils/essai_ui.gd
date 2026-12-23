extends Node
# controle : -- --pui --sortie= : photos de chaque panneau de l'interface
func _ready() -> void:
	var p: Partie = get_parent(); var s := p.salon; var d := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--sortie="): d = a.trim_prefix("--sortie=")
	var prise := func(n: String, att := .5) -> void: await get_tree().create_timer(att, true, false, true).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [d, n])
	await prise.call("u1_recit", 1.2); while p.recit_ouvert: p.suite_recit()
	p.P.argent = 85; p.P.b.faim = 12.; p.P.vaisselle = 3; p.decors(); p.embaucher("port"); await prise.call("u2_jeu", 1.5)
	p.toast("Faim +43, Confort +11", true); p.toast("En panne : Douche."); p.toast("Une lettre assez longue pour passer sur deux lignes dans la colonne des avis."); p.vit(0); p.enfiler("frigo", "Grignoter des restes"); p.enfiler("wc", "Utiliser les toilettes"); p.enfiler("biblio", "Lire un roman de gare"); p.notice.visible = true; await prise.call("u3_avis"); p.notice.visible = false
	p.file.clear(); p.maj_file(); p.P.argent = 9; p.ouvrir_menu("gaziniere" if s.maison.objets.has("gaziniere") else "frigo", Vector2(640, 300)); await prise.call("u4_menu"); p.ouvrir_menu("telephone", Vector2(1200, 500)); await prise.call("u4_menu2"); p.menu.visible = false
	p.vit(1); s.causerie.S.vu.gus = 1; s.causerie.ouvrir(s.voisins.gus); await prise.call("u5_causerie", 2.2); s.causerie.fermer(); await prise.call("u5_apres", .4)
	p.ouvrir_systeme(); await prise.call("u6_menu"); p.systeme.emplacements(true); await prise.call("u6_sauver"); p.systeme.volumes(); await prise.call("u6_volumes"); p.systeme.fermer()
	p.P.argent = 100; p.amenager.ouvrir(); await prise.call("u7_salon", .8); for r: String in ["Murs", "Papiers peints", "Portes"]: p.amenager.aller_rayon(r); await prise.call("u7_" + r.replace(" ", "_"), .6)
	p.amenager.fermer(); print("ui finie, icones ", Style.images.size()); get_tree().quit()
