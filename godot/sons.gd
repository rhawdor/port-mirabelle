class_name Sons extends Node
# Tout ce qui s'entend : effets places dans la maison, voix en charabia, ambiance, radio et musique
const ACTES := { # objet : [son, en continu, volume, son de fin]
	douche = ["douche", true, -9, ""], lavabo = ["eau", true, -14, ""], evier = ["eau", true, -11, "couverts"], gaziniere = ["cuisson", true, -7, "couverts"], frigo = ["mange", false, -8, ""], biblio = ["page", false, -9, ""], bureau = ["machine", false, -9, "papier"], lit = ["ronfle", false, -13, ""], mirabellier = ["feuilles", false, -8, ""], quetschier = ["feuilles", false, -8, ""], wc = ["", false, 0, "chasse"], boite = ["papier", false, -6, ""], telephone = ["", false, 0, ""], radio = ["", false, 0, ""]}
const STATIONS := [["bossa", "Radio Noyau 98.7"], ["valse", "Radio Quai, accordéon"], ["nuit", "La Voix du phare"]]
const REGLABLES := {musique = "Musique", effets = "Bruitages", voix = "Voix", ambiance = "Ambiance"}
var salon: Node3D; var tenus := {}; var chemins := {}; var tour_voix := 0; var fond: AudioStreamPlayer; var pause_fond := 12.; var acte := {}; var relance := 0.
static func bus(n: String) -> StringName: # un reglage de volume par famille de sons
	if AudioServer.get_bus_index(n) < 0: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, n); AudioServer.set_bus_send(AudioServer.bus_count - 1, &"Master")
	return n
static func volumes(s: Dictionary) -> void: for k: String in REGLABLES: var i := AudioServer.get_bus_index(bus(k)); AudioServer.set_bus_volume_db(i, linear_to_db(maxf(s.get(k, 1.), .001))); AudioServer.set_bus_mute(i, s.get(k, 1.) < .02)
static func flux(n: String, continu := false) -> AudioStreamWAV:
	var f: AudioStreamWAV = load("res://sons/%s.wav" % n)
	if continu and f.loop_mode == AudioStreamWAV.LOOP_DISABLED: f = f.duplicate(); f.loop_mode = AudioStreamWAV.LOOP_FORWARD; f.loop_begin = 0; f.loop_end = int(f.get_length() * f.mix_rate) - 2
	return f
func _ready() -> void:
	for k: String in REGLABLES: bus(k)
	get_tree().node_added.connect(brancher)
	for b in get_parent().find_children("*", "BaseButton", true, false): brancher(b)
	if salon == null: return
	volumes(salon.sens); tenir("mer", "mer", Vector3.INF, -19 if salon.partie.sur_ile() else -27, "ambiance"); placer()
func brancher(n: Node) -> void: if n is BaseButton and not n.pressed.is_connected(clic): n.pressed.connect(clic)
func clic() -> void: if is_inside_tree(): jouer("clic", Vector3.INF, -16)
func ou(id: String) -> Vector3: return salon.maison.objets[id].boite.get_center() if salon.maison.objets.has(id) else Vector3.INF
func lecteur(f: AudioStream, p: Vector3, vol: float, b: String) -> Node:
	var l: Node; if p == Vector3.INF: l = AudioStreamPlayer.new()
	else: l = AudioStreamPlayer3D.new(); l.unit_size = 6.5; l.max_db = 0.; l.panning_strength = .7; l.attenuation_filter_cutoff_hz = 9000.
	l.stream = f; l.volume_db = vol; l.bus = bus(b); add_child(l); if p != Vector3.INF: l.global_position = p
	return l
func jouer(n: String, p := Vector3.INF, vol := 0., haut := 1., b := "effets") -> Node:
	if not is_inside_tree(): return null
	var l := lecteur(flux(n), p, vol, b); l.pitch_scale = haut; l.finished.connect(l.queue_free); l.play(); return l
func tenir(cle: String, n: String, p: Vector3, vol: float, b := "effets") -> void: # son continu
	if tenus.has(cle): return
	var l := lecteur(flux(n, true), p, -50., b); l.play(randf() * l.stream.get_length()); tenus[cle] = l; create_tween().tween_property(l, "volume_db", vol, .5)
