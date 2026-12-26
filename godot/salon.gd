extends Node3D
# Salon d'essai : juger l'image avant de transferer le jeu
const LX := 3.6; const LZ := 2.8; const H := 2.7
var M := {}; var cam := Camera3D.new(); var az := 0.72; var pente := 0.52; var dist := 8.2; var distV := 8.2; var azV := 0.72; var vise := Vector3(0, .8, 0)
var soleil := DirectionalLight3D.new(); var env := Environment.new(); var ciel := ProceduralSkyMaterial.new(); var lampes: Array[Light3D] = []; var abats: Array[StandardMaterial3D] = []; var allume := false; var nuit := false
var gris := 0.; var appoint := DirectionalLight3D.new(); var douce := OmniLight3D.new(); var murs := {}; var partie := Partie.new(); var maison: Maison; var plan: Plan; var meubles: Meubles; var vue_murs := 0; var reel := 0; var assise_en := []; var jourv := -1.; var jours := -1.; var suspensions := []; var joueur: Humain; var voisins := {}; var causerie := Causerie.new(); var visites := Visites.new(); var place := 0.0; var fige := false; var grilleN := AStarGrid2D.new(); var chemin := PackedVector2Array(); var assis := false; var but := ""; var gi := VoxelGI.new(); var sonde := ReflectionProbe.new(); var aide: Label; var cadre_aide: PanelContainer; var photo := ""; var bouton: Button

func pbr(nom: String, teinte := Color.WHITE, rug := 1.0, rel := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_texture = tex(nom + "_c"); m.albedo_color = teinte; m.normal_enabled = true; m.normal_texture = tex(nom + "_n"); m.normal_scale = rel; m.roughness_texture = tex(nom + "_r"); m.roughness = rug; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; return m
static var cache := {} # textures gardees d'une scene a l'autre : un trajet en ville ne redecode rien
func tex(n: String) -> Texture2D:
	if not cache.has(n): cache[n] = ImageTexture.create_from_image(images[n])
	return cache[n]
static var images := {}
func precharger() -> void: # decode les textures sur tous les coeurs
	if not images.is_empty(): return
	var noms := []; for f in ["parquet", "noyer", "toile", "papier", "platre", "tapis", "tableau", "herbe"]: for q in ["_c", "_n", "_r"]: noms.append(f + q)
	var lus := []; lus.resize(noms.size()); var d := ProjectSettings.globalize_path("res://textures/")
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(func(k: int) -> void: var c := Humain.cuite(noms[k]); lus[k] = c if c else Humain.alleger(Image.load_from_file(d + noms[k] + ".png"), noms[k].ends_with("_n")), noms.size()))
	for k in noms.size(): images[noms[k]] = lus[k]
func uni(c: Color, rug := .6, met := 0.0) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = rug; m.metallic = met; return m
func tissu(c: Color, rel := 1.0) -> StandardMaterial3D: var m := pbr("toile", c, 1.0, rel); m.uv1_scale = Vector3(4, 4, 1); m.rim_enabled = true; m.rim = .10; m.rim_tint = .9; m.metallic_specular = .25; return m

func _ready() -> void:
	if "--pessai" in OS.get_cmdline_user_args(): DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true); DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true) # une fenetre d'essai ne prend ni le clavier ni la souris
	for a in OS.get_cmdline_user_args(): if a.begins_with("--photo="): photo = a.trim_prefix("--photo=")
	if "--pgestes" in OS.get_cmdline_user_args(): set_process(false); load("res://outils/essai_gestes.gd").call("planche", self); return # charge a la demande : outils/ n'est pas dans les versions mobiles
	if photo == "" and not FileAccess.file_exists(Createur.chemin()): set_process(false); get_tree().change_scene_to_file.call_deferred("res://createur.tscn"); return # premiere fois : on cree son personnage
	get_viewport().msaa_3d = Viewport.MSAA_4X; precharger()
	var verre := uni(Color(.85, .93, .95, .10), .03); verre.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; verre.metallic_specular = .4
	var voil := tissu(Color(.95, .91, .82), .6); voil.cull_mode = BaseMaterial3D.CULL_DISABLED; voil.backlight_enabled = true; voil.backlight = Color(.55, .5, .4)
	var feu := uni(Color(.10, .22, .07), .6); feu.cull_mode = BaseMaterial3D.CULL_DISABLED; feu.backlight_enabled = true; feu.backlight = Color(.12, .22, .04)
	M = {sol = pbr("parquet", Color(1.18, 1.12, 1.05), .95), noyer = pbr("noyer", Color(1.15, 1.1, 1.05)), clair = pbr("noyer", Color(2.1, 2.0, 1.75)), papier = pbr("papier", Color(1.12, 1.12, 1.08)), blanc = pbr("platre", Color(1.02, 1.01, .98), .55, .4), platre = pbr("platre"), canape = tissu(Color(.10, .235, .27)), fauteuil = tissu(Color(.80, .66, .46)), coussinA = tissu(Color(.78, .42, .12)), coussinB = tissu(Color(.86, .80, .68)), coussinC = tissu(Color(.50, .13, .10)), laiton = uni(Color(.78, .57, .26), .28, 1.0), verre = verre, voile = voil, feuille = feu, noir = uni(Color(.03, .03, .035), .35), faience = uni(Color(.88, .85, .78), .16), terre = uni(Color(.52, .24, .13), .8), bleu = uni(Color(.10, .22, .36), .2), page = uni(Color(.86, .81, .69), .9), herbe = pbr("herbe")}
	M.herbe.uv1_scale = Vector3(.5, .5, 1)
	chrono("matieres lues"); maison = Maison.new(self); maison.matieres(); partie.salon = self; causerie.salon = self; causerie.charger_partie(); Meubles.base = Ville.MEUBLES[partie.ville.ici()] if partie.en_ville() else (Ile.MEUBLES if partie.sur_ile() else Meubles.DEPART); plan = Plan.new(self); plan.D = partie.P.maison; meubles = Meubles.new(self); lumiere(); chrono("matieres de la maison"); maison.batir(); chrono("jardin ou lieu"); plan.construire(); chrono("murs"); dehors(); chrono("dehors"); if photo != "" or "--pplans" in OS.get_cmdline_user_args() or "--pvoisins" in OS.get_cmdline_user_args(): fige = true
	visites.salon = self; perso(); chrono("personnage"); peupler(); chrono("voisins"); interface(); chrono("meubles et interface"); add_child(visites); visites.demarrer(); if visites.chez("gus"): voisins.gus.poser_assis()
	if partie.P.pos.size() == 2 and libre(Vector2(partie.P.pos[0], partie.P.pos[1])): joueur.position = Vector3(partie.P.pos[0], 0, partie.P.pos[1])
	sons = Sons.new(); sons.salon = self; add_child(sons); chrono("sons")
	degager_gens(); add_child(gi); lire_reglages(); Qualite.entrer(sens, REGLAGES); Qualite.jouer(); Qualite.appliquer(self); get_viewport().size_changed.connect(ajuster); cuire(); chrono("lumiere indirecte")
	sonde.size = Vector3(LX * 2 + .3, H + .5, LZ * 2 + .3); sonde.position = Vector3(0, 1.3, 0); if partie.sur_ile(): sonde.position = Ile.SONDE[0]; sonde.size = Ile.SONDE[1]
	sonde.box_projection = true; sonde.interior = true; sonde.ambient_mode = ReflectionProbe.AMBIENT_DISABLED; sonde.intensity = .8; sonde.enable_shadows = true; add_child(sonde)
	if not partie.en_ville(): Habits.preparer()
	lire_reglages(); foyer = Vector2(joueur.position.x, joueur.position.z); suivre = fige or "--ppartie" in OS.get_cmdline_user_args(); add_child(cam); cam.fov = 34; cam.near = .05; cadrer(1.0); cam.make_current(); heure(false)
	if photo != "": fige = true; seance()
	if "--pplans" in OS.get_cmdline_user_args(): essai_plans()
	if "--pfond" in OS.get_cmdline_user_args(): essai_fond()
	if "--pmeubles" in OS.get_cmdline_user_args(): essai_meubles()
	if "--pediteur" in OS.get_cmdline_user_args(): essai_editeur()
	if "--pobjets" in OS.get_cmdline_user_args(): essai_objets()
	if "--phistoire" in OS.get_cmdline_user_args(): essai_histoire()
	if "--plong" in OS.get_cmdline_user_args(): essai_long()
	if "--pservice" in OS.get_cmdline_user_args(): essai_service()
	if "--pparole" in OS.get_cmdline_user_args(): essai_parole()
	if "--pcoince" in OS.get_cmdline_user_args(): essai_coince()
	if "--psons" in OS.get_cmdline_user_args(): essai_sons()
	if "--pportes" in OS.get_cmdline_user_args(): essai_portes()
	if "--pcamera" in OS.get_cmdline_user_args(): essai_camera()
	if "--ppartie" in OS.get_cmdline_user_args(): essai_partie()
	if "--pvoisins" in OS.get_cmdline_user_args(): essai_voisins()
	if "--pville" in OS.get_cmdline_user_args() and not get_tree().root.has_node("EssaiVille"): var ev: Node = (load("res://outils/essai_ville.gd") as GDScript).new(); ev.name = "EssaiVille"; get_tree().root.add_child.call_deferred(ev)
	if "--pmesure" in OS.get_cmdline_user_args(): add_child((load("res://outils/mesure.gd") as GDScript).new())
	if "--pvisites" in OS.get_cmdline_user_args(): essai_visites()
	if "--pchapitre2" in OS.get_cmdline_user_args() and not get_tree().root.has_node("Essai2"): var e2: Node = (load("res://outils/essai_chapitre2.gd") as GDScript).new(); e2.name = "Essai2"; get_tree().root.add_child.call_deferred(e2)
	if "--pvie" in OS.get_cmdline_user_args() and not get_tree().root.has_node("EssaiVie"): var e4: Node = (load("res://outils/essai_vie.gd") as GDScript).new(); e4.name = "EssaiVie"; get_tree().root.add_child.call_deferred(e4)
	if "--pquotidien" in OS.get_cmdline_user_args() and not get_tree().root.has_node("EssaiQuotidien"): var e5: Node = (load("res://outils/essai_quotidien.gd") as GDScript).new(); e5.name = "EssaiQuotidien"; get_tree().root.add_child.call_deferred(e5)
	if "--pchapitre3" in OS.get_cmdline_user_args() and not get_tree().root.has_node("Essai3"): var e3: Node = (load("res://outils/essai_chapitre3.gd") as GDScript).new(); e3.name = "Essai3"; get_tree().root.add_child.call_deferred(e3)
	if "--parcours" in OS.get_cmdline_user_args(): partie.ouvrir_systeme(); Createur.parcours(self, "Modifier le personnage")

func lumiere() -> void:
	var s := Sky.new(); s.sky_material = ciel; s.radiance_size = Sky.RADIANCE_SIZE_256; env.background_mode = Environment.BG_SKY; env.sky = s; env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_white = 6.0
	env.ssao_enabled = true; env.ssao_radius = .55; env.ssao_intensity = 1.6; env.ssao_power = 1.4; env.ssao_light_affect = .15; env.ssil_enabled = true; env.ssil_radius = 2.5; env.ssil_intensity = .7
	env.ssr_enabled = true; env.ssr_max_steps = 48; env.glow_enabled = true; env.glow_intensity = .5; env.glow_bloom = .03; env.glow_hdr_threshold = 1.1; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.adjustment_enabled = true; env.adjustment_contrast = 1.0; env.adjustment_saturation = 1.0
	var w := WorldEnvironment.new(); w.environment = env; add_child(w)
	soleil.shadow_enabled = true; soleil.light_angular_distance = .6; soleil.directional_shadow_max_distance = 26; soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; soleil.shadow_bias = .02; soleil.shadow_normal_bias = .6; add_child(soleil); soleil.look_at_from_position(Vector3.ZERO, Vector3(.78, -.62, .50))
	appoint.light_specular = 0; appoint.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY; add_child(appoint); douce.position = Vector3(1.3, 2.1, .5); douce.omni_range = 6; douce.light_specular = 0; douce.light_size = .5; douce.light_color = Color(1., .74, .48); add_child(douce)

func chrono(n: String) -> void: if "--pmesure" in OS.get_cmdline_user_args(): print("   %6d ms  %s" % [Time.get_ticks_msec(), n]) # voir outils/mesure.gd
func accrocher(mur: String, m: Node3D) -> void: if murs.has(mur): murs[mur].get_or_add("plus", []).append(m)
static var cuites := {} # lumiere deja calculee, par lieu et par disposition
func cuire() -> void: # lumiere indirecte, a refaire quand la maison change
	if Mobile.leger(): return # ce moteur ne sait pas s'en servir : ambiance() la remplace
	var cle := str([partie.P.maison.murs, partie.P.maison.sols, partie.P.meubles.map(func(m: Dictionary) -> Array: return [m.id, snappedf(m.x, .01), snappedf(m.z, .01), snappedf(m.r, .01), m.get("c", "")]), partie.P.lieu, partie.P.sortie.get("ou", ""), gi.subdiv]).hash()
	var r: Rect2 = plan.etendue().grow(.2); gi.size = Vector3(r.size.x, H + .5, r.size.y); gi.position = Vector3(r.get_center().x, H / 2, r.get_center().y); var g := [joueur] + voisins.values(); for v: Humain in g: v.corps.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var t0 := Time.get_ticks_msec(); if cuites.has(cle): gi.data = cuites[cle]
	else: gi.bake()
	if "--pediteur" in OS.get_cmdline_user_args(): print("cuisson ", Time.get_ticks_msec() - t0, " ms")
	for v: Humain in g: v.corps.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	if gi.data: gi.data.energy = 2.6; gi.data.interior = false; gi.data.use_two_bounces = true; gi.data.normal_bias = .5; gi.data.bias = 1.0
	if gi.data: if cuites.size() > 5: cuites.erase(cuites.keys()[0])
	if gi.data: cuites[cle] = gi.data
func livre(o: Moule, p: Vector3, t: Vector3, c: Color, a: float) -> void: # couverture et tranche
	var r := Basis(Vector3.UP, a); var m := uni(c, .55); for s: float in [0., 1.]: o.pave(m, p + Vector3(0, .002 + s * (t.y - .004), 0), Vector3(t.x, .004, t.z), .0015, 1, r)
	o.pave(m, p + r * Vector3(0, t.y / 2, -t.z / 2), Vector3(t.x, t.y, .005), .002, 1, r); o.pave(M.page, p + Vector3(0, t.y / 2, 0), Vector3(t.x - .012, t.y - .008, t.z - .01), .001, 1, r)
func bouquet(o: Moule, p: Vector3) -> void:
	var al := RandomNumberGenerator.new(); al.seed = 8; var pet := [uni(Color(.93, .88, .80), .6), uni(Color(.85, .45, .30), .6), uni(Color(.95, .72, .25), .6)]
	for k in 15:
		var an := al.randf() * TAU; var ec := al.randf_range(.02, .13); var f := p + Vector3(cos(an) * ec, al.randf_range(.05, .19), sin(an) * ec); var d := (f - p).normalized(); var bs := Basis(Quaternion(Vector3.UP, d)); o.tour(M.feuille, p, [[.0016, -.12], [.0016, (f - p).length()]], 5, 1, bs); var mt: Material = pet[k % 3]
		for j in 9: feuille(o, mt, f, bs * Vector3(cos(j * .7), .55, sin(j * .7)), .036, .019, .4)
		if k % 2 == 0: feuille(o, M.feuille, p.lerp(f, .4), Vector3(cos(an + 1), .6, sin(an + 1)), .09, .024, .5)
func feuille(o: Moule, m: Material, p: Vector3, d: Vector3, l: float, w: float, courbe: float) -> void:
	d = d.normalized(); var c := d.cross(Vector3.UP).normalized(); var h := c.cross(d).normalized()
	o.nappe(m, func(u: float, v: float) -> Vector3: var k := w * pow(maxf(0., sin(PI * pow(clampf(v, 0., 1.), .8))), .8); return p + d * l * v - Vector3.UP * courbe * l * v * v + c * (u - .5) * 2 * k + h * absf(u - .5) * k * .7, 4, 8)
func abat(o: Moule, p: Vector3, r0: float, r1: float, h: float) -> void: # tous les abat-jour s'allument ensemble
	if abats.is_empty(): var n := tissu(Color(.95, .85, .66)); n.cull_mode = BaseMaterial3D.CULL_DISABLED; n.emission_enabled = true; n.emission = Color(1., .60, .28); n.emission_energy_multiplier = 0.; n.emission_texture = tex("toile_c"); abats.append(n)
	o.tour(abats[0], p, [[r0, 0], [r1, h]], 48); for q: Array in [[r0, 0.], [r1, h]]: o.tour(M.coussinB, p + Vector3(0, q[1], 0), [[q[0] - .003, -.006], [q[0] + .004, -.006], [q[0] + .004, .006], [q[0] - .003, .006]], 48)
func dehors() -> void:
	var ile: bool = partie.sur_ile(); if ile: Ile.terrain(self)
	elif partie.en_ville(): partie.ville.dehors()
	else: var o := Moule.new(16); o.pave(M.herbe, Vector3(0, -.23, 0), Vector3(60, .2, 44), .01, 1, Basis(), 0, true); var g := o.finir(self); g.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var mer := uni(Color(.05, .16, .22), .12); var q := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(3000, 3000); pl.material = mer; q.mesh = pl; q.position.y = Ile.MER if ile else -4.; q.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; add_child(q)
	var loin := construire_phare(Vector3(-100, -4, -260)); phare_ = loin[0]; faisceau = loin[1] # celui de Port-Mirabelle
	if ile or partie.P.f.has("carte"): phare_ile = construire_phare(Ile.PHARE if ile else Vector3(95, -4, -330), M.bleu)
	if ile or partie.en_ville(): return
	var h := Moule.new(17); var al := RandomNumberGenerator.new(); al.seed = 3
	for k in 900: var cote := k % 2; var u := al.randf_range(-7, 7); var c := Vector3(u, al.randf_range(-.1, .75), -8.5 + al.randf_range(-.5, .5)) if cote else Vector3(-10 + al.randf_range(-.5, .5), al.randf_range(-.1, .6), u); feuille(h, M.feuillage, c, Vector3(al.randf_range(-1, 1), al.randf_range(0, 1), al.randf_range(-1, 1)), .4, .13, .3)
	var hh := h.finir(self); hh.gi_mode = GeometryInstance3D.GI_MODE_DISABLED

