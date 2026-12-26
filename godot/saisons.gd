class_name Saisons extends RefCounted
# Le temps qui passe : quatre saisons d'une semaine, la pluie et la neige, les anniversaires. Rien a sauver : tout se deduit du jour
const SEMAINE := 7; const NOMS := ["Été", "Automne", "Hiver", "Printemps"]
const ARRIVE := ["L’été s’installe. Les mirabelles aussi.", "L’automne est là. Il pleut plus souvent, et le potager boit tout seul.", "Voici l’hiver : la terre gèle, le chauffage coûte, et une cheminée change la vie.", "Le printemps revient. Tout repousse, même les factures."]
const PLUIE := [.14, .5, .45, .32] # part des jours ou il tombe quelque chose
const SOL := [Color(1, 1, 1), Color(1.35, .98, .55), Color(1, 1, 1), Color(.95, 1.12, .82)]; const HAIE := [Color(.13, .25, .07), Color(.36, .20, .05), Color(.24, .27, .25), Color(.17, .33, .08)]
const ANNIVERSAIRES := {gus = 5, lila = 11, regis = 16, odette = 20, basile = 25} # jour de l'annee, qui en compte 28
const SOUHAIT := "Joyeux anniversaire !"
const MERCI := {gus = "Qui t’a dit ? … Bon. Merci. J’arrête de compter depuis soixante.", lila = "Tu t’en es souvenu ! Je vais le dire à l’antenne. Deux fois !", regis = "Mon assistante l’avait oublié. Vous, non. C’est noté, et c’est très agréable.", odette = "Soixante-quinze ans, encore ? J’avais demandé autre chose, cette année.", basile = "Au phare, je me le souhaitais à moi-même. À deux, c’est nettement mieux."}
static func recenser(note: Callable) -> void:
	note.call("moi", SOUHAIT); for id: String in MERCI: note.call(id, MERCI[id])
var partie: Partie; var P: Dictionary:
	get: return partie.P
var gouttes: MultiMeshInstance3D; var gris := 0.; var tombe := false; var vue := -1; var texture_: Texture2D; var relief_: Texture2D
func _init(p: Partie) -> void: partie = p
func saison() -> int: return partie.jourN() / SEMAINE % 4
func hiver() -> bool: return saison() == 2
func heures(j: int) -> Array: # [debut, fin] de l'averse de ce jour-la ; vide : beau temps
	var a := RandomNumberGenerator.new(); a.seed = j * 7919 + 13; if j < 2 or a.randf() > PLUIE[j / SEMAINE % 4]: return []
	var d := a.randf_range(6., 18.); return [d, minf(24., d + a.randf_range(3., 8.))]
func pleut() -> bool: var q := heures(partie.jourN()); return not q.is_empty() and partie.heure() >= q[0] and partie.heure() < q[1]
func facture() -> float: return 1.3 if hiver() else 1. # le chauffage
func perte(k: String) -> float: # il fait froid : le confort fond, sauf pres d'un feu recent
	return 1.45 if k == "confort" and hiver() and not au_chaud() else 1.
func au_chaud() -> bool: return P.t < float(P.f.get("chaud", -1.)) or P.meubles.any(func(m: Dictionary) -> bool: return m.id == "poele")
func refus(quoi: String) -> String:
	if quoi in ["mirabellier", "quetschier", "potager"] and hiver(): return "rien ne pousse en hiver"
	return "il neige" if hiver() and pleut() else ("il pleut" if pleut() else "") if quoi in ["barbecue", "banc", "hamac", "arbre"] else ""
func demain() -> String: var q := heures(partie.jourN() + 1); return "demain, temps sec" if q.is_empty() else "demain, %s vers %d h" % ["neige" if (partie.jourN() + 1) / SEMAINE % 4 == 2 else "pluie", int(q[0])]
# ---------- chaque jour ----------
func quotidien() -> void:
	var j := partie.jourN(); if int(P.f.get("saison_j", -1)) == j or partie.heure() < 8.: return
	var avant := int(P.f.get("saison_j", j)); P.f.saison_j = j; if P.m < 2: return
	if avant / SEMAINE != j / SEMAINE: partie.toast(ARRIVE[saison()], true)
	if partie.simule: return
	for id: String in ANNIVERSAIRES:
		if not partie.salon.voisins.has(id) or partie.salon.visites.loin(id): continue
		if anniversaire(id): partie.toast("C’est l’anniversaire de %s aujourd’hui." % Voisin.QUI[id].nom.get_slice(" ", 0), true)
		elif (j - 1) % 28 == ANNIVERSAIRES[id] and int(P.f.get("fete_" + id, -1)) != j - 1 and partie.amis_(id) >= 30: partie.relations.amitie(id, -8); partie.toast("Tu as oublié l’anniversaire de %s : −8 d’amitié." % Voisin.QUI[id].nom.get_slice(" ", 0))
