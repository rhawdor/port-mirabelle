class_name Moule extends RefCounted
# Accumule des volumes par matiere puis en fait un seul maillage. Unites : metres.
var lots := {}
var alea := RandomNumberGenerator.new()
func _init(graine := 1) -> void: alea.seed = graine
func lot(mat: Material, souple := false) -> Dictionary:
	var cle := [mat, souple]
	if not lots.has(cle): lots[cle] = {v = PackedVector3Array(), n = PackedVector3Array(), u = PackedVector2Array(), i = PackedInt32Array(), souple = souple, mat = mat}
	return lots[cle]
func tri(l: Dictionary, a: int, b: int, c: int) -> void:
	if (l.v[b] - l.v[a]).cross(l.v[c] - l.v[a]).dot(l.n[a] + l.n[b] + l.n[c]) > 0.0: l.i.append_array([a, c, b])
	else: l.i.append_array([a, b, c])
func grille(l: Dictionary, base: int, nx: int, ny: int) -> void:
	for y in ny - 1:
		for x in nx - 1:
			var a := base + y * nx + x
			tri(l, a, a + 1, a + nx); tri(l, a + 1, a + nx + 1, a + nx)
# Bloc aux aretes adoucies. gonfle : rembourrage ; droit : motif jamais tourne
func pave(mat: Material, centre: Vector3, t: Vector3, r := 0.006, ech := 1.0, rot := Basis(), gonfle := 0.0, droit := false) -> void:
	var l := lot(mat, gonfle != 0.0); var a := t * 0.5; r = minf(r, minf(a.x, minf(a.y, a.z)) * 0.98); var inn := a - Vector3.ONE * r
	var dec := Vector2.ZERO if droit else Vector2(alea.randf(), alea.randf()) * 5.0; var pas := 3 if r > .02 else (2 if r > .008 else 1); var plat := r <= .0025 and gonfle == 0. # une arete d'un millimetre ne se voit pas : 12 triangles au lieu de 108
	if plat: r = 0.; inn = a
	for ax in 3:
		for s: float in [-1.0, 1.0]:
			var i := (ax + 1) % 3; var j := (ax + 2) % 3; var ci := coupes(a[i], r, 0 if plat else pas, gonfle != 0.0); var cj := coupes(a[j], r, 0 if plat else pas, gonfle != 0.0); var base := l.v.size() as int
			for vj: float in cj:
				for vi: float in ci:
					var p := Vector3.ZERO; p[ax] = s * a[ax]; p[i] = vi; p[j] = vj
					var c := p.clamp(-inn, inn); var n := (p - c).normalized(); if plat: n[ax] = s
					var q := c + n * r
					if gonfle != 0.0:
						var k := pow(maxf(0, 1.0 - pow(vi / a[i], 2)), 0.6) * pow(maxf(0, 1.0 - pow(vj / a[j], 2)), 0.6)
						q[ax] += s * gonfle * k * minf(1.0, minf(a[i], a[j]) / 0.2) * (1.0 + 0.12 * sin(vi * 17.0 + dec.x) * sin(vj * 14.0 + dec.y))
					var h := i; var v := j
					if droit: h = 0 if ax != 0 else 2; v = 1 if ax != 1 else 2
					elif t[j] > t[i]: h = j; v = i
					var monde := centre + (rot * q if not droit else q)
					l.v.append(centre + rot * q); l.n.append((rot * n).normalized())
					l.u.append((Vector2(monde[h], -monde[v]) if droit else Vector2(q[h], q[v])) / ech + dec)
			grille(l, base, ci.size(), cj.size())
func coupes(a: float, r: float, pas: int, dense: bool) -> PackedFloat32Array:
	var o := PackedFloat32Array(); if pas == 0: o.append(-a); o.append(a); return o
	for k in pas + 1: o.append(-a + r * k / pas)
	if dense: for k in range(1, 12): o.append(lerpf(-a + r, a - r, k / 12.0))
	for k in pas + 1: o.append(a - r + r * k / pas)
	return o
# Tournage : profil [rayon, hauteur]
func tour(mat: Material, centre: Vector3, profil: Array, seg := 32, ech := 1.0, rot := Basis(), plis := 0.0, np := 0) -> void:
	var l := lot(mat); var base := l.v.size() as int; var long := 0.0
	for k in profil.size():
		var p: Array = profil[k]; var a: Array = profil[maxi(0, k - 1)]; var b: Array = profil[mini(profil.size() - 1, k + 1)]; var tg := Vector2(b[0] - a[0], b[1] - a[1]).normalized()
		if k > 0: long += Vector2(p[0] - a[0], p[1] - a[1]).length()
		for s in seg + 1:
			var an := TAU * s / seg; var ra: float = p[0] * (1.0 + plis * cos(an * np)); l.v.append(centre + rot * Vector3(cos(an) * ra, p[1], sin(an) * ra)); l.n.append((rot * Vector3(cos(an) * tg.y, -tg.x, sin(an) * tg.y)).normalized()); l.u.append(Vector2(long, an * 0.12) / ech)
	grille(l, base, seg + 1, profil.size())
# Surface libre : f(u, v) -> point
func nappe(mat: Material, f: Callable, nu: int, nv: int, ech := Vector2.ONE) -> void:
	var l := lot(mat); var base := l.v.size() as int
	for j in nv + 1:
		for i in nu + 1:
			var u := float(i) / nu; var v := float(j) / nv; var p: Vector3 = f.call(u, v); var n: Vector3 = ((f.call(u + 0.004, v) as Vector3) - p).cross((f.call(u, v + 0.004) as Vector3) - p)
			l.v.append(p); l.n.append(n.normalized() if n.length() > 1e-9 else Vector3.UP); l.u.append(Vector2(u, v) * ech)
	grille(l, base, nu + 1, nv + 1)
func dalle(mat: Material, r: Rect2, y: float, ech: float) -> void: pave(mat, Vector3(r.get_center().x, y - .06, r.get_center().y), Vector3(r.size.x, .12, r.size.y), .001, ech, Basis(), 0, true)
func maille() -> ArrayMesh:
	var m := ArrayMesh.new()
	for l: Dictionary in lots.values():
		var t := []; t.resize(Mesh.ARRAY_MAX); t[Mesh.ARRAY_VERTEX] = l.v; t[Mesh.ARRAY_NORMAL] = l.n; t[Mesh.ARRAY_TEX_UV] = l.u; t[Mesh.ARRAY_INDEX] = l.i
		var st := SurfaceTool.new(); st.create_from_arrays(t)
		if l.souple: st.deindex(); st.set_smooth_group(0); st.generate_normals(); st.index()
		st.generate_tangents(); st.set_material(l.mat); st.commit(m)
	return m
func finir(parent: Node, fixe := true) -> MeshInstance3D:
	var o := MeshInstance3D.new(); o.mesh = maille(); o.gi_mode = GeometryInstance3D.GI_MODE_STATIC if fixe else GeometryInstance3D.GI_MODE_DYNAMIC; parent.add_child(o); return o