var phare_ile := [] # [noeud, faisceau]
func construire_phare(ou: Vector3, bande: Material = M.rouge) -> Array:
	var phare := Node3D.new(); add_child(phare); phare.position = ou; var o := Moule.new(18); var roc: Material = maison.teinte(Color(.30, .28, .26), .95); var al := RandomNumberGenerator.new(); al.seed = 6
	for k in 30: var a := al.randf() * TAU; var d := al.randf_range(1., 8.); o.pave(roc, Vector3(cos(a) * d, .2 - d * .12, sin(a) * d), Vector3(al.randf_range(2.5, 5.), al.randf_range(1.6, 3.2), al.randf_range(2.5, 5.)), .5, 4., Basis.from_euler(Vector3(al.randf_range(-.3, .3), al.randf() * 3, al.randf_range(-.3, .3))))
	for k in 6: var r0 := 2.5 - k * .16; o.tour(bande if k % 2 else M.blanc, Vector3(0, 1.2 + k * 2.3, 0), [[r0, 0], [r0 - .16, 2.3]], 40)
	o.tour(M.blanc, Vector3(0, 15., 0), [[1.55, 0], [2.4, .3], [2.4, .5], [0, .5]], 40); for k in 20: var a := k * TAU / 20; o.tour(M.noir, Vector3(cos(a) * 2.3, 15.5, sin(a) * 2.3), [[.03, 0], [.03, 1.]], 6)
	for y: float in [15.95, 16.5]: o.tour(M.noir, Vector3(0, y, 0), [[2.27, 0], [2.34, .03], [2.27, .06], [2.2, .03], [2.27, 0]], 40)
	for k in 8: var a := k * TAU / 8; o.tour(M.noir, Vector3(cos(a) * 1.3, 15.5, sin(a) * 1.3), [[.05, 0], [.05, 2.2]], 6)
	o.tour(bande, Vector3(0, 17.7, 0), [[1.65, 0], [1.5, .25], [.7, 1.1], [.12, 1.4], [.12, 1.8], [0, 1.9]], 32); o.pave(M.noyer, Vector3(.6, 2.3, 2.35), Vector3(1.0, 2.1, .3), .05); for y: float in [6., 10.]: o.pave(M.noir, Vector3(.5, y, 2.2 - y * .06), Vector3(.5, .8, .3), .05)
	var g := o.finir(phare, false); g.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var feux := Node3D.new(); phare.add_child(feux); feux.position.y = 16.6; feux.visible = false; var boule := MeshInstance3D.new(); var sp := SphereMesh.new(); sp.radius = .85; sp.height = 1.7; boule.mesh = sp; boule.material_override = maison.lueur(Color(1., .86, .55), 6.); boule.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; feux.add_child(boule)
	var sh := Shader.new(); sh.code = "shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled; uniform float force = 1.; varying float loin; void vertex() { loin = UV.y; } void fragment() { float b = abs(dot(NORMAL, VIEW)); ALBEDO = vec3(1., .84, .55) * force; ALPHA = pow(1. - loin, 1.6) * b * b * .55; }"
	var mt := ShaderMaterial.new(); mt.shader = sh; for c: float in [-1., 1.]:
		var f := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.height = 90; cy.top_radius = .5; cy.bottom_radius = 7.; cy.cap_top = false; cy.cap_bottom = false; f.mesh = cy; f.material_override = mt; f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; f.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; f.rotation.z = c * PI / 2; f.position.x = c * 45; feux.add_child(f)
	return [phare, feux]
var feu_: Node3D
func montrer_feu(ou: Vector3, on: bool, dv := Vector2.INF) -> void:
	if not on:
		if feu_: feu_.queue_free(); feu_ = null; maison.objets.erase("feu")
		return
	if feu_: return
	feu_ = Node3D.new(); add_child(feu_); feu_.position = ou; maison.objet("feu", "Flammes !", ou + Vector3(0, .45, 0), Vector3(1.1, 1.3, 1.0), dv if dv != Vector2.INF else Vector2(ou.x, ou.z + .72), PI if dv == Vector2.INF else atan2(ou.x - dv.x, ou.z - dv.y))
	for q: Array in [[150, .62, Color(1.1, .17, .0, .95), .17, 1.35, true], [26, 1.9, Color(.10, .09, .09, .4), .42, 1.1, false]]: # flammes, puis fumee
		var g := GPUParticles3D.new(); g.amount = q[0]; g.lifetime = q[1]; g.preprocess = 1.; var m := ParticleProcessMaterial.new(); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; m.emission_box_extents = Vector3(.28, .04, .2); m.direction = Vector3.UP; m.spread = 12; m.initial_velocity_min = q[4] * .35; m.initial_velocity_max = q[4]; m.gravity = Vector3(0, .6, 0); m.scale_min = .6; m.scale_max = 1.2
		var cu := Curve.new(); for z: Vector2 in ([Vector2(0, .5), Vector2(.25, 1.), Vector2(1, .05)] if q[5] else [Vector2(0, .3), Vector2(1, 1.)]): cu.add_point(z)
		var ct := CurveTexture.new(); ct.curve = cu; m.scale_curve = ct; var gr := Gradient.new(); gr.set_color(0, Color(1.6, .75, .10, 1.) if q[5] else Color(q[2], 0.)); gr.set_color(1, Color(.8, .12, .02, 0.) if q[5] else Color(q[2], 0.)); gr.add_point(.4, q[2]); var gt := GradientTexture1D.new(); gt.gradient = gr; m.color_ramp = gt; g.process_material = m
		var qd := QuadMesh.new(); qd.size = Vector2(q[3], q[3] * (1.5 if q[5] else 1.)); var mt := StandardMaterial3D.new(); mt.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.vertex_color_use_as_albedo = true; mt.albedo_texture = halo();
		qd.material = mt; g.draw_pass_1 = qd; g.position.y = 0. if q[5] else .6; feu_.add_child(g)
	var l := OmniLight3D.new(); l.light_color = Color(1., .5, .15); l.light_energy = 1.; l.omni_range = 3.2; l.light_bake_mode = Light3D.BAKE_DISABLED; l.light_specular = .2; l.position = Vector3(0, .5, .3); feu_.add_child(l)
func halo() -> Texture2D: var t := GradientTexture2D.new(); t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(.5, .5); t.fill_to = Vector2(.5, 0.); var g := Gradient.new(); g.set_color(0, Color.WHITE); g.set_color(1, Color(1, 1, 1, 0)); g.add_point(.55, Color(1, 1, 1, .8)); t.gradient = g; t.width = 64; t.height = 64; return t
func inviter(k: String) -> void: # un nouveau voisin entre dans la partie
	if voisins.has(k): return
	var v := Voisin.new(); voisins[k] = v; add_child(v); v.fabriquer(k, self); visites.arrivee(k); v.corps.gi_mode = GeometryInstance3D.GI_MODE_STATIC
func perso() -> void: joueur = Humain.new(); joueur.p = Humain.relire(Createur.chemin()); Humain.precharger([joueur.p] + Voisin.QUI.values().map(func(q: Dictionary) -> Dictionary: var d := Humain.defaut(); d.merge(q.p, true); return d)); add_child(joueur); joueur.construire(); joueur.siege = SIEGE; joueur.position = Vector3(.95, 0, .55); joueur.rotation.y = .5
func peupler() -> void:
	partie.salon = self; partie.actif = not fige; causerie.salon = self; add_child(causerie); if photo != "": causerie.visible = false
	for k: String in Voisin.QUI: if causerie.S.get("p", partie.P).get("f", {}).has({odette = "fin", basile = "venu"}.get(k, "")) or k not in ["odette", "basile"]: var v := Voisin.new(); voisins[k] = v; add_child(v); v.fabriquer(k, self)
func gens(sauf: Node3D) -> Array[Vector2]: # ou sont les autres
	var o: Array[Vector2] = []; if joueur != sauf: o.append(Vector2(joueur.position.x, joueur.position.z))
	for v: Voisin in voisins.values(): if v != sauf: o.append(v.ici())
	return o
func fauteuil_libre(q: Voisin) -> bool: return voisins.values().all(func(v: Voisin) -> bool: return v == q or not (v.assise or v.place > 0. or v.but == "fauteuil")) and not siege_voisin().is_empty() and partie.etapes.reserve() != siege_voisin().id and Vector2(joueur.position.x, joueur.position.z).distance_to(siege_voisin().acces) > .8
func dans_porte(p: Vector2) -> bool: # assez pres d'une porte pour gener le passage
	for o in plan.seuils: if o.distance_to(p) < .75: return true
	return false
func trouver(de: Vector2, a: Vector2, sauf: Node3D, strict := false) -> PackedVector2Array: # chemin qui contourne les gens, ou les ignore s'ils bouchent tout
	var pris: Array[Vector2i] = []
	for g in gens(sauf):
		var c := Vector2i((g / .15).round())
		for x in range(-3, 4): for y in range(-3, 4): var q := c + Vector2i(x, y); if grilleN.region.has_point(q) and not grilleN.is_point_solid(q) and (Vector2(q) * .15).distance_to(g) < .42: grilleN.set_point_solid(q); pris.append(q)
	var o := PackedVector2Array(); for c in grilleN.get_id_path(pres(de), pres(a)): o.append(Vector2(c) * .15)
	for q in pris: grilleN.set_point_solid(q, false)
	if o.is_empty() and not strict: for c in grilleN.get_id_path(pres(de), pres(a)): o.append(Vector2(c) * .15)
	return o
func voisin_sous(s: Vector2) -> Voisin:
	var o := cam.project_ray_origin(s); var r := cam.project_ray_normal(s); var m := 1e9; var b: Voisin = null
	for v: Voisin in voisins.values():
		var c := v.position - v.basis.z * (.35 if v.assise else 0.); var h: Variant = AABB(c + Vector3(-.27, 0, -.27), Vector3(.54, 1.35 if v.assise else 1.78, .54)).intersects_ray(o, r); if h != null and o.distance_to(h) < m: m = o.distance_to(h); b = v
	return b
func aborder(v: Voisin) -> void:
	if v.absent or v.dehors() and not (v.position.x > -4.8 and v.position.x < 9.5): partie.toast("Trop loin."); return
	causerie.fermer(); v.arreter(); v.occupe = true; if v.dehors(): aller(Vector2(v.position.x, 6.15), "voisin:" + v.id); return # par-dessus la cloture
	var j := Vector2(joueur.position.x, joueur.position.z); var d := (j - v.ici()).normalized(); if v.assise: d = Vector2(sin(v.rotation.y), cos(v.rotation.y))
	if v.assise or j.distance_to(v.ici()) > 1.25: aller(v.ici() + d * (.75 if v.assise else .95), "voisin:" + v.id)
	else: lever(); chemin = PackedVector2Array(); but = "voisin:" + v.id
func liberer() -> void: # on renonce a aller parler a quelqu'un
	if but.begins_with("voisin:"): voisins[but.substr(7)].occupe = false
const SIEGE := -.06
const CASES := Rect2i(-34, -42, 101, 85)
var grille_n := 0; var reliees := PackedByteArray(); var coins_ := []; var encombre: Array[Rect2] = [] # emprise des meubles
func obstacles() -> Array[Rect2]:
	var o: Array[Rect2] = []; for r in plan.barres: o.append(r.grow(.17))
	for r: Rect2 in Maison.OBST: o.append(r.grow(.14))
	if partie.en_ville(): for r: Rect2 in Ville.OBST[partie.ville.ici()]: o.append(r.grow(.14))
	for r in encombre: o.append(r.grow(.13))
	return o
func preparer_chemins() -> void:
	grilleN.region = CASES; grilleN.cell_size = Vector2(.15, .15); grilleN.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; grilleN.update(); grilleN.fill_solid_region(CASES, false); grille_n += 1
	for r in obstacles():
		var a := Vector2i((r.position / .15).ceil()); var b := Vector2i((r.end / .15).floor()); var z := Rect2i(a, b - a + Vector2i.ONE).intersection(CASES); if b.x >= a.x and b.y >= a.y and z.has_area(): grilleN.fill_solid_region(z, true)
	reliees.resize(CASES.size.x * CASES.size.y); reliees.fill(0); var d := pres(Maison.PORTAIL); var file: Array[Vector2i] = [d]; reliees[case_(d)] = 1 # ce qu'on atteint depuis le portail
	while not file.is_empty():
		var c: Vector2i = file.pop_back(); for v: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: var q := c + v; if CASES.has_point(q) and reliees[case_(q)] == 0 and not grilleN.is_point_solid(q): reliees[case_(q)] = 1; file.append(q)
	coins_ = (Ville.COINS[partie.ville.ici()] if partie.en_ville() else (Ile.COINS if partie.sur_ile() else Voisin.COINS)).filter(func(q: Array) -> bool: return relie(q[0])); if coins_.is_empty(): coins_ = [[Maison.PORTAIL + Vector2(-1., -.2), PI], [Maison.PORTAIL + Vector2(-2., 0.), PI]]
func case_(c: Vector2i) -> int: return (c.y - CASES.position.y) * CASES.size.x + c.x - CASES.position.x
func relie(p: Vector2) -> bool: return voisine(p, func(c: Vector2i) -> bool: return reliees[case_(c)] == 1) != Vector2i.MAX # accessible a pied, a une demi-case pres
func voisine(p: Vector2, bon: Callable) -> Vector2i: # la case voulue, ou celle d'a cote
	var o := Vector2i((p / .15).round()); if CASES.has_point(o) and bon.call(o): return o
	for x in range(-1, 2): for y in range(-1, 2): var c := o + Vector2i(x, y); if CASES.has_point(c) and (Vector2(c) * .15).distance_to(p) < .19 and bon.call(c): return c
	return Vector2i.MAX
func refuge(p: Vector2) -> Vector2: # la case accessible la plus proche
	if relie(p): return p
	var m := 1e9; var b := Maison.PORTAIL; for y in range(CASES.position.y, CASES.end.y): for x in range(CASES.position.x, CASES.end.x): if reliees[case_(Vector2i(x, y))] == 1: var q := Vector2(x, y) * .15; if q.distance_to(p) < m: m = q.distance_to(p); b = q
	return b
func degager_gens() -> void: # personne ne reste mure, ni dans un meuble
	for v: Humain in [joueur] + voisins.values():
		if v is Voisin and (v.absent or v.assise or v.dehors()): continue
		var q := refuge(Vector2(v.position.x, v.position.z)); v.position = Vector3(q.x, v.position.y, q.y); if v is Voisin: v.chemin = PackedVector2Array()
func siege_voisin() -> Dictionary: # un fauteuil ou les voisins peuvent s'asseoir
	for o: Dictionary in maison.objets.values(): if o.get("type", "") in ["bergere", "fauteuil"] and not o.isole: return o
	return {}
func asseoir_encore() -> void: # le fauteuil a bouge ou disparu : on se releve
	for v: Voisin in voisins.values(): if v.assise or v.place > 0.: var o := siege_voisin(); if o.is_empty() or Vector2(o.assise[0].x, o.assise[0].z).distance_to(v.ici()) > .7: v.lever_si()
func joignables(e: Rect2, plus: Array) -> bool: # avec un meuble de plus en e, peut-on encore aller partout ?
	var pris: Array[Vector2i] = []; var g := e.grow(.14); var bon := true; var d := pres(Maison.PORTAIL)
	for x in range(int(g.position.x / .15) - 1, int(g.end.x / .15) + 2): for y in range(int(g.position.y / .15) - 1, int(g.end.y / .15) + 2):
		var c := Vector2i(x, y); if CASES.has_point(c) and not grilleN.is_point_solid(c) and g.has_point(Vector2(c) * .15): grilleN.set_point_solid(c); pris.append(c)
	var va := func(q: Vector2) -> bool: var c := voisine(q, func(k: Vector2i) -> bool: return not grilleN.is_point_solid(k)); return c != Vector2i.MAX and not grilleN.get_id_path(d, c).is_empty()
	if not pris.is_empty():
		for o: Dictionary in maison.objets.values(): if not o.get("isole", false) and not o.has("trace") and not (o.get("accs", [o.acces]) as Array).any(va): bon = false; break
	if bon and not plus.is_empty(): bon = plus.any(va)
	for c in pris: grilleN.set_point_solid(c, false)
	return bon
func libre(p: Vector2) -> bool: return Plan.MARCHE.has_point(p) and not obstacles().any(func(r: Rect2) -> bool: return r.has_point(p))
func pres(p: Vector2) -> Vector2i:
	var o := Vector2i((p / .15).round()); if CASES.has_point(o) and not grilleN.is_point_solid(o): return o
	var m := 1e9; var b := o
	for r in range(1, 102):
		for x in range(-r, r + 1): for y: int in ([-r, r] if absi(x) < r else range(-r, r + 1)): var c := o + Vector2i(x, y); if CASES.has_point(c) and not grilleN.is_point_solid(c): var d := (Vector2(c) * .15).distance_to(p); if d < m: m = d; b = c
		if m < r * .15: break
	return b
func aller(p: Vector2, quoi := "") -> void:
	lever(); liberer(); but = quoi; chemin = trouver(Vector2(joueur.position.x, joueur.position.z), p, joueur)
