class_name Humain extends Node3D
# Habitant reglable : corps et vetements MakeHuman (CC0), mouvements Rocketbox (MIT)
const EXPR := {cligne = {"eye-left-closure": 1., "eye-right-closure": 1.}, sourire = {"mouth-corner-puller": .8}, parle = {"mouth-open": .5}, surpris = {"eyebrows-left-up": .8, "eyebrows-right-up": .8}, fache = {"eyebrows-left-down": .8, "eyebrows-right-down": .8, "mouth-depression": .5}}
static var H := {}; static var B: PackedByteArray; static var MH := {}; static var MB: PackedFloat32Array; static var cache := {}; static var ombreur: Shader
var p := defaut(); var sq := Skeleton3D.new(); var corps := MeshInstance3D.new(); var rang := {}; var ref: Array[Quaternion] = []; var hanche0 := 1.0; var chev := .1
var clip := "idle"; var t := 0.0; var avant := ""; var tav := 0.0; var fondu := 1.0; var vitesse := 1.0; var humeur := {sourire = .5, surpris = .3}; var parle := false; var cligne := 2.0; var regard := Vector2.ZERO; var tregard := 0.0; var expr := {}
const CLIPS := {idle = "f_idle_neutral_01", marche = "f_walk_neutral_01", assoir = "f_sit_down_chair_01", assis = "f_sit_chair_idle_neutral_01", lever = "f_sit_stand_up_chair_01", parler = "f_gestic_talk_neutral_01"}
static func defaut() -> Dictionary: return {genre = 0.0, age = .08, muscle = .5, poids = .45, taille = .5, proportions = .75, poitrine = .5, origine = [0., 0., 1.], teint = 0.0, cheveux = "long01", c_cheveux = Color(.20, .10, .055), tenue = "female_casualsuit01", c_tenue = Color.WHITE, c_bas = Color.WHITE, chaussures = "shoes03", chapeau = "", yeux = Color("#6b3f16"), sourcils = "eyebrow001", traits = {"r-eye-scale-decr,l-eye-scale-decr|r-eye-scale-incr,l-eye-scale-incr": .35, "nose-scale-horiz-decr|nose-scale-horiz-incr": -.35, "chin-width-decr|chin-width-incr": -.4, "eyebrows-angle-down|eyebrows-angle-up": .4, "torso-vshape-decr|torso-vshape-incr": -.4}}
static func charger() -> void:
	if not H.is_empty(): return
	var d := "res://humains/"; H = JSON.parse_string(FileAccess.get_file_as_string(d + "formes.json")); B = FileAccess.get_file_as_bytes(d + "formes.bin"); MH = JSON.parse_string(FileAccess.get_file_as_string(d + "mouvements.json")); MB = FileAccess.get_file_as_bytes(d + "mouvements.bin").to_float32_array()
	var code := """shader_type spatial; render_mode cull_disabled;
uniform sampler2D d : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D n : hint_normal, filter_linear_mipmap_anisotropic; uniform sampler2D ao : filter_linear_mipmap; uniform vec3 teinte : source_color = vec3(1.); uniform float force = 0.; uniform vec3 teinte_bas : source_color = vec3(1.); uniform float force_bas = 0.; uniform float moyenne = .5; uniform float moyenne_bas = .5; uniform float rugosite = .85; uniform float seuil = .4; uniform int sorte = 0; uniform float speculaire = .35;
float lum(vec3 c){ return dot(c, vec3(.3,.59,.11)); }
void fragment(){ vec4 c = texture(d, UV); float l = lum(c.rgb); ALBEDO = mix(c.rgb, mix(teinte_bas, teinte, COLOR.r) * clamp(pow(l / mix(moyenne_bas, moyenne, COLOR.r), .8), .2, 1.7), mix(force_bas, force, COLOR.r)); NORMAL_MAP = texture(n, UV).xyz; NORMAL_MAP_DEPTH = .9; AO = texture(ao, UV).r; AO_LIGHT_AFFECT = .3; ROUGHNESS = rugosite; SPECULAR = speculaire;
 if (sorte == 1) { vec2 e = 1.5 / vec2(textureSize(d, 0)); float k = 1.1 / moyenne; NORMAL_MAP = vec3(.5 + clamp((lum(texture(d, UV - vec2(e.x, 0.)).rgb) - lum(texture(d, UV + vec2(e.x, 0.)).rgb)) * k, -.35, .35), .5 + clamp((lum(texture(d, UV - vec2(0., e.y)).rgb) - lum(texture(d, UV + vec2(0., e.y)).rgb)) * k, -.35, .35), 1.); }
 if (sorte == 2) { float iris = 1. - smoothstep(.10, .28, l); ALBEDO = mix(min(c.rgb * 1.55, vec3(.85)), teinte * min(pow(l / .012, .7) * .4, 1.), iris); }
 ALPHA_ICI }"""
	ombreur = Shader.new(); ombreur.code = code.replace("ALPHA_ICI", "ALPHA = c.a; ALPHA_SCISSOR_THRESHOLD = seuil; ALPHA_ANTIALIASING_EDGE = seuil * .8; ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(d, 0));")
