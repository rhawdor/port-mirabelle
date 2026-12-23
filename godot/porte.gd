class_name Porte extends Node3D
# Battant qui s'ouvre quand quelqu'un approche, a l'oppose de lui, et se referme ensuite
var salon: Node3D; var mur := ""; var baie := .9; var sens := -1.; var angle := 0.; var vise := 0.; var reste := 0.; var milieu := Vector3.ZERO; var feuille: MeshInstance3D
static func dessiner(o: Moule, M: Dictionary, larg: float, h: float, style: String, m: Material, c0: float) -> void: # c0 : 1 le battant part vers la droite, -1 vers la gauche
	var e := .04; var x := func(k: float) -> float: return larg * k * c0
	if style in ["vitree", "double"]:
		for k: float in [.07, .93]: o.pave(m, Vector3(x.call(k), h / 2 + .008, 0), Vector3(larg * .14, h, e), .005)
		o.pave(m, Vector3(x.call(.5), h * .16, 0), Vector3(larg * .74, h * .32 - .016, e), .005); o.pave(m, Vector3(x.call(.5), h - .05, 0), Vector3(larg * .74, .12, e), .005); o.pave(M.verre, Vector3(x.call(.5), h * .64, 0), Vector3(larg * .74, h * .66, .008), .001)
		for y: float in [.49, .66, .82]: o.pave(m, Vector3(x.call(.5), h * y, 0), Vector3(larg * .74, .022, .03), .004)
		o.pave(m, Vector3(x.call(.5), h * .64, 0), Vector3(.022, h * .64, .03), .004)
	else:
		o.pave(m, Vector3(x.call(.5), h / 2 + .008, 0), Vector3(larg, h, e), .005)
		if style != "pleine": for q: Array in [[.28, .40], [.70, .44]]: for c: float in [-1., 1.]: for k: float in [.29, .71]: o.pave(m, Vector3(x.call(k), h * q[0], c * (e / 2 + .002)), Vector3(larg * .32, h * q[1] * .82, .012), .006)
		if style == "entree": for c: float in [-1., 1.]: o.tour(M.laiton, Vector3(x.call(.5), 1.42, c * (e / 2 + .012)), [[.045, -.006], [.055, 0], [.045, .006], [.037, 0], [.045, -.006]], 28, 1, Basis(Vector3.RIGHT, PI / 2))
	for c: float in [-1., 1.]: o.tour(M.laiton, Vector3((larg - .07) * c0, 1.0, c * e / 2), [[0, 0], [.028, 0], [.028, .006], [.010, .012], [.010, .035], [.025, .042], [.029, .058], [.020, .072], [0, .076]], 22, 1, Basis(Vector3.RIGHT, c * PI / 2))
func fabriquer(s: Node3D, g: Node3D, nom: String, la: float, ha: float, style: String, m: Material, cote: float) -> void:
	salon = s; mur = nom; baie = la; sens = cote; var larg := (la / 2 if style == "double" else la) - .03; position = Vector3(cote * (la / 2 - .015), 0, -.08); g.add_child(self); var o := Moule.new(91); dessiner(o, s.M, larg, ha - .02, style, m, -cote)
	feuille = o.finir(self, false); feuille.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; milieu = Vector3(-position.x, 0, 0)
func centre() -> Vector2: var g: Vector3 = (get_parent() as Node3D).global_transform * (position + milieu); return Vector2(g.x, g.z)
func _process(dt: float) -> void:
	var cache: bool = salon.murs.get(mur, {}).get("etat", false); feuille.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if cache else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var inv := (get_parent() as Node3D).global_transform.affine_inverse(); var proche := false; var cote := 0.
	for q: Vector2 in salon.gens(null):
		var l := inv * Vector3(q.x, 0, q.y) - Vector3(0, 0, -.08)
		if absf(l.z) < 1.0 and absf(l.x) < baie * .75: proche = true; if cote == 0. or absf(l.z) < absf(cote): cote = l.z
	if proche:
		reste = .7
		if vise == 0.: vise = 1.75 * (1. if cote > 0. else -1.) * -sens; if sens < 0.: salon.bruit("porte", global_position)
	else:
		reste -= dt
		if reste <= 0. and vise != 0.: vise = 0.; if sens < 0.: salon.bruit("porte_ferme", global_position)
	angle = lerpf(angle, vise, 1 - exp(-dt * 6.5)); rotation.y = angle