func lever() -> void: if assis: assis = false; place = 0.; joueur.position.y = 0.; joueur.jouer("lever", .25); joueur.vitesse = 1.7

func interface() -> void:
	cadre_aide = PanelContainer.new(); cadre_aide.visible = false; partie.add_child(cadre_aide); partie.visible = photo == "" and not "--pplans" in OS.get_cmdline_user_args(); add_child(partie)
func heure(n: bool) -> void: nuit = n; ambiance(0. if n else 1.); eclairer(n)
func ambiance(j: float) -> void: # 0 nuit, 1 plein jour ; entre les deux le ciel rougit
	jourv = j; var c := func(a: Color, b: Color) -> Color: return a.lerp(b, j)
	var rouge := 4. * j * (1. - j); soleil.light_energy = lerpf(.10, 4.2, j); soleil.light_color = c.call(Color(.55, .68, 1.), Color(1., .89, .72)).lerp(Color(1., .55, .28), rouge * .7)
	ciel.sky_top_color = c.call(Color(.008, .014, .04), Color(.22, .43, .72)); ciel.sky_horizon_color = c.call(Color(.03, .045, .09), Color(.78, .84, .88)).lerp(Color(.95, .50, .28), rouge * .6); ciel.ground_horizon_color = ciel.sky_horizon_color; ciel.ground_bottom_color = c.call(Color(.01, .012, .02), Color(.25, .27, .22))
	env.background_energy_multiplier = 1.; env.ambient_light_energy = 1.; env.tonemap_exposure = lerpf(1.3, 1.45, j); appoint.light_energy = lerpf(.02, .42, j); appoint.light_color = c.call(Color(.6, .7, 1.), Color(1., .96, .90)); douce.light_energy = lerpf(.5, 0., j)
	if gris > 0.: # ciel couvert : moins de soleil, tout palit
		soleil.light_energy *= 1. - gris * .8; soleil.light_color = soleil.light_color.lerp(Color(.8, .86, .95), gris * .7); var nu := Color(.50, .54, .58) * lerpf(.06, 1., j); ciel.sky_top_color = ciel.sky_top_color.lerp(nu * .8, gris); ciel.sky_horizon_color = ciel.sky_horizon_color.lerp(nu, gris); ciel.ground_horizon_color = ciel.sky_horizon_color
	if Mobile.leger(): env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = c.call(Color(.62, .66, .95), Color(1., .93, .82)); env.ambient_light_energy = lerpf(.16, .62, j)
func suivre_heure() -> void:
	var h := partie.heure(); var j := smoothstep(5.8, 7.8, h) * (1. - smoothstep(19.6, 21.6, h)) if scene_ == "" else .04; if absf(j - jourv) > .012 or (j != jourv and j in [0., 1.]): ambiance(j)
	var n := j < .45; if n != nuit or jours < 0.: nuit = n; jours = 1.; eclairer(n)
func eclairer(o: bool) -> void:
	allume = o; for l in lampes: l.light_energy = l.get_meta("e") if o else 0.; l.visible = o
	for m in abats: m.emission_energy_multiplier = 1.5 if o else 0.
	sonde.update_mode = ReflectionProbe.UPDATE_ALWAYS
	for k in 2: # la scene a pu changer entre-temps
		await get_tree().process_frame; if not is_inside_tree(): return
	sonde.update_mode = ReflectionProbe.UPDATE_ONCE

func poser(id: String, pose: String) -> void: # commence une action : attitude devant l'objet, assise, couchee...
	var o: Dictionary = maison.objets[id]; joueur.rotation.y = o.face; joueur.geste = ""
	var role: String = partie.role(id); if pose == "couche" and role == "lit": Habits.mettre(joueur, "nuit")
	if role == "wc": Habits.flouter(joueur, Vector2(.62, .46), .56)
	if role == "bain": Habits.mettre(joueur, "bain")
	match pose:
		"assis": assise_en = o.assise; assis = true; place = .45; joueur.siege = o.assise[2]; joueur.jouer("idle", .25)
		"couche": joueur.basis = o.g.basis * Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP); joueur.jouer("idle", 0.); joueur.position = o.g.transform * Vector3(-.32, .62, joueur.sq.get_bone_global_pose(joueur.rang.tete).origin.y - .55); joueur.humeur = {cligne = 1.}; o.plat.visible = false; o.bosse.visible = true
		"laver": joueur.position = o.dedans; joueur.rotation.y = o.g.rotation.y + PI / 2; joueur.geste = "laver"; o.rideau.visible = true; Habits.mettre(joueur, "bain"); Habits.flouter(joueur, Vector2(.62, .86), 1.02); Habits.vapeur(self, o.dedans, true)
		"absent": joueur.visible = false
		"parler": joueur.jouer("parler", .3); joueur.parle = true; if role in ["telephone", "cabine"]: joueur.geste = "telephoner"
		"debout": pass
		_: joueur.geste = pose
func reprendre(id: String, pose: String) -> void: # fin d'une action : on se remet debout
	var o: Dictionary = maison.objets.get(id, {}); joueur.geste = ""; joueur.parle = false; Habits.flouter(joueur, Vector2.ZERO, 0.); Habits.vapeur(self, Vector3.ZERO, false); Habits.mettre(joueur, "")
	match pose:
		"assis": lever()
		"couche": joueur.basis = Basis(); joueur.rotation.y = PI; joueur.position = Vector3(o.acces.x, 0, o.acces.y); o.plat.visible = true; o.bosse.visible = false
		"laver": joueur.position = Vector3(o.acces.x, 0, o.acces.y); o.rideau.visible = false
		"absent": joueur.visible = true
		"parler": joueur.jouer("idle", .3)
func _process(dt: float) -> void:
	Qualite.cadence(self); var tic := Time.get_ticks_usec(); var dr := clampf((tic - reel) / 1e6, 0., .1); reel = tic
	deplacer_camera(dr); faisceau.visible = partie.P.f.has("coffret") and (jourv < .6 or scene_ != ""); faisceau.rotation.y += dr * .75; if not phare_ile.is_empty(): phare_ile[1].visible = partie.P.f.has("feu_ile") and (jourv < .6 or scene_ != "") or scene_ in ["ile", "deux"] and partie.rn.text != "Odette"; phare_ile[1].rotation.y -= dr * .6
	if feu_: (feu_.get_child(2) as OmniLight3D).light_energy = randf_range(.6, 1.3)
	if partie.actif and not fige: visites.suivre()
	if (scene_ == "bal") != (bal_ != null): # la nuit du bal, tout le monde est sur le quai
		if bal_: bal_.ranger(); bal_ = null
		else: bal_ = Bal.new(); add_child(bal_); bal_.dresser(self)
	for w: Voisin in voisins.values(): if not fige and bal_ == null: w.vie(dt)
	if partie.actif: suivre_heure()
	if bal_: cadrer(1.); return
	partie.etapes.suivre_main()
	if partie.occupe():
		if not partie.travaille(): joueur.humeur = {cligne = 1.} if partie.act.a.pose == "couche" else mine()
		if joueur.clip == "assis" and partie.act.get("geste", "") != "": joueur.geste = partie.act.geste
	elif partie.actif and causerie.v == null: joueur.humeur = mine()
	var fl: Node3D = joueur.get_node_or_null("flou"); if fl: fl.visible = joueur.geste == "laver" or joueur.clip == "assis"
	if joueur.clip == "lever": cadrer(1 - exp(-dr * 8)); return
	if place > 0.: # derniers centimetres devant le canape, puis elle s'assoit
		if assise_en.is_empty(): assise_en = maison.objets.canape.assise if maison.objets.has("canape") else [joueur.position, joueur.rotation.y, 0.]
		var ass: Vector3 = assise_en[0]; var fa: float = assise_en[1]; place -= dt; var k := 1 - exp(-dt * 12); joueur.position = joueur.position.lerp(ass + Vector3(sin(fa), 0, cos(fa)) * (.06 + .45 * joueur.hanche0 / .92), k); joueur.rotation.y = lerp_angle(joueur.rotation.y, fa, k)
		if place <= 0.: joueur.jouer("assoir", .3); joueur.vitesse = 1.7
	var p := Vector2(joueur.position.x, joueur.position.z); var v := Vector2.ZERO
	if chemin.size() > 0:
		while chemin.size() > 0 and p.distance_to(chemin[0]) < .1: chemin.remove_at(0)
		if chemin.size() > 0: v = (chemin[0] - p).normalized() * ALLURE
	passe -= dt
	if v != Vector2.ZERO:
		var q := p + v * (minf(dt, p.distance_to(chemin[0]) / ALLURE) if chemin.size() > 0 else dt); for g in gens(joueur): if passe <= 0. and q.distance_to(g) < .42 and q.distance_to(g) < p.distance_to(g): var e := (p - g).normalized(); q = p + (v - e * v.dot(e)) * dt # on glisse autour des gens
		if chemin.size() > 0 or libre(q) or not libre(p): p = q
		elif libre(Vector2(q.x, p.y)): p.x = q.x
		elif libre(Vector2(p.x, q.y)): p.y = q.y
		joueur.position = Vector3(p.x, 0, p.y); joueur.rotation.y = lerp_angle(joueur.rotation.y, atan2(v.x, v.y), 1 - exp(-dt * 10)); joueur.jouer("marche", .2); joueur.vitesse = ALLURE / (1.217 * joueur.hanche0 / .92)
	elif not assis and not partie.occupe():
		if joueur.clip != "parler": joueur.jouer("idle", .3)
		if but == "canape": but = ""; assis = true; place = .45; joueur.jouer("idle", .25)
		elif but == "acte": but = ""; partie.arrive()
		elif but.begins_with("voisin:"):
			var w: Voisin = voisins[but.substr(7)]; but = ""; if w.ici().distance_to(p) < 1.8: causerie.ouvrir(w)
			else: w.occupe = false
	if chemin.size() > 0 and v != Vector2.ZERO: # coince par quelqu'un : on se contente d'etre assez pres, sinon on contourne
		var fin := chemin[chemin.size() - 1]; pietine = pietine + dt if Vector2(joueur.position.x, joueur.position.z).distance_to(avant_pas) < .3 * dt else 0.; avant_pas = Vector2(joueur.position.x, joueur.position.z)
		if pietine > .5:
			pietine = 0.
			if avant_pas.distance_to(fin) < .75 and not plan.seuils.any(func(s: Vector2) -> bool: return s.distance_to(avant_pas) < .8): chemin = PackedVector2Array() # jamais au milieu d'une porte
			else:
				bouchons += 1; chemin = trouver(avant_pas, fin, joueur)
				if bouchons > 1: bouchons = 0; passe = 1.2 # toujours coince : on se faufile
	if causerie.v: var w: Voisin = causerie.v; w.vers_point(p); joueur.rotation.y = lerp_angle(joueur.rotation.y, atan2(w.position.x - p.x, w.position.z - p.y), 1 - exp(-dt * 7)); cadrer_duo(p, w)
	cadrer(1 - exp(-dr * 8))
const ALLURE := 1.7 # pas du joueur, en m/s
var portes := []
var sons: Sons
func voix(q: String, t: String) -> void: # "moi", un voisin, ou rien pour la narration
	if sons == null or not (q == "moi" or Voisin.QUI.has(q)): return
	sons.parler(locuteur(q), t, Vector3.INF, -11.)
func locuteur(q: String) -> String: return q if q != "moi" else ("homme" if joueur.p.get("genre", 0.) > .5 else "femme")
func duree_voix(q: String, t: String) -> float: return sons.duree(locuteur(q), t) if sons else 0.
func bruit(n: String, ou := Vector3.INF, vol := -10.) -> void: if sons: sons.jouer(n, ou, vol)
var pietine := 0.; var passe := 0.; var bouchons := 0; var avant_pas := Vector2.ZERO
func ecarter(p: Vector2) -> void: # on libere la place devant l'objet voulu
	for w: Voisin in voisins.values(): if w.ici().distance_to(p) < .8 and not w.occupe and not w.assise and w.place <= 0.: w.quitter_ami(); w.partir_de(p)
func mine() -> Dictionary: var m := partie.humeur(); return {sourire = .8} if m > 65 else ({sourire = .3} if m > 40 else {fache = .7})
var duo := false; var foyer_avant := Vector2.ZERO; var suivre_avant := false
func cadrer_duo(p: Vector2, w: Voisin) -> void: # la camera se met de profil, du cote le plus proche
	if not duo: duo = true; foyer_avant = foyer; suivre_avant = suivre; suivre = false; bouge = false; foyer = (p + w.ici()) / 2; var a := atan2(w.position.x - p.x, w.position.z - p.y) + PI / 2; azV = az + wrapf(a - az, -PI, PI) if absf(wrapf(a - az, -PI, PI)) < PI / 2 else az + wrapf(a + PI - az, -PI, PI); distV = 4.3
var scene_ := "" # vue fixe pendant un recit
const PLANS := {phare = [Vector3(-79, 3.5, -212), Vector3(-97, 6.5, -260), 34.], ile = [Vector3(9., 3.2, 15.), Vector3(-9.5, 7.4, -13.), 38.], ponton = [Vector3(27., 4.2, 17.), Vector3(4., 1.6, 0.), 36.], deux = [Vector3(3., 11., 14.), Vector3(-22., 10.5, -50.), 40.], bal = [Vector3(-9., .1, -111.5), Vector3(-8.2, -.9, -122.), 46.]}
var bal_: Bal
var phare_: Node3D; var faisceau: Node3D
func cadrer(k: float) -> void:
	if scene_ != "": var q: Array = PLANS[scene_]; cam.look_at_from_position(q[0], q[1]); cam.fov = q[2]; return
	cam.fov = 34
	az = lerp_angle(az, azV, k); dist = lerpf(dist, distV, k); var c := Vector3(foyer.x, 0, foyer.y)
	if joueur_vise != Vector3.INF: c = joueur_vise
	elif suivre and joueur: c = joueur.position
	if causerie.v == null and duo: # fin de conversation : la vue revient ou elle etait
		duo = false; if not bouge: foyer = foyer_avant; suivre = suivre_avant
	var f := smoothstep(8.5, 3.0, dist); var gl := 1. if partie.amenager.visible or ouverte_ and not suivre else smoothstep(14., 8., dist); vise = vise.lerp(Vector3(lerpf(2.4, c.x, gl), lerpf(.75, .80 if causerie.v else 1.15, f), lerpf(.8, c.z, gl)), k); pente = clampf(lerpf(.56, .20, f) + inclin, .10, 1.35)
	appoint.rotation = Vector3(-.75, az + .45, 0)
	cam.position = vise + Vector3(sin(az) * cos(pente), sin(pente), cos(az) * cos(pente)) * dist; cam.look_at(vise); cam.v_offset = lerpf(cam.v_offset, -dist * .10 if partie.amenager.visible else 0., k) # le panneau des travaux ne cache pas la scene
	var dv := Vector3(sin(az), 0, cos(az))
	for n: String in murs: # murs cote camera : invisibles mais ils arretent toujours la lumiere
		var w: Dictionary = murs[n]; var d: Vector3 = w.n if w.dedans[0] else -w.n; var cote: Vector3 = w.n * (1. if (vise - w.p).dot(w.n) > -.08 else -1.); var cache_mur: bool = d.dot(dv) < -.05 if w.dedans[0] != w.dedans[1] else cote.dot(dv) < -.05
		if vue_murs > 0: cache_mur = vue_murs == 2
		if w.get("etat") == cache_mur: continue
		w.etat = cache_mur
		for m: GeometryInstance3D in w.mailles + w.get("plus", []): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if cache_mur else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
var doigts := {} # doigts poses sur la scene : numero, position
func toucher(e: InputEvent) -> void: # deux doigts : glisser pour deplacer, pincer pour zoomer, pivoter pour tourner
	if e is InputEventScreenTouch:
		if e.pressed: doigts[e.index] = e.position
		else: doigts.erase(e.index)
		if doigts.size() > 1: appui = Vector2.INF; glisse = false; partie.amenager.trace_ = Vector2.INF # le premier doigt ne clique plus
	elif doigts.has(e.index):
		if doigts.size() == 2 and not partie.bloque():
			var a: Vector2 = doigts[e.index]; var b: Vector2 = doigts.values()[1 if doigts.keys()[0] == e.index else 0]; var u := a - b; var w: Vector2 = e.position - b
			if u.length() > 20. and w.length() > 20.: zoomer(pow(clampf(u.length() / w.length(), .8, 1.25), sens.zoomer)); tourner_vue(u.angle_to(w))
			pousser(-(e.position - a) / 2. * dist * .00115 * sens.deplacer)
		doigts[e.index] = e.position
func retour() -> void: # bouton retour d'Android
	if partie.recit_ouvert: return
	for on: bool in [true, false]: var x := InputEventKey.new(); x.keycode = KEY_ESCAPE; x.physical_keycode = KEY_ESCAPE; x.pressed = on; Input.parse_input_event(x)
