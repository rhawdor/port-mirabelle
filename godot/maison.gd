class_name Maison extends RefCounted
# Matieres, jardin, et liste des objets utilisables
const PORTAIL := Vector2(7.9, 6.0); const OBST := [Rect2(2.75, 5.05, .3, .3), Rect2(-1.75, 4.45, .5, .5)] # boite aux lettres, mirabellier
var s: Node3D; var M: Dictionary; var objets := {}; var dalles := []
func _init(salon: Node3D) -> void: s = salon; M = s.M
static func carreaux(a: Color, b: Color, joint: Color, n := 4, rug := .25) -> StandardMaterial3D: # carrelage peint : n x n carreaux par motif
	var t := 512; var i := Image.create(t, t, false, Image.FORMAT_RGB8); var h := Image.create(t, t, false, Image.FORMAT_RGB8); var r := Image.create(t, t, false, Image.FORMAT_RGB8); i.fill(joint); h.fill(Color.BLACK); r.fill(Color.WHITE); var c := t / n; var al := RandomNumberGenerator.new(); al.seed = 5
	for x in n:
		for y in n: var q := Rect2i(x * c + 2, y * c + 2, c - 4, c - 4); var k := al.randf_range(.94, 1.04); i.fill_rect(q, (a if (x + y) % 2 == 0 else b) * Color(k, k, k)); h.fill_rect(q, Color.WHITE); r.fill_rect(q, Color(rug, rug, rug))
	h.bump_map_to_normal_map(2.); for q in [i, h, r]: q.generate_mipmaps(q == h)
	var m := StandardMaterial3D.new(); m.albedo_texture = ImageTexture.create_from_image(i); m.normal_enabled = true; m.normal_texture = ImageTexture.create_from_image(h); m.normal_scale = .5; m.roughness_texture = ImageTexture.create_from_image(r); m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; return m
func matieres() -> void:
	M.feuillage = M.feuille.duplicate(); M.feuillage.albedo_color = Color(.13, .25, .07); M.feuillage.metallic_specular = .08; M.feuillage.roughness = .9
	M.damier = carreaux(Color(.80, .77, .68), Color(.30, .42, .36), Color(.40, .38, .34)); M.mosaique = carreaux(Color(.82, .85, .86), Color(.62, .74, .78), Color(.55, .57, .57), 8); M.faienceMur = carreaux(Color(.86, .87, .84), Color(.84, .86, .84), Color(.62, .62, .58), 6, .15)
	M.murCuisine = s.pbr("platre", Color(.98, .88, .62)); M.murBains = s.pbr("platre", Color(.66, .82, .86)); M.murChambre = s.pbr("papier", Color(1.2, 1.0, 1.02)); M.crepi = s.pbr("platre", Color(1.05, .98, .88)); M.email = s.uni(Color(.90, .89, .84), .12); M.menthe = s.uni(Color(.42, .62, .54), .3); M.inox = s.uni(Color(.70, .71, .72), .3, .9); M.fonte = s.uni(Color(.05, .05, .055), .55); M.gris = s.uni(Color(.32, .33, .35), .5); M.drap = s.tissu(Color(.92, .90, .85)); M.edredon = s.tissu(Color(.36, .20, .30)); M.pierre = s.pbr("platre", Color(.72, .69, .62)); M.miroir = s.uni(Color(.9, .92, .93), .02, 1.); M.ecorce = s.pbr("noyer", Color(.9, .8, .7)); M.prune = s.uni(Color(.95, .66, .10), .35); M.rouge = s.uni(Color(.62, .08, .06), .35)
func objet(id: String, nom: String, centre: Vector3, t: Vector3, acces: Vector2, face: float, plus := {}) -> void: objets[id] = {id = id, nom = nom, boite = AABB(centre - t / 2, t), acces = acces, face = face}.merged(plus)
var teintes := {}
func teinte(c: Color, r: float) -> Material: # couleur unie, gardee pour ne pas la recreer
	var k := [c, r]; if not teintes.has(k): teintes[k] = s.uni(c, r)
	return teintes[k]
