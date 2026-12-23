class_name Ile extends RefCounted
# L'ile de la Quetsche : maison du gardien, jardin de pierre, ponton et phare. Le jardin garde les emplacements de celui d'Odette (boite, arbre, portail)
const PHARE := Vector3(-12.5, -1., -13.); const MER := -1.3
const SONDE := [Vector3(-.48, 1.3, -1.18), Vector3(7.5, 3.2, 5.3)] # reflets de la grande piece
const MEUBLES := [["frigo", -3.66, -3.2, PI / 2], ["evier", -3.69, -2.05, PI / 2], ["gaziniere", -3.67, -.95, PI / 2], ["etagere", -4., -.95, PI / 2, 1.78], ["grande", -1.9, -1.3, 0.], ["chaise", -2.25, -.57, PI], ["chaise", -1.55, -2.03, 0.], ["suspension", -1.9, -1.3, 0.],
	["buffet", -3.74, .45, PI / 2], ["radio", -3.74, .7, PI / 2], ["biblio", 1.5, -3.39, 0.], ["bergere", 1.45, -1.6, .25], ["liseuse", 2.8, -2.98, 0.], ["poele", -2.2, .94, PI], ["telephone", 2.8, .98, -PI / 2],
	["lit", 5.3, -.16, 0.], ["chevet", 6.32, -.97, 0.], ["lampe_t", 6.32, -.97, 0.], ["commode", 5.4, 2.79, PI], ["suspension", 5.8, 1.4, 0.],
	["douche", 5.8, -3.17, 0.], ["wc", 4.7, -3.21, 0.], ["lavabo", 6.02, -1.75, -PI / 2], ["miroir", 6.24, -1.75, -PI / 2, 1.52], ["suspension", 4.7, -2.4, 0.],
	["bureau", 7.4, -3., 0.], ["suspension", 7.4, -2.2, 0.], ["hamac", -1.4, -5.35, 0.], ["applique", 2.44, -4.4, -PI / 2, 1.8]]
const COINS := [[Vector2(-2.8, .3), -PI / 2], [Vector2(-.3, .2), 0.], [Vector2(1.9, -.5), -PI / 2], [Vector2(2.3, -2.2), -1.8], [Vector2(1.4, -4.9), PI], [Vector2(7.4, 1.6), PI / 2], [Vector2(2.2, 3.6), .8], [Vector2(3.8, 4.2), -2.2], [Vector2(-.4, 4.6), -1.4], [Vector2(-2.9, 3.6), 2.6], [Vector2(5.8, 4.7), .3]] # ou se tenir debout
static func plan() -> Dictionary: # la maison du gardien : sejour, veranda sur le large, salle d'eau, chambre et cabinet de travail
	var m := []; var n := func(ax: float, az: float, bx: float, bz: float, f: Array, o := []) -> void: m.append({u = m.size() + 1, a = [ax, az], b = [bx, bz], f = f, o = o})
	var W := -4.08; var VW := -2.88; var VE := 2.52; var X := 3.12; var B := 6.32; var E := 8.52; var V := -5.88; var N := -3.68; var C := -1.28; var S := 1.32; var D := 3.12; var P := "granit"; var J := "soubassement_b"; var L := "lambris"
	n.call(W, N, VW, N, [J, P]); n.call(VW, N, VE, N, [J, L], [Plan.p_("double", 2.4, "port")]); n.call(VE, N, X, N, [J, P])
	n.call(VW, V, VE, V, [L, P], [Plan.f_("baie", 1.4, "", "port"), Plan.f_("baie", 4., "", "port")]); n.call(VW, V, VW, N, [P, L], [Plan.f_("haute", 1.1, "", "port")]); n.call(VE, V, VE, N, [L, P], [Plan.f_("etroite", .6, "", "port")])
	n.call(X, N, B, N, ["lambris_v", P], [Plan.f_("petite", .7, "", "port")]); n.call(B, N, E, N, ["nuit", P], [Plan.f_("carree", 1.1, "", "port")])
	n.call(W, N, W, S, [P, J], [Plan.f_("cuisine", 1.63, "", "port"), Plan.f_("classique", 4.1, "voile", "port")]); n.call(W, S, X, S, [P, J], [Plan.f_("classique", 3.5, "voile", "port"), Plan.p_("entree", 5.08, "port")])
	n.call(X, N, X, C, [J, "lambris_v"], [Plan.p_("panneaux", 1.6)]); n.call(X, C, X, S, [J, "bleu"], [Plan.p_("panneaux", 1.3)]); n.call(X, S, X, D, [P, "bleu"])
	n.call(X, C, B, C, ["bleu", "lambris_v"]); n.call(B, C, E, C, ["bleu", "nuit"], [Plan.p_("panneaux", 1.4)]); n.call(B, N, B, C, ["lambris_v", "nuit"]); n.call(E, N, E, C, ["nuit", P]); n.call(E, C, E, D, ["bleu", P], [Plan.f_("grande", 2.4, "bleu", "port")]); n.call(X, D, E, D, [P, "bleu"], [Plan.f_("classique", 2.3, "bleu", "port")])
	return {v = 1, uid = m.size(), murs = m, sols = [[-.3, -1.3, "dalles"], [0., -4.8, "parquet_f"], [4.6, -2.5, "damier_n"], [7.4, -2.4, "parquet_f"], [5.8, 1., "parquet_c"]]}