func _input(e: InputEvent) -> void: if e is InputEventScreenTouch and not e.pressed: doigts.erase(e.index) # leve au-dessus d'un panneau
func _notification(q: int) -> void: # appel ou autre application : ces doigts ne seront peut-etre jamais releves
	if q in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]: doigts.clear(); appui = Vector2.INF; glisse = false
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch or e is InputEventScreenDrag: toucher(e); return
	if e is InputEventMouseMotion:
		var parm: float = dist * .00115 * sens.deplacer # le sol suit a peu pres la souris
		if e.button_mask & MOUSE_BUTTON_MASK_RIGHT: tourner_vue(-e.relative.x * .0032, e.relative.y * .0022)
		elif e.button_mask & MOUSE_BUTTON_MASK_MIDDLE: pousser(-e.relative * parm)
		elif e.button_mask & MOUSE_BUTTON_MASK_LEFT and appui != Vector2.INF:
			if not glisse and e.position.distance_to(appui) > (Mobile.seuil() if Mobile.actif() or doigts.size() > 0 else 8.): glisse = true
			if glisse: pousser(-e.relative * parm)
	elif e is InputEventPanGesture:
		if sens.doigts > .5: zoomer(1. + clampf(e.delta.y, -4, 4) * .010 * sens.zoomer); tourner_vue(e.delta.x * .008)
		else: pousser(e.delta.limit_length(12.) * dist * .0045 * sens.deplacer)
	elif e is InputEventMagnifyGesture: zoomer(pow(clampf(e.factor, .8, 1.25), -.8 * sens.zoomer))
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE:
			if causerie.v: causerie.fermer()
			elif partie.menu.visible: partie.menu.visible = false
			else: partie.ouvrir_systeme()
		elif e.keycode == KEY_SPACE: partie.vit(0 if partie.vitesse > 0 else 1)
		elif e.physical_keycode == KEY_1: partie.vit(1)
		elif e.physical_keycode == KEY_2: partie.vit(3)
		elif e.physical_keycode == KEY_3: partie.vit(12)
		elif e.physical_keycode == KEY_C: recentrer()
		elif e.physical_keycode == KEY_V: partie.ville.telephoner()
	elif e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP and e.pressed: zoomer(1. - .05 * sens.zoomer)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN and e.pressed: zoomer(1. + .053 * sens.zoomer)
		elif e.button_index == MOUSE_BUTTON_LEFT: # on agit au relachement, sauf si on a fait glisser la vue
			if e.pressed: appui = e.position; glisse = false
			else:
				if appui != Vector2.INF and not glisse and not e.canceled: cliquer(e.position)
				appui = Vector2.INF; glisse = false
func objet_sous(s: Vector2) -> String: # l'objet utilisable le plus proche sous la souris
	var o := cam.project_ray_origin(s); var r := cam.project_ray_normal(s); var m := 1e9; var b := ""
	for k: String in maison.objets: var h: Variant = (maison.objets[k].boite as AABB).intersects_ray(o, r); if h != null and o.distance_to(h) < m: m = o.distance_to(h); b = k
	return b
func montrer_nom(l: Label, s: Vector2, on: bool) -> void:
	var k := objet_sous(s) if on and Mobile.survole() and partie.actif and not partie.recit_ouvert and not partie.amenager.visible and not partie.menu.visible and get_viewport().gui_get_hovered_control() == null else ""; l.visible = k != ""
	if k != "": l.text = maison.objets[k].nom + (" · en panne" if partie.P.casse.has(k) else ""); l.reset_size(); l.position = s + Vector2(16, -8)
func cliquer(s: Vector2) -> void:
	if partie.amenager.visible: partie.amenager.cliquer(s); return
	if partie.menu.visible: partie.menu.visible = false; return
	if partie.bloque(): return
	var w := voisin_sous(s)
	if w:
		if w != causerie.v and partie.tout_annuler(): aborder(w)
		return
	var k := objet_sous(s)
	if k != "": causerie.fermer(); partie.ouvrir_menu(k, s); return
	var h: Variant = Plane(Vector3.UP, 0).intersects_ray(cam.project_ray_origin(s), cam.project_ray_normal(s)); if h == null: return
	if partie.tout_annuler(): causerie.fermer(); aller(Vector2(h.x, h.z))

func seance() -> void: # controle : -- --photo=/dossier
	print("pret en ", Time.get_ticks_msec(), " ms"); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var prise := func(n: String) -> void:
		for k in 14: await get_tree().process_frame
		await get_tree().process_frame; RenderingServer.force_draw(false); get_viewport().get_texture().get_image().save_png("%s/%s.png" % [photo, n])
	var vue := func(a: float, di: float) -> void: azV = a; distV = di; az = a; dist = di; for k in 4: cadrer(1.)
	await prise.call("1_jour"); var t0 := Time.get_ticks_usec(); for k in 60: await get_tree().process_frame
	print("ips jour ", 60e6 / (Time.get_ticks_usec() - t0), " fenetre ", get_viewport().get_texture().get_size())
	vue.call(.35, 3.3); await prise.call("2_perso"); joueur.position = Vector3(-1.9, 0, -1.3); var p0 := joueur.position; aller(Vector2(-1, -1.45), "canape"); t0 = Time.get_ticks_msec(); while not assis and Time.get_ticks_msec() - t0 < 5000: await get_tree().process_frame
	print("assis=", assis, " en ", Time.get_ticks_msec() - t0, " ms"); while joueur.clip != "assis" and Time.get_ticks_msec() - t0 < 12000: await get_tree().process_frame
	print("installee en ", Time.get_ticks_msec() - t0, " ms"); await get_tree().create_timer(.6).timeout
	vue.call(1.1, 3.0); await prise.call("3_cote"); vue.call(.45, 4.2); await prise.call("3_assis"); heure(true); vue.call(.72, 8.2); await prise.call("4_nuit"); eclairer(true); vue.call(.72, 8.2); var ev := func(k: Key, on: bool) -> void: var x := InputEventKey.new(); x.physical_keycode = k; x.keycode = k; x.pressed = on; Input.parse_input_event(x)
	var clic := func(q: Vector3) -> void:
		var pq := get_viewport().get_screen_transform() * cam.unproject_position(q)
		for on: bool in [true, false]: var x := InputEventMouseButton.new(); x.button_index = MOUSE_BUTTON_LEFT; x.pressed = on; x.position = pq; x.global_position = pq; Input.parse_input_event(x); await get_tree().process_frame; await get_tree().process_frame
	var a0 := joueur.position; ev.call(KEY_D, true); await get_tree().create_timer(2.9).timeout; ev.call(KEY_D, false); print("clavier : camera deplacee=", snappedf(foyer.distance_to(Vector2(a0.x, a0.z)), .01), " personnage immobile=", a0.distance_to(joueur.position) < .05); recentrer(); vue.call(.72, 8.2)
	await clic.call(Vector3(1.2, 0, 1.2)); await get_tree().create_timer(6.).timeout; print("clic sol : ecart=", snappedf(joueur.position.distance_to(Vector3(1.2, 0, 1.2)), .01))
	heure(true); t0 = Time.get_ticks_usec()
	for k in 60: await get_tree().process_frame
	print("ips nuit ", 60e6 / (Time.get_ticks_usec() - t0)); vue.call(1.2, 5.0); await prise.call("5_nuit2"); get_tree().quit()

func essai_voisins() -> void: # controle : -- --pvoisins ; images dans --sortie=
	var d := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--sortie="): d = a.trim_prefix("--sortie=")
	seed(3); fige = true; print("pret en ", Time.get_ticks_msec(), " ms"); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var prise := func(n: String) -> void: await get_tree().process_frame; RenderingServer.force_draw(false); get_viewport().get_texture().get_image().save_png("%s/%s.png" % [d, n])
	var clic := func(q: Vector2) -> void:
		for on: bool in [true, false]: var x := InputEventMouseButton.new(); x.button_index = MOUSE_BUTTON_LEFT; x.pressed = on; x.position = get_viewport().get_screen_transform() * q; x.global_position = x.position; Input.parse_input_event(x); await get_tree().process_frame
	for k in 25: await get_tree().process_frame
	var t0 := Time.get_ticks_usec(); for k in 60: await get_tree().process_frame
	print("ips a quatre ", 60e6 / (Time.get_ticks_usec() - t0)); await prise.call("v0_ensemble")
	for id: String in voisins: # portraits
		var w: Voisin = voisins[id]; var tt := w.tete() - Vector3(0, .2, 0); set_process(false); w.cligne = 9; cam.look_at_from_position(tt + Vector3(sin(w.rotation.y + .35), .06, cos(w.rotation.y + .35)) * 1.5, tt - Vector3(0, .12, 0)); await get_tree().create_timer(.4).timeout; await prise.call("v1_" + id); set_process(true)
	fige = false
	var seul := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--qui="): seul = a.trim_prefix("--qui=")
	for id: String in voisins:
		if seul != "" and id != seul: continue
		suivre = false; foyer = voisins[id].ici(); await get_tree().create_timer(1.3).timeout; foyer = voisins[id].ici(); await get_tree().create_timer(.3).timeout
		await clic.call(cam.unproject_position(voisins[id].tete() - Vector3(0, .5, 0))); var t1 := Time.get_ticks_msec(); while causerie.v == null and Time.get_ticks_msec() - t1 < 8000: await get_tree().process_frame
		print(id, " : conversation=", causerie.v != null and causerie.v.id == id, " apres ", Time.get_ticks_msec() - t1, " ms, distance ", snappedf(voisins[id].ici().distance_to(Vector2(joueur.position.x, joueur.position.z)), .01)); await get_tree().create_timer(1.1).timeout; await prise.call("v2_" + id)
		for k in 6: # tout au bouton : presentations puis un sujet
			var b: Button = null; for x: Button in causerie.choix.get_children(): if x.text in ["Continuer", "Joli costume. On peut discuter ?"]: b = x
			if b == null: break
			await clic.call(b.get_global_rect().get_center()); await get_tree().process_frame; await get_tree().process_frame
		var av: int = causerie.S.rel[id]; for x: Button in causerie.choix.get_children(): if x.text.begins_with("Parler musique"): await clic.call(x.get_global_rect().get_center()); break
		await get_tree().create_timer(1.9).timeout; print("   ", causerie.dit.text, "  >  ", causerie.texte.text, "  choix : ", causerie.choix.get_children().map(func(x: Button) -> String: return x.text)); await prise.call("v2b_" + id)
		for tour in 2:
			if causerie.choix.get_child_count() > 0 and causerie.choix.get_child(causerie.choix.get_child_count() - 1).text != "Au revoir": await clic.call((causerie.choix.get_child(0) as Button).get_global_rect().get_center())
			await get_tree().create_timer(4.8).timeout
		print("   musique : amitie ", av, " -> ", causerie.S.rel[id], ", replique : ", causerie.texte.text); await prise.call("v3_" + id)
		for x: Button in causerie.choix.get_children(): if x.text == "Au revoir": await clic.call(x.get_global_rect().get_center()); break
		await get_tree().process_frame; print("   fermee=", causerie.v == null, " libre=", not voisins[id].occupe)
	if seul != "": print("sauvegarde : ", FileAccess.get_file_as_string(causerie.fichier())); get_tree().quit(); return
	print("sauvegarde : ", FileAccess.get_file_as_string(causerie.fichier())); Engine.time_scale = 6.; var lieux := {}; var actes := {}; var serre := 9.; t0 = Time.get_ticks_msec() # vie autonome acceleree : 2 minutes de jeu
	while Time.get_ticks_msec() - t0 < 20000:
		await get_tree().process_frame
		for w: Voisin in voisins.values():
			lieux.get_or_add(w.id, {})[Vector2i(w.ici() / .6)] = 1; actes[w.id + ":" + ("bavarde" if w.ami else w.clip)] = 1; if not w.assise and w.place <= 0. and w.clip not in UNES and not libre(w.ici()): actes[w.id + ":PRES_MEUBLE"] = snapped(w.ici(), Vector2(.01, .01))
			for g in gens(w): serre = minf(serre, g.distance_to(w.ici()))
	print("actes : ", actes.keys(), actes.values().filter(func(x: Variant) -> bool: return x is Vector2), " cases visitees : ", lieux.values().map(func(x: Dictionary) -> int: return x.size()), " plus petit ecart ", snappedf(serre, .01)); Engine.time_scale = 1.; await get_tree().create_timer(.5).timeout; await prise.call("v4_apres"); get_tree().quit()
var foyer := Vector2(.95, .55); var suivre := false; var inclin := 0.; var glisse := false; var appui := Vector2.INF; var bouge := false
const REGLAGES := "user://reglages.json"; var sens := {deplacer = 1., tourner = 1., zoomer = 1., doigts = 0., musique = .8, effets = 1., voix = 1., ambiance = 1., parlees = 1., qualite = 0.}
func ajuster() -> void: Qualite.vue(get_viewport(), Qualite.niveau(sens))
func _exit_tree() -> void: Habits.recevoir(); Qualite.sortir()
func lire_reglages() -> void:
	var o: Variant = JSON.parse_string(FileAccess.get_file_as_string(REGLAGES)) if FileAccess.file_exists(REGLAGES) else null
	if o is Dictionary: for k: String in sens: if typeof(o.get(k)) == TYPE_FLOAT: sens[k] = clampf(o[k], 0., 3.)
func pousser(v: Vector2) -> void: # v en metres, dans le repere de l'ecran
	if v == Vector2.ZERO: return
	if suivre or not ouverte_: foyer = Vector2(vise.x, vise.z) # on part de ce qu'on voit : la vue ne saute pas
	suivre = false; ouverte_ = true; bouge = true; foyer = (foyer + v.rotated(-az)).clamp(Vector2(-10, -11), Vector2(15, 12))
func zoomer(k: float) -> void: distV = clampf(distV * k, 2.6, 16.)
func tourner_vue(a: float, b := 0.) -> void: azV += a * sens.tourner; inclin = clampf(inclin + b * sens.tourner, -.25, .75)
var ouverte_ := false # la vue a ete deplacee a la main : meme de loin, elle reste ou on l'a mise
func recentrer() -> void: suivre = true; ouverte_ = false; inclin = 0.; distV = clampf(distV, 4., 9.)
func deplacer_camera(dr: float) -> void: # ZQSD ou fleches : la camera ; A et E : tourner ; R et F : zoomer
	if partie.bloque() or fige and photo == "": return
	var d := Vector2.ZERO; for k: Array in [[KEY_A, -1, 0], [KEY_D, 1, 0], [KEY_W, 0, -1], [KEY_S, 0, 1]]: if Input.is_physical_key_pressed(k[0]): d += Vector2(k[1], k[2])
	for k: Array in [[KEY_LEFT, -1, 0], [KEY_RIGHT, 1, 0], [KEY_UP, 0, -1], [KEY_DOWN, 0, 1]]: if Input.is_key_pressed(k[0]): d += Vector2(k[1], k[2])
	elan = elan.lerp(d.limit_length(1.), 1 - exp(-dr * 9)); if elan.length() > .01: pousser(elan * dr * (1.2 + dist * .42) * sens.deplacer)
	var t := float(Input.is_physical_key_pressed(KEY_E)) - float(Input.is_physical_key_pressed(KEY_Q)); if t != 0.: tourner_vue(t * dr * 1.3)
	var z := float(Input.is_physical_key_pressed(KEY_F)) - float(Input.is_physical_key_pressed(KEY_R)); if z != 0.: zoomer(1. + z * dr * .9 * sens.zoomer)
var elan := Vector2.ZERO
const UNES := ["assoir", "lever"]
func essai_plans() -> void: # controle : -- --pplans --sortie= : vues de chaque piece
	var d := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--sortie="): d = a.trim_prefix("--sortie=")
	fige = true; cadre_aide.visible = false; print("pret en ", Time.get_ticks_msec(), " ms")
	for q: Array in [["p_maison", Vector3(2.4, 0, 1), .72, 14.], ["p_cuisine", Vector3(4.9, 0, -1.3), .6, 5.4], ["p_bains", Vector3(7.6, 0, -1.2), -.5, 4.8], ["p_chambre", Vector3(6.1, 0, 1.6), .5, 6.], ["p_jardin", Vector3(1.6, 0, 4.9), .3, 8.], ["p_salon", Vector3(.95, 0, .55), .72, 8.2]]:
		joueur.position = q[1]; azV = q[2]; az = q[2]; dist = q[3]; distV = q[3]; for k in 6: cadrer(1.)
		await get_tree().create_timer(.35).timeout; await get_tree().process_frame; RenderingServer.force_draw(false); get_viewport().get_texture().get_image().save_png("%s/%s.png" % [d, q[0]])
	get_tree().quit()
func essai_fond() -> void: # -- --pfond --sortie= : fabrique des images pour l'ecran titre
	var d := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--sortie="): d = a.trim_prefix("--sortie=")
	while partie.recit_ouvert: partie.suite_recit()
	partie.visible = false; causerie.visible = false; visites.visible = false; joueur.visible = false; for w: Voisin in voisins.values(): w.visible = false
	for q: Array in [["titre", 21.3, .55, 8.2, Vector2(-3.1, .7), -.17]]:
		partie.vit(0); partie.P.t = q[1] * 60; foyer = q[4]; joueur_vise = Vector3(q[4].x, 0, q[4].y); azV = q[2]; az = q[2]; distV = q[3]; dist = q[3]; inclin = q[5]; for k in 8: cadrer(1.)
		await get_tree().create_timer(2.5, true, false, true).timeout; for k in 8: cadrer(1.)
		repere_off(); await get_tree().process_frame; RenderingServer.force_draw(false); get_viewport().get_texture().get_image().save_png("%s/f_%s.png" % [d, q[0]])
	get_tree().quit()