static func ent(a: Array) -> PackedInt32Array: return B.slice(int(a[0]), int(a[0] + a[1])).to_int32_array()
static func reels(a: Array) -> PackedFloat32Array: return B.slice(int(a[0]), int(a[0] + a[1])).to_float32_array()
static func vec3(a: Array) -> PackedVector3Array: return B.slice(int(a[0]), int(a[0] + a[1])).to_vector3_array()
static func cuite(n: String) -> Image: # image deja reduite et compressee pour les telephones (outils/mobile/cuire.gd), ou rien
	var c := "res://cuit/%s.res" % n.get_basename(); return load(c) if ResourceLoader.exists(c) else null
static func existe(n: String) -> bool: return ResourceLoader.exists("res://cuit/%s.res" % n.get_basename()) or FileAccess.file_exists("res://humains/tex/" + n)
static func decoder(n: String) -> Array:
	var pret := cuite(n); if pret: return [pret, pret.get_meta("moy"), pret.get_meta("mini")]
	var i := Image.load_from_file(ProjectSettings.globalize_path("res://humains/tex/" + n)); var m := i.duplicate() as Image; m.convert(Image.FORMAT_RGBA8); m.resize(128, 128, Image.INTERPOLATE_BILINEAR); var s := 0.; var w := 0.
	for x in 128:
		for y in 128: var c := m.get_pixel(x, y).srgb_to_linear(); s += c.get_luminance() * c.a; w += c.a
	return [alleger(i, n.ends_with("_n.png")), clampf(s / maxf(w, 1), .02, 1), m]
static func alleger(i: Image, relief := false) -> Image: # format compresse des cartes graphiques : 4 fois moins de memoire
	i.generate_mipmaps(relief)
	if i.get_width() % 4 == 0 and i.get_height() % 4 == 0: i.compress(Image.COMPRESS_S3TC, Image.COMPRESS_SOURCE_NORMAL if relief else Image.COMPRESS_SOURCE_GENERIC)
	return i
static func garder(n: String, d: Array) -> void: var tx := ImageTexture.create_from_image(d[0]); tx.set_meta("moy", d[1]); tx.set_meta("mini", d[2]); cache[n] = tx
static func image(n: String) -> Texture2D:
	if not cache.has(n): garder(n, decoder(n))
	return cache[n]
func peau() -> String:
	var o: Array = p.origine; var k := 2 if o[2] >= maxf(o[0], o[1]) else (0 if o[0] >= o[1] else 1); return "%s_%s_%s" % ["young" if p.age < .33 else ("middleage" if p.age < .7 else "old"), ["african", "asian", "caucasian"][k], "male" if p.genre > .5 else "female"]
static func precharger(ps: Array) -> void: # decode en parallele les images de plusieurs personnages
	charger(); var l := {"iris_brown.png": 1, "dents_d.png": 1, "eyelashes01_d.png": 1}
	for q: Dictionary in ps:
		var h := Humain.new(); h.p = q; l["peau_%s.png" % h.peau()] = 1; h.free()
		for n: String in [q.tenue, q.chaussures, q.chapeau, q.cheveux, q.sourcils]: if n != "": for f: String in H.pieces[n].tex.values(): l[f] = 1
	var noms := l.keys().filter(func(n: String) -> bool: return not cache.has(n)); var lus := []; lus.resize(noms.size()); if noms.is_empty(): return
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(func(k: int) -> void: lus[k] = decoder(noms[k]), noms.size()))
	for k in noms.size(): garder(noms[k], lus[k])
static func geo(nom: String) -> Dictionary: # parties fixes d'une piece, depliees une seule fois
	if cache.has("g:" + nom): return cache["g:" + nom]
	var q: Dictionary = H.base if nom == "base" else H.pieces[nom]; var iv := ent(q.iv); var bo := ent(q.bo); var bw := reels(q.bw); var o := PackedInt32Array(); var w := PackedFloat32Array(); o.resize(iv.size() * 4); w.resize(iv.size() * 4)
	for i in iv.size(): for k in 4: o[i * 4 + k] = bo[iv[i] * 4 + k]; w[i * 4 + k] = bw[iv[i] * 4 + k]
	var g := {iv = iv, uv = B.slice(int(q.uv[0]), int(q.uv[0] + q.uv[1])).to_vector2_array(), tri = ent(q.tri), bo = o, bw = w}
	if nom != "base": g.ref = ent(q.ref); g.bar = vec3(q.bar); g.dec = vec3(q.dec)
	if nom != "base" and q.genre == "clothes": g.coul = hautbas(g)
	cache["g:" + nom] = g; return g
static func hautbas(g: Dictionary) -> PackedColorArray: # blanc pour le haut, noir pour le bas, par morceau de tissu
	var iv: PackedInt32Array = g.iv; var tr: PackedInt32Array = g.tri; var n: int = g.bar.size(); var pe := PackedInt32Array(); pe.resize(n); for i in n: pe[i] = i
	var rac := func(i: int) -> int:
		while pe[i] != i: pe[i] = pe[pe[i]]; i = pe[i]
		return i
	for i in range(0, tr.size(), 3):
		var a: int = rac.call(iv[tr[i]])
		for k in [1, 2]: var b: int = rac.call(iv[tr[i + k]]); pe[b] = a
	var V := vec3(H.base.v); var so := {}; var nb := {}; var ta := 0.; for i in H.os[0].tete: ta += V[int(i)].y / H.os[0].tete.size()
	for i in n: var a: int = rac.call(i); so[a] = so.get(a, 0.) + V[g.ref[i * 3]].y; nb[a] = nb.get(a, 0) + 1
	var o := PackedColorArray(); o.resize(iv.size()); for i in iv.size(): var a: int = rac.call(iv[i]); o[i] = Color.WHITE if so[a] / nb[a] > ta + .02 else Color.BLACK
	return o