func anniversaire(id: String) -> bool: return partie.jourN() % 28 == ANNIVERSAIRES.get(id, -1)
func boutons(id: String) -> Array: # dans la conversation
	if not anniversaire(id): return []
	return [["Lui souhaiter son anniversaire", souhaiter, int(P.f.get("fete_" + id, -1)) == partie.jourN()]]
func souhaiter() -> void:
	var c: Causerie = partie.salon.causerie; var id := c.v.id
	c.dire([["moi", SOUHAIT], [id, MERCI[id]]], func() -> void: P.f["fete_" + id] = partie.jourN(); c.lien(14); partie.ajouter("social", 20); partie.ajouter("fun", 12); partie.relations.aimer(id, 6 if partie.relations.coeur(id) > 0 else 0); c.menu(MERCI[id]))
func arroser() -> void: # la pluie fait le travail
	if hiver(): return
	for k: String in P.f: if k.begins_with("pot_") and int(P.f[k].eau) != partie.jourN(): P.f[k].eau = partie.jourN(); P.f[k].soins = int(P.f[k].soins) + 1
# ---------- ce qu'on voit et ce qu'on entend ----------
func suivre(dt: float) -> void:
	var S := partie.salon; var p := pleut(); gris = move_toward(gris, .85 if p else 0., dt * .12); if absf(gris - S.gris) > .02 or gris != S.gris and gris in [0., .85]: S.gris = gris; S.ambiance(S.jourv)
	if vue != saison(): vue = saison(); peindre()
	if p == tombe: return
	tombe = p; if gouttes: gouttes.queue_free(); gouttes = null
	if S.sons: S.sons.lacher("pluie")
	if not p: return
	if P.m >= 2: partie.toast("Il se met à neiger." if hiver() else "Il se met à pleuvoir.")
	arroser(); if not partie.en_ville(): gouttes = rideau(hiver()); S.add_child(gouttes)
	if S.sons and not hiver(): S.sons.tenir("pluie", "pluie", Vector3.INF, -24., "ambiance")
func peindre() -> void: # la terrasse d'herbe et la haie prennent les couleurs de la saison
	var M: Dictionary = partie.salon.M; var h: StandardMaterial3D = M.herbe; if texture_ == null: texture_ = h.albedo_texture
	h.albedo_texture = null if hiver() else texture_; h.albedo_color = Color(.46, .51, .60) if hiver() else SOL[saison()]; (M.feuillage as StandardMaterial3D).albedo_color = HAIE[saison()]
func rideau(neige: bool) -> MultiMeshInstance3D: # des gouttes, partout sauf dans la maison ; le materiel les fait tomber tout seul
	var S := partie.salon; var al := RandomNumberGenerator.new(); al.seed = 4; var n := 900 if Mobile.leger() else 2400; var l := []
	for k in n * 2: if l.size() < n: var q := Vector2(al.randf_range(-15., 19.), al.randf_range(-13., 15.)); if dehors(q): l.append(q)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; var qu := QuadMesh.new(); qu.size = Vector2(.055, .055) if neige else Vector2(.016, .42); mm.mesh = qu; mm.instance_count = l.size()
	for k in l.size(): mm.set_instance_transform(k, Transform3D(Basis(), Vector3(l[k].x, 0, l[k].y))); mm.set_instance_custom_data(k, Color(al.randf(), al.randf(), 0, 0))
	var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = """shader_type spatial; render_mode unshaded, cull_disabled, shadows_disabled;
uniform float vite; uniform float flou; uniform vec4 teinte : source_color;
void vertex() { float y = mod(INSTANCE_CUSTOM.x * 7. - TIME * vite * (.8 + .4 * INSTANCE_CUSTOM.y), 7.); vec3 d = normalize(vec3(INV_VIEW_MATRIX[0].x, 0., INV_VIEW_MATRIX[0].z)); float b = sin(TIME * 1.3 + INSTANCE_CUSTOM.y * 40.) * flou; VERTEX = d * (VERTEX.x + b) + vec3(0., VERTEX.y + y, 0.); }
void fragment() { ALBEDO = teinte.rgb; ALPHA = teinte.a * smoothstep(.5, .1, abs(UV.x - .5)) * smoothstep(.5, .2, abs(UV.y - .5)); }"""
	m.set_shader_parameter("vite", .9 if neige else 9.); m.set_shader_parameter("flou", .16 if neige else 0.); m.set_shader_parameter("teinte", Color(1, 1, 1, .95) if neige else Color(.80, .88, .95, .75))
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = m; o.custom_aabb = AABB(Vector3(-16, -1, -14), Vector3(36, 9, 30)); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; return o
func dehors(q: Vector2) -> bool: # loin des pieces : une goutte dans le salon ferait mauvais effet
	var pl: Plan = partie.salon.plan; for d: Vector2 in [Vector2.ZERO, Vector2(.25, 0), Vector2(-.25, 0), Vector2(0, .25), Vector2(0, -.25)]: if pl.ou(pl.T, q + d) != 0: return false
	return true