func repere_off() -> void: partie.repere.visible = false
func essai_partie() -> void: # controle : -- --ppartie --sortie= [--moitie=0|1] : chaque objet, avec de vrais clics
	var d := ""; var mo := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sortie="): d = a.trim_prefix("--sortie=")
		if a.begins_with("--moitie="): mo = int(a.trim_prefix("--moitie="))
	var prise := func(n: String) -> void: await get_tree().process_frame; RenderingServer.force_draw(false); get_viewport().get_texture().get_image().save_png("%s/%s.png" % [d, n])
	var clic := func(q: Vector2) -> void:
		for on: bool in [true, false]: var x := InputEventMouseButton.new(); x.button_index = MOUSE_BUTTON_LEFT; x.pressed = on; x.position = get_viewport().get_screen_transform() * q; x.global_position = x.position; Input.parse_input_event(x); await get_tree().process_frame
	seed(4); print("pret en ", Time.get_ticks_msec(), " ms"); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); await get_tree().create_timer(.8).timeout; if mo == 0: await prise.call("j_intro")
	for k in 6:
		if not partie.recit_ouvert: break
		for b: Button in partie.voile.find_children("*", "Button", true, false): await clic.call(b.get_global_rect().get_center())
	print("intro fermee=", not partie.recit_ouvert); var TT := [[["boite", "Lire la lettre d’Odette"], ["mirabellier", "Cueillir et vendre les fruits"], ["radio", "Écouter Radio Quai, accordéon"]], [["frigo", "Grignoter des restes"], ["gaziniere", "Cuisiner un bon plat"], ["evier", "Laver la vaisselle"], ["bureau", "Écrire un article"]], [["wc", "Utiliser les toilettes"], ["douche", "Prendre une douche"], ["lavabo", "Se parler avec assurance"], ["biblio", "Lire un roman de gare"]], [["canape", "Se détendre"], ["lit", "Faire la sieste"], ["telephone", "Appeler un proche"]], [], []]; var T: Array = TT[mo]
	partie.P.argent = 200
	for q: Array in T:
		for k: String in partie.P.b: partie.P.b[k] = 60.
		partie.menu.visible = false; azV = {"lit": .5, "bureau": .4, "boite": .3, "mirabellier": .3, "radio": 1.1, "telephone": -.6}.get(q[0], -.35); distV = 7.5; await get_tree().create_timer(.9).timeout
		var c: Vector3 = (maison.objets[q[0]].boite as AABB).get_center(); joueur_vise = c; await get_tree().create_timer(.7).timeout; var s := cam.unproject_position(c); await clic.call(s); var clique: bool = partie.menu.visible
		if not clique: print("   PAS DE MENU sur ", q[0], " sous=", objet_sous(s), " voisin=", voisin_sous(s)); partie.ouvrir_menu(q[0], Vector2(500, 300))
		for k in 3: await get_tree().process_frame
		if q[0] == "gaziniere": await prise.call("j_menu")
		var vu := false; for b: Button in partie.menul.find_children("*", "Button", true, false): if b.text.begins_with(q[1]): vu = not b.disabled; await clic.call(b.get_global_rect().get_center()); break
		joueur_vise = Vector3.INF; var t0 := Time.get_ticks_msec(); while not partie.occupe() and Time.get_ticks_msec() - t0 < 14000: await get_tree().process_frame
		var ecart: float = Vector2(joueur.position.x, joueur.position.z).distance_to(maison.objets[q[0]].acces) if maison.objets.has(q[0]) else -1.; print(q[0], " : menu=", clique, " bouton=", vu, " commence=", partie.occupe(), " en ", Time.get_ticks_msec() - t0, " ms, ecart ", snappedf(ecart, .01))
		await get_tree().create_timer(2.6 if partie.occupe() and partie.act.a.pose == "assis" else 1.1).timeout; distV = 4.2; await get_tree().create_timer(.7).timeout; await prise.call("k_" + q[0]); partie.vit(12); t0 = Time.get_ticks_msec(); while (partie.occupe() or not partie.act.is_empty() or not partie.file.is_empty()) and Time.get_ticks_msec() - t0 < 14000: await get_tree().process_frame
		partie.vit(1); print("   finie=", partie.act.is_empty(), " en ", Time.get_ticks_msec() - t0, " ms, besoins ", partie.P.b.values().map(func(x: float) -> int: return int(x)), " argent ", partie.P.argent, " mission ", partie.mission()); while partie.recit_ouvert: partie.suite_recit()
	if mo == 4: fin_essai_travail(prise)
	elif mo == 5: fin_essai_nuit(prise)
	else: get_tree().quit()
var joueur_vise := Vector3.INF
func fin_essai_travail(prise: Callable) -> void:
	partie.P.f.lettre = 1; partie.P.m = 2; for k: String in partie.P.b: partie.P.b[k] = 70.
	partie.embaucher("gazette"); partie.P.job.jour = -1; partie.P.t = 1440 + 8 * 60 + 59.; var parti := false; var t0 := Time.get_ticks_msec(); var a0: int = partie.P.argent
	while Time.get_ticks_msec() - t0 < 25000 and not (parti and joueur.visible): 
		parti = parti or not joueur.visible
		if partie.vitesse == 1 and partie.travaille(): partie.vit(12)
		await get_tree().process_frame
	print("travail : parti=", parti, " revenu=", joueur.visible, " paie=", partie.P.argent - a0, " heure ", snappedf(partie.heure(), .01), " perf ", partie.P.job.get("perf"), " vitesse ", partie.vitesse); while partie.recit_ouvert: partie.suite_recit()
	azV = .72; distV = 12; await get_tree().create_timer(1.5).timeout; await prise.call("j_jardin")
	partie.enfiler("frigo", "Grignoter des restes"); partie.enfiler("lit", "Dormir"); await get_tree().create_timer(1.).timeout; var n := partie.file.size(); partie.tout_annuler(); await get_tree().process_frame; await get_tree().process_frame; print("file avant ", n, " apres annulation ", partie.file.size(), " action=", partie.act)
	partie.P.m = 4; partie.P.argent = 500; causerie.S.vu.regis = 1; print("indice : ", visites.indice().strip_edges(), " cible ", partie.cible()); visites.maintenant("regis"); await get_tree().create_timer(.3).timeout; aborder(voisins.regis); t0 = Time.get_ticks_msec(); while causerie.v == null and Time.get_ticks_msec() - t0 < 12000: await get_tree().process_frame
	print("regis : conversation=", causerie.v != null, " echeance=", partie.P.f.get("du")); await get_tree().create_timer(.6).timeout; await prise.call("j_taxe")
	for k in 3:
		for b: Button in causerie.choix.get_children(): if b.text.begins_with("Payer la taxe") or b.text == "Continuer": b.pressed.emit(); break
		await get_tree().process_frame; await get_tree().process_frame
	await get_tree().create_timer(.5).timeout; print("taxe payee=", partie.P.f.has("taxe"), " argent ", partie.P.argent, " mission ", partie.mission()); while partie.recit_ouvert: partie.suite_recit()
	partie.sauver(); var c2 := Causerie.new(); var p2 := Partie.new(); var s2 := {partie = p2}; var lu: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(causerie.fichier())); p2.lire(lu.p); print("relecture : mission ", p2.P.m == partie.P.m, " argent ", p2.P.argent == partie.P.argent, " heure ", absf(p2.P.t - partie.P.t) < .01, " metier ", p2.P.job.id, " comp ", p2.P.comp == partie.P.comp, " position ", p2.P.pos); c2.free(); p2.free(); s2.clear(); get_tree().quit()
func fin_essai_nuit(prise: Callable) -> void:
	partie.P.t = 20.6 * 60; azV = .72; distV = 9; await get_tree().create_timer(2.).timeout; await prise.call("j_soir"); partie.P.t = 23 * 60.; partie.vit(12); await get_tree().create_timer(80.).timeout; print("nuit : voisins partis=", voisins.values().map(func(v: Voisin) -> bool: return v.absent), " lampes=", allume); await prise.call("j_nuit")
	partie.vit(1); partie.P.t = 1440 + 7 * 60. + 5; await get_tree().create_timer(4.).timeout; print("matin : maison vide=", voisins.values().map(func(v: Voisin) -> bool: return not visites.chez(v.id))); var t0 := Time.get_ticks_usec(); for k in 90: await get_tree().process_frame
	print("ips ", 90e6 / (Time.get_ticks_usec() - t0)); get_tree().quit()
func essai_camera() -> void: # controle : -- --pcamera --sortie= : vue, menu et sauvegardes, avec de vrais evenements
	var d := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--sortie="): d = a.trim_prefix("--sortie=")
	var T := get_viewport().get_screen_transform(); var prise := func(n: String) -> void: await get_tree().process_frame; RenderingServer.force_draw(false); get_viewport().get_texture().get_image().save_png("%s/%s.png" % [d, n])
	var bout := func(q: Vector2, b: MouseButton, on: bool) -> void: var x := InputEventMouseButton.new(); x.button_index = b; x.pressed = on; x.position = T * q; x.global_position = x.position; Input.parse_input_event(x); await get_tree().process_frame
	var glis := func(q: Vector2, r: Vector2, m: int) -> void: var x := InputEventMouseMotion.new(); x.button_mask = m; x.position = T * q; x.global_position = x.position; x.relative = T.basis_xform(r); Input.parse_input_event(x); await get_tree().process_frame
	var touche_ := func(k: Key, on: bool) -> void: var x := InputEventKey.new(); x.physical_keycode = k; x.keycode = k; x.pressed = on; Input.parse_input_event(x); await get_tree().process_frame
	var presser := func(t: String) -> bool:
		await get_tree().process_frame; await get_tree().process_frame
		for b: Button in partie.systeme.find_children("*", "Button", true, false):
			if b.text.begins_with(t) and b.is_visible_in_tree(): var c := b.get_global_rect().get_center(); await bout.call(c, MOUSE_BUTTON_LEFT, true); await bout.call(c, MOUSE_BUTTON_LEFT, false); return true
		print("   BOUTON ABSENT ", t); return false
	await get_tree().create_timer(1., true, false, true).timeout; while partie.recit_ouvert: partie.suite_recit()
	var tour := Engine.get_meta("tour", 0) as int; Engine.set_meta("tour", tour + 1)
	if tour == 1: print("apres chargement : argent ", partie.P.argent, " (doit etre 111), tenue ", joueur.p.tenue); await prise.call("m_fin"); get_tree().quit(); return
	var j0 := joueur.position; var f0 := foyer; await touche_.call(KEY_D, true); await get_tree().create_timer(1., true, false, true).timeout; await touche_.call(KEY_D, false); await get_tree().create_timer(.4, true, false, true).timeout; print("touche D 1 s : vue ", snappedf(foyer.distance_to(f0), .01), " m, personnage ", snappedf(joueur.position.distance_to(j0), .01))
	var a0 := azV; await touche_.call(KEY_E, true); await get_tree().create_timer(1., true, false, true).timeout; await touche_.call(KEY_E, false); print("touche E 1 s : rotation ", roundi(rad_to_deg(azV - a0)), " degres")
	a0 = azV; await bout.call(Vector2(700, 400), MOUSE_BUTTON_RIGHT, true); for k in 10: await glis.call(Vector2(700 + k * 20, 400), Vector2(20, 0), MOUSE_BUTTON_MASK_RIGHT)
	await bout.call(Vector2(900, 400), MOUSE_BUTTON_RIGHT, false); print("clic droit glisse 200 px : ", roundi(rad_to_deg(azV - a0)), " degres")
	f0 = foyer; await bout.call(Vector2(700, 400), MOUSE_BUTTON_LEFT, true); for k in 10: await glis.call(Vector2(700 + k * 20, 400), Vector2(20, 0), MOUSE_BUTTON_MASK_LEFT)
	await bout.call(Vector2(900, 400), MOUSE_BUTTON_LEFT, false); print("glisser 200 px : vue ", snappedf(foyer.distance_to(f0), .01), " m, marche=", chemin.size() > 0, " menu=", partie.menu.visible)
	var d0 := distV; for k in 5: await bout.call(Vector2(700, 400), MOUSE_BUTTON_WHEEL_UP, true)
	print("5 crans de molette : ", snappedf(distV / d0, .01)); d0 = distV; f0 = foyer; for k in 10: var x := InputEventPanGesture.new(); x.position = T * Vector2(700, 400); x.delta = Vector2(0, 3); Input.parse_input_event(x); await get_tree().process_frame
	print("trackpad 10 x 3 : vue ", snappedf(foyer.distance_to(f0), .01), " m, zoom ", snappedf(distV / d0, .01)); await touche_.call(KEY_C, true); await touche_.call(KEY_C, false); await get_tree().create_timer(.8, true, false, true).timeout; print("C : ecart vue personnage ", snappedf(Vector2(vise.x, vise.z).distance_to(Vector2(joueur.position.x, joueur.position.z)), .01))
	partie.P.argent = 111; await touche_.call(KEY_ESCAPE, true); await touche_.call(KEY_ESCAPE, false); await get_tree().create_timer(.3, true, false, true).timeout; print("echap : menu=", partie.systeme.visible); await prise.call("m_menu"); var t0: float = partie.P.t; await get_tree().create_timer(.5, true, false, true).timeout; print("temps arrete=", t0 == partie.P.t)
	await presser.call("Réglages"); await get_tree().create_timer(.2, true, false, true).timeout; await prise.call("m_reglages"); await presser.call("Retour"); await presser.call("Sauvegarder"); await presser.call("Emplacement 1"); await get_tree().create_timer(.2, true, false, true).timeout; await prise.call("m_sauver"); print("fichier ecrit=", FileAccess.file_exists(Systeme.fichier(1)), " ", Systeme.fichier(1)); await presser.call("Retour"); await presser.call("Reprendre"); print("reprise=", not partie.systeme.visible, " vitesse ", partie.vitesse)
	partie.P.argent = 5; await touche_.call(KEY_ESCAPE, true); await touche_.call(KEY_ESCAPE, false); await presser.call("Charger"); await presser.call("Emplacement 1")
