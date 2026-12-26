class_name Chat extends Node3D
# Le chat de la maison : il mange, dort, reclame, et fait une betise si on l'oublie. P.chat : robe, nom, faim, jeu, lien, betise
const ROBES := [["Florin", "Roux, sûr de lui, déjà assis sur ta chaise", Color(.62, .27, .07), Color(.86, .74, .58)], ["Charbon", "Noir, discret, sauf à cinq heures du matin", Color(.035, .033, .038), Color(.05, .048, .055)], ["Quai", "Gris comme la digue, et aussi têtu qu’elle", Color(.27, .29, .32), Color(.62, .63, .64)], ["Quetsche", "Blanche, avec une opinion sur tout", Color(.84, .81, .75), Color(.92, .90, .86)]]
const PRIX := 60
var partie: Partie; var corps := Node3D.new(); var tete := Node3D.new(); var queue: Array[Node3D] = []; var pattes: Array[Node3D] = []; var yeux: Array[Node3D] = []
var chemin := PackedVector2Array(); var etat := "assis"; var attente := 4.; var temps := 0.; var haut := 0.; var note := 0.
var K: Dictionary:
	get: return partie.P.chat
static func adopter(p: Partie) -> void: # quatre chats attendent chez la veterinaire
	var l := []; for k in ROBES.size(): l.append(["%s : %s" % [ROBES[k][0], ROBES[k][1].left(1).to_lower() + ROBES[k][1].substr(1)], func() -> void: p.carte.fermer(); p.P.argent -= PRIX; accueillir(p, k)])
	p.carte.montrer("Quatre candidats", "La vétérinaire ouvre quatre paniers. Personne ne bouge. Enfin, si : l’un d’eux bâille.", l + [["Finalement, non", func() -> void: p.carte.fermer()]])
static func accueillir(p: Partie, k: int) -> void:
	p.P.chat.merge({robe = k, nom = ROBES[k][0], faim = 60., jeu = 60., lien = 15., betise = p.P.t}, true); p.toast("%s est chez toi. Ou l’inverse." % ROBES[k][0], true); installer(p); p.sauver()
static func installer(p: Partie) -> void: # au chargement, et a l'adoption
	if p.simule or p.en_ville() or p.P.chat.is_empty() or p.chat != null: return
	var c := Chat.new(); c.partie = p; p.chat = c; p.salon.add_child(c); var q: Vector2 = p.salon.refuge(Vector2(1.2, .4)); c.position = Vector3(q.x, 0, q.y)
func _ready() -> void: # assemble comme un meuble : quelques volumes doux, articules
	var S := partie.salon; var r: Array = ROBES[clampi(int(K.robe), 0, 3)]; var a: StandardMaterial3D = S.uni(r[2], .9); var b: StandardMaterial3D = S.uni(r[3], .9); var oeil: StandardMaterial3D = S.uni(Color(.42, .52, .10), .15); var noir: StandardMaterial3D = S.uni(Color(.02, .02, .02), .2); var rose: StandardMaterial3D = S.uni(Color(.62, .30, .28), .6)
	add_child(corps); corps.position.y = .165; var o := Moule.new(5); var c := Basis(Vector3.RIGHT, PI / 2)
	o.tour(a, Vector3(0, 0, -.17), [[0, 0], [.040, .008], [.062, .04], [.070, .10], [.064, .17], [.066, .24], [.058, .30], [.036, .335], [0, .345]], 20, 1, c); o.tour(b, Vector3(0, -.022, -.10), [[0, 0], [.046, .03], [.052, .12], [.048, .22], [0, .27]], 16, 1, c); poser(o, corps)
	corps.add_child(tete); tete.position = Vector3(0, .075, .175); o = Moule.new(6); o.tour(a, Vector3(0, -.045, .012), [[0, 0], [.036, .008], [.052, .035], [.050, .06], [.034, .085], [0, .094]], 20); o.tour(b, Vector3(0, -.016, .045), [[0, 0], [.018, .003], [.021, .014], [.012, .026], [0, .030]], 14, 1, c); o.tour(rose, Vector3(0, -.002, .071), [[0, 0], [.0055, .002], [0, .006]], 8, 1, c)
	for s: float in [-1., 1.]:
		o.tour(a, Vector3(s * .030, .030, .004), [[.019, 0], [.012, .024], [0, .046]], 4, 1, Basis(Vector3.BACK, -s * .22)); o.tour(rose, Vector3(s * .0295, .031, .0095), [[.012, 0], [.007, .018], [0, .034]], 4, 1, Basis(Vector3.BACK, -s * .22))
		var y := Node3D.new(); tete.add_child(y); y.position = Vector3(s * .0205, .012, .050); yeux.append(y); var oy := Moule.new(7); oy.tour(oeil, Vector3.ZERO, [[0, 0], [.0095, .001], [.0085, .005], [0, .009]], 14, 1, c); oy.pave(noir, Vector3(0, 0, .0085), Vector3(.0035, .0125, .003), .001); poser(oy, y)
	poser(o, tete)
	for q: Vector2 in [Vector2(-.038, .115), Vector2(.038, .115), Vector2(-.040, -.115), Vector2(.040, -.115)]:
		var n := Node3D.new(); corps.add_child(n); n.position = Vector3(q.x, -.02, q.y); pattes.append(n); o = Moule.new(8); o.tour(a, Vector3(0, -.13, 0), [[.013, 0], [.014, .05], [.022, .12], [.024, .15], [0, .165]], 12); o.pave(b, Vector3(0, -.136, .008), Vector3(.030, .020, .042), .009); poser(o, n)
	var par := corps
	for k in 6: var n := Node3D.new(); par.add_child(n); n.position = Vector3(0, .03, -.165) if k == 0 else Vector3(0, 0, -.046); queue.append(n); o = Moule.new(9); o.tour(b if k == 5 and int(K.robe) == 0 else a, Vector3.ZERO, [[0, -.004], [.0135, 0], [.0125, .048], [0, .054]], 10, 1, Basis(Vector3.RIGHT, -PI / 2)); poser(o, n); par = n