func lacher(cle: String) -> void:
	if not tenus.has(cle): return
	var l: Node = tenus[cle]; tenus.erase(cle); var t := create_tween(); t.tween_property(l, "volume_db", -50., .6); t.tween_callback(l.queue_free)
# ---------- actions ----------
func debut(id: String, nom: String) -> void:
	fin(false); var a: Array = ACTES.get(salon.partie.role(id), ["", false, 0, ""]).duplicate(); var p := ou(id); if salon.maison.objets.has(id): p = Vector3(salon.joueur.position.x, 1., salon.joueur.position.z).lerp(p, .6)
	if nom == "Réparer" or nom == "Faire venir Gus" or nom.begins_with("Réparer"): a = ["outils", false, -8, ""]
	elif nom.begins_with("Creuser"): a = ["pelle", false, -5, "couverts"]
	elif nom == "Éponger": a = ["eau", true, -20, ""]
	elif nom == "Éteindre les flammes": a = ["eau", true, -4, ""]
	elif nom == "Manger ton plat" or nom.begins_with("Finir la soupe"): a = ["mange", false, -8, "couverts"]
	elif nom == "Chercher la fréquence fantôme": a = ["fantome", false, -3, ""]
	elif nom == "Jouer du piano": a = ["musique_fond", false, -5, ""]
	elif nom.begins_with("Débarrasser") or nom.begins_with("Tout débarrasser"): a = ["eau", true, -11, "couverts"]
	elif nom == "Reprendre la lecture" or nom.contains("le livre"): a = ["page", false, -9, ""]
	elif nom == "Regarder la télévision": a = ["musique_bossa", false, -17, ""]
	elif nom == "Peindre un tableau": a = ["page", false, -14, "papier"]
	elif nom == "Observer les poissons": a = ["eau", true, -24, ""]
	elif nom == "Faire des grillades": a = ["cuisson", true, -7, "couverts"]
	elif nom == "Faire une flambée" or nom.begins_with("Regarder le feu"): a = ["feu", true, -17, ""]
	elif nom.begins_with("Bricoler"): a = ["outils", false, -9, ""]
	elif nom in ["Se servir un verre", "Offrir une tournée"]: a = ["", false, 0, "couverts"]
	elif nom.begins_with("Arroser"): a = ["eau", true, -15, ""]
	elif nom == "Travailler": a = ["", false, 0, ""]
	elif nom == "Se parler avec assurance": a = ["", false, 0, ""]; salon.voix("moi", "Regarde-toi. Tu es formidable. Enfin, tu es là.")
	elif id == "telephone": jouer("telephone", p, -8)
	acte = {p = p, a = a}; relance = 0.; if a[0] != "" and a[1]: tenir("acte", a[0], p, a[2])
func fin(ok: bool) -> void:
	lacher("acte"); if ok and not acte.is_empty() and acte.a[3] != "": jouer(acte.a[3], acte.p, -9)
	acte = {}
func sol(q: Vector3) -> String: return salon.plan.sol_sous(Vector2(q.x, q.z))
func placer() -> void: # le ronron suit le frigo
	lacher("frigo"); if salon.maison.objets.has("frigo"): tenir("frigo", "frigo", ou("frigo"), -30, "ambiance")
func marcher(h: Node3D, vol: float) -> void: # un pas tous les 70 cm
	var c: Array = chemins.get_or_add(h, [h.position, 0.]); var d: float = c[0].distance_to(h.position); c[0] = h.position; if d > .6 or not h.visible: return
	c[1] += d; if c[1] > .68: c[1] = 0.; jouer("pas_%s%d" % [sol(h.position), randi() % 4], h.position, vol, randf_range(.94, 1.06))