func essai_objets() -> void: # controle : -- --pobjets --sortie= [--volet=0|1] : s'asseoir pour lire, regarder, manger ; vaisselle, annulation, vieille partie
	var d := ""; var volet := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sortie="): d = a.trim_prefix("--sortie=")
		if a.begins_with("--volet="): volet = int(a.trim_prefix("--volet="))
	var prise := func(n: String) -> void: await get_tree().process_frame; RenderingServer.force_draw(false); get_viewport().get_texture().get_image().save_png("%s/%s.png" % [d, n])
	await get_tree().create_timer(.5).timeout
	while partie.recit_ouvert: partie.suite_recit()
	fige = true; suivre = true; distV = 3.6; partie.P.argent = 500; var e := partie.etapes
	for w: Voisin in voisins.values(): w.lever_si(); w.position = Vector3(6. + QUI_[w.id], 0, 4.6)
	var etat_ := func(n: String) -> void: print(n, " : etat=", partie.act.get("etat", "-"), " lieu=", partie.act.get("lieu", "-"), " assis=", assis, " main=", partie.P.main.get("k", "-"), " traces=", partie.P.traces.map(func(t: Dictionary) -> String: return "%s@%s y%.2f" % [t.k, e.meuble(int(t.u)).get("id", "sol"), t.y]), " vaisselle=", partie.P.vaisselle, " faim=", int(partie.P.b.faim), " fun=", int(partie.P.b.fun), " file=", partie.file.size(), " ", snappedf(partie.ordre(), .1))
	var jusque := func(f: Callable, s := 20.) -> bool:
		var t0 := Time.get_ticks_msec()
		while not f.call():
			if Time.get_ticks_msec() - t0 > s * 1000.: print("   DELAI"); return false
			await get_tree().process_frame
		return true
	var faire_ := func(o: String, nom: String, vue := .4, photo_ := "") -> void: # va au bout, avec une image au milieu
		for k: String in partie.P.b: partie.P.b[k] = 50.
		partie.enfiler(o, nom); azV = vue; await jusque.call(func() -> bool: return partie.occupe() and partie.act.nom == nom)
		if photo_ != "": await get_tree().create_timer(5.).timeout; await prise.call(photo_)
		etat_.call("  pendant " + nom); partie.vit(12); await jusque.call(func() -> bool: return partie.act.is_empty() or partie.act.nom != nom); partie.vit(1); partie.vitesse = 1; etat_.call("  apres " + nom); await get_tree().create_timer(.4).timeout
	var fini := func() -> bool: return partie.act.is_empty() and partie.file.is_empty()
	if volet == 3: etat_.call("partie rechargee"); partie.sauver(); await prise.call("o16_vieille"); get_tree().quit(); return
	if volet == 0:
		await faire_.call("biblio", "Lire un roman de gare", .5, "o1_lire"); azV = .5; await get_tree().create_timer(1.).timeout; await prise.call("o1b_livre")
		await faire_.call("frigo", "Grignoter des restes", 2.4, "o2_table"); await get_tree().create_timer(3.).timeout; await prise.call("o2b_assiette")
		partie.P.meubles.append({u = 501, id = "tele", x = -1., z = 2.35, r = PI}); partie.amenager.installer(); await faire_.call("m_501", "Regarder la télévision", 2.5, "o3_tele")
		voisins.gus.position = Vector3(5.32, 0, -.76); voisins.gus.assise = true; await faire_.call("frigo", "Grignoter des restes", .5, "o4_canape"); voisins.gus.assise = false; voisins.gus.position = Vector3(6., 0, 4.6); await get_tree().create_timer(.8).timeout; await prise.call("o4b_tablebasse")
		print("  un ordre de tout laver"); await faire_.call("evier", "Laver la vaisselle", 0., "o5_laver")
	elif volet == 1:
		partie.enfiler("frigo", "Grignoter des restes"); await jusque.call(func() -> bool: return partie.P.main.get("k", "") == "plat"); await get_tree().create_timer(.5).timeout; await prise.call("o6_porter")
		partie.sauver(); var p2 := Partie.new(); p2.lire(JSON.parse_string(FileAccess.get_file_as_string(causerie.fichier())).p); print("  relu en portant : main=", p2.P.main.get("k", ""), " traces ", p2.P.traces.size()); p2.free()
		partie.tout_annuler(); etat_.call("  annule en portant")
		var k: String = maison.objets.keys().filter(func(x: String) -> bool: return x.begins_with("trace_")).back(); partie.P.b.faim = 40.; partie.enfiler(k, "Manger ton plat"); await jusque.call(func() -> bool: return partie.occupe()); partie.act.t = 7.5; partie.tout_annuler(); etat_.call("  annule a moitie mange"); await get_tree().create_timer(.8).timeout; await prise.call("o7_annule")
		k = maison.objets.keys().filter(func(x: String) -> bool: return x.begins_with("trace_")).back(); await faire_.call(k, "Manger ton plat")
		k = maison.objets.keys().filter(func(x: String) -> bool: return x.begins_with("trace_")).back(); print("  menu ", partie.actions(k).map(func(a: Dictionary) -> String: return a.nom + " " + a.si)); await faire_.call(k, "Débarrasser et laver")
		partie.P.comp.cuisine = 1500.; partie.enfiler("gaziniere", "Cuisiner un bon plat"); partie.vit(12); await jusque.call(func() -> bool: return partie.occupe() and partie.act.nom == "Manger ton plat"); partie.vit(1); partie.vitesse = 1; await get_tree().create_timer(5.).timeout; await prise.call("o8_repas"); partie.vit(12); await jusque.call(fini); partie.vit(1); partie.vitesse = 1; etat_.call("  cuisine puis mange")
		var am := partie.amenager; am.ouvrir(); var ro: Dictionary = partie.P.meubles.filter(func(m: Dictionary) -> bool: return m.id == "ronde")[0]; am.prendre(ro); print("  table en main, traces visibles ", partie.ombres.keys()); am.poser("ronde", Vector2(5.98, -1.1), 0.); etat_.call("  table deplacee " + str(partie.P.traces.map(func(t: Dictionary) -> Vector2: return Vector2(t.x, t.z)))); am.prendre(partie.P.meubles.filter(func(m: Dictionary) -> bool: return m.id == "ronde")[0]); am.vendre(); etat_.call("  table vendue"); am.defaire(); etat_.call("  vente annulee"); am.fermer(); await get_tree().create_timer(1.5).timeout
		var n: int = partie.P.meubles.size(); partie.P.meubles = partie.P.meubles.filter(func(m: Dictionary) -> bool: return not m.id in ["canape", "bergere", "chaise"]); am.installer(); print("  sans siege, ", n - partie.P.meubles.size(), " otes"); await faire_.call("biblio", "Lire un roman de gare", .5, "o9_debout"); await jusque.call(fini); etat_.call("  livre pose ou rendu"); await faire_.call("frigo", "Grignoter des restes", .5, "o10_debout")
		var q := Partie.new(); q.lire({vaisselle = 3, plat = 60., t = 900., meubles = [], argent = 5}); print("  vieille partie : ", q.P.traces.map(func(t: Dictionary) -> String: return "%s u%d %.2f,%.2f,%.2f" % [t.k, t.u, t.x, t.y, t.z]), " plat ", q.P.plat); q.free()
	else: # traces au jardin et au sol, radio, siege pris en route, tout debarrasser
		partie.P.f.station = 1; await faire_.call("radio", "S’installer pour écouter", 1.2, "o11_radio")
		partie.enfiler("biblio", "Lire un roman de gare"); await jusque.call(func() -> bool: return partie.act.get("siege", false)); var l0: String = partie.act.lieu; voisins.lila.position = Vector3(maison.objets[l0].assise[0].x, 0, maison.objets[l0].assise[0].z); voisins.lila.assise = true; await jusque.call(func() -> bool: return partie.occupe()); print("  siege pris en route : ", l0, " -> ", partie.act.lieu, " ", partie.act.a.pose); partie.tout_annuler(); voisins.lila.assise = false; voisins.lila.position = Vector3(7., 0, 4.6)
		for q: Array in [[Vector2(-2., 1.6), false], [Vector2(1.4, 4.2), false], [Vector2(5.6, 2.4), false], [Vector2(-1., -1.4), true]]: e.deposer({k = "assiette"}, e.surface(q[0]) if q[1] else {}, q[0])
		e.montrer(); partie.decors(); etat_.call("  quatre assiettes"); foyer = Vector2(2., 1.); suivre = false; distV = 9.; await get_tree().create_timer(1.2).timeout; await prise.call("o12_semees"); suivre = true; distV = 4.
		var k: String = maison.objets.keys().filter(func(x: String) -> bool: return x.begins_with("trace_") and maison.objets[x].nom == "Assiette sale").back(); partie.enfiler(k, "Tout débarrasser et laver"); partie.vit(3); await jusque.call(func() -> bool: return partie.P.main.get("l", []).size() >= 3); await prise.call("o13_pile"); partie.vit(1); partie.vitesse = 1; azV = joueur.rotation.y + .6; for k_ in 3: await get_tree().create_timer(.7).timeout; print("  pile a ", snappedf(e.tenu.global_position.distance_to(joueur.global_position + Vector3(0, 1., 0)), .01), " m du corps, geste ", joueur.geste); await prise.call("o13_pile%d" % k_)
		partie.vit(3); await jusque.call(func() -> bool: return partie.occupe(), 25.); etat_.call("  a l'evier"); partie.vit(12); await jusque.call(fini); etat_.call("  tout lave")
		partie.P.meubles.append({u = 502, id = "barbecue", x = 4.4, z = 3.9, r = 0.}); partie.P.meubles.append({u = 503, id = "banc", x = 5.6, z = 4.2, r = 0.}); partie.P.meubles.append({u = 504, id = "piano", x = 2.6, z = 2.2, r = PI}); partie.P.meubles.append({u = 505, id = "gnome", x = 0., z = 4., r = 0.}); partie.amenager.installer(); await faire_.call("m_502", "Faire des grillades"); await jusque.call(func() -> bool: return partie.occupe() and partie.act.nom == "Manger ton plat"); azV = .3; await get_tree().create_timer(5.).timeout; await prise.call("o14_jardin"); partie.vit(12); await jusque.call(fini); partie.vit(1); partie.vitesse = 1; etat_.call("  grillades mangees")
		await faire_.call("m_505", "Arroser le gnome", .5, "o15_arrosoir")
	get_tree().quit()
func essai_portes() -> void: # controle : -- --pportes --sortie=
	var d := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--sortie="): d = a.trim_prefix("--sortie=")
	var prise := func(n: String) -> void: await get_tree().process_frame; RenderingServer.force_draw(false); get_viewport().get_texture().get_image().save_png("%s/%s.png" % [d, n])
	await get_tree().create_timer(.5).timeout; while partie.recit_ouvert: partie.suite_recit()
	suivre = true; for w: Voisin in voisins.values(): w.position = Vector3(-2.5, 0, 4 + QUI_[w.id])
	fige = true; azV = -.45; distV = 5.; var k := 0
	for q: Vector2 in [Vector2(4.6, -1.3), Vector2(2.6, -1.2), Vector2(2.6, 1.45), Vector2(5.8, 1.65), Vector2(7.7, -1.2), Vector2(7., .8), Vector2(1.2, 1.5), Vector2(1.5, 4.3)]:
		aller(q); var mx := 0.; var t0 := Time.get_ticks_msec(); var pris := false
		while chemin.size() > 0 and Time.get_ticks_msec() - t0 < 9000:
			var o: float = portes.map(func(p: Porte) -> float: return absf(p.angle)).max(); mx = maxf(mx, o); if o > 1.2 and not pris: pris = true; k += 1; await prise.call("d%d" % k)
			await get_tree().process_frame
		print("vers ", q, " : ouverture max ", snappedf(mx, .01), " arrive=", Vector2(joueur.position.x, joueur.position.z).distance_to(q) < .3)
	aller(Vector2(3.4, 5.)); await get_tree().create_timer(3.).timeout; print("refermees=", portes.all(func(p: Porte) -> bool: return absf(p.angle) < .05), " nombre ", portes.size()); get_tree().quit()
const QUI_ := {gus = 0, lila = 1, regis = 2}
func essai_sons() -> void: # controle : -- --psons --sortie= : enregistre ce que le jeu fait entendre
	var d := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--sortie="): d = a.trim_prefix("--sortie=")
	var en := AudioEffectRecord.new(); AudioServer.add_bus_effect(0, en); await get_tree().create_timer(.4).timeout; while partie.recit_ouvert: partie.suite_recit()
	var mesure := func(n: String, s: float) -> void:
		var mx := {}; var t0 := Time.get_ticks_msec(); while Time.get_ticks_msec() - t0 < s * 1000: await get_tree().process_frame; for i in AudioServer.bus_count: mx[AudioServer.get_bus_name(i)] = maxf(mx.get(AudioServer.get_bus_name(i), -99.), AudioServer.get_bus_peak_volume_left_db(i, 0))
		print(n.rpad(26), mx.keys().map(func(k: StringName) -> String: return "%s %d" % [k, mx[k]]), "  sons actifs ", sons.get_child_count())
	en.set_recording_active(true); await mesure.call("ambiance seule", 1.5); aller(Vector2(4.7, -1.3)); await mesure.call("marche et porte", 5.)
	for q: Array in [["gaziniere", "Cuisiner un bon plat"], ["douche", "Prendre une douche"], ["bureau", "Écrire un article"], ["biblio", "Lire un roman de gare"], ["radio", "Écouter Radio Noyau 98.7"]]:
		partie.file.clear(); partie.act = {}; var o: Dictionary = maison.objets[q[0]]; joueur.position = Vector3(o.acces.x, 0, o.acces.y); partie.P.argent = 100; partie.enfiler(q[0], q[1]); partie.lancer(); chemin = PackedVector2Array(); but = ""; partie.arrive(); await mesure.call(q[1], 3.); partie.finir(q[0] == "radio"); await get_tree().create_timer(.2).timeout
	await mesure.call("radio", 4.); voix("gus", "En 1987. Une valse. Le plancher ne s’en est jamais remis."); await mesure.call("voix de Gus", 2.); voix("lila", "Celle qui te fait rater ton arrêt. Si tu descends au bon endroit, elle était moyenne."); await mesure.call("voix de Lila", 2.)
	partie.son("mission", -8.); await mesure.call("mission", 1.8); partie.P.t += 13 * 60.; await mesure.call("nuit", 2.); en.set_recording_active(false); en.get_recording().save_to_wav(d + "/partie.wav"); get_tree().quit()
func essai_meubles() -> void: # controle : -- --pmeubles --sortie= : achat, pose, usage, vente, incendie
	var d := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--sortie="): d = a.trim_prefix("--sortie=")
	var prise := func(n: String) -> void: await get_tree().process_frame; RenderingServer.force_draw(false); get_viewport().get_texture().get_image().save_png("%s/%s.png" % [d, n])
	var clic := func(q: Vector2) -> void:
		for on: bool in [true, false]: var x := InputEventMouseButton.new(); x.button_index = MOUSE_BUTTON_LEFT; x.pressed = on; x.position = get_viewport().get_screen_transform() * q; x.global_position = x.position; Input.parse_input_event(x); await get_tree().process_frame
	await get_tree().create_timer(.4).timeout; while partie.recit_ouvert: partie.suite_recit()
	fige = true; var am := partie.amenager; partie.P.argent = 5000; partie.P.meubles = Meubles.depart(); am.installer(); am.ouvrir(); foyer = Vector2(-.5, .8); distV = 7.5; azV = .3; await get_tree().create_timer(1.2, true, false, true).timeout; await prise.call("a1_catalogue")
	# une pose a la souris, puis deplacement et vente
	print("visee ", cam.unproject_position(Vector3(.5, 0, .5)), " -> ", am.au_sol(cam.unproject_position(Vector3(.5, 0, .5))), " vise ", vise); am.acheter("gnome"); await clic.call(cam.unproject_position(Vector3(.5, 0, .5))); print("souris ", get_viewport().get_mouse_position(), " vise ", vise, " tenu ", am.main); print("pose au clic : ", partie.P.meubles, " argent ", partie.P.argent); await get_tree().process_frame
	await clic.call(cam.unproject_position(Vector3(.5, .2, .5))); print("repris=", not am.main.is_empty()); am.tourner(); await clic.call(cam.unproject_position(Vector3(.45, 0, -.6))); print("deplace : ", partie.P.meubles)
	await clic.call(cam.unproject_position(Vector3(.45, .2, -.6))); am.vendre(); print("vendu : ", partie.P.meubles.size(), " argent ", partie.P.argent); am.acheter("piano"); am.rot = 0.; print("refus sur la table : ", am.refus("piano", Vector2(-1., 0.), 0.), " / devant la porte : ", am.refus("aquarium", Vector2(1.2, 2.1), 0.), " / telephone : ", am.refus("tele", Vector2(2.6, .15), 0.)); am.lacher()
	var t0 := Time.get_ticks_usec(); for k in 20: am.refus("banc", Vector2(2 + k * .1, 4.), 0.)
	print("controle d'une place : ", (Time.get_ticks_usec() - t0) / 20000., " ms")
	var ordre := {piano = [Rect2(-3., .6, 5., 1.9), [PI, -PI / 2, PI / 2, 0.]], tele = [Rect2(-.4, 1.2, 2.5, 1.2), [PI]], tapis = [Rect2(1.2, .2, .8, .8), [0.]], fauteuil = [Rect2(1.4, -.6, 1.2, 1.5), [-PI / 2, 0.]], aquarium = [Rect2(4., 1.5, 2.2, 1.), [PI, 0.]], plante = [Rect2(4., .4, 2.2, 2.), [0.]], fleurs = [Rect2(-3.2, -2.4, 6., 5.), [0., PI / 2]], lampadaire = [Rect2(-3.2, .7, 6., 1.7), [0., PI]], maquette = [Rect2(-3.2, -2.4, 6., 5.), [0., PI]], chevalet = [Rect2(4, 3.6, 3, 1.5), [0.]], banc = [Rect2(-.5, 3.4, 2, 2), [0.]], barbecue = [Rect2(5., 3.4, 3, 1), [0.]], flamant = [Rect2(-3., 3.4, 3, 2), [0.]], gnome = [Rect2(-3., 3.4, 6, 2), [0.]]}
	for id: String in ordre:
		var mis := false; for r: float in ordre[id][1]:
			for k in 160:
				var z: Rect2 = ordre[id][0]; var p := (z.position + z.size * Vector2(k % 16 / 15., k / 16 / 9.)).snapped(Vector2(.05, .05)); if mis or am.refus(id, p, r) != "": continue
				am.acheter(id); am.poser(id, p, r); mis = true
		if not mis: print("PAS DE PLACE : ", id)
	print("poses ", partie.P.meubles.size(), " cadre vise ", partie.ordre()); await get_tree().create_timer(.4, true, false, true).timeout; await prise.call("a2_salon"); am.fermer(); foyer = Vector2(3., 4.); azV = .1; await get_tree().create_timer(1.2).timeout; await prise.call("a3_jardin")
	partie.P.meubles = JSON.parse_string(JSON.stringify(partie.P.meubles)); am.installer(); suivre = true; distV = 4.6
	for m: Dictionary in partie.P.meubles.filter(func(x: Dictionary) -> bool: return not x.has("v")):
		var k := "m_%d" % int(m.u); var l := partie.actions(k); if l.is_empty(): continue
		var o: Dictionary = maison.objets[k]; joueur.position = Vector3(o.acces.x, 0, o.acces.y); partie.enfiler(k, l[0].nom); partie.lancer(); chemin = PackedVector2Array(); but = ""; partie.arrive(); azV = o.face + PI + .7; await get_tree().create_timer(2.8 if m.id in ["piano", "fauteuil", "banc"] else .5).timeout; for k_ in 700: if partie.act.has("pas"): await get_tree().process_frame
		print(m.id, " : ", l[0].nom, " en cours=", partie.occupe()); if m.id in ["piano", "fauteuil", "banc", "tele", "chevalet"]: await prise.call("a4_" + m.id)
		partie.act.t = 999.; partie.finir(true); await get_tree().create_timer(.9).timeout
	partie.P.t = 3 * 1440. + 720; joueur.position = Vector3(4.8, 0, -1.2); partie.rel().gus = 0; partie.enflammer(); joueur.position = Vector3(5.5, 0, -1.5); azV = .1; await get_tree().create_timer(1.8).timeout; await prise.call("a5_feu"); await clic.call(cam.unproject_position(Vector3(4.8, 1.3, -2.44))); await get_tree().process_frame; print("menu du feu : ", partie.menul.get_children().map(func(x: Control) -> String: return x.text)); await clic.call((partie.menul.get_child(1) as Button).get_global_rect().get_center())
	t0 = Time.get_ticks_msec(); while not partie.feu.is_empty() and Time.get_ticks_msec() - t0 < 14000: await get_tree().process_frame
	print("feu eteint=", partie.feu.is_empty(), " en ", (Time.get_ticks_msec() - t0) / 1000., " s, gaziniere cassee=", partie.P.casse.has("gaziniere")); get_tree().quit()
