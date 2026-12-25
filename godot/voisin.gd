class_name Voisin extends Humain
# Un voisin : apparence faite avec l'editeur, caractere, et petite vie autonome dans la piece
const LK := "nose-scale-horiz-decr|nose-scale-horiz-incr"; const LJ := "head-fat-decr|head-fat-incr"; const LM := "chin-width-decr|chin-width-incr"; const LP := "nose-scale-depth-decr|nose-scale-depth-incr"; const LS := "eyebrows-angle-down|eyebrows-angle-up"; const LY := "r-eye-scale-decr,l-eye-scale-decr|r-eye-scale-incr,l-eye-scale-incr"; const LB := "nose-hump-decr|nose-hump-incr"; const LV := "mouth-lowerlip-volume-decr,mouth-upperlip-volume-decr|mouth-lowerlip-volume-incr,mouth-upperlip-volume-incr"; const LC := "torso-vshape-decr|torso-vshape-incr"; const LO := "r-cheek-bones-decr,l-cheek-bones-decr|r-cheek-bones-incr,l-cheek-bones-incr"
const QUI := {
	basile = {nom = "Basile", role = "Gardien de phare, répare les radios", gouts = {musique = 1.3, bricolage = 1.5, ragots = .5, blague = 1.1}, humeur = {sourire = .4}, depart = Vector3(2.2, 0, 4.4),
		p = {genre = 1., age = .93, muscle = .42, poids = .32, taille = .6, cheveux = "short01", c_cheveux = "#e9e6df", tenue = "male_casualsuit03", c_tenue = "#22385a", c_bas = "#5a5348", chaussures = "shoes01", yeux = "#3f6f8c", sourcils = "eyebrow005", teint = .06, traits = {LK: -.1, LJ: -.35, LP: .35, LB: .25, LS: .35, LY: .15, LO: .2}}},
	odette = {nom = "Odette", role = "Grand-tante, gardienne de phare", gouts = {bricolage = 1.4, blague = 1.4, compliment = .8}, humeur = {sourire = .75}, depart = Vector3(1.6, 0, 4.2),
		p = {genre = 0., age = .92, muscle = .5, poids = .5, taille = .36, cheveux = "ponytail01", c_cheveux = "#e2ded6", tenue = "male_casualsuit05", c_tenue = "#c8962e", c_bas = "#3c4a5c", chaussures = "shoes05", yeux = "#4a6478", sourcils = "eyebrow010", teint = .05, traits = {LK: .1, LJ: .3, LY: .3, LS: .3}}},
	gus = {nom = "Gus", role = "Voisin, bricole et ronchonne", gouts = {bricolage = 1.8, ragots = -1., blague = .6, musique = .4}, humeur = {sourire = .25}, depart = Vector3(-2.3, 0, .1),
		p = {genre = 1., age = .8, muscle = .55, poids = .78, taille = .48, cheveux = "short02", c_cheveux = "#a9a59d", tenue = "male_worksuit01", chaussures = "shoes01", chapeau = "fedora_cocked", yeux = "#5a7486", sourcils = "eyebrow005", teint = .12, traits = {LK: .5, LJ: .55, LP: .3, LM: .3, LS: -.2, LO: .3}}},
	lila = {nom = "Lila", role = "Anime la radio du coin", gouts = {musique = 1.8, ragots = 1.4, bricolage = -.6}, humeur = {sourire = .7, surpris = .25}, depart = Vector3(1.9, 0, -1.8),
		p = {genre = 0., age = .1, muscle = .5, poids = .42, taille = .5, origine = [.8, 0., .35], cheveux = "braid01", c_cheveux = "#2a171c", tenue = "male_casualsuit05", c_tenue = "#7a1f24", c_bas = "#3a3a40", chaussures = "shoes05", yeux = "#4a2c14", sourcils = "eyebrow010", teint = -.45, traits = {LK: -.2, LY: .45, LM: -.45, LS: .5, LV: .3, LC: -.4}}},
	regis = {nom = "Régis Vautour", role = "Promoteur immobilier", gouts = {blague = -1., bricolage = -1.}, humeur = {sourire = .1, fache = .25}, depart = Vector3(2.75, 0, 1.6),
		p = {genre = 1., age = .42, muscle = .4, poids = .3, taille = .66, cheveux = "short02", c_cheveux = "#0b0808", tenue = "male_elegantsuit01", chaussures = "shoes03", yeux = "#6e767c", sourcils = "eyebrow007", teint = -.1, traits = {LK: -.45, LJ: -.5, LP: .5, LB: .4, LM: -.15, LS: .3, LO: .6}}}}