static func depart() -> Dictionary: # tout n'est pas en etat
	return {maison = plan(), meubles = Meubles.depart(MEUBLES, 9101), casse = {douche = 1, gaziniere = 1}, flaques = {douche = 1}, traces = [], mieux = {}}

# ---------- decor ----------
static func bord(a: float) -> float: # distance du rivage dans cette direction, depuis (2.5, 0)
	var r := 1. / sqrt(pow(cos(a) / 19.5, 2) + pow(sin(a) / 14., 2)); var e := wrapf(a - atan2(PHARE.z, PHARE.x - 2.5), -PI, PI)
	return r * (1. + .5 * exp(-pow(e / .4, 2))) + .5 * sin(a * 3. + 1.) + .35 * sin(a * 7.)
static func couronne(o: Moule, m: Material, profil: Array, ech: float) -> void: # anneau de terrain : profil [part du rayon, hauteur]
	var l := o.lot(m); var base: int = l.v.size(); var nb := 97
	for q: Array in profil: for k in nb:
		var a := TAU * k / (nb - 1.); var r: float = bord(a) * q[0]; var p := Vector3(2.5 + cos(a) * r, q[1], sin(a) * r)
		l.v.append(p); l.n.append((Vector3(cos(a), 0, sin(a)) * q[2] + Vector3.UP).normalized()); l.u.append(Vector2(p.x, p.z) / ech)
	o.grille(l, base, nb, profil.size())
static func terrain(s: Node3D) -> void: # l'ile, ses rochers, la bruyere et le ponton
	var M: Dictionary = s.M; var roc: Material = s.maison.teinte(Color(.33, .31, .29), .95); var o := Moule.new(301)
	couronne(o, M.herbe, [[0., -.012, 0.], [.45, -.012, 0.], [.86, -.012, 0.], [.94, -.28, .5]], 1.); couronne(o, roc, [[.93, -.26, .6], [1., -.9, 1.], [1.12, -2.4, 1.]], 1.)
	var al := RandomNumberGenerator.new(); al.seed = 21
	for k in 130: # rochers du rivage, sauf devant le ponton
		var a := al.randf() * TAU; if absf(wrapf(a - .5, -PI, PI)) < .17: continue
		var r := bord(a) * al.randf_range(.95, 1.09); var t := al.randf_range(.5, 1.7); o.pave(roc, Vector3(2.5 + cos(a) * r, al.randf_range(-1.1, -.5), sin(a) * r), Vector3(t * al.randf_range(.8, 1.5), t * .9, t), .16, 2., Basis.from_euler(Vector3(al.randf_range(-.3, .3), al.randf() * 3., al.randf_range(-.3, .3))))
	for k in 26: o.pave(M.pierre, Vector3(-9.4 + k * .95, -.02, 7.4 + al.randf_range(-.1, .1)), Vector3(.7, .06, .75), .03, 1., Basis(Vector3.UP, al.randf_range(-.25, .25))) # le chemin
	for k in 40: o.pave(M.noyer, Vector3(15.2 + k * .24, -.04, 7.4), Vector3(.21, .05, 1.5), .008) # le ponton
	for k in 6: for z: float in [6.62, 8.18]: o.tour(M.ecorce, Vector3(15.4 + k * 1.85, -3., z), [[.09, 0], [.09, 3.35], [0, 3.36]], 12)
	barque(o, M, Vector3(20.5, MER + .3, 9.15)); o.finir(s).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var b := Moule.new(302); var mauve: Material = M.feuillage.duplicate(); mauve.albedo_color = Color(.36, .17, .34)
	for k in 210: # touffes de bruyere, hors du jardin et du chemin
		var a := al.randf() * TAU; var r := bord(a) * sqrt(al.randf_range(.12, .8)); var p := Vector2(2.5 + cos(a) * r, sin(a) * r)
		if Rect2(-6.2, -7.4, 17.4, 16.2).has_point(p) or absf(p.y - 7.4) < 1. or p.distance_to(Vector2(PHARE.x, PHARE.z)) < 3.4: continue
		for j in 9: s.feuille(b, mauve if j % 3 else M.feuillage, Vector3(p.x + al.randf_range(-.3, .3), -.03, p.y + al.randf_range(-.3, .3)), Vector3(al.randf_range(-.7, .7), 1., al.randf_range(-.7, .7)), al.randf_range(.22, .45), .07, .25)
	b.finir(s).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