func melange() -> Dictionary: # poids de chaque deformation
	var o := {}; var sx := {female = 1. - p.genre, male = p.genre}; var ag := {young = 1. - p.age, old = p.age}; var tri := func(v: float, n: String) -> Dictionary: return {"min" + n: maxf(0, 1 - 2 * v), "average" + n: 1 - absf(2 * v - 1), "max" + n: maxf(0, 2 * v - 1)}
	var or_: Array = p.origine if p.origine[0] + p.origine[1] + p.origine[2] > .05 else [0., 0., 1.]; var so: float = or_[0] + or_[1] + or_[2]; var mu: Dictionary = tri.call(p.muscle, "muscle"); var po: Dictionary = tri.call(p.poids, "weight"); var ta: Dictionary = tri.call(p.taille, "height"); var se: Dictionary = tri.call(p.poitrine, "cup")
	for s: String in sx: for a: String in ag:
		var f: float = sx[s] * ag[a]; if f <= 0: continue
		var k := 0; for r in ["african", "asian", "caucasian"]: o["%s-%s-%s" % [r, s, a]] = f * or_[k] / so; k += 1
		for m: String in mu: for w: String in po:
			var g: float = f * mu[m] * po[w]; if g <= 0: continue
			var b := "%s-%s-%s-%s" % [s, a, m, w]; o["universal-" + b] = g; for h: String in ta: o[b + "-" + h] = g * ta[h]
			o[b + "-idealproportions"] = g * maxf(0, p.proportions * 2 - 1); o[b + "-uncommonproportions"] = g * maxf(0, 1 - p.proportions * 2); if s == "female": for c: String in se: o["%s-%s-averagefirmness" % [b, c]] = g * se[c]
	for n: String in p.traits:
		var v: float = p.traits[n]; var paire: Array = n.split("|"); if absf(v) < .01: continue
		for c: String in String(paire[1] if v > 0 else paire[0]).split(","): o[c] = o.get(c, 0.) + absf(v)
	return o
func forme() -> PackedVector3Array:
	var P := vec3(H.base.v); var m := melange()
	for n: String in m:
		var f: float = m[n]; if f < .001 or not H.cibles.has(n): continue
		var c := cible(n); var ix: PackedInt32Array = c[0]; var ve: PackedVector3Array = c[1]
		for i in ix.size(): P[ix[i]] += ve[i] * f
	return P
static func cible(n: String) -> Array:
	if not cache.has("c:" + n): var c: Array = H.cibles[n]; cache["c:" + n] = [ent([c[0], c[2] * 4]), vec3([c[1], c[2] * 12])]
	return cache["c:" + n]
static func caler(P: PackedVector3Array, nom: String, delta := false) -> PackedVector3Array:
	var g := geo(nom); var r: PackedInt32Array = g.ref; var b: PackedVector3Array = g.bar; var d: PackedVector3Array = g.dec; var e := Vector3.ONE; var O := PackedVector3Array(); O.resize(b.size()); var ec: Dictionary = H.pieces[nom].ech
	if not delta:
		for a in 3:
			var q: Variant = ec.get("xyz"[a])
			if q != null: e[a] = absf(P[int(q[0])][a] - P[int(q[1])][a]) / q[2]
	for i in b.size(): var w := b[i]; var v := P[r[i * 3]] * w.x + P[r[i * 3 + 1]] * w.y + P[r[i * 3 + 2]] * w.z; O[i] = v if delta else v + d[i] * e
	return O