const COINS := [[Vector2(1.95, -1.85), PI], [Vector2(2.9, -1.85), PI], [Vector2(-2.4, 1.75), -PI / 2], [Vector2(-2.7, -1.3), -PI / 2], [Vector2(1.5, 1.5), -2.4], [Vector2(2.7, .5), -1.6], [Vector2(-.6, 1.6), PI], [Vector2(.6, -1.0), .6], [Vector2(5.1, -1.7), PI], [Vector2(1.9, 4.1), .8], [Vector2(3.6, 4.3), -2.2], [Vector2(-.6, 4.5), -1.4], [Vector2(-2.4, 3.9), 2.6], [Vector2(5.8, 4.9), .3]]
var absent := false; var id := ""; var salon: Node3D; var chemin := PackedVector2Array(); var but := ""; var assise := false; var place := 0.; var attente := 0.; var occupe := false; var face := 0.; var bloque := 0.; var ami: Voisin; var repliques := []; var pause_ := 0.; var mene := false; var fache := false; var muet := 0; var emotion := 0.; var force := 0.; var detours := 0
func fabriquer(qui: String, s: Node3D) -> void:
	id = qui; salon = s; name = "Voisin_" + qui; var d: Dictionary = QUI[qui]
	for k: String in d.p: p[k] = Color(d.p[k]) if k in ["c_cheveux", "c_tenue", "c_bas", "yeux"] else d.p[k]
	construire(); position = d.depart; humeur = d.humeur.duplicate(); attente = randf_range(5, 11); t = randf() * 5
	if id == "lila": rotation.y = PI + .5; face = rotation.y; casque()
	elif id in ["odette", "basile"]: rotation.y = PI; face = PI
	else: rotation.y = -2.1; face = rotation.y
func poser_assis() -> void:
	if salon.siege_voisin().is_empty(): return
	position = devant(); rotation.y = cap_(); clip = "assis"; assise = true; bas = 1.; siege = -.04; attente = randf_range(18, 35)
func lever_si() -> void:
	if not assise and place <= 0.: return
	assise = false; place = 0.; but = ""; var q: Vector2 = salon.refuge(ici()); position = Vector3(q.x, 0, q.y); jouer("idle", 0.)
func cap_() -> float: var o: Dictionary = salon.siege_voisin(); return rotation.y if o.is_empty() else o.assise[1]
func devant() -> Vector3: var o: Dictionary = salon.siege_voisin(); return position if o.is_empty() else o.assise[0] + Vector3(sin(cap_()), 0, cos(cap_())) * (.06 + .45 * hanche0 / .92)
func casque() -> void: # le casque de la radio, autour du cou
	var a := BoneAttachment3D.new(); sq.add_child(a); a.bone_name = "cou"; var n := StandardMaterial3D.new(); n.albedo_color = Color(.05, .05, .06); n.roughness = .45; var r := StandardMaterial3D.new(); r.albedo_color = Color(.75, .33, .08); r.roughness = .4
	var arc := MeshInstance3D.new(); var to := TorusMesh.new(); to.inner_radius = .078; to.outer_radius = .092; arc.mesh = to; arc.material_override = n; arc.rotation.x = .35; arc.position = Vector3(0, .0, .015); a.add_child(arc)
	for s: float in [-1., 1.]:
		for q: Array in [[.036, .026, n, 0.], [.026, .032, r, 0.]]: var c := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = q[0]; cy.bottom_radius = q[0]; cy.height = q[1]; c.mesh = cy; c.material_override = q[2]; c.rotation = Vector3(PI / 2 - .25, s * .5, 0); c.position = Vector3(s * .058, -.03, .098); a.add_child(c)
