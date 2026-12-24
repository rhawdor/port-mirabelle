class_name Bal extends Node3D
# Le quai de la conserverie, la nuit du bal : bati pendant le recit seulement. Les voisins et le personnage y sont deplaces, puis rendus a leur place
const LIEU := Vector3(-9., -2.6, -122.); const RAYON := 1.55
var salon: Node3D; var gardes := []; var couples := []; var ensemble := false; var t := 0.
func dresser(s: Node3D) -> void:
	salon = s; position = LIEU; var M: Dictionary = s.M; var o := Moule.new(401); var al := RandomNumberGenerator.new(); al.seed = 74
	for x in 11: for z in 7: o.pave(M.pierre, Vector3(-10. + x * 2., -.10 + al.randf_range(-.008, .008), -6. + z * 2.), Vector3(1.97, .2, 1.97), .03, 1.) # dalles
	o.pave(s.maison.teinte(Color(.30, .28, .26), .95), Vector3(0, -1.6, 0), Vector3(22., 2.8, 14.), .1, 2.)
	for x in 6: for z in 6: o.pave(M.clair if (x + z) % 2 else M.noyer, Vector3(-3. + x * 1.2, .02, -3. + z * 1.2), Vector3(1.19, .04, 1.19), .004, 1., Basis(Vector3.UP, PI / 2 * ((x + z) % 2))) # la piste
	for x in 6: o.tour(M.fonte, Vector3(-9.5 + x * 3.8, 0, -6.6), [[.17, 0], [.14, .08], [.10, .3], [.19, .38], [.17, .5], [0, .54]], 20) # bittes d'amarrage
	# la table et ses pots, a droite ; l'orchestre de Basile, a gauche
	o.pave(M.drap, Vector3(6.2, .76, -2.4), Vector3(3., .05, .9), .015); o.pave(M.drap, Vector3(6.2, .52, -1.96), Vector3(3., .46, .02), .008); for x: float in [4.9, 7.5]: o.pave(M.noyer, Vector3(x, .38, -2.4), Vector3(.08, .74, .7), .01)
	for k in 12: o.tour(s.maison.teinte([Color(.86, .50, .06), Color(.30, .06, .20), Color(.62, .10, .06)][k % 3], .15), Vector3(4.95 + k * .22, .785, -2.35 + (k % 2) * .26), [[0, 0], [.05, 0], [.055, .012], [.055, .11], [.045, .13], [0, .13]], 16)
	o.pave(M.noyer, Vector3(-6.6, .55, -2.8), Vector3(1.5, 1.1, .55), .02); o.pave(M.email, Vector3(-6.6, .80, -2.46), Vector3(1.2, .03, .18), .004); o.tour(M.laiton, Vector3(-5.5, 0, -2.9), [[.16, 0], [.03, .05], [.03, 1.5], [0, 1.5]], 18)
	o.nappe(M.laiton, func(u: float, v: float) -> Vector3: var a := u * TAU; var r := .03 + .34 * v * v; return Vector3(-5.5 + cos(a) * r, 1.55 + sin(a) * r, -2.9 + v * .7), 32, 12); o.nappe(M.laiton, func(u: float, v: float) -> Vector3: var a := -u * TAU; var r := .026 + .34 * v * v; return Vector3(-5.5 + cos(a) * r, 1.55 + sin(a) * r, -2.9 + v * .7), 32, 12) # la sirene
	# mats et guirlandes de lampions
	var mats := [Vector3(-8.5, 0, -5.4), Vector3(0, 0, -5.8), Vector3(8.5, 0, -5.4), Vector3(8.8, 0, 3.4), Vector3(-8.8, 0, 3.4)]
	for m: Vector3 in mats: o.tour(M.noyer, m, [[.09, 0], [.06, 4.], [0, 4.05]], 14)
	var tons := [Color(1., .52, .14), Color(.95, .22, .20), Color(1., .80, .36), Color(.35, .75, .70)]; var n := 0
	for q: Array in [[0, 1], [1, 2], [2, 3], [4, 0], [4, 1], [1, 3]]:
		var a: Vector3 = mats[q[0]] + Vector3(0, 3.95, 0); var b: Vector3 = mats[q[1]] + Vector3(0, 3.95, 0); var nb := int(a.distance_to(b) / 1.15); var pos := func(k: float) -> Vector3: return a.lerp(b, k) - Vector3(0, sin(k * PI) * .75, 0)
		o.nappe(M.noir, func(u: float, v: float) -> Vector3: return pos.call(clampf(v, 0., 1.)) + Vector3(cos(u * TAU), sin(u * TAU), 0) * .008, 5, 20)
		for k in range(1, nb): n += 1; o.tour(s.maison.lueur(tons[n % 4], 2.2), pos.call(k / float(nb)) - Vector3(0, .30, 0), [[0, 0], [.06, .01], [.125, .08], [.14, .14], [.125, .20], [.06, .27], [0, .28]], 18)
	o.finir(self).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	for p: Vector3 in [Vector3(-4.5, 3.1, .5), Vector3(4.5, 3.1, .5), Vector3(0, 3.2, -3.5)]: var l := OmniLight3D.new(); l.position = p; l.light_color = Color(1., .70, .42); l.light_energy = 3.4; l.omni_range = 10.; l.omni_attenuation = 1.1; add_child(l)
	placer()
