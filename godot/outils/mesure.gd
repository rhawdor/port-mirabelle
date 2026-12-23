extends Node
# mesure : -- --pmesure [--deux : recharge la scene, comme un trajet en ville] : temps de chargement, cout d'une image cote processeur, memoire. Marche sans affichage (--headless)
func _ready() -> void:
	var charge := Time.get_ticks_msec(); await get_tree().create_timer(1.).timeout; var s: Node3D = get_tree().current_scene; var p: Partie = s.partie
	while p.recit_ouvert: p.suite_recit()
	p.vit(1); print("charge en %.1f s" % (charge / 1000.)); var n := 0; var t := 0; var r := 0; var noeuds := {}
	for m: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false): if m.mesh: n += 1; for k in m.mesh.get_surface_count(): r += 1; t += (m.mesh as ArrayMesh).surface_get_array_index_len(k) / 3 if m.mesh is ArrayMesh else 0
	var gros := []; for m: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
		if m.mesh is ArrayMesh: 
			var q := 0; for k in m.mesh.get_surface_count(): q += (m.mesh as ArrayMesh).surface_get_array_index_len(k) / 3
			gros.append([q, m.get_parent().name, m.global_position.snapped(Vector3.ONE * .1), m.get_aabb().size.snapped(Vector3.ONE * .1), m.cast_shadow, m.visible])
	gros.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0]); for g: Array in gros.slice(0, 22): print("   ", g)
	for f: String in ["pointer", "tableau", "cible", "faits", "ordre", "humeur"]:
		var a := Time.get_ticks_usec(); for k in 50: p.call(f)
		print("   %s : %.3f ms" % [f, (Time.get_ticks_usec() - a) / 50000.])
	print("maillages %d, surfaces %d, triangles %d" % [n, r, t])
	for o: Node in [s] + s.find_children("*", "", true, false) + [p]: if o.is_processing(): var k: String = o.get_script().resource_path.get_file() if o.get_script() else o.get_class(); noeuds[k] = noeuds.get(k, 0) + 1
	for q: String in ["bain", "nuit", "", "bain", ""]: var a := Time.get_ticks_usec(); Habits.mettre(s.joueur, q); print("   tenue %-5s %d ms" % [q, (Time.get_ticks_usec() - a) / 1000])
	p.set_process(false); 
	for q: Array in [["_process", [.016]], ["tableau", []], ["vivre", [.016]], ["autonome", [.016]]]: # ce que coute l'image qui suit chaque appel : mise en page comprise
		var pire := 0.; var somme := 0.
		for k in 30: var a := Time.get_ticks_usec(); p.callv(q[0], q[1]); await get_tree().process_frame; var d := (Time.get_ticks_usec() - a) / 1000.; pire = maxf(pire, d); somme += d
		print("   image apres %-10s moyenne %.2f ms, pire %.2f ms" % [q[0], somme / 30., pire])
	p.set_process(true)
	print("noeuds actifs ", noeuds); await cout("tout", s)
	for v: Voisin in s.voisins.values(): v.set_process(false)
	s.joueur.set_process(false); await cout("sans animation des corps", s); p.set_process(false); await cout("sans partie", s); s.sons.set_process(false); await cout("sans sons", s); s.set_process(false); await cout("sans salon", s)
	if "--deux" in OS.get_cmdline_user_args() and not Engine.has_meta("deux"): Engine.set_meta("deux", 1); print("   %6d ms  RECHARGEMENT" % Time.get_ticks_msec()); get_tree().reload_current_scene()
	else: get_tree().quit()
func cout(nom: String, _s: Node3D) -> void:
	var total := 0.; for k in 120: await get_tree().process_frame; total += Performance.get_monitor(Performance.TIME_PROCESS)
	print("%-28s %.2f ms (pire image de la seconde), memoire %.0f Mo" % [nom, total / 120. * 1000., Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.])