func poser(o: Moule, ou: Node3D) -> void: var g := o.finir(ou, false); g.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
func ici() -> Vector2: return Vector2(position.x, position.z)
func attendu() -> bool: return partie.act.get("o", "") == "chat" or partie.file.any(func(e: Dictionary) -> bool: return e.o == "chat")
func _process(dt: float) -> void:
	if partie.bloque() or K.is_empty(): return
	temps += dt; attente -= dt; noter(dt)
	if attendu(): chemin = PackedVector2Array(); if etat == "marche": etat = "assis"; attente = 5.
	if chemin.size() > 0: marcher(dt)
	elif attente <= 0.: decider()
	bouger(dt)
func noter(dt: float) -> void: # il se clique comme un objet, la ou il est
	note -= dt; if note > 0.: return
	note = .2; var S := partie.salon; var moi := ici(); var j := Vector2(S.joueur.position.x, S.joueur.position.z); var m := 1e9; var acc := moi
	if partie.act.get("o", "") == "chat" and S.maison.objets.has("chat"): return # on ne deplace pas le rendez-vous
	for k in 8: var p := moi + Vector2.from_angle(k * PI / 4) * .48; if S.relie(p) and p.distance_to(j) < m: m = p.distance_to(j); acc = p
	S.maison.objet("chat", K.nom, position + Vector3(0, .17, 0), Vector3(.36, .36, .42), acc, atan2(moi.x - acc.x, moi.y - acc.y), {isole = m > 1e8, accs = [acc], trace = 0, type = "chat"})
func marcher(dt: float) -> void:
	var q := ici(); while chemin.size() > 0 and q.distance_to(chemin[0]) < .08: chemin.remove_at(0)
	if chemin.is_empty(): etat = "assis"; attente = randf_range(6, 14); return
	var v := (chemin[0] - q).normalized(); q += v * minf(.75 * dt, q.distance_to(chemin[0])); position.x = q.x; position.z = q.y; rotation.y = lerp_angle(rotation.y, atan2(v.x, v.y), 1 - exp(-dt * 9)); etat = "marche"; haut = 0.
func aller(p: Vector2) -> void: chemin = partie.salon.trouver(ici(), p, self); etat = "marche"
func decider() -> void:
	attente = randf_range(8, 18); var S := partie.salon; var h := partie.heure()
	if float(K.faim) < 25. or float(K.jeu) < 15.: # il vient reclamer
		if S.joueur.visible and ici().distance_to(Vector2(S.joueur.position.x, S.joueur.position.z)) > 1.: aller(S.refuge(Vector2(S.joueur.position.x + .5, S.joueur.position.z + .3)))
		if not partie.occupe() or partie.act.a.pose != "absent": S.bruit("miaou", position, -9.)
		return
	if randf() < (.75 if h >= 22. or h < 7. or h >= 13. and h < 17. else .3): etat = "dort"; attente = randf_range(25, 60); return
	if S.coins_.is_empty() or randf() < .35: etat = "assis"; return
	aller((S.coins_.pick_random() as Array)[0])
