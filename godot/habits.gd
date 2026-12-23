class_name Habits extends RefCounted
# Tenues de circonstance : pyjama au lit, t-shirt et short sous la douche ; un carrelage flou et de la vapeur suggerent le reste
const TENUES := {
	nuit = {tenue = "male_casualsuit02", chaussures = "", chapeau = "", c_tenue = Color(.30, .42, .62), c_bas = Color(.20, .28, .46)},
	bain = {tenue = "female_casualsuit02", chaussures = "", chapeau = "", c_tenue = Color(.10, .34, .38), c_bas = Color(.62, .16, .12)},
}
static func pour(p: Dictionary, quoi: String) -> Dictionary: var d := p.duplicate(true); d.merge(TENUES.get(quoi, {}), true); return d
static var tache := -1; static var noms := []; static var lus := []
static func preparer() -> void: # les images de ces tenues se decodent pendant qu'on joue : sinon, presque une seconde d'arret devant la douche
	if tache >= 0: return
	noms = []; for q: Dictionary in TENUES.values(): for n: String in Humain.H.pieces[q.tenue].tex.values(): if not Humain.cache.has(n) and not n in noms: noms.append(n)
	if noms.is_empty(): return
	lus = []; lus.resize(noms.size()); tache = WorkerThreadPool.add_group_task(func(k: int) -> void: lus[k] = Humain.decoder(noms[k]), noms.size(), 1)
static func recevoir() -> void:
	if tache < 0: return
	WorkerThreadPool.wait_for_group_task_completion(tache); tache = -1; for k in noms.size(): Humain.garder(noms[k], lus[k])
	lus = []
static func mettre(h: Humain, quoi: String) -> void: # sans toucher a h.p : c'est lui qui est sauvegarde
	if h.get_meta("habit", "") == quoi: return
	recevoir(); h.set_meta("habit", quoi); var vrai := h.p; h.p = pour(vrai, quoi); h.construire(); h.p = vrai; h._process(0.)
static func flouter(h: Humain, t: Vector2, y: float) -> void: # t vide : on retire
	var f: Node = h.get_node_or_null("flou"); if f: f.name = "parti"; f.queue_free()
	if t == Vector2.ZERO: return
	var s := Shader.new(); s.code = """shader_type spatial; render_mode unshaded, shadows_disabled, cull_disabled, fog_disabled;
uniform sampler2D ecran : hint_screen_texture, filter_nearest, repeat_disable;
void vertex(){ MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); MODELVIEW_MATRIX[3].xyz *= 1. - .34 / max(length(MODELVIEW_MATRIX[3].xyz), 1.); }
void fragment(){ vec2 c = vec2(VIEWPORT_SIZE.y / 52.); vec2 k = (floor(FRAGCOORD.xy / c) + .5) * c; vec3 o = vec3(0.); for (int i = 0; i < 4; i++) { o += textureLod(ecran, (k + c * (vec2(float(i % 2), float(i / 2)) - .5) * .6) / VIEWPORT_SIZE, 0.).rgb; } ALBEDO = o / 4.; }"""
	var m := ShaderMaterial.new(); m.shader = s; m.render_priority = 5; var q := QuadMesh.new(); q.size = t; q.material = m
	var n := MeshInstance3D.new(); n.name = "flou"; n.mesh = q; n.position.y = y; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; h.add_child(n)
static func vapeur(ou: Node3D, lieu: Vector3, on: bool) -> void:
	var v: Node = ou.get_node_or_null("vapeur"); if v: v.name = "partie"; v.queue_free()
	if not on: return
	var g := Node3D.new(); g.name = "vapeur"; ou.add_child(g); g.position = lieu + Vector3(0, 1.35, 0); var tx: Texture2D = ou.halo() # quelques nuages, pas de particules : elles sortent noires sur certains moteurs
	for k in 6:
		var m := StandardMaterial3D.new(); m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_texture = tx; m.albedo_color = Color(1, 1, 1, .0); m.render_priority = 6
		var q := QuadMesh.new(); q.size = Vector2(.46, .46); q.material = m; var n := MeshInstance3D.new(); n.mesh = q; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; g.add_child(n)
		var x := Vector3(sin(k * 2.4) * .24, k * .13, cos(k * 2.4) * .2); n.position = x; m.albedo_color.a = .16; var w := n.create_tween().set_loops(); var d := 1.7 + k * .23
		w.tween_property(n, "position", x + Vector3(0, .45, 0), d); w.parallel().tween_property(m, "albedo_color:a", 0., d); w.tween_callback(func() -> void: n.position = x); w.tween_property(m, "albedo_color:a", .2, .6)
