extends Node
# mesure : -- --pmesure [--partie_=chargement|images] : temps de chargement, cout d'une image cote processeur, memoire. Marche sans affichage (--headless)
func _ready() -> void:
	var charge := Time.get_ticks_msec(); await get_tree().create_timer(1.).timeout; var s: Node3D = get_tree().current_scene; var p: Partie = s.partie
	while p.recit_ouvert: p.suite_recit()
	p.vit(1); print("charge en %.1f s" % (charge / 1000.)); var n := 0; var t := 0; var r := 0; var noeuds := {}
	for m: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false): if m.mesh: n += 1; for k in m.mesh.get_surface_count(): r += 1; t += (m.mesh as ArrayMesh).surface_get_array_index_len(k) / 3 if m.mesh is ArrayMesh else 0
	print("maillages %d, surfaces %d, triangles %d" % [n, r, t])
	for o: Node in [s] + s.find_children("*", "", true, false) + [p]: if o.is_processing(): var k: String = o.get_script().resource_path.get_file() if o.get_script() else o.get_class(); noeuds[k] = noeuds.get(k, 0) + 1
	print("noeuds actifs ", noeuds); await cout("tout", s)
	for v: Voisin in s.voisins.values(): v.set_process(false)
	s.joueur.set_process(false); await cout("sans animation des corps", s); p.set_process(false); await cout("sans partie", s); s.sons.set_process(false); await cout("sans sons", s); s.set_process(false); await cout("sans salon", s); get_tree().quit()
func cout(nom: String, _s: Node3D) -> void:
	var total := 0.; for k in 120: await get_tree().process_frame; total += Performance.get_monitor(Performance.TIME_PROCESS)
	print("%-28s %.2f ms par image, memoire %.0f Mo" % [nom, total / 120. * 1000., Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.])