func _process(dt: float) -> void:
	if salon == null or salon.joueur == null: return
	marcher(salon.joueur, -11.); for v: Voisin in salon.voisins.values(): marcher(v, -18.)
	var reel := dt / maxf(Engine.time_scale, .01); var P: Partie = salon.partie
	if not acte.is_empty() and acte.a[0] != "" and not acte.a[1] and P.vitesse > 0 and not P.bloque():
		relance -= reel; if relance <= 0.: var l := jouer(acte.a[0], acte.p, acte.a[2], randf_range(.96, 1.04)); relance = l.stream.get_length() + randf_range(.3, 1.6)
	if tenus.has("acte"): tenus.acte.stream_paused = P.vitesse == 0
	# le jour, la nuit
	var nuit: bool = P.heure() > 20.8 or P.heure() < 5.6
	if nuit: tenir("nuit", "grillons", Vector3.INF, -25, "ambiance"); lacher("jour")
	else: tenir("jour", "oiseaux", Vector3.INF, -21, "ambiance"); lacher("nuit")
	if P.feu.is_empty(): lacher("feu"); lacher("alarme")
	else: tenir("feu", "feu", ou(P.feu.get("ou", "gaziniere")), -2); tenir("alarme", "alarme", ou(P.feu.get("ou", "gaziniere")), -17)
	# radio, sinon une musique discrete de temps en temps
	var st := int(P.P.f.get("station", 0)); 
	for i in STATIONS.size():
		if st == i + 1: tenir("radio%d" % i, "musique_" + STATIONS[i][0], ou("radio"), -7, "musique")
		else: lacher("radio%d" % i)
		if tenus.has("radio%d" % i): var l: Node = tenus["radio%d" % i]; l.volume_db = lerpf(l.volume_db, -19. if salon.causerie.v or parle() else -7., minf(1., reel * 3.)) # la radio baisse quand on parle
	if st > 0:
		if fond: fond.queue_free(); fond = null
		pause_fond = 40.
	elif fond == null:
		pause_fond -= reel; if pause_fond <= 0.: fond = lecteur(flux("musique_nuit" if nuit else "musique_fond"), Vector3.INF, -23., "musique"); fond.play(); fond.finished.connect(func() -> void: fond.queue_free(); fond = null; pause_fond = randf_range(50, 120))
# ---------- voix : des syllabes inventees, au rythme de la phrase ----------
var lu: Node # la phrase enregistree en cours
static func prise(qui: String, t: String) -> String: return "res://voix/%s_%s.ogg" % [qui, t.md5_text().left(16)]
func enregistree(qui: String, t: String) -> bool: return salon != null and salon.sens.get("parlees", 1.) > .5 and ResourceLoader.exists(prise(qui, t))
func duree(qui: String, t: String) -> float: return (load(prise(qui, t)) as AudioStream).get_length() if enregistree(qui, t) else 0.
func parle() -> bool: return is_instance_valid(lu) and lu.playing
func figer(on: bool) -> void: if is_instance_valid(lu): lu.stream_paused = on
func taire() -> void:
	tour_voix += 1; if is_instance_valid(lu): lu.queue_free()
	lu = null
func parler(qui: String, t: String, p := Vector3.INF, vol := -7.) -> void:
	taire()
	if enregistree(qui, t): # vraie phrase, dite par la voix du personnage
		lu = lecteur(load(prise(qui, t)), p, vol + 5., "voix"); lu.finished.connect(lu.queue_free); lu.play(); return
	var tour := tour_voix; var n := clampi(t.length() / 7, 3, 15); var l := lecteur(flux("voix_" + qui), p, vol + (3. if qui in ["gus", "homme"] else 0.), "voix"); var demande := t.strip_edges().ends_with("?"); var fort := 1.05 if t.contains("!") else 1.; var mot := randi_range(2, 4)
	for i in n:
		if not is_inside_tree(): return
		if tour != tour_voix or not is_instance_valid(l): break
		var u := float(i) / maxi(1, n - 1); l.pitch_scale = fort * randf_range(.96, 1.05) * (1.05 - .11 * u + (.22 * maxf(0., u - .7) / .3 if demande else 0.)); l.play(randi() % 16 * .185)
		await get_tree().create_timer(.172 / l.pitch_scale, true, false, true).timeout; mot -= 1; if not is_inside_tree(): return
		if mot == 0 and is_instance_valid(l): l.stop(); mot = randi_range(2, 4); await get_tree().create_timer(randf_range(.05, .13), true, false, true).timeout
	if is_instance_valid(l): l.queue_free()