static func barque(o: Moule, M: Dictionary, p: Vector3) -> void: # la barque de Gus
	var c: StandardMaterial3D = M.menthe.duplicate(); c.cull_mode = BaseMaterial3D.CULL_DISABLED; var lar := func(u: float) -> float: return .72 * pow(maxf(0., 1. - pow(absf(2. * u - 1.), 2.4)), .6)
	o.nappe(c, func(u: float, v: float) -> Vector3: return p + Vector3((u - .5) * 3.8, .22 * pow(2. * u - 1., 2.) + .3 - sin(clampf(v, 0., 1.) * PI) * .55, cos(v * PI) * lar.call(clampf(u, 0., 1.))), 24, 14)
	for x: float in [-.9, .1, 1.]: o.pave(M.noyer, p + Vector3(x, .16, 0), Vector3(.26, .04, 2. * lar.call(x / 3.8 + .5) - .06), .008)
	o.pave(M.noir, p + Vector3(-1.75, .5, 0), Vector3(.26, .42, .3), .06)
static func jardin(m: Maison) -> void: # memes emplacements que chez Odette : boite, arbre, portail
	var s := m.s; var M := m.M; var al := RandomNumberGenerator.new(); al.seed = 31; var g: MeshInstance3D
	for q: Vector2 in [Vector2(1.05, 2.3), Vector2(1.15, 2.95), Vector2(1.45, 3.6), Vector2(1.9, 4.2), Vector2(2.6, 4.6), Vector2(3.4, 4.9), Vector2(4.1, 5.15), Vector2(4.8, 5.3), Vector2(5.5, 5.5), Vector2(6.2, 5.65), Vector2(6.9, 5.8), Vector2(7.6, 5.95)]:
		var r := al.randf_range(.25, .33); var d := Moule.new(64); d.tour(M.pierre, Vector3(0, -.02, 0), [[r, 0], [r, .022], [r - .015, .03], [0, .032]], 7, 1, Basis(Vector3.UP, al.randf() * 3)); g = d.finir(s); g.position = Vector3(q.x, 0, q.y); m.dalles.append(g)
	var seuil := Moule.new(65); seuil.pave(M.pierre, Vector3(0, -.06, 0), Vector3(1.4, .12, .5), .02); g = seuil.finir(s); g.position = Vector3(1., 0, 1.66); m.dalles.append(g)
	var o := Moule.new(303); var x := -5.3
	while x < 10.2: # muret de pierres seches
		var w := al.randf_range(.26, .46); if x + w < 7.1 or x > 8.7: for h in 3: o.pave(M.pierre, Vector3(x + w / 2 + (h % 2) * .1, .08 + h * .17, 6.75 + al.randf_range(-.03, .03)), Vector3(w - .02, .17, al.randf_range(.26, .36)), .035, 1., Basis(Vector3.UP, al.randf_range(-.08, .08)))
		x += w
	o.pave(M.noyer, Vector3(2.9, .5, 5.2), Vector3(.09, 1.02, .09), .01); o.pave(M.noyer, Vector3(2.9, 1.12, 5.2), Vector3(.34, .26, .42), .012); o.pave(M.menthe, Vector3(2.9, 1.27, 5.2), Vector3(.42, .04, .5), .01); g = o.finir(s); m.objet("boite", "Caisse à courrier", Vector3(2.9, .6, 5.2), Vector3(.4, 1.3, .5), Vector2(2.9, 5.75), PI)
	o = Moule.new(304); var base := Vector3(-1.5, 0, 4.7); var pente := Basis(Vector3.BACK, -.28); o.tour(M.ecorce, base, [[.2, -.1], [.14, .1], [.11, .7], [.09, 1.2], [.05, 1.5]], 18, .5, pente) # couche par le vent d'ouest
	var prune: Material = m.teinte(Color(.13, .08, .24), .4); var bouts := []
	for k in 9: var a := k * 2.4; var d := Vector3(cos(a) * .7 + .75, al.randf_range(.25, .8), sin(a)).normalized(); var l := al.randf_range(.6, 1.05); var de := base + pente * Vector3(0, 1.05 + k * .04, 0); o.tour(M.ecorce, de, [[.045, 0], [.016, l]], 8, .5, Basis(Quaternion(Vector3.UP, d))); bouts.append(de + d * l)
	for b: Vector3 in bouts:
		for k in 58: var d := Vector3(al.randfn() * 1.3, al.randfn() * .5, al.randfn()) * .25; s.feuille(o, M.feuillage, b + d, Vector3(al.randfn() + .6, al.randf_range(-.3, .5), al.randfn()), al.randf_range(.12, .19), .05, .3)
		for k in 6: o.tour(prune, b + Vector3(al.randfn() * .28, al.randf_range(-.34, .1), al.randfn() * .28), [[0, 0], [.014, .005], [.022, .026], [.016, .048], [0, .055]], 10)
	o.finir(s); m.objet("quetschier", "Quetschier", base + Vector3(.3, 1., 0), Vector3(1.5, 2., 1.2), Vector2(-.95, 4.95), -PI / 2 - .4)
	m.objet("phare_ile", "Phare de l’île", PHARE + Vector3(0, 3.5, 0), Vector3(5., 5., 5.), Vector2(-4.65, -5.7), -2.3)