func lueur(c: Color, e: float) -> StandardMaterial3D: var m: StandardMaterial3D = s.uni(c, .4); m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = e; return m
func eau() -> StandardMaterial3D: var m: StandardMaterial3D = s.uni(Color(.35, .68, .78, .32), .04); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.emission_enabled = true; m.emission = Color(.12, .35, .42); m.emission_energy_multiplier = .5; return m
func ecran() -> StandardMaterial3D: var m: StandardMaterial3D = s.uni(Color(.05, .07, .08), .08); m.emission_enabled = true; m.emission = Color(.30, .48, .56); m.emission_energy_multiplier = .35; return m
func bleu_tapis() -> StandardMaterial3D: var m: StandardMaterial3D = s.pbr("tapis", Color(.42, .85, 1.5)); return m
func jardin() -> void:
	var o := Moule.new(61); o.pave(M.herbe, Vector3(2.4, -.075, .05), Vector3(16.4, .13, 14.), .001, 1, Basis(), 0, true); var g := o.finir(s); g.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	o = Moule.new(62); var al := RandomNumberGenerator.new(); al.seed = 12; var pas := [Vector2(1.2, 3.25), Vector2(1.25, 3.85), Vector2(1.55, 4.4), Vector2(2.1, 4.8), Vector2(2.7, 4.65), Vector2(3.4, 4.9), Vector2(4.1, 5.15), Vector2(4.8, 5.3), Vector2(5.5, 5.5), Vector2(6.2, 5.65), Vector2(6.9, 5.8), Vector2(7.6, 5.95), Vector2(8.3, 6.0)]
	for q: Vector2 in pas: var r := al.randf_range(.24, .30); var d := Moule.new(64); d.tour(M.pierre, Vector3(0, -.02, 0), [[r, 0], [r, .022], [r - .015, .03], [0, .032]], 9, 1, Basis(Vector3.UP, al.randf() * 3)); g = d.finir(s); g.position = Vector3(q.x, 0, q.y); dalles.append(g)
	var seuil := Moule.new(65); seuil.pave(M.pierre, Vector3(0, -.06, 0), Vector3(1.4, .12, .5), .02); g = seuil.finir(s); g.position = Vector3(1.2, 0, 3.21); dalles.append(g)
	for k in 46: # cloture
		var x := -5.2 + k * .33; if x > 7.2: continue
		o.pave(M.blanc, Vector3(x, .36, 6.75), Vector3(.075, .74, .022), .008); if k % 6 == 0: o.pave(M.blanc, Vector3(x, .4, 6.72), Vector3(.09, .86, .09), .012)
	for y: float in [.2, .54]: o.pave(M.blanc, Vector3(.98, y, 6.735), Vector3(12.4, .05, .025), .006)
	o.pave(M.noyer, Vector3(2.9, .5, 5.2), Vector3(.07, 1.02, .07), .01); o.pave(M.rouge, Vector3(2.9, 1.1, 5.2), Vector3(.24, .22, .42), .07); o.pave(M.laiton, Vector3(3.03, 1.2, 5.12), Vector3(.012, .14, .03), .004); g = o.finir(s); objet("boite", "Boîte aux lettres", Vector3(2.9, .6, 5.2), Vector3(.4, 1.3, .5), Vector2(2.9, 5.75), PI)
	o = Moule.new(63); var base := Vector3(-1.5, 0, 4.7); o.tour(M.ecorce, base, [[.17, -.1], [.12, .1], [.09, .7], [.085, 1.15], [.05, 1.5]], 18, .5)
	var bouts := []; for k in 9: var a := k * 2.4; var d := Vector3(cos(a), al.randf_range(.5, 1.3), sin(a)).normalized(); var l := al.randf_range(.6, 1.0); o.tour(M.ecorce, base + Vector3(0, 1.1 + k * .03, 0), [[.04, 0], [.016, l]], 8, .5, Basis(Quaternion(Vector3.UP, d))); bouts.append(base + Vector3(0, 1.1 + k * .03, 0) + d * l)
	for b: Vector3 in bouts:
		for k in 62: var d := Vector3(al.randfn(), al.randfn() * .7, al.randfn()) * .26; s.feuille(o, M.feuillage, b + d, Vector3(al.randfn(), al.randf_range(-.4, .6), al.randfn()), al.randf_range(.12, .19), .05, .3)
		for k in 6: o.tour(M.prune, b + Vector3(al.randfn() * .28, al.randf_range(-.34, .1), al.randfn() * .28), [[0, 0], [.016, .005], [.024, .022], [.018, .04], [0, .045]], 10)
	o.finir(s); objet("mirabellier", "Mirabellier", base + Vector3(0, 1.1, 0), Vector3(1.2, 2.2, 1.2), Vector2(-.95, 4.95), -PI / 2 - .4)
func batir() -> void:
	var ile: bool = s.partie.sur_ile(); if ile: Ile.jardin(self)
	elif s.partie.en_ville(): s.partie.ville.batir()
	else: jardin()
	if not ile: s.partie.ville.rue()
	objet("chemin", "Chemin du ponton" if ile else (Ville.LIEUX[s.partie.ville.ici()].rue if s.partie.en_ville() else "Chemin du port"), Vector3(7.9, .55, 6.75), Vector3(1.5, 1.1, .5), PORTAIL, 0.); objet("portail", "Portail", Vector3(0, -50, 0), Vector3.ONE * .01, PORTAIL, 0.)