func surface(m: ArrayMesh, nom: String, V: PackedVector3Array, mat: Material, cachees: PackedByteArray, ex: Array, tang: bool) -> void:
	var g := geo(nom); var iv: PackedInt32Array = g.iv; var tr: PackedInt32Array = g.tri; var N := PackedVector3Array(); N.resize(V.size())
	for i in range(0, tr.size(), 3): var a := iv[tr[i]]; var b := iv[tr[i + 1]]; var c := iv[tr[i + 2]]; var n := (V[c] - V[a]).cross(V[b] - V[a]); N[a] += n; N[b] += n; N[c] += n
	var v := PackedVector3Array(); var no := PackedVector3Array(); v.resize(iv.size()); no.resize(iv.size()); for i in iv.size(): v[i] = V[iv[i]]; no[i] = N[iv[i]].normalized()
	if cachees.size() > 0:
		var t2 := PackedInt32Array()
		for i in range(0, tr.size(), 3): if not (cachees[iv[tr[i]]] and cachees[iv[tr[i + 1]]] and cachees[iv[tr[i + 2]]]): t2.append(tr[i]); t2.append(tr[i + 1]); t2.append(tr[i + 2])
		tr = t2
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = v; A[Mesh.ARRAY_NORMAL] = no; A[Mesh.ARRAY_TEX_UV] = g.uv; if g.has("coul"): A[Mesh.ARRAY_COLOR] = g.coul
	A[Mesh.ARRAY_BONES] = g.bo; A[Mesh.ARRAY_WEIGHTS] = g.bw; A[Mesh.ARRAY_INDEX] = tr
	if tang: var st := SurfaceTool.new(); st.create_from_arrays(A); st.generate_tangents(); A = st.commit_to_arrays()
	var F := []
	for x: PackedVector3Array in ex:
		var f := []; f.resize(Mesh.ARRAY_MAX); var dv := PackedVector3Array(); dv.resize(iv.size())
		if x.size() > 0:
			for i in iv.size(): dv[i] = x[iv[i]]
		var z := PackedVector3Array(); z.resize(iv.size()); f[Mesh.ARRAY_VERTEX] = dv; f[Mesh.ARRAY_NORMAL] = z
		if tang: var zt := PackedFloat32Array(); zt.resize(iv.size() * 4); f[Mesh.ARRAY_TANGENT] = zt
		F.append(f)
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, F); m.surface_set_material(m.get_surface_count() - 1, mat)
func matiere(nom: String) -> Material:
	var q: Dictionary = H.pieces[nom]; var m := ShaderMaterial.new(); m.shader = ombreur; var plat := image_unie(Color(.5, .5, 1)); var blanc := image_unie(Color.WHITE); var tx: Texture2D = image("iris_brown.png") if nom == "yeux" else image(q.tex.d)
	m.set_shader_parameter("d", tx); m.set_shader_parameter("n", image(q.tex.n) if q.tex.has("n") else plat); m.set_shader_parameter("ao", image(q.tex.a) if q.tex.has("a") else blanc); m.set_shader_parameter("moyenne", tx.get_meta("moy"))
	match q.genre:
		"hair": m.set_shader_parameter("teinte", p.c_cheveux); m.set_shader_parameter("force", 1.); m.set_shader_parameter("rugosite", .62); m.set_shader_parameter("speculaire", .3); m.set_shader_parameter("sorte", 1)
		"eyebrows": m.set_shader_parameter("seuil", .38); m.set_shader_parameter("teinte", (p.c_cheveux as Color).darkened(.2).lerp(Color(.36, .22, .15), .3)); m.set_shader_parameter("force", 1.)
		"eyelashes": m.set_shader_parameter("seuil", .35); m.set_shader_parameter("teinte", Color(.05, .035, .03)); m.set_shader_parameter("force", 1.)
		"eyes": m.set_shader_parameter("seuil", .5); m.set_shader_parameter("rugosite", .12); m.set_shader_parameter("speculaire", .5); m.set_shader_parameter("sorte", 2); m.set_shader_parameter("teinte", p.yeux)
		"teeth": m.set_shader_parameter("rugosite", .3)
		_:
			if nom == p.tenue:
				var mo := clartes(nom, tx); m.set_shader_parameter("moyenne", mo.x); m.set_shader_parameter("moyenne_bas", mo.y)
				m.set_shader_parameter("teinte", p.c_tenue); m.set_shader_parameter("force", 0. if p.c_tenue == Color.WHITE else .85); m.set_shader_parameter("teinte_bas", p.c_bas); m.set_shader_parameter("force_bas", 0. if p.c_bas == Color.WHITE else .85)
	return m
static func clartes(nom: String, tx: Texture2D) -> Vector2: # clarte moyenne du tissu, haut et bas separes
	if cache.has("m:" + nom): return cache["m:" + nom]
	var g := geo(nom); var mi: Image = tx.get_meta("mini"); var s := Vector2.ZERO; var n := Vector2.ZERO; var uv: PackedVector2Array = g.uv
	for i in range(0, uv.size(), 2):
		var c := mi.get_pixel(clampi(int(fposmod(uv[i].x, 1.) * 128), 0, 127), clampi(int(fposmod(uv[i].y, 1.) * 128), 0, 127)).srgb_to_linear().get_luminance()
		if g.coul[i].r > .5: s.x += c; n.x += 1
		else: s.y += c; n.y += 1
	cache["m:" + nom] = Vector2(clampf(s.x / maxf(n.x, 1), .02, 1), clampf(s.y / maxf(n.y, 1), .02, 1)); return cache["m:" + nom]
static func image_unie(c: Color) -> Texture2D:
	if not cache.has(c): var i := Image.create(4, 4, false, Image.FORMAT_RGBA8); i.fill(c); cache[c] = ImageTexture.create_from_image(i)
	return cache[c]