func bouger(dt: float) -> void: # la pose vient par glissement
	var k := 1. - exp(-dt * 7.); var m := etat == "marche"; var d := etat == "dort"; var a := etat == "assis"; var pas := temps * 9.
	corps.position.y = lerpf(corps.position.y, .165 + (absf(sin(pas)) * .006 if m else 0.) if not d else .068, k); corps.rotation.x = lerp_angle(corps.rotation.x, -.62 if a else 0., k); corps.rotation.z = lerp_angle(corps.rotation.z, .22 if d else 0., k)
	corps.scale.y = 1. + (sin(temps * 1.8) * .025 if d or a else 0.); tete.rotation.x = lerp_angle(tete.rotation.x, .62 + sin(temps * .7) * .08 if a else (.35 if d else 0.), k); tete.rotation.y = lerp_angle(tete.rotation.y, .9 if d else (sin(temps * .45) * .5 if a else 0.), k)
	for i in 4:
		var av := i < 2; var c := sin(pas + (0. if i in [0, 3] else PI)) * .55 if m else ((.62 if av else -.95) if a else (1.25 if av else -1.25) * (1. if d else 0.)); pattes[i].rotation.x = lerp_angle(pattes[i].rotation.x, c, k if not m else 1.)
	for i in 6: queue[i].rotation.x = lerp_angle(queue[i].rotation.x, (.28 if i < 4 else -.1) if m else (.25 if a and i == 0 else 0.), k); queue[i].rotation.y = lerp_angle(queue[i].rotation.y, .48 if d or a else sin(temps * 2.2 - i * .6) * .16, k)
	for y in yeux: y.scale.y = lerpf(y.scale.y, .08 if d or fmod(temps, 5.) < .12 else 1., minf(1., k * 3.))
# ---------- s'en occuper ----------
static func actions(p: Partie) -> Array:
	var K_: Dictionary = p.P.chat; if K_.is_empty(): return []
	var soin := func(k: String, n: float, l: float) -> void: K_[k] = clampf(float(K_[k]) + n, 0., 100.); K_.lien = clampf(float(K_.lien) + l, 0., 100.)
	var ami: float = float(K_.lien) / 100.
	return [p.A("Caresser " + K_.nom, 10, {fun = 12 + 16 * ami, social = 6 + 14 * ami}, {pose = "cueillir", fin = func() -> void: soin.call("jeu", 12., 3.)}),
		p.A("Remplir la gamelle", 6, {}, {pose = "cueillir", cout = 4, si = "déjà pleine" if float(K_.faim) > 85. else "", fin = func() -> void: soin.call("faim", 100., 4.); p.toast("%s mange comme si c’était la dernière fois." % K_.nom)}),
		p.A("Agiter une ficelle", 20, {fun = 30 + 14 * ami, energie = -3}, {pose = "agir", fin = func() -> void: soin.call("jeu", 60., 5.); if randf() < .5: p.toast(["%s a gagné. La ficelle a perdu.", "%s fait semblant de ne pas s’intéresser. Puis bondit."].pick_random() % K_.nom)})]
static func vivre(p: Partie, gm: float) -> void:
	var K_: Dictionary = p.P.chat; if K_.is_empty(): return
	K_.faim = maxf(0., float(K_.faim) - .058 * gm); K_.jeu = maxf(0., float(K_.jeu) - .045 * gm); if p.simule or p.en_ville(): return
	if minf(float(K_.faim), float(K_.jeu)) > 12. or p.P.t < float(K_.betise): return
	K_.betise = p.P.t + 720.; K_.lien = maxf(0., float(K_.lien) - 7.); var faim: bool = float(K_.faim) <= 12.
	if faim: p.etapes.salir(2); K_.faim = 35.; p.toast("%s a fait tomber deux assiettes, en te regardant. La gamelle est vide." % K_.nom)
	else: p.P.b.decor = maxf(0., p.P.b.decor - 18.); K_.jeu = 30.; p.toast("%s s’ennuyait. Les rideaux ont essayé de résister." % K_.nom)
	if float(K_.lien) <= 0.: p.toast("%s est parti vivre chez Gus. Il paraît qu’ils se comprennent." % K_.nom); K_.clear(); if p.chat: p.chat.queue_free(); p.chat = null; p.salon.maison.objets.erase("chat")