func dehors() -> bool: return position.z > 6.35 # dans le chemin, derriere la cloture
func ici() -> Vector2: return Vector2(position.x, position.z)
func tete() -> Vector3: return sq.global_transform * sq.get_bone_global_pose(rang.tete).origin + Vector3(0, .24, 0)
func ressentir(e: Dictionary, duree_ := 5.) -> void: humeur = e; emotion = duree_
func arreter() -> void: chemin = PackedVector2Array(); but = ""; quitter_ami()
func quitter_ami() -> void:
	mene = false
	if ami: var a := ami; a.mene = false; ami = null; parle = false; a.parle = false; a.ami = null; a.attente = randf_range(4, 9); attente = randf_range(3, 8)
func vie(dt: float) -> void:
	if emotion > 0.: emotion -= dt; if emotion <= 0.: humeur = QUI[id].humeur.duplicate()
	if clip in UNE: return
	if salon.visites.conduire(self, dt): return # chez soi, dans le chemin, ou a la porte : voir visites.gd
	if place > 0.:
		place -= dt; var k := 1 - exp(-dt * 10); position = position.lerp(devant(), k); rotation.y = lerp_angle(rotation.y, cap_(), k)
		if place <= 0.: siege = -.04; jouer("assoir", .3); vitesse = 1.5; assise = true; attente = randf_range(20, 40)
		return
	if assise:
		attente -= dt; if attente <= 0. and not occupe: assise = false; jouer("lever", .25); vitesse = 1.5; attente = randf_range(2, 5)
		return
	if occupe:
		tourner(dt)
		if clip == "marche": jouer("idle", .25)
	elif ami: bavarder(dt)
	elif chemin.size() > 0: marcher(dt)
	elif but == "fauteuil": but = ""; place = .5; jouer("idle", .25)
	elif but.begins_with("ami:"): rejoindre(but.substr(4))
	else:
		detours = 0
		if salon.dans_porte(ici()): partir_de(ici()); return # on ne s'attarde jamais dans un passage
		if clip != "idle": jouer("idle", .3)
		tourner(dt); attente -= dt; if attente <= 0.: decider()
func tourner(dt: float) -> void: rotation.y = lerp_angle(rotation.y, face, 1 - exp(-dt * 6))
func vers_point(q: Vector2) -> void: face = atan2(q.x - position.x, q.y - position.z)
func marcher(dt: float) -> void:
	var q := ici(); while chemin.size() > 0 and q.distance_to(chemin[0]) < .1: chemin.remove_at(0)
	if chemin.is_empty(): return
	var v := (chemin[0] - q).normalized(); var gene := false
	force -= dt; if dehors() or chemin[0].y > 6.35: force = maxf(force, .1)
	if force <= 0.:
		for o: Vector2 in salon.gens(self): if o.distance_to(q) < .62 and (o - q).normalized().dot(v) > .3: gene = true
	if gene: # quelqu'un passe : on attend un peu (chacun son delai), puis on contourne, et sinon on se faufile
		bloque += dt; if clip != "idle": jouer("idle", .25)
		if bloque > .5 + .35 * QUI.keys().find(id):
			bloque = 0.; detours += 1; var autre: PackedVector2Array = salon.trouver(q, chemin[chemin.size() - 1], self, true)
			if detours < 2 and autre.size() > 0 and autre.size() < chemin.size() + 14: chemin = autre
			else: force = 1.5; detours = 0
		return
	bloque = 0.; q += v * minf(.95 * dt, q.distance_to(chemin[0])); position = Vector3(q.x, 0, q.y); rotation.y = lerp_angle(rotation.y, atan2(v.x, v.y), 1 - exp(-dt * 8)); jouer("marche", .25); vitesse = .95 / (1.217 * hanche0 / .92)