func essai_histoire() -> void: # controle : -- --phistoire --sortie= : de la maison a arranger jusqu'au retour d'Odette
	var d := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--sortie="): d = a.trim_prefix("--sortie=")
	var prise := func(n: String) -> void: await get_tree().process_frame; RenderingServer.force_draw(false); get_viewport().get_texture().get_image().save_png("%s/%s.png" % [d, n])
	var passer := func() -> void:
		var n := 0; while partie.recit_ouvert and n < 30: n += 1; partie.suite_recit(); await get_tree().process_frame
	var faire_ := func(o: String, nom: String) -> void:
		var a := partie.trouver_action(o, nom); if a.is_empty() or a.si != "": print("   IMPOSSIBLE ", nom, " ", a.get("si", "absente")); return
		partie.file.clear(); partie.act = {}; partie.enfiler(o, nom); partie.lancer(); chemin = PackedVector2Array(); but = ""; partie.arrive(); await get_tree().process_frame; if partie.occupe(): partie.act.t = 999.; partie.finir(true)
		await get_tree().process_frame
	var parler := func(q: String, debut: String) -> void:
		causerie.S.vu[q] = 1; causerie.ouvrir(voisins[q]); await get_tree().process_frame; var b: Button = null; for x: Button in causerie.choix.get_children(): if x.text.begins_with(debut): b = x
		if b == null or b.disabled: print("   BOUTON ABSENT ", debut, " ", causerie.choix.get_children().map(func(x: Button) -> String: return x.text)); causerie.fermer(); return
		b.pressed.emit(); var n := 0; while causerie.v and n < 20:
			n += 1; await get_tree().process_frame; var c: Array = causerie.choix.get_children().filter(func(x: Button) -> bool: return x.text == "Continuer"); if c.size() > 0: c[0].pressed.emit()
			else: break
		await get_tree().process_frame; if causerie.v: causerie.fermer()
	await get_tree().create_timer(.4).timeout; await passer.call(); fige = true; for w: Voisin in voisins.values(): w.lever_si()
	var ami: bool = "--ami" in OS.get_cmdline_user_args(); partie.P.m = 6; partie.P.argent = 900; partie.P.f = {intro = 1, lettre = 1, mange = 1, douche = 1, embauche = 1, taxe = 1, promo = 1}; for q: String in partie.rel(): partie.rel()[q] = 60
	print("mission ", partie.mission(), " ", partie.faits(), " cible ", partie.cible()); var am := partie.amenager; for q: Array in [["fleurs", Vector2(-.6, 1.6)], ["aquarium", Vector2(4.6, 1.9)]]: am.main = {u = 0, id = q[0]}; am.fantome = meubles.modele(q[0], self); print("place : [", am.refus(q[0], q[1], 0.), "]"); am.poser(q[0], q[1], 0.)
	partie.P.b.decor = 80.; partie.avancer_histoire(); await passer.call(); print("mission ", partie.mission(), " cible ", partie.cible()); await parler.call("lila", "Lui demander son secret"); print("   ", partie.faits(), " cible ", partie.cible()); partie.P.comp.mecanique = 310.; await faire_.call("radio", "Réparer les ondes courtes"); partie.P.t = 1440. * 9 + 22.5 * 60; await faire_.call("radio", "Chercher la fréquence fantôme"); await prise.call("h1_message"); await passer.call()
	print("mission ", partie.mission(), " cible ", partie.cible()); partie.P.b.energie = 80.; await faire_.call("mirabellier", "Creuser entre les racines"); await prise.call("h2_coffret"); partie.suite_recit(); partie.suite_recit(); await get_tree().create_timer(1.6).timeout; await prise.call("h3_phare"); await passer.call()
	print("mission ", partie.mission(), " cible ", partie.cible()); await parler.call("gus", "Lui montrer la clé"); print("   ", partie.faits(), " cible ", partie.cible()); await faire_.call("chemin", "Monter au phare"); partie.suite_recit(); await get_tree().create_timer(.8).timeout; await prise.call("h4_odette"); await passer.call()
	print("mission ", partie.mission(), " cible ", partie.cible()); await parler.call("lila", "Lui révéler"); print("   ", partie.faits(), " cible ", partie.cible()); await parler.call("regis", "Lui parler de la conserverie" if ami else "Lui opposer"); await get_tree().create_timer(.5).timeout; await prise.call("h5_fin"); await passer.call()
	print("fin ", partie.P.f.get("fin"), " mission ", partie.mission(), " argent ", partie.P.argent, " odette=", voisins.has("odette")); partie.P.t = 1440. * 10 + 600; await get_tree().create_timer(1.).timeout; foyer = voisins.odette.ici(); suivre = false; distV = 4.; azV = .4; await get_tree().create_timer(1.2).timeout; await prise.call("h6_odette_jardin"); await parler.call("odette", "Bavarder"); causerie.S.vu.odette = 1; aborder(voisins.odette); await get_tree().create_timer(4.).timeout; print("conversation odette=", causerie.v != null); await prise.call("h7_odette"); causerie.fermer(); await faire_.call("chemin", "Se promener sur le port"); await parler.call("gus", "Aider à l"); print("atelier en file : ", partie.file.map(func(e: Dictionary) -> String: return e.nom), " ", partie.act.get("nom", "")); print("reves ", partie.faits()); get_tree().quit()
func essai_long() -> void: # controle : -- --plong --moitie=N : fin de partie acceleree, actions au hasard, discussions
	seed(hash(causerie.essai)); await get_tree().create_timer(.4).timeout; while partie.recit_ouvert: partie.suite_recit()
	partie.P.m = 11; partie.P.argent = 900; partie.P.f.merge({lettre = 1, coffret = 1, radio = 1, message = 1, cle = 1, phare = 1, fin = "ami", station = 2}, true); inviter("odette"); partie.P.t = 1440. * 8 + 500; partie.embaucher("gazette")
	var n := 0; for id: String in ["piano", "tele", "fauteuil", "aquarium", "chevalet", "banc", "barbecue", "gnome"]:
		for k in 400:
			var p := Vector2(randf_range(-3.2, 8.2), randf_range(-2.4, 6.)).snapped(Vector2(.05, .05)); var r := randi() % 4 * PI / 2; if partie.amenager.refus(id, p, r) != "": continue
			n += 1; partie.P.uid = int(partie.P.uid) + 1; partie.P.meubles.append({u = int(partie.P.uid), id = id, x = p.x, z = p.y, r = r}); partie.amenager.installer(); break
	var t0 := Time.get_ticks_msec(); var faites := {}; var temps := {}; var bloques := 0; var parles := 0; var images := 0; var j0 := partie.jourN(); var der := t0; var pos := joueur.position; partie.vit(12)
	while Time.get_ticks_msec() - t0 < (12000 if "--court" in OS.get_cmdline_user_args() else 48000):
		await get_tree().process_frame; images += 1; if partie.recit_ouvert: partie.suite_recit()
		if partie.vitesse < 12 and causerie.v == null and not partie.recit_ouvert: partie.vit(12)
		var et := "causerie" if causerie.v else (str(partie.act.get("etat", "")) + " " + str(partie.act.get("nom", "")) if not partie.act.is_empty() else ("vers " + but if but != "" else ("clip " + joueur.clip + " file %d chemin %d" % [partie.file.size(), chemin.size()]))); temps[et] = snappedf(temps.get(et, 0.) + get_process_delta_time() / maxf(Engine.time_scale, .01), .01)
		if partie.occupe() and randf() < .03 and partie.act.t < partie.act.a.dur - 1.: var saut: float = partie.act.a.dur - 1. - partie.act.t; partie.act.t += saut; partie.P.t += saut
		if causerie.v and randf() < .006: causerie.partir()
		if causerie.v:
			var b: Array = causerie.choix.get_children().filter(func(x: Button) -> bool: return not x.disabled); if b.size() > 0 and randf() < .06: parles += 1; (b.pick_random() as Button).pressed.emit()
		elif partie.act.is_empty() and partie.file.is_empty() and but == "":
			var la: Array = voisins.values().filter(func(v: Voisin) -> bool: return not v.absent); if randf() < .12 and la.size() > 0: aborder(la.pick_random())
			else:
				var o: String = maison.objets.keys().pick_random(); var l := partie.actions(o).filter(func(a: Dictionary) -> bool: return a.si == "" and a.cout <= partie.P.argent and a.nom != "Démissionner"); if l.size() == 0: continue
				var a: Dictionary = l.pick_random(); partie.enfiler(o, a.nom); faites[a.nom] = faites.get(a.nom, 0) + 1
		if joueur.position.distance_to(pos) > .05 or partie.occupe() or causerie.v: der = Time.get_ticks_msec(); pos = joueur.position
		elif Time.get_ticks_msec() - der > 5000: bloques += 1; print("BLOQUE en ", pos, " act ", partie.act.get("nom", ""), " but ", but, " etat ", partie.act.get("etat", "")); partie.file.clear(); partie.act = {}; but = ""; chemin = PackedVector2Array(); der = Time.get_ticks_msec()
	print("jours ", partie.jourN() - j0, ", ", faites.size(), " actions differentes, ", parles, " repliques, blocages ", bloques, ", ips ", images / 48, ", meubles ", n, ", noeuds son ", sons.get_child_count(), ", amities ", partie.rel()); var cles := temps.keys(); cles.sort_custom(func(a: String, b: String) -> bool: return temps[a] > temps[b]); print("   temps : ", cles.slice(0, 8).map(func(c: String) -> String: return "%s %.1f" % [c, temps[c]])); get_tree().quit()
func essai_coince() -> void: # controle : -- --pcoince --moitie=N [--face] : personne ne reste coince dans une porte
	seed(hash(causerie.essai)); await get_tree().create_timer(.4).timeout
	while partie.recit_ouvert: partie.suite_recit()
	var centres := portes.map(func(o: Porte) -> Vector2: var g: Vector3 = (o.get_parent() as Node3D).global_transform * (o.position + o.milieu); return Vector2(g.x, g.z)); print("portes ", centres)
	var face: bool = "--face" in OS.get_cmdline_user_args(); var der := {}; var dep := {}; var pire := {}; var but_f := {}
	if face: # croisement force dans chaque porte
		for i in centres.size():
			var c: Vector2 = centres[i]; var n := Vector2(0, 1) if absf(((portes[i] as Porte).get_parent() as Node3D).global_transform.basis.z.z) > .5 else Vector2(1, 0)
			var l: Array = [voisins.gus, voisins.lila, voisins.regis]; var sens := [1., -1., 1.]; var rec := [.55, .55, 1.25]
			for k in 3:
				var w: Voisin = l[k]; w.lever_si(); w.arreter(); w.place = 0.; w.attente = 60.; var a: Vector2 = c - n * sens[k] * rec[k]; w.position = Vector3(a.x, 0, a.y)
			joueur.position = Vector3(-3., 0, 5.)
			for k in 3: l[k].chemin = trouver(l[k].ici(), c + n * sens[k] * (1.5 + k * .45), l[k]); but_f[k] = c + n * sens[k]
			var t := 0.
			while t < 12. and not [0, 1, 2].all(func(k: int) -> bool: return (l[k].ici() - c).dot(n) * sens[k] > .5): await get_tree().process_frame; t += get_process_delta_time()
			print("porte ", i, " croisement ", "REUSSI en %.1f s" % t if t < 12. else "COINCE", " ", l.map(func(w: Voisin) -> float: return snappedf((w.ici() - c).dot(n), .01)))
		fige = true # un voisin immobile bouche chaque porte : le joueur doit passer quand meme
		for i in centres.size():
			var c: Vector2 = centres[i]; var n := Vector2(0, 1) if absf(((portes[i] as Porte).get_parent() as Node3D).global_transform.basis.z.z) > .5 else Vector2(1, 0)
			voisins.gus.position = Vector3(c.x, 0, c.y); var de := c - n * .9; joueur.position = Vector3(de.x, 0, de.y); aller(c + n * .9); var t := 0.
			while t < 12. and not chemin.is_empty(): await get_tree().process_frame; t += get_process_delta_time()
			print("porte ", i, " joueur ", "PASSE en %.1f s" % t if (Vector2(joueur.position.x, joueur.position.z) - c).dot(n) > .5 else "COINCE", " de ", de, " a ", Vector2(joueur.position.x, joueur.position.z), " vise ", c + n * .9, " t ", snappedf(t, .1), " obstacles ", obstacles().filter(func(q: Rect2) -> bool: return q.grow(.1).has_point(c + n * .9)))
		get_tree().quit(); return
	partie.vit(3); partie.P.t = floorf(partie.P.t / 1440.) * 1440. + 430.; var t0 := Time.get_ticks_msec(); var jeu := 0.; var sauts := 0; var avant := {}
	while Time.get_ticks_msec() - t0 < 50000:
		await get_tree().process_frame; var dt := get_process_delta_time(); jeu += dt; if partie.recit_ouvert: partie.suite_recit()
		if partie.vitesse != 3: partie.vit(3)
		if partie.heure() > 22.: partie.P.t += 540.
		for k: String in partie.P.b: partie.P.b[k] = 80.
		if chemin.is_empty() and randf() < .01: aller(coins_.pick_random()[0])
		for id: String in voisins.keys() + ["moi"]:
			var q: Vector2 = Vector2(joueur.position.x, joueur.position.z) if id == "moi" else voisins[id].ici()
			var pres_ := centres.any(func(c: Vector2) -> bool: return c.distance_to(q) < .75); der[id] = der.get(id, 0.) + dt if pres_ else 0.; pire[id] = maxf(pire.get(id, 0.), der[id])
	print("duree jeu %.0f s, plus long arret dans une porte : " % jeu, pire); get_tree().quit()
func essai_parole() -> void: # controle : -- --pparole --moitie=N : recits et conversations avec les phrases enregistrees
	await get_tree().create_timer(.4).timeout; var muets := []; var n := 0; var son := func(q: String, t: String) -> void: if duree_voix(q, t) <= 0.: muets.append([q, t])
	while partie.recit_ouvert:
		if partie.rn.text != "": n += 1; await get_tree().create_timer(.5).timeout; print("recit ", partie.rn.text, " parle=", sons.parle(), " ", snappedf(duree_voix("moi", partie.rt.text), .1), " s")
		partie.suite_recit(); await get_tree().process_frame
	print("silence apres le recit=", not sons.parle()); partie.recit(Partie.LETTRE); await get_tree().create_timer(.4).timeout; print("lettre d'Odette lue=", sons.parle()); while partie.recit_ouvert: partie.suite_recit()
	fige = true; causerie.S.vu.merge({gus = 1, lila = 1, regis = 1}, true)
	for id: String in ["gus", "lila", "regis"]:
		causerie.ouvrir(voisins[id]); await get_tree().create_timer(.3).timeout; son.call(id, causerie.texte.text); var levres: bool = voisins[id].parle; var d := duree_voix(id, causerie.texte.text); await get_tree().create_timer(d + .4).timeout
		print(id, " accueil %.1f s" % d, " levres pendant=", levres, " apres=", voisins[id].parle, " son fini=", not sons.parle())
		var tour_ := 0
		while tour_ < 3 and causerie.v:
			var b: Array = causerie.choix.get_children().filter(func(x: Button) -> bool: return not x.disabled and x.text != "Au revoir" and not x.text.begins_with("Lui ") and not x.text.begins_with("Payer") and not x.text.begins_with("Nég")); var x: Button = b.pick_random(); var t0 := Time.get_ticks_msec(); x.pressed.emit(); await get_tree().process_frame
			var ph := causerie.dit.text.trim_prefix("Toi : "); son.call("moi", ph); var pd := duree_voix("moi", ph); while causerie.v and causerie.texte.text == "" and Time.get_ticks_msec() - t0 < 12000: await get_tree().process_frame
			print("   toi %.1f s, reponse apres %.1f s : " % [pd, (Time.get_ticks_msec() - t0) / 1000.], causerie.texte.text.left(50), " parle=", sons.parle(), " levres=", voisins[id].parle); son.call(id, causerie.texte.text); tour_ += 1; await get_tree().create_timer(.6).timeout
		causerie.partir(); await get_tree().create_timer(.3).timeout; print("   au revoir dit=", sons.parle(), " panneau ferme=", causerie.v == null); await get_tree().create_timer(.3).timeout
	sens.parlees = 0.; voix("gus", "Oui ?"); await get_tree().create_timer(.2).timeout; print("charabia : phrase enregistree=", sons.parle(), " lecteurs=", sons.get_child_count()); print("SANS ENREGISTREMENT ", muets); get_tree().quit()
func essai_service() -> void: # controle : -- --pservice --moitie=N [--payer] : de la sauvegarde jusqu'au retour du travail
	await get_tree().create_timer(.5).timeout; var h := func() -> String: return "%02d:%02d" % [int(partie.heure()), int(partie.P.t) % 60]
	print("debut ", h.call(), " argent ", partie.P.argent, " facture ", partie.P.facture, " job ", partie.P.job); var t0 := Time.get_ticks_msec(); var parti := false
	if "--payer" in OS.get_cmdline_user_args():
		for o: String in maison.objets: for a: Dictionary in partie.actions(o): if a.nom.contains("facture"): print("   ", o, " : ", a.nom, " ", a.si); if partie.file.is_empty() and partie.act.is_empty(): partie.enfiler(o, a.nom)
		while not partie.P.facture.is_empty() and Time.get_ticks_msec() - t0 < 25000: await get_tree().process_frame
		print("facture payee a ", h.call(), " argent ", partie.P.argent)
	partie.vit(3)
	while Time.get_ticks_msec() - t0 < 62000:
		await get_tree().process_frame; if partie.recit_ouvert: partie.suite_recit()
		if partie.travaille() and partie.act.get("etat", "") == "faire" and not parti: parti = true; print("au travail a ", h.call()); partie.vit(12)
		if parti and not partie.travaille(): break
	print("fin ", h.call(), " parti=", parti, " argent ", partie.P.argent, " job ", partie.P.job, " mecanique ", partie.niv("mecanique")); get_tree().quit()