func _init() -> void: charger(); add_child(sq); sq.add_child(corps); corps.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC; corps.extra_cull_margin = 1.5
func construire() -> void:
	var t0_ := Time.get_ticks_msec()
	var cle_ := str(p); if faits_.has(cle_): var f: Array = faits_[cle_]; squelette(f[0], f[1]); habiller(f[2]); return
	var P := forme(); var pieces: Array = [p.tenue, p.chaussures, p.chapeau, p.cheveux].filter(func(x: String) -> bool: return x != "") + [p.sourcils, "eyelashes01", "yeux", "dents"]; var ca := PackedByteArray(); ca.resize(P.size()); var calees := {}; var sol := 9.
	for n: String in pieces:
		calees[n] = caler(P, n)
		if n in [p.tenue, p.chaussures, p.chapeau]:
			for e: Array in H.pieces[n].ef:
				for i in range(int(e[0]), mini(int(e[1]) + 1, ca.size())): ca[i] = 1
	for i in 13380: sol = minf(sol, P[i].y)
	if p.chaussures != "": for v: Vector3 in calees[p.chaussures]: sol = minf(sol, v.y)
	var J := []
	for o: Dictionary in H.os:
		var a := Vector3.ZERO; var z := Vector3.ZERO
		for i: float in o.tete: a += P[int(i)] / o.tete.size()
		for i: float in o.bout: z += P[int(i)] / o.bout.size()
		J.append([a, z])
	squelette(J, sol)
	if p.chaussures != "": # le haut des chaussures reste sous le pantalon
		var v: PackedVector3Array = calees[p.chaussures]
		for i in v.size():
			var c := "G" if v[i].x > 0 else "D"; var b: Vector3 = J[rang["pied" + c]][0]; var h: Vector3 = J[rang["tibia" + c]][0]; var k := smoothstep(.075, .11, v[i].y - sol) * .24
			if k > 0: var a := b.lerp(h, clampf((v[i].y - b.y) / (h.y - b.y), 0, 1)); v[i].x = lerpf(v[i].x, a.x, k); v[i].z = lerpf(v[i].z, a.z, k)
		calees[p.chaussures] = v
	var ex := []
	for k: String in EXPR:
		var d := PackedVector3Array(); d.resize(P.size())
		for n: String in EXPR[k]:
			var c := cible("expr-" + n); var ci: PackedInt32Array = c[0]; var cv: PackedVector3Array = c[1]
			for i in ci.size(): d[ci[i]] += cv[i] * EXPR[k][n]
		ex.append(d)
	for n: String in calees:
		var v: PackedVector3Array = calees[n]
		for i in v.size(): v[i].y -= sol
		calees[n] = v
	for i in P.size(): P[i].y -= sol
	var m := ArrayMesh.new(); for k: String in EXPR: m.add_blend_shape(k)
	m.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_RELATIVE; var pe := StandardMaterial3D.new(); pe.albedo_texture = image("peau_%s.png" % peau()); pe.albedo_color = Color(1, .97, .93).lerp(Color(.62, .46, .36), maxf(0, p.teint)).lerp(Color(1.25, 1.22, 1.2), maxf(0, -p.teint)); if Mobile.leger(): pe.albedo_color *= Color(1.42, 1.52, 1.62) # ce moteur n'eclaire pas sous la peau
	pe.roughness = .6; pe.metallic_specular = .32; pe.subsurf_scatter_enabled = true; pe.subsurf_scatter_strength = .18; pe.subsurf_scatter_skin_mode = true; pe.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var tif := PackedByteArray()
	if p.chapeau != "" and p.cheveux != "": # le chapeau ecrase les cheveux
		var bord := 9.; for v: Vector3 in calees[p.chapeau]: bord = minf(bord, v.y)
		tif.resize(calees[p.cheveux].size()); for i in tif.size(): tif[i] = 1 if calees[p.cheveux][i].y > bord + .035 else 0
	if p.origine[0] > maxf(p.origine[1], p.origine[2]): pe.albedo_color *= Color(.92, 1.06, 1.08)
	surface(m, "base", P, pe, ca, ex, false); var vide := []; for k in EXPR.size(): vide.append(PackedVector3Array())
	for n: String in pieces: var vis: bool = H.pieces[n].genre in ["eyebrows", "eyelashes", "teeth"]; surface(m, n, calees[n], matiere(n), tif if n == p.cheveux else PackedByteArray(), ex.map(func(d: PackedVector3Array) -> PackedVector3Array: return caler(d, n, true)) if vis else vide, true)
	if faits_.size() > 9: faits_.erase(faits_.keys()[0])
	faits_[cle_] = [J, sol, m]; habiller(m)
	if "--pmesure" in OS.get_cmdline_user_args(): print("   corps modele en %d ms : %s" % [Time.get_ticks_msec() - t0_, p.tenue])
static var faits_ := {} # corps deja modeles : les memes gens reviennent a chaque changement de lieu
func squelette(J: Array, sol: float) -> void:
	if sq.get_bone_count() == 0:
		for o: Dictionary in H.os:
			rang[o.nom] = sq.get_bone_count(); sq.add_bone(o.nom)
			if o.parent != "": sq.set_bone_parent(rang[o.nom], rang[o.parent])
	for i in J.size(): var pa := sq.get_bone_parent(i); sq.set_bone_rest(i, Transform3D(Basis(), J[i][0] - (J[pa][0] if pa >= 0 else Vector3(0, sol, 0))))
	sq.reset_bone_poses(); chev = J[rang.piedG][0].y - sol; hanche0 = J[0][0].y - sol; reperes(J)
func habiller(m: ArrayMesh) -> void:
	corps.mesh = m; corps.skin = sq.create_skin_from_rest_transforms(); corps.skeleton = corps.get_path_to(sq) if is_inside_tree() else NodePath("..")
# ---------- mouvements ----------
static func echant(c: String, t: float) -> Array: # [quaternions, bassin, pied gauche, pied droit]
	var d: Array = MH.clips[CLIPS[c]]; var n := int(d[1]); var x := clampf(t / d[2], 0, 1) * (n - 1); var i := mini(int(x), n - 2); var f := x - i; var l: int = MH.os.size() * 4 + 9; var a := int(d[0]) / 4 + i * l; var q: Array[Quaternion] = []
	for k in MH.os.size(): var u: int = a + k * 4; var w: int = u + l; q.append(Quaternion(MB[u], MB[u + 1], MB[u + 2], MB[u + 3]).slerp(Quaternion(MB[w], MB[w + 1], MB[w + 2], MB[w + 3]), f))
	var o := [q]; var dz := -.45 if c in ["assis", "lever"] else (-1.46 * x / (n - 1) if c == "marche" else 0.)
	for k in 3: var h: int = a + l - 9 + k * 3; o.append(Vector3(MB[h], MB[h + 1], MB[h + 2]).lerp(Vector3(MB[h + l], MB[h + l + 1], MB[h + l + 2]), f) + Vector3(0, 0, dz))
	return o