func decider() -> void:
	attente = randf_range(7, 16); var h := randf()
	if h < .22 and salon.fauteuil_libre(self): chemin = salon.trouver(ici(), Vector2(devant().x, devant().z), self); but = "fauteuil"; return
	if h < .55:
		var l: Array = salon.voisins.values().filter(func(v: Voisin) -> bool: return v != self and not v.absent and salon.visites.chez(v.id) and not v.dehors() and not v.occupe and not v.assise and v.ami == null and v.chemin.is_empty() and v.place <= 0. and v.clip == "idle" and not salon.dans_porte(v.ici()))
		if l.size() > 0: var v: Voisin = l.pick_random(); chemin = salon.trouver(ici(), v.ici() + (ici() - v.ici()).normalized() * .95, self); but = "ami:" + v.id; v.attente = 9.; return
	var c: Array = salon.coins_.pick_random(); for o: Vector2 in salon.gens(self): if o.distance_to(c[0]) < .7: return
	chemin = salon.trouver(ici(), c[0], self); face = c[1]
func partir_de(p: Vector2) -> void:
	var c: Array = salon.coins_.filter(func(q: Array) -> bool: return q[0].distance_to(p) > 1.5 and salon.gens(self).all(func(o: Vector2) -> bool: return o.distance_to(q[0]) > .7))
	if c.is_empty(): c = salon.coins_.filter(func(q: Array) -> bool: return q[0].distance_to(p) > 1.5)
	if c.is_empty(): c = salon.coins_
	c = c.pick_random(); but = ""; chemin = salon.trouver(ici(), c[0], self); face = c[1]; attente = randf_range(7, 14)
func rejoindre(q: String) -> void:
	but = ""; var v: Voisin = salon.voisins[q]
	if v.occupe or v.assise or v.ami or v.clip != "idle" or v.ici().distance_to(ici()) > 1.5 or salon.dans_porte(ici()) or salon.dans_porte(v.ici()): attente = 1.; return
	ami = v; v.ami = self; v.chemin = PackedVector2Array(); mene = true; pause_ = 0.; var q_: Array = salon.partie.relations.causette(id, v.id); repliques = q_[0]; fache = q_[1]; muet = 4 if repliques.is_empty() else 0; vers_point(v.ici()); v.vers_point(ici())
func bavarder(dt: float) -> void: # un seul des deux mene la conversation
	tourner(dt); if not mene: return
	pause_ -= dt; if pause_ > 0.: return
	if repliques.is_empty() and muet <= 0: # tout est dit
		var a := ami; var f := fache; jouer("idle", .4); ami.jouer("idle", .4); quitter_ami(); salon.partie.relations.apres(id, a.id, f)
		return
	var e: Array = repliques.pop_front() if muet <= 0 else [id if muet % 2 == 0 else ami.id, "…"]; if muet > 0: muet -= 1
	pause_ = 2.4 if e[1] == "…" else maxf(clampf(e[1].length() * .055, 2.2, 5.), salon.duree_voix(e[0], e[1]) + .35)
	for v: Voisin in [self, ami]:
		var dit: bool = v.id == e[0]; v.parle = dit; v.jouer("parler" if dit else "idle", .4); if e[1] != "…": v.ressentir({fache = 1.} if fache else {sourire = .8}, 6.)
		if not dit: continue
		v.t = randf() * 20; salon.causerie.bulle(v, e[1], pause_); if e[1] != "…" and salon.causerie.v == null and not salon.sons.parle(): salon.sons.parler(v.id, e[1], v.position + Vector3(0, 1.5, 0), -11.)