func essai_editeur() -> void: # controle : -- --pediteur --sortie= : agrandir, percer, tapisser, meubler, annuler, avec de vrais clics
	var d := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--sortie="): d = a.trim_prefix("--sortie=")
	var prise := func(n: String) -> void: await get_tree().process_frame; await get_tree().process_frame; await get_tree().process_frame; RenderingServer.force_draw(false); get_viewport().get_texture().get_image().save_png("%s/%s.png" % [d, n])
	var souris := func(q: Vector2, on: int) -> void:
		var x: InputEvent = InputEventMouseMotion.new() if on < 0 else InputEventMouseButton.new(); x.position = get_viewport().get_screen_transform() * q; x.global_position = x.position
		if on >= 0: x.button_index = MOUSE_BUTTON_LEFT; x.pressed = on == 1
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): x.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(x); await get_tree().process_frame; await get_tree().process_frame
	var clic := func(q: Vector2) -> void: await souris.call(q, -1); await souris.call(q, 1); await souris.call(q, 0)
	var vers := func(q: Vector3) -> Vector2: return cam.unproject_position(q)
	var glisser := func(a: Vector2, b: Vector2) -> void:
		var pa: Vector2 = vers.call(Vector3(a.x, 0, a.y)); var pb: Vector2 = vers.call(Vector3(b.x, 0, b.y)); await souris.call(pa, -1); await souris.call(pa, 1); await souris.call(pa.lerp(pb, .5), -1); await souris.call(pb, -1); await prise.call("e_trace"); await souris.call(pb, 0)
	var am := partie.amenager; var carte := func(nom: String) -> void:
		for b: Button in am.ligne.get_children().filter(func(x: Node) -> bool: return x is Button): if b.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == nom): am.defil.ensure_control_visible(b); await get_tree().process_frame; await get_tree().process_frame; await clic.call(b.get_global_rect().get_center()); return
		print("CARTE ABSENTE ", nom)
	var etat := func(t: String) -> void: print(t, " : murs ", plan.D.murs.size(), " pieces ", plan.T.n - 1, " ouvertures ", plan.D.murs.reduce(func(n: int, w: Dictionary) -> int: return n + w.o.size(), 0), " meubles ", partie.P.meubles.size(), " argent ", partie.P.argent, " | ", am.info.text)
	var regard := func(p: Vector2, a: float, di: float) -> void: foyer = p; suivre = false; azV = a; distV = di; inclin = .55; for k in 40: cadrer(.3)
	await get_tree().create_timer(.4).timeout; while partie.recit_ouvert: partie.suite_recit()
	print("isoles au depart ", maison.objets.keys().filter(func(k: String) -> bool: return maison.objets[k].get("isole", false)), " gus assis=", voisins.gus.assise); var norme := func(x: String) -> String: return JSON.stringify(JSON.parse_string(x), "", true)
	fige = true; partie.P.argent = 5000; am.ouvrir(); etat.call("depart"); for r: String in Meubles.RAYONS + am.CONSTRUIRE: am.aller_rayon(r); await get_tree().create_timer(.15, true, false, true).timeout; await prise.call("r_" + r.replace(" ", "_"))
	regard.call(Vector2(-1.5, -4.), PI + .35, 13.); am.aller_rayon("Murs"); await carte.call("Pièce entière"); await glisser.call(Vector2(.3, -2.9), Vector2(-3.7, -5.9)); etat.call("piece au nord"); await prise.call("e1_piece")
	await glisser.call(Vector2(.3, -2.9), Vector2(-3.7, -5.9)); etat.call("deja batie"); await carte.call("Tracer un mur"); await glisser.call(Vector2(-1.5, 3.5), Vector2(-1.5, 5.6)); etat.call("dans le mirabellier")
	am.aller_rayon("Papiers peints"); regard.call(Vector2(-1.7, -4.3), .35, 10.); await carte.call("Rayures bleu marine"); await souris.call(vers.call(Vector3(-3.6, 1.3, -4.4)), -1); await prise.call("e2_survol"); await clic.call(vers.call(Vector3(-3.6, 1.3, -4.4))); etat.call("papier")
	am.aller_rayon("Sols"); await carte.call("Damier noir et blanc"); await clic.call(vers.call(Vector3(-1.5, 0, -4.4))); etat.call("sol")
	am.aller_rayon("Fenêtres"); await carte.call("Grande fenêtre"); am.peindre("r", "ocre"); am.peindre("c", "port"); await clic.call(vers.call(Vector3(-1.7, 1.5, -5.8))); etat.call("fenetre"); await prise.call("e3_fenetre")
	am.aller_rayon("Portes"); regard.call(Vector2(-1.6, -1.6), .2, 9.); inclin = .2; await get_tree().create_timer(.1, true, false, true).timeout; for k in 40: cadrer(.3)
	await prise.call("e3_vue"); await carte.call("Double porte vitrée"); await clic.call(vers.call(Vector3(-.9, 2.6, -2.8))); etat.call("porte refusee"); await clic.call(vers.call(Vector3(-3.0, 1.2, -2.8))); etat.call("porte sur le lampadaire")
	am.aller_rayon("Éclairage"); await clic.call(vers.call(Vector3(-2.52, 1.5, -2.33))); print("tenu ", am.main.get("id", "")); await clic.call(vers.call(Vector3(.2, 0, -.9))); etat.call("lampadaire deplace"); am.aller_rayon("Portes"); await carte.call("Porte vitrée"); await clic.call(vers.call(Vector3(-3.0, 1.2, -2.8))); etat.call("porte vitree")
	await clic.call(vers.call(Vector3(-3.0, 1.2, -2.8))); am.prendre_outil({}); await clic.call(vers.call(Vector3(-3.0, 1.2, -2.8))); print("choisie ", am.ouverture()); am.peindre("c", "canard"); etat.call("porte repeinte"); await prise.call("e4_porte")
	am.aller_rayon("Salon"); await carte.call("Vieux canapé"); am.teindre("brique"); regard.call(Vector2(-1.7, -4.), .3, 8.); await clic.call(vers.call(Vector3(-1.3, 0, -4.4))); etat.call("canape"); print("   ", am.pourquoi, " ", am.fantome.position if am.fantome else Vector3.ZERO)
	am.aller_rayon("Décoration"); await carte.call("Horloge"); await clic.call(vers.call(Vector3(-3.6, 1.7, -4.1))); etat.call("horloge"); await prise.call("e5_meuble")
	var avant: String = norme.call(am.photo()); for k in am.passe.size(): am.defaire()
	etat.call("tout annule"); await prise.call("e6_annule"); while not am.futur.is_empty(): am.refaire()
	print("retabli a l'identique=", norme.call(am.photo()) == avant)
	am.aller_rayon("Salon"); regard.call(Vector2(-1.5, 1.), .5, 9.); await clic.call(vers.call(Vector3(-3.0, .5, 1.75))); print("buffet tenu ", am.main.get("id", ""), " dessus ", am.main.get("dessus", []).size()); await prise.call("e7_buffet"); am.vendre(); etat.call("vente refusee"); await clic.call(vers.call(Vector3(-1.2, 0, 1.6))); etat.call("buffet pose"); print("   radio : ", partie.P.meubles.filter(func(m: Dictionary) -> bool: return m.id == "radio"))
	am.aller_rayon("Murs"); regard.call(Vector2(5.5, -1.), .5, 12.); await carte.call("Abattre un mur"); await clic.call(vers.call(Vector3(6.6, 2.4, -1.2))); etat.call("cloison abattue"); await prise.call("e8_abattu"); am.defaire()
	var t0 := Time.get_ticks_msec(); am.fermer(); print("fermeture ", Time.get_ticks_msec() - t0, " ms, isoles ", maison.objets.keys().filter(func(k: String) -> bool: return maison.objets[k].get("isole", false))); for z in 3: await get_tree().process_frame
	regard.call(Vector2(-1., -2.5), .45, 11.); await get_tree().create_timer(.6).timeout; await prise.call("e9_fini"); regard.call(Vector2(-1., -4.), PI + .5, 11.); await get_tree().create_timer(.4).timeout; await prise.call("e9_dehors")
	fige = false; joueur.position = Vector3(5.5, 0, 1.6); aller(Vector2(-2.6, -4.2)); t0 = Time.get_ticks_msec(); while not chemin.is_empty() and Time.get_ticks_msec() - t0 < 20000: await get_tree().process_frame
	print("a pied dans la nouvelle piece : ecart ", snappedf(Vector2(joueur.position.x, joueur.position.z).distance_to(Vector2(-2.6, -4.2)), .01), " sol ", plan.sol_sous(Vector2(-2.6, -4.2)))
	partie.sauver(); var lu: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(causerie.fichier())); var p2 := Partie.new(); p2.lire(lu.p); print("relu : murs ", p2.P.maison.murs.size(), " meubles ", p2.P.meubles.size(), " pareil=", norme.call(JSON.stringify(p2.P.maison)) == norme.call(JSON.stringify(partie.P.maison))); p2.free(); var vieux := Partie.new(); vieux.lire({argent = 10, meubles = [{u = 1, id = "gnome", x = 0, z = 5, r = 0}]}); print("ancienne partie : meubles ", vieux.P.meubles.size(), " murs ", vieux.P.maison.murs.size()); vieux.free(); get_tree().quit()
func essai_visites() -> void: # controle : -- --pvisites --moitie=N --sortie= [--jours] : images d'abord, ou deux semaines accelerees
	var d := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--sortie="): d = a.trim_prefix("--sortie=")
	var prise := func(n: String) -> void: await get_tree().process_frame; RenderingServer.force_draw(false); get_viewport().get_texture().get_image().save_png("%s/%s.png" % [d, n])
	var etats := func() -> Array: return voisins.keys().map(func(k: String) -> String: return k + ":" + (visites.e(k).ou if visites.e(k).ou != "" else "chez soi"))
	print("pret ", Time.get_ticks_msec()); seed(11); await get_tree().create_timer(.5).timeout; while partie.recit_ouvert: partie.suite_recit()
	if "--jours" in OS.get_cmdline_user_args():
		partie.P.f.merge({lettre = 1, mange = 1, douche = 1, embauche = 1}, true); partie.P.m = 5; partie.P.argent = 900; var ami: int = 40 if "--ami" in OS.get_cmdline_user_args() else 0; for q: String in partie.rel(): partie.rel()[q] = ami
		if "--gus" in OS.get_cmdline_user_args(): partie.P.m = 3; partie.rel().gus = 10
		var t0 := Time.get_ticks_msec(); var occupee := 0.; var total := 0.; var nuit := 0; var der := 0; var perdus := {}; var fin_: float = partie.P.t + 14 * 1440.; var ouverte := 0.; get_viewport().disable_3d = true
		while partie.P.t < fin_ and Time.get_ticks_msec() - t0 < 48000:
			await get_tree().process_frame; if partie.recit_ouvert: partie.suite_recit()
			Engine.time_scale = 12.; partie.vitesse = 12; for k: String in partie.P.b: partie.P.b[k] = 80.
			var a: float = partie.P.t; var gm: float = get_process_delta_time() * (0. if not visites.parmi(["vient", "part"]).is_empty() else 45.); partie.P.t += gm # les trajets gardent leur duree
			if Time.get_ticks_msec() - der > 16000: der = Time.get_ticks_msec(); print("   j", snappedf(partie.P.t / 1440., .01), " ", der / 1000, " s ips ", Engine.get_frames_per_second(), etats.call())
			if partie.heure() >= 23. and partie.act.is_empty() and partie.file.is_empty(): partie.enfiler("lit", "Dormir")
			if partie.heure() >= 7. and partie.heure() < 22.9 and partie.occupe(): partie.finir(false)
			var la: Array = visites.parmi(["ici"]); total += gm; if la.size() > 0: occupee += gm
			if partie.heure() < 6. and la.size() > 0: nuit += 1
			for w: Voisin in voisins.values(): if visites.e(w.id).ou == "part" and partie.P.t > visites.e(w.id).fin + 80.: perdus[w.id] = w.ici()
			if visites.carte.visible: ouverte += get_process_delta_time(); if ouverte > .1: ouverte = 0.; if randf() < .67: visites.repondre(randf() < .5)
		var c := {}; for x: Array in visites.compte: c[x[0] + " " + x[1]] = c.get(x[0] + " " + x[1], 0) + 1
		print("jours ", snappedf((partie.P.t - fin_) / 1440. + 14., .1), " en ", (Time.get_ticks_msec() - t0) / 1000., " s ; maison occupee %.0f %%" % (100. * occupee / maxf(total, 1.)), " nuit ", nuit, " perdus ", perdus); print("evenements ", c); print("visites non demandees : ", visites.compte.filter(func(x: Array) -> bool: return x[1] in ["imprevu", "histoire", "debut"]).map(func(x: Array) -> String: return "%s %s j%.1f" % [x[0], x[1], x[2] / 1440.])); get_tree().quit(); return
	var attendre_ := func(f: Callable, s: float) -> bool:
		var t0 := Time.get_ticks_msec(); print("      ", t0 / 1000, " s, ips ", Engine.get_frames_per_second()); while not f.call() and Time.get_ticks_msec() - t0 < s * 1000.: await get_tree().process_frame
		return f.call()
	if "--passant" in OS.get_cmdline_user_args(): partie.P.t = 1440. + 930.; for w: Voisin in voisins.values(): visites.rentrer(w)
	if "--ancienne" in OS.get_cmdline_user_args(): # une vraie partie d'avant, puis le telephone, puis le cafe d'Odette
		partie.P.job = {}; partie.P.t = floorf(partie.P.t / 1440.) * 1440. + 14. * 60.; for id: String in ["gus", "lila", "regis"]: visites.maintenant(id); visites.e(id).merge({ou = "ici", motif = "debut", fin = partie.P.t + 12.}, true)
		partie.vit(3); print("arrivee : ", etats.call(), " besoin [", visites.besoin(), "] ", visites.indice().strip_edges()); print("tous rentres=", await attendre_.call(func() -> bool: return visites.parmi(["ici", "part"]).is_empty(), 40.)); visites.V.imprevu = 1e12; visites.V.passant = 1e12; for id: String in ["gus", "lila", "regis"]: visites.e(id).revoir = 0.
		partie.tout_annuler(); partie.rel().gus = 60; partie.enfiler("telephone", "Inviter Gus"); print("appel : gus en route=", await attendre_.call(func() -> bool: return visites.e("gus").ou == "vient", 20.)); print("   entre=", await attendre_.call(func() -> bool: return visites.chez("gus") and not voisins.gus.dehors(), 40.))
		visites.partir("gus"); await attendre_.call(func() -> bool: return voisins.gus.absent, 30.); inviter("odette"); print("odette ", visites.e("odette")); visites.partir("odette"); await attendre_.call(func() -> bool: return voisins.odette.absent, 30.); partie.P.t = 9. * 1440. + 500.; visites.V.jour = -1; print("cafe du mercredi=", await attendre_.call(func() -> bool: return visites.chez("odette") and not voisins.odette.dehors(), 30.), " ", etats.call()); get_tree().quit(); return
	if "--passant" in OS.get_cmdline_user_args(): await essai_passant(prise, attendre_); return
	print("premier matin : ", etats.call()); distV = 14.; azV = .3; foyer = Vector2(2.5, 3.); partie.vit(3); partie.P.t = 720. + 40.
	print("maison vide=", await attendre_.call(func() -> bool: return visites.parmi(["ici", "part"]).is_empty(), 40.), " ", etats.call()); await get_tree().create_timer(.5).timeout; await prise.call("w1_vide")
	partie.P.f.lettre = 1; print("telephone : ", partie.actions("telephone").filter(func(a: Dictionary) -> bool: return a.nom.begins_with("Inviter")).map(func(a: Dictionary) -> String: return a.nom + " [" + a.si + "]"))
	partie.P.t = 1440. + 780.; partie.rel().gus = 60; visites.e("gus").revoir = 0.; visites.inviter("gus"); print("invite : ", etats.call()); partie.P.t = visites.e("gus").fin + 1.; print("arrive=", await attendre_.call(func() -> bool: return visites.chez("gus"), 25.)); await get_tree().create_timer(2.).timeout; await prise.call("w2_invite")
	aborder(voisins.gus); print("conversation=", await attendre_.call(func() -> bool: return causerie.v != null, 12.)); if causerie.v: visites.e("gus").fin = partie.P.t - 5.; causerie.S.vu.gus = 1; causerie.menu("…"); await get_tree().create_timer(1.).timeout; print("reste pendant la conversation=", visites.chez("gus"), " ", causerie.choix.get_children().map(func(x: Button) -> String: return x.text)); await prise.call("w3_causerie")
	if causerie.v: for b: Button in causerie.choix.get_children(): if b.text == "Le raccompagner": b.pressed.emit(); break
	partie.vit(3); print("raccompagne=", await attendre_.call(func() -> bool: return voisins.gus.absent, 30.)); partie.P.t = 1440. + 900.; visites.V.passant = 1e12; visites.envoyer("lila", "imprevu"); print("sonne=", await attendre_.call(func() -> bool: return visites.e("lila").ou == "porte", 25.), " vitesse ", partie.vitesse); foyer = visites.seuil()[0]; suivre = false; distV = 7.; await get_tree().create_timer(1.).timeout; await prise.call("w4_porte")
	visites.repondre(false); partie.vit(3); print("refus, repartie=", await attendre_.call(func() -> bool: return voisins.lila.absent, 25.), " amitie ", partie.rel().lila); visites.envoyer("regis", "imprevu"); await attendre_.call(func() -> bool: return visites.e("regis").ou == "porte", 25.); var n := visites.carte.find_children("*", "Button", true, false); await get_tree().process_frame; await get_tree().process_frame; (n[0] as Button).pressed.emit(); print("faire entrer : ", etats.call()); partie.enfiler("lit", "Faire la sieste"); print("sieste : repart=", await attendre_.call(func() -> bool: return visites.e("regis").ou in ["part", ""], 25.)); partie.finir(false); await attendre_.call(func() -> bool: return voisins.regis.absent, 25.)
	await essai_passant(prise, attendre_)
func essai_passant(prise: Callable, attendre_: Callable) -> void:
	partie.vit(1); partie.tout_annuler(); visites.V.passant = 0.; await get_tree().create_timer(8.).timeout; for w: Voisin in voisins.values(): if visites.e(w.id).ou == "passe":
		foyer = Vector2(2.5, 7.); distV = 12.; joueur.position = Vector3(4., 0, 5.5); await attendre_.call(func() -> bool: return w.position.x > -1. and w.position.x < 8.5, 20.); await prise.call("w5_passant"); aborder(w); print("passant ", w.id, " aborde=", await attendre_.call(func() -> bool: return causerie.v == w, 12.)); await get_tree().create_timer(1.2).timeout; await prise.call("w6_cloture"); causerie.S.vu[w.id] = 1; if causerie.v: causerie.menu("…"); print("   ", causerie.choix.get_children().map(func(x: Button) -> String: return x.text)); for b: Button in causerie.choix.get_children(): if b.text.ends_with("faire entrer"): b.pressed.emit(); break
		partie.vit(3); print("   entre=", await attendre_.call(func() -> bool: return not w.dehors() and visites.chez(w.id), 25.)); break
	partie.sauver(); var lu: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(causerie.fichier())); print("sauve ", lu.p.vis.qui); get_tree().quit()