static func meler(a: Array, b: Array, f: float) -> Array:
	var q: Array[Quaternion] = []; for i in a[0].size(): q.append((a[0][i] as Quaternion).slerp(b[0][i], f))
	return [q, a[1].lerp(b[1], f), a[2].lerp(b[2], f), a[3].lerp(b[3], f)]
func lieu(b: int, G: Dictionary, h: Vector3) -> Vector3: # position d'un os a partir des orientations
	var pa := sq.get_bone_parent(b); return h if pa < 0 else lieu(pa, G, h) + (G[pa] as Quaternion) * sq.get_bone_rest(b).origin
func membre(G: Dictionary, h: Vector3, cu: int, ti: int, pi: int, T: Vector3, plus: Vector3, coude := Vector3.ZERO) -> void: # plie deux os pour que le troisieme atteigne T
	var P := lieu(cu, G, h); var ot := sq.get_bone_rest(ti).origin; var op := sq.get_bone_rest(pi).origin; var a := ot.length(); var b := op.length(); var d := T - P; var l := clampf(d.length(), .1, (a + b) * .998); var u := d.normalized(); T = P + u * l
	var po: Vector3 = G[cu] * (ot + plus) if coude == Vector3.ZERO else coude; po = (po - u * po.dot(u)).normalized(); var ca := (a * a + l * l - b * b) / (2 * a * l); var K := u * a * ca + po * a * sqrt(maxf(0, 1 - ca * ca))
	G[cu] = vers(G[cu] * ot, K) * G[cu]; G[ti] = vers(G[ti] * op, T - P - K) * G[ti]
static func vers(a: Vector3, b: Vector3) -> Quaternion: a = a.normalized(); b = b.normalized(); return Quaternion() if a.dot(b) > .99999 else Quaternion(a, b)
static func base(x: Vector3, y: Vector3) -> Quaternion: x = x.normalized(); y = (y - x * x.dot(y)).normalized(); return Basis(x, y, x.cross(y)).get_rotation_quaternion()
func reperes(J: Array) -> void: # oriente chaque os cible comme son equivalent Rocketbox
	ref.clear(); ref.resize(MH.os.size()); var moy: Array = echant("idle", 0)[0]; var pos := func(n: String) -> Vector3: return J[rang[n]][0]
	var bout := func(n: String) -> Vector3: return J[rang[n]][1]
	for k in MH.os.size():
		var n: String = MH.os[k]; var c := n.right(1); var s := 1. if c == "G" else -1.
		if n == "hanche": ref[k] = base(Vector3.UP, Vector3.BACK)
		elif n in ["dos1", "dos2", "dos3", "cou", "tete"]: var x := Basis(moy[k]).x; x.x = 0; ref[k] = base(x, Vector3.BACK)
		elif n.begins_with("clav"): ref[k] = base(pos.call("bras" + c) - pos.call(n), Vector3.FORWARD)
		elif n.begins_with("bras"): ref[k] = base(pos.call("avant" + c) - pos.call(n), Vector3.FORWARD)
		elif n.begins_with("avant"): ref[k] = base(pos.call("main" + c) - pos.call(n), Vector3.FORWARD)
		elif n.begins_with("cuisse"): ref[k] = base(pos.call("tibia" + c) - pos.call(n), Vector3.BACK)
		elif n.begins_with("tibia"): ref[k] = base(pos.call("pied" + c) - pos.call(n), Vector3.BACK)
		elif n.begins_with("pied"): var f: Vector3 = pos.call("orteil" + c) - pos.call(n); f.y = 0; ref[k] = base(Vector3.DOWN, f)
		elif n.begins_with("orteil"): var f: Vector3 = bout.call(n) - pos.call(n); f.y = 0; ref[k] = base(f, Vector3.UP)
		else:
			var d: Vector3 = pos.call("doigt31" + c) - pos.call("main" + c); var v: Vector3 = pos.call("doigt21" + c) - pos.call("doigt51" + c); var paume := d.cross(v) * s
			if n.begins_with("main"): ref[k] = base(d, paume)
			elif n.begins_with("doigt1"): var im: int = MH.os.find("main" + c); ref[k] = ref[im] * moy[im].inverse() * moy[k]
			else: ref[k] = base(bout.call(n) - pos.call(n), paume)