func placer() -> void:
	var v: Dictionary = salon.voisins; var c: String = salon.partie.P.f.get("cavalier", "lila"); couples = [[salon.joueur, v[c], Vector3(.0, .04, 1.5), 0.]]
	for h: Humain in [salon.joueur] + v.values(): gardes.append([h, h.position, h.rotation.y, h.visible, h.clip, h.t, h.humeur, h.siege, h.bas, h.parle])
	var debout := {odette = [Vector3(3.5, 0, -.9), -.9], basile = [Vector3(-3.6, 0, -.9), .9], gus = [Vector3(5.0, 0, -.2), -.7], regis = [Vector3(6.4, 0, -1.0), -.5], lila = [Vector3(-5.0, 0, -1.5), .6]}
	for id: String in v:
		if id == c: continue
		var h: Humain = v[id]; h.siege = 0.; h.bas = 0.; h.visible = true; h.position = LIEU + debout[id][0]; h.rotation.y = debout[id][1]; h.jouer("parler" if id == "lila" else "idle", 0.); h.parle = id == "lila"; h.humeur = {sourire = .8}
	for b: Array in salon.causerie.bulles: b[0].queue_free() # pas de replique restee en l'air au-dessus d'un voisin deplace
	salon.causerie.bulles.clear()
	for q: Array in couples: danser_(q)
	if salon.sons: salon.sons.tenir("bal", "musique_valse", Vector3.INF, -13., "musique")
func danser_(q: Array) -> void:
	for k in 2: var h: Humain = q[k]; h.visible = true; h.siege = 0.; h.bas = 0.; h.parle = false; h.humeur = {sourire = 1.}; h.jouer("marche", .3); h.vitesse = .62; h.geste = "valse" if k == 0 else "valse_2"
func _process(dt: float) -> void:
	t += dt
	if not ensemble and salon.partie.rt.text.begins_with("Puis Basile") and salon.voisins.has("basile"): ensemble = true; var q := [salon.voisins.odette, salon.voisins.basile, Vector3(0, .04, -1.7), PI]; couples.append(q); danser_(q)
	for q: Array in couples: # chaque couple tourne sur lui-meme et glisse le long de la piste
		var a: float = t * .32 + q[3]; var c := LIEU + (q[2] as Vector3) + Vector3(cos(a) * RAYON, 0, sin(a) * .7); var r := t * 1.05 + float(q[3])
		for k in 2: var h: Humain = q[k]; var d := Vector3(sin(r + k * PI), 0, cos(r + k * PI)); h.position = c - d * .27; h.rotation.y = r + k * PI
func ranger() -> void: # chacun reprend sa place
	set_process(false); couples.clear()
	for g: Array in gardes:
		var h: Humain = g[0]; if not is_instance_valid(h): continue
		h.geste = ""; h.position = g[1]; h.rotation.y = g[2]; h.visible = g[3]; h.jouer(g[4], 0.); h.t = g[5]; h.humeur = g[6]; h.siege = g[7]; h.bas = g[8]; h.parle = g[9]
	if salon.sons: salon.sons.lacher("bal")
	queue_free()