func jouer(c: String, f := .25) -> void: if c != clip: avant = clip; tav = t; clip = c; t = 0.; vitesse = 1.; fondu = 0. if f > 0 else 1.; dfondu = f
var dernier := ""; var dfondu := .25; var boucle := true
# Un geste, pour la main gauche (la droite en miroir) : poignet, direction des doigts, paume, coude, flexion des doigts, ampleur. x vers l'exterieur, y vers le haut, z vers l'avant ; assis, le dos est a z = -.45
const GESTES := {
	agir = [Vector3(.13, 1.04, .37), Vector3(-.2, -.12, 1.), Vector3(-.5, -.85, 0.), Vector3(.5, -1., -.3), .5, .04],
	lire = [Vector3(.12, 1.13, .27), Vector3(-.3, .5, .8), Vector3(-.75, .4, -.3), Vector3(.5, -1., -.2), .42, .004],
	cueillir = [Vector3(.12, 1.56, .32), Vector3(-.1, 1., .45), Vector3(-.3, -.3, 1.), Vector3(.8, -.7, -.2), .4, .07],
	laver = [Vector3(.16, 1.62, .03), Vector3(-.6, .75, -.35), Vector3(-.8, -.6, -.1), Vector3(1., -.25, .35), .4, .03],
	taper = [Vector3(.13, .84, .09), Vector3(-.12, -.12, 1.), Vector3(0., -1., 0.), Vector3(.6, -1., -.3), .5, .01],
	porter = [Vector3(.15, 1.0, .3), Vector3(-.35, .1, 1.), Vector3(-.5, .85, 0.), Vector3(.5, -1., -.4), .4, .003],
	lire_assis = [Vector3(.12, .80, -.06), Vector3(-.3, .5, .8), Vector3(-.75, .4, -.3), Vector3(.6, -1., -.2), .42, .004],
	manger = [Vector3(.13, .78, -.02), Vector3(-.45, .05, .9), Vector3(-.3, .95, 0.), Vector3(.6, -1., -.2), .4, .004],
	manger_debout = [Vector3(.12, 1.09, .30), Vector3(-.45, .05, .9), Vector3(-.3, .95, 0.), Vector3(.5, -1., -.3), .4, .004],
	telephoner = [Vector3(.125, 1.47, .085), Vector3(-.12, 1., -.2), Vector3(-1., 0., -.1), Vector3(.7, -1., .3), 1.0, .004],
	valse = [Vector3(.15, 1.30, .37), Vector3(-.1, .1, 1.), Vector3(-.1, -1., .1), Vector3(.7, -.8, -.2), .3, 0.],
	valse_2 = [Vector3(.15, 1.30, .37), Vector3(-.1, .1, 1.), Vector3(-.1, -1., .1), Vector3(.7, -.8, -.2), .3, 0.]}
static var rangs := {} # nom d'os -> rang dans MH.os
func gesticuler(G: Dictionary, h: Vector3, ech: float) -> void: # le poignet vise un point ; la main garde une orientation plausible au lieu de pendre ; les doigts se plient
	if rangs.is_empty(): for k in MH.os.size(): rangs[MH.os[k]] = k
	var g: Array = GESTES.get(dernier, GESTES.agir)
	for k in 2:
		if dernier == "telephoner" and k == 0: continue # l'autre main continue de parler
		var c: String = "GD"[k]; var mi := Vector3(1. if k == 0 else -1., 1, 1); var ph := t * 3.1 + k * 2.1; var am: float = g[5]; var T: Vector3 = g[0]; var dir: Vector3 = g[1]; var pau: Vector3 = g[2]; var pli: float = g[4]
		T += Vector3(sin(ph * .7), sin(ph), cos(ph * 1.3)) * am
		if dernier == "cueillir": var u := smoothstep(-.4, .6, sin(t * 1.5 + k * PI)); T = Vector3(.15, 1.16, .30).lerp(T, u); dir = Vector3(-.3, .25, .9).lerp(dir, u); pau = Vector3(-.4, .9, 0).lerp(pau, u); pli = lerpf(.7, pli, u) # une main cueille, l'autre recueille
		if dernier.begins_with("valse") and (k == 1) == (dernier == "valse"): T = Vector3(.40, 1.27, .26); dir = Vector3(.45, .6, .65); pau = Vector3(-.5, -.3, .8); pli = .45 # une main tenue, l'autre a l'epaule
		if k == 1 and dernier.begins_with("manger"): # la fourchette va a la bouche
			var u := smoothstep(.2, .9, sin(t * 1.7)); T = (T + Vector3(.02, .06, 0)).lerp(lieu(rang.tete, G, h) / ech * mi - Vector3(0, siege * bas / ech, 0) + Vector3(.07, .0, .17), u); dir = Vector3(-.45, -.25, .85).lerp(Vector3(-.9, .35, -.1), u); pau = Vector3(-.5, -.8, 0).lerp(Vector3(-.1, -.3, -1.), u); pli = 1.1
		T = T * mi * ech; T.y += siege * bas; dir = (dir * mi).normalized(); pau = (pau * mi).normalized(); var bm: int = rang["main" + c]; var avant_: Quaternion = G[bm]
		membre(G, h, rang["bras" + c], rang["avant" + c], bm, lieu(bm, G, h).lerp(T, kg), Vector3.ZERO, g[3] * mi)
		var b := base(dir, pau); var axe := dir.cross(pau).normalized(); G[bm] = avant_.slerp((b * ref[rangs["main" + c]].inverse()).normalized(), kg); var suit: Quaternion = G[bm] * avant_.inverse()
		for d in range(1, 6):
			for n in range(1, 4):
				var nom := "doigt%d%d%s" % [d, n, c]; var o: int = rang[nom]
				if d == 1: G[o] = suit * G[o]; continue
				var a: float = pli * [.5, 1.35, 1.9][n - 1] * (1. + .07 * (d - 3)); if dernier == "taper" and n == 1: a += .22 * maxf(0., sin(t * 13. + d * 2.3 + k * 1.7))
				G[o] = (suit * G[o]).slerp((Quaternion(axe, a) * b * ref[rangs[nom]].inverse()).normalized(), kg)
	var pen := Quaternion(Vector3.RIGHT, {cueillir = -.24, laver = .12, telephoner = .0, valse = .0, valse_2 = .0}.get(dernier, .24) * kg); for n in ["cou", "tete"]: G[rang[n]] = pen * G[rang[n]]
static func duree(c: String) -> float: return MH.clips[CLIPS[c]][2]
var geste := ""; var kg := 0.; var siege := 0.0; var bas := 0.0; const UNE := ["assoir", "lever"]
func lire(c: String, u: float) -> Array:
	var L := duree(c); if c in UNE: return echant(c, minf(u, L))
	var T := fmod(u, L); var e := echant(c, T); if c != "marche" and T > L - .5: e = meler(e, echant(c, 0), smoothstep(L - .5, L, T))
	return e
func _process(dt: float) -> void:
	if ref.is_empty() or not is_visible_in_tree(): return # personne ne regarde : on ne calcule rien
	t += dt * vitesse; if clip in UNE and t >= duree(clip): jouer("assis" if clip == "assoir" else "idle", .35)
	var e := lire(clip, t); if fondu < 1.: fondu = minf(1, fondu + dt / dfondu); e = meler(lire(avant, tav), e, smoothstep(0, 1, fondu))
	var but := 0.; var av := t / duree(clip)
	if clip == "assis": but = 1.
	elif clip == "assoir": but = smoothstep(.35, .8, av)
	elif clip == "lever": but = 1 - smoothstep(.2, .65, av)
	bas = lerpf(bas, but, 1 - exp(-dt * 20)); var ech := hanche0 / .92; var q: Array[Quaternion] = e[0]; var h: Vector3 = e[1] * ech + Vector3(0, siege * bas, 0); sq.set_bone_pose_position(0, h); var G := {}
	for k in q.size(): G[rang[MH.os[k]]] = (q[k] * ref[k].inverse()).normalized()
	for k in 2: # les pieds restent poses au sol, les mains sur les cuisses
		var c: String = "GD"[k]; var T: Vector3 = e[2 + k] * ech; T.y += chev - .1 * ech; membre(G, h, rang["cuisse" + c], rang["tibia" + c], rang["pied" + c], T, Vector3(0, 0, .03))
		if bas > .01: var m := lieu(rang["main" + c], G, h); membre(G, h, rang["bras" + c], rang["avant" + c], rang["main" + c], m + Vector3((.015 if k == 0 else -.015), .075, .02) * bas, Vector3.ZERO)
	kg = lerpf(kg, 0. if geste == "" else 1., 1 - exp(-dt * 7))
	if geste != "": dernier = geste
	if kg > .01: gesticuler(G, h, ech)
	for b: int in G: var pa := sq.get_bone_parent(b); sq.set_bone_pose_rotation(b, G[b] if pa < 0 else (G[pa] as Quaternion).inverse() * G[b])
	for c in ["G", "D"]: # la torsion du poignet se repartit dans l'avant-bras
		var l := sq.get_bone_pose_rotation(rang["main" + c]); var ax := sq.get_bone_rest(rang["main" + c]).origin.normalized(); var d := ax * Vector3(l.x, l.y, l.z).dot(ax); var tw := Quaternion(d.x, d.y, d.z, l.w); if tw.length() > .01: sq.set_bone_pose_rotation(rang["tors" + c], Quaternion().slerp(tw.normalized(), .5))
	visage(dt)
func visage(dt: float) -> void:
	cligne -= dt; if cligne < -.16: cligne = randf_range(1.8, 5.5)
	tregard -= dt; if tregard < 0: tregard = randf_range(.8, 3.); regard = Vector2(randf_range(-.16, .16), randf_range(-.05, .08))
	for c in ["G", "D"]: var b: int = rang["oeil" + c]; sq.set_bone_pose_rotation(b, sq.get_bone_pose_rotation(b).slerp(Quaternion(Vector3.UP, regard.x) * Quaternion(Vector3.RIGHT, regard.y), 1 - exp(-dt * 25)))
	var i := 0
	for k: String in EXPR:
		var v: float = humeur.get(k, 0.)
		if k == "cligne": v = maxf(v, 1 - absf(cligne + .08) / .08 if cligne < 0 else 0.); expr[k] = v
		elif k == "parle": v = maxf(0, sin(t * 11.) * .5 + sin(t * 17.3) * .4) if parle else 0.; expr[k] = v
		else: expr[k] = lerpf(expr.get(k, 0.), v, 1 - exp(-dt * 6)); v = expr[k]
		if corps.mesh: corps.set_blend_shape_value(i, v); i += 1
static func sauver(d: Dictionary, chemin: String) -> void:
	var o := d.duplicate(true); for k: String in o: if o[k] is Color: o[k] = "#" + (o[k] as Color).to_html(false)
	FileAccess.open(chemin, FileAccess.WRITE).store_string(JSON.stringify(o, "  "))
static func relire(chemin: String) -> Dictionary: # toute valeur absente ou inconnue garde son defaut
	var d := defaut(); if not FileAccess.file_exists(chemin): return d
	var o: Variant = JSON.parse_string(FileAccess.get_file_as_string(chemin)); if not o is Dictionary: return d
	charger()
	for k: String in d:
		if not o.has(k): continue
		if d[k] is Color: d[k] = Color.from_string(str(o[k]), d[k])
		elif d[k] is String: d[k] = o[k] if o[k] is String and (H.pieces.has(o[k]) or (o[k] == "" and k in ["chapeau", "cheveux"])) else d[k]
		elif typeof(o[k]) == typeof(d[k]) and (k != "origine" or o[k].size() == 3): d[k] = o[k]
	return d
