class_name Etapes extends RefCounted
# Enchainement d'une action dans la maison : aller, prendre, porter, s'asseoir, faire, laisser une trace.
# Une action de Partie.actions() demande un enchainement avec "trajet" ; tout le reste est commun.
# Traces : P.traces = [{n, k: assiette|plat|livre, u: meuble dessous (0 = sol), lx, lz: place sur ce meuble, x, y, z, (nom, b, dur: plat)}]
# En main : P.main = {k, l: [traces portees]}
const NOMS := {assiette = "Assiette sale", plat = "Plat", livre = "Livre"}
const POIDS := {assiette = 7., plat = 1., livre = 2.}
const MOUS := ["canape", "canape_b", "bergere", "fauteuil", "banc"] # assises confortables
const TABLES := ["ronde", "grande"]
const PRIS := {table_b = [Vector3(-.36, .04, .2), Vector3(.32, .12, .13)], ronde = [Vector3(.08, .1, .17)]} # deja occupe par le modele : x, z, rayon
const EVIER := .885
var partie: Partie; var tenu: MeshInstance3D; var pose_en := Vector3.INF; var tele: Node3D; var formes := {}
var salon: Node3D:
	get: return partie.salon
var P: Dictionary:
	get: return partie.P
func _init(p: Partie) -> void: partie = p

# ---------- sauvegarde ----------
static func convertir(P_: Dictionary, vieux: bool) -> void: # les anciennes parties comptaient la vaisselle
	for t: Dictionary in P_.traces: t.n = int(t.n); t.u = int(t.get("u", 0))
	if not vieux: return
	for i in int(P_.vaisselle): poser_sur(P_, {k = "assiette"}, "evier", Vector2(.06, .07), EVIER + i * .022)
	if P_.plat > 0.: poser_sur(P_, {k = "plat", nom = "Ton plat", b = {faim = P_.plat, fun = 6, confort = 12}, dur = 15.}, "gaziniere", Vector2(.1, .1), .93)
	P_.plat = 0.
static func poser_sur(P_: Dictionary, t: Dictionary, id: String, l: Vector2, y: float) -> void: # range une trace sur le premier meuble de ce type, sans la maison
	var n := 1
	for q: Dictionary in P_.traces: n = maxi(n, int(q.n) + 1)
	t.merge({n = n, u = 0, lx = 0., lz = 0., x = 1., y = 0., z = 1.}, true)
	for m: Dictionary in P_.meubles:
		if Meubles.famille(m.id) == id:
			var p := Vector2(m.x, m.z) + Meubles.tourner(l, m.r); t.merge({u = int(m.u), lx = l.x, lz = l.y, x = p.x, y = y, z = p.y}, true); break
	P_.traces.append(t)
func salir(n: int) -> void: # de la vaisselle de plus pres de l'evier
	for i in n: poser_sur(P, {k = "assiette"}, "evier", Vector2(.06, .07), EVIER + empiles(Vector2(.06, .07), "evier") * .022)
	montrer()
func empiles(l: Vector2, id: String) -> int:
	var n := 0
	for t: Dictionary in P.traces:
		var m := meuble(int(t.u)); if m.get("id", "") == id and Vector2(t.lx, t.lz).distance_to(l) < .06: n += 1
	return n
func meuble(u: int) -> Dictionary:
	for m: Dictionary in P.meubles:
		if int(m.u) == u: return m
	return {}
func sales() -> Array: return P.traces.filter(func(t: Dictionary) -> bool: return t.k == "assiette")
func trace(id: String) -> Dictionary:
	for t: Dictionary in P.traces:
		if "trace_%d" % int(t.n) == id: return t
	return {}
func desordre() -> float: # ce que les traces retirent au cadre
	var n := {}
	for t: Dictionary in P.traces: n[t.k] = n.get(t.k, 0) + 1
	return minf(42., n.get("assiette", 0) * POIDS.assiette) + n.get("plat", 0) * POIDS.plat + n.get("livre", 0) * POIDS.livre
func vieillir() -> void: # un plat oublie une journee n'est plus qu'une assiette sale
	for t: Dictionary in P.traces:
		if t.k == "plat" and P.t - t.get("t", P.t) > 1440.: t.k = "assiette"; montrer(); return

# ---------- ce qu'on peut faire d'une trace ----------
func actions(id: String) -> Array:
	var t := trace(id); if t.is_empty(): return []
	match t.k:
		"plat": return [partie.A("Manger ton plat", t.get("dur", 15.), t.b, {trajet = "manger", fin = partie.mange})]
		"livre": return [partie.A("Reprendre la lecture", 50, {fun = 42}, {trajet = "lire", pose = "lire"}), partie.A("Ranger le livre", 2, {}, {trajet = "ranger", si = "" if a("biblio") else "il manque une bibliothèque"})]
		"assiette":
			var non := "" if a("evier") or a_meuble("evier") else "il manque un évier"; var l := [partie.A("Débarrasser et laver", 8, {fun = -1}, {trajet = "ranger", si = non})]
			if sales().size() > 1: l.append(tout(non, "Tout débarrasser et laver"))
			return l
	return []
func tout(non := "", nom := "Laver la vaisselle") -> Dictionary: return partie.A(nom, 6 + sales().size() * 4, {fun = -3}, {trajet = "ranger", tout = true, si = non})
func a(id: String) -> bool: return salon.maison.objets.has(id)
func a_meuble(id: String) -> bool: return P.meubles.any(func(m: Dictionary) -> bool: return m.id == id)

# ---------- sieges ----------
func occupe(id: String) -> bool: # quelqu'un d'autre s'y trouve, ou y va
	var o: Dictionary = salon.maison.objets.get(id, {}); if not o.has("assise"): return false
	var p := Vector2(o.assise[0].x, o.assise[0].z)
	for v: Voisin in salon.voisins.values():
		if v.absent: continue
		if (v.assise or v.place > 0.) and v.ici().distance_to(p) < .75: return true
		if v.but == "fauteuil" and salon.siege_voisin().get("id", "") == id: return true
	return false
func siege_pris(id: String) -> bool: # le meuble de ce type devant lequel on est
	return salon.maison.objets.keys().any(func(k: String) -> bool: return salon.maison.objets[k].get("type", "") == id and occupe(k) and salon.maison.objets[k].acces.distance_to(ici()) < .5)
func poser_pret(t: Dictionary, o: Dictionary, p: Vector2) -> void: # le plat attend sur l'appareil qui l'a cuit
	var u := 0
	for k: int in partie.amenager.poses: if is_same(partie.amenager.poses[k], o.get("g")): u = k
	var m := meuble(u); if m.is_empty(): deposer(t, surface(p), p)
	else: deposer(t, {u = u, p = Vector2(m.x, m.z) + Meubles.tourner(Vector2(.1, .1), m.r), y = .93 if Meubles.famille(m.id) == "gaziniere" else o.boite.end.y}, p)
	montrer()
func reserve() -> String: return partie.act.get("lieu", "") if partie.act.get("siege", false) else "" # le siege ou le personnage va
func marche(de: Vector2, o: Dictionary) -> float: # longueur du trajet
	var l: PackedVector2Array = salon.trouver(de, o.acces, salon.joueur)
	if l.is_empty(): return 0. if de.distance_to(o.acces) < .4 else INF
	return l.size() * .16 if l[l.size() - 1].distance_to(o.acces) < .35 else INF
func siege(de: Vector2, note: Callable) -> String: # le meilleur siege libre ; note : malus en metres, INF pour refuser
	var m := 1e9; var b := ""
	for k: String in salon.maison.objets:
		var o: Dictionary = salon.maison.objets[k]
		if not o.has("assise") or not (o.get("type", "") in MOUS or o.get("type", "") == "chaise") or o.get("isole", false) or occupe(k): continue
		var n: float = note.call(o); if n >= 1e8: continue
		n += marche(de, o); if n < m: m = n; b = k
	return b if m < 25. else ""
func confort(o: Dictionary) -> float: return 0. if o.type in ["canape", "canape_b", "bergere", "fauteuil"] else (3. if o.type == "banc" else 2.)
func ou(p: Vector2) -> int: return Plan.ou(salon.plan.T, p)
func voit(o: Dictionary, ecran: Dictionary) -> float: # ce siege fait-il face a l'ecran ?
	var p := Vector2(o.assise[0].x, o.assise[0].z); var c: Vector3 = ecran.boite.get_center(); var d := Vector2(c.x, c.z) - p; var l := d.length()
	if l < 1.1 or l > 6.5 or ou(p) != ou(Vector2(c.x, c.z)): return INF
	var de_face := d.normalized().dot(Vector2(sin(o.assise[1]), cos(o.assise[1]))); var r: float = ecran.g.rotation.y; var angle := -d.normalized().dot(Vector2(sin(r), cos(r)))
	return INF if de_face < .55 or angle < .4 else (1. - de_face) * 6. + (1. - angle) * 4. + confort(o)
func table_de(o: Dictionary) -> Dictionary: # {u, p, y} : la place mise devant cette chaise
	if o.type != "chaise": return {}
	var s := Vector2(o.assise[0].x, o.assise[0].z); var f := Vector2(sin(o.assise[1]), cos(o.assise[1])); var m := 1e9; var b := {}
	for t: Dictionary in P.meubles:
		if not t.id in TABLES: continue
		var e := Meubles.emprise(t.id, Vector2(t.x, t.z), t.r).grow(-.15)
		for k: float in [0., .24, -.24]:
			var v := s + f * .47 + f.orthogonal() * k; var p := v.clamp(e.position, e.end); var d := p.distance_to(v) + absf(k) * .2 + (.3 if pile(p) > 0. or gene(t, p) else 0.)
			if p.distance_to(v) < .28 and (p - s).normalized().dot(f) > .6 and d < m: m = d; b = {u = int(t.u), p = p, y = Meubles.C[t.id][8] + pile(p)}
	return b
func pile(p: Vector2) -> float: # hauteur de vaisselle deja posee la
	var h := 0.
	for t: Dictionary in P.traces:
		if Vector2(t.x, t.z).distance_to(p) < .12: h += .034 if t.k == "livre" else .022
	return h
func gene(m: Dictionary, p: Vector2) -> bool: # un objet occupe deja ce coin du plateau
	var l := Meubles.tourner(p - Vector2(m.x, m.z), -m.r)
	for q: Vector3 in PRIS.get(m.id, []):
		if l.distance_to(Vector2(q.x, q.y)) < q.z: return true
	return P.meubles.any(func(q: Dictionary) -> bool: return Meubles.C.has(q.id) and Meubles.genre(q.id) == "pose" and Meubles.emprise(q.id, Vector2(q.x, q.z), q.r).grow(.1).has_point(p))

# ---------- poser quelque part ----------
func surface(de: Vector2, r := 1.35) -> Dictionary: # le plateau libre le plus proche : {u, p, y}
	var m := 1e9; var b := {}
	for t: Dictionary in P.meubles:
		var evier: bool = t.id == "evier"
		if not Meubles.C.has(t.id) or t.id == "bureau" or not evier and (Meubles.genre(t.id) != "" or Meubles.C[t.id].size() < 9): continue
		var c := Vector2(t.x, t.z); if c.distance_to(de) > r + 1. or ou(c) != ou(de): continue
		if evier:
			var p := c + Meubles.tourner(Vector2(.06, .07), t.r); var d := p.distance_to(de) + .1
			if d < r and d < m: m = d; b = {u = int(t.u), p = p, y = EVIER + pile(p)}
			continue
		var e := Meubles.emprise(t.id, c, t.r).grow(-.13); var nx := maxi(1, int(e.size.x / .12)); var nz := maxi(1, int(e.size.y / .12))
		for i in nx + 1:
			for j in nz + 1:
				var p := e.position + e.size * Vector2(float(i) / nx, float(j) / nz); var d := p.distance_to(de)
				if d > r or d + (.25 if pile(p) > 0. else 0.) >= m or gene(t, p): continue
				m = d + (.25 if pile(p) > 0. else 0.); b = {u = int(t.u), p = p, y = Meubles.C[t.id][8] + pile(p)}
	return b
func deposer(t: Dictionary, s: Dictionary, de: Vector2) -> void: # sur un plateau, sinon par terre
	var n := 1
	for q: Dictionary in P.traces + P.main.get("l", []): n = maxi(n, int(q.get("n", 0)) + 1)
	if not t.has("n"): t.n = n
	t.t = P.t
	if s.is_empty():
		var q := de
		for k in 12:
			var c := de + Vector2(.42, 0).rotated(k * TAU / 12.)
			if salon.relie(c) and ou(c) == ou(de) and pile(c) == 0. and not salon.dans_porte(c): q = c; break
		t.merge({u = 0, lx = 0., lz = 0., x = q.x, y = pile(q), z = q.y}, true)
	else:
		var m := meuble(s.u); var l := Meubles.tourner(s.p - Vector2(m.x, m.z), -m.r); t.merge({u = s.u, lx = l.x, lz = l.y, x = s.p.x, y = s.y, z = s.p.y}, true)
	P.traces.append(t)
func tout_poser(de: Vector2) -> void: # on repose ce qu'on avait en main
	for t: Dictionary in P.main.get("l", []): deposer(t, surface(de), de)
	P.main = {}
func suivre_meubles() -> void: # les traces suivent leur meuble ; s'il est vendu elles tombent
	var tenus: int = int(partie.amenager.main.get("u", 0)) if not partie.amenager.main.is_empty() else 0
	for t: Dictionary in P.traces:
		var u := int(t.get("u", 0))
		if u > 0 and u != tenus:
			var m := meuble(u)
			if m.is_empty(): t.u = 0; t.y = 0.
			else: var p := Vector2(m.x, m.z) + Meubles.tourner(Vector2(t.lx, t.lz), m.r); t.x = p.x; t.z = p.y
		if int(t.u) == 0 and not salon.libre(Vector2(t.x, t.z)) and tenus == 0: var q: Vector2 = salon.refuge(Vector2(t.x, t.z)); t.x = q.x; t.z = q.y; t.y = 0.
func approche(p: Vector2, u: int) -> Vector2: # d'ou l'on peut l'attraper
	for o: Dictionary in salon.maison.objets.values():
		if u > 0 and is_same(o.get("g"), partie.amenager.poses.get(u)) and not o.get("isole", false) and o.acces.distance_to(p) < 1.1: return o.acces
	var m := 1e9; var b := Vector2.INF; var ici := ou(p)
	for x in range(-8, 9):
		for y in range(-8, 9):
			var c := (p / .15).round() * .15 + Vector2(x, y) * .15; var d := absf(c.distance_to(p) - .4)
			if d < m and c.distance_to(p) < 1.2 and salon.CASES.has_point(Vector2i((c / .15).round())) and salon.reliees[salon.case_(Vector2i((c / .15).round()))] == 1 and ou(c) == ici: m = d; b = c
	return b
func montrer() -> void: # traces visibles et cliquables ; appele par decors() et apres chaque changement de meubles
	if partie.simule or not partie.is_inside_tree() or salon.plan == null: return
	if partie.act.is_empty() and not P.main.is_empty(): tout_poser(Vector2(P.pos[0], P.pos[1]) if P.pos.size() == 2 else Vector2(salon.joueur.position.x, salon.joueur.position.z)) # partie quittee les mains pleines
	suivre_meubles(); P.vaisselle = mini(sales().size(), 99)
	var objets: Dictionary = salon.maison.objets
	for k: String in objets.keys():
		if k.begins_with("trace_") or k == "evier": objets.erase(k)
	for k: String in partie.ombres.keys():
		if k.begins_with("trace_"): partie.ombres[k].queue_free(); partie.ombres.erase(k)
	for t: Dictionary in P.traces:
		var k := "trace_%d" % int(t.n); var u := int(t.u); var tenue: bool = u > 0 and meuble(u).is_empty()
		if tenue: continue # le meuble est dans la main du decorateur
		var g := forme(t.k, int(t.n)); salon.add_child(g); g.position = Vector3(t.x, t.y, t.z); g.rotation.y = int(t.n) * 1.7; partie.ombres[k] = g
		if meuble(u).get("id", "") == "evier" and t.k == "assiette": continue # la pile de l'evier se lave d'un bloc
		var p := Vector2(t.x, t.z); var a_ := approche(p, u); var isole := a_ == Vector2.INF; if isole: a_ = p
		salon.maison.objet(k, t.get("nom", NOMS[t.k]), Vector3(t.x, t.y + .06, t.z), Vector3(.28, .16, .28), a_, atan2(p.x - a_.x, p.y - a_.y), {trace = true, isole = isole})
	var ev := {}
	for q: Dictionary in P.meubles:
		if q.id == "evier" and partie.amenager.poses.has(int(q.u)): ev = q; break
	if ev.is_empty() or sales().is_empty() and P.main.get("k", "") != "assiette": return
	var p := Vector2(ev.x, ev.z); var accs := Meubles.acces("evier", p, ev.r); var bons := accs.filter(func(x: Vector2) -> bool: return salon.relie(x)); var a_: Vector2 = accs[0] if bons.is_empty() else bons[0]; var q := p + Meubles.tourner(Vector2(-.14, .07), ev.r)
	salon.maison.objet("evier", "Vaisselle sale", Vector3(q.x, .95, q.y), Vector3(.75, .25, .5) if absf(sin(ev.r)) < .5 else Vector3(.5, .25, .75), a_, atan2(q.x - a_.x, q.y - a_.y), {isole = bons.is_empty()})

# ---------- formes ----------
func forme(k: String, n := 0) -> MeshInstance3D:
	var c := "%s%d" % [k, n % 2 if k in ["assiette", "plat"] else 0]
	if not formes.has(c):
		var o := Moule.new(4); var M: Dictionary = salon.M; var U := func(x: Color, r := .6) -> Material: return salon.maison.teinte(x, r)
		if k in ["assiette", "plat"]: o.tour(M.faience if n % 2 == 0 else M.bleu, Vector3.ZERO, [[0, .004], [.06, .002], [.115, .018], [.115, .022], [.07, .009], [0, .008]], 32)
		match k:
			"assiette":
				o.tour(U.call(Color(.42, .20, .08), .25), Vector3(.012, .0095, -.01), [[.05, 0], [.035, .0012], [0, .0015]], 20, 1, Basis(), .35, 5)
				for q: Vector3 in [Vector3(-.045, .011, .02), Vector3(.03, .011, .045), Vector3(.05, .012, -.02)]: o.pave(U.call(Color(.70, .48, .22)), q, Vector3(.012, .007, .009), .003)
				couvert(o)
			"plat":
				o.tour(U.call(Color(.86, .66, .30)), Vector3(-.02, .009, -.01), [[.062, 0], [.055, .02], [.03, .034], [0, .038]], 24, 1, Basis(), .16, 7)
				o.tour(U.call(Color(.55, .14, .06), .35), Vector3(-.015, .038, -.008), [[.036, 0], [.022, .009], [0, .011]], 18, 1, Basis(), .2, 5)
				for q: Vector2 in [Vector2(.055, .03), Vector2(.045, .05), Vector2(.062, .008)]: o.tour(U.call(Color(.22, .38, .12)), Vector3(q.x, .009, q.y), [[0, 0], [.014, .004], [.012, .018], [0, .022]], 10)
				couvert(o)
			"livre": salon.livre(o, Vector3.ZERO, Vector3(.17, .034, .24), Color(.45, .10, .08), 0.)
			"livre_ouvert":
				for s: float in [-1., 1.]:
					var r := Basis(Vector3.BACK, s * .16); o.pave(U.call(Color(.45, .10, .08), .55), Vector3(s * .078, .004 + .012, 0), Vector3(.158, .006, .23), .002, 1, r); o.pave(M.page, Vector3(s * .076, .014 + .012, 0), Vector3(.148, .014, .218), .003, 1, r)
			"papier": o.pave(M.page, Vector3.ZERO, Vector3(.15, .003, .21), .001)
			"arrosoir":
				var v: Material = U.call(Color(.24, .42, .36), .35); o.tour(v, Vector3(0, -.09, 0), [[0, 0], [.075, 0], [.08, .01], [.07, .16], [.055, .165], [.05, .15]], 28)
				o.tour(v, Vector3(0, -.05, .06), [[.018, 0], [.010, .22], [.03, .24], [0, .25]], 14, 1, Basis(Vector3.RIGHT, .85)); o.nappe(v, func(x: float, y: float) -> Vector3: var w := x * PI; return Vector3(cos(y * TAU) * .008, .07 + sin(w) * (.07 + .008 * sin(y * TAU)), -cos(w) * (.06 + .008 * sin(y * TAU))), 16, 8)
		formes[c] = o.maille()
	var g := MeshInstance3D.new(); g.mesh = formes[c]; g.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; return g
func couvert(o: Moule) -> void: o.pave(salon.M.inox, Vector3(.0, .024, .03), Vector3(.19, .003, .010), .001, 1, Basis(Vector3.UP, .5)); o.pave(salon.M.inox, Vector3(-.075, .025, .071), Vector3(.045, .003, .022), .001, 1, Basis(Vector3.UP, .5))
func montrer_tenu(k: String) -> void:
	if tenu: tenu.queue_free(); tenu = null
	pose_en = Vector3.INF; if k == "": return
	tenu = forme(k); salon.add_child(tenu)
	for i in range(1, P.main.get("l", []).size() if k == "assiette" else 1): var g := forme(k, i); tenu.add_child(g); g.position.y = i * .022
	suivre_main()
func suivre_main() -> void: # ce qu'on tient suit les mains
	if tele: var l := .75 + .25 * sin(Time.get_ticks_msec() * .0071) * sin(Time.get_ticks_msec() * .0023); (tele.get_child(0) as OmniLight3D).light_energy = .9 * l; ((tele.get_child(1) as MeshInstance3D).material_override as StandardMaterial3D).emission = Color(.35, .55, .75).lerp(Color(.8, .62, .45), .5 + .5 * sin(Time.get_ticks_msec() * .0011)) * l
	if tenu == null: return
	var j: Humain = salon.joueur; tenu.visible = j.visible
	if pose_en != Vector3.INF: tenu.global_transform = Transform3D(j.global_basis, pose_en); return
	var m := func(c: String) -> Vector3: return j.sq.global_transform * j.sq.get_bone_global_pose(j.rang["main" + c]).origin
	var g: Vector3 = m.call("G"); var d: Vector3 = m.call("D"); var av := j.global_basis.z; var k: String = P.main.get("k", "")
	if partie.act.get("geste", "").begins_with("manger"): tenu.global_transform = Transform3D(j.global_basis, g + av * .07 - j.global_basis.x * .07 + Vector3(0, .02, 0))
	elif partie.act.get("geste", "").begins_with("lire") or partie.act.get("a", {}).get("pose", "") == "lire": tenu.global_transform = Transform3D(j.global_basis * Basis(Vector3.RIGHT, .75), (g + d) / 2 + av * .06 + Vector3(0, .02, 0))
	else: tenu.global_transform = Transform3D(j.global_basis * (Basis(Vector3.UP, PI / 2) if k == "livre" else Basis()), (g + d) / 2 + av * .07 + Vector3(0, .015, 0))
func allumer(on: bool, o := {}) -> void: # l'ecran eclaire la piece pendant qu'on regarde
	if not on or o.is_empty():
		if tele: tele.queue_free(); tele = null
		return
	if tele: return
	tele = Node3D.new(); var l := OmniLight3D.new(); l.light_color = Color(.62, .78, 1.); l.omni_range = 2.8; l.light_bake_mode = Light3D.BAKE_DISABLED; l.position = Vector3(-.07, .75, .5); tele.add_child(l)
	var q := MeshInstance3D.new(); var pl := QuadMesh.new(); pl.size = Vector2(.46, .36); q.mesh = pl; q.material_override = salon.maison.lueur(Color(.1, .12, .14), 1.6); q.position = Vector3(-.07, .71, .1725); if o.get("type", "") == "tele_b": pl.size = Vector2(1.1, .62); q.position = Vector3(0, .84, .042); q.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; tele.add_child(q); o.g.add_child(tele)

# ---------- enchainement ----------
func preparer(act: Dictionary) -> bool: # vrai si l'action se fait en plusieurs etapes
	var a_: Dictionary = act.a; var tr: String = a_.get("trajet", ""); act.lieu = act.o; act.geste = a_.get("geste", "")
	if a_.has("outil"): montrer_tenu(a_.outil)
	if tr == "": return false
	a_ = a_.duplicate(); a_.b = a_.b.duplicate(); act.a = a_; var pas: Array[Dictionary] = []; var o: Dictionary = salon.maison.objets[act.o]; var t := trace(act.o)
	match tr:
		"lire": pas = [{e = "prendre", k = "livre", t = t}, {e = "place", note = func(q: Dictionary) -> float: return confort(q)}]
		"tele": pas = [{e = "tele"}, {e = "place", note = voit.bind(o)}]
		"radio": var c: Vector3 = o.boite.get_center(); pas = [{e = "place", note = func(q: Dictionary) -> float: return INF if ou(q.acces) != ou(Vector2(c.x, c.z)) or q.acces.distance_to(Vector2(c.x, c.z)) > 7. else confort(q)}]
		"manger": pas = [{e = "prendre", k = "plat", t = t if not t.is_empty() else {k = "plat", nom = a_.get("plat", "Plat entamé"), b = a_.b.duplicate(), dur = a_.dur}}, {e = "place", note = func(q: Dictionary) -> float: return -4. if not table_de(q).is_empty() else confort(q) + 2.}]
		"ranger":
			var l: Array = (sales() if a_.has("tout") else [t]).duplicate(); var p: Vector2 = o.acces; var dest := "biblio" if not l.is_empty() and l[0].k == "livre" else "evier"
			if dest == "evier": l = l.filter(func(q: Dictionary) -> bool: return meuble(int(q.u)).get("id", "") != "evier" or is_same(q, t)) # celles de l'evier y sont deja
			while not l.is_empty():
				l.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return Vector2(x.x, x.z).distance_to(p) < Vector2(y.x, y.z).distance_to(p)); var q: Dictionary = l.pop_front(); var ob: Dictionary = salon.maison.objets.get("trace_%d" % int(q.n), {})
				if ob.is_empty() or ob.isole: continue
				if not is_same(q, t): pas.append({e = "aller", o = ob.id})
				p = ob.acces; pas.append({e = "prendre", k = q.k, t = q})
			pas.append({e = "aller", o = dest}); a_.pose = "agir"; act.lieu = dest
	act.pas = pas; suivante(); return true
func suivante() -> void: # etape suivante de l'action en cours
	var act := partie.act; if act.is_empty(): return
	if act.pas.is_empty(): act.erase("pas"); partie.commencer(); return
	var s: Dictionary = act.pas.pop_front(); act.s = s; salon.joueur.geste = "porter" if tenu else ""
	match s.e:
		"aller": aller(s.o)
		"prendre", "tele": act.etat = "geste"; act.t = 0.; act.fin = 1.6; if not s.get("t", {}).is_empty() and s.t.has("x"): regarder(Vector2(s.t.x, s.t.z)); if tenu == null: salon.joueur.geste = "agir"
		"place": placer(s.note)
func regarder(p: Vector2) -> void: var j: Humain = salon.joueur; j.rotation.y = atan2(p.x - j.position.x, p.y - j.position.z)
func ici() -> Vector2: return Vector2(salon.joueur.position.x, salon.joueur.position.z)
func aller(id: String) -> void:
	var o: Dictionary = salon.maison.objets.get(id, {}); partie.act.etat = "aller"
	if o.is_empty() or o.get("isole", false): partie.toast("Impossible d’y accéder."); partie.finir(false); return
	vers(o.acces)
func vers(p: Vector2) -> void:
	partie.act.etat = "aller"; salon.ecarter(p); salon.aller(p, "acte")
	if salon.chemin.is_empty() and ici().distance_to(p) > .4: partie.toast("Impossible d’y accéder."); partie.finir(false)
func placer(note: Callable) -> void: # le meilleur siege, sinon debout sur place
	var act := partie.act; var k := siege(ici(), note); act.siege = k != ""; act.note = note
	if k == "":
		var s := surface(ici(), 5.) if act.a.trajet == "manger" else {}; var p := approche(s.p, s.u) if not s.is_empty() else Vector2.INF # debout, mais pres d'un plateau
		if p == Vector2.INF: suivante()
		else: act.debout = s.p; vers(p)
		return
	act.lieu = k; aller(k)
func avancer(gm: float) -> void: # un geste : prendre, allumer
	var act := partie.act; act.t += gm; if act.t < act.fin: return
	var s: Dictionary = act.s
	if s.e == "tele": allumer(true, salon.maison.objets.get(act.o, {})); partie.son("clic", -14.)
	else:
		if s.t.has("n"):
			if not P.traces.has(s.t): partie.toast("Ce n’est plus possible."); partie.finir(false); return
			P.traces.erase(s.t)
		var l: Array = P.main.get("l", []); l.append(s.t if not s.t.is_empty() else {k = s.k}); P.main = {k = s.k, l = l}; montrer_tenu(s.k); montrer(); if s.k == "assiette": partie.son("couverts", -16.)
	suivante()
func arrive() -> void: # au bout d'un trajet
	var act := partie.act
	if act.get("siege", false) and occupe(act.lieu): # on s'est fait prendre la place
		act.essais = act.get("essais", 0) + 1; act.siege = false
		if act.essais < 4: placer(act.note); return
		act.lieu = act.o
	suivante()
func commencer(act: Dictionary) -> void: # juste apres la mise en place : ce que les mains font
	var a_: Dictionary = act.a; var tr: String = a_.get("trajet", ""); var j: Humain = salon.joueur; if tr == "": return
	var o: Dictionary = salon.maison.objets.get(act.lieu, {}); var assis: bool = act.get("siege", false)
	if assis and o.get("type", "") in MOUS: a_.b.confort = maxf(a_.b.get("confort", 0), 30. if tr != "manger" else 14.)
	match tr:
		"lire": montrer_tenu("livre_ouvert"); act.geste = "lire_assis" if assis else "lire"
		"manger":
			act.geste = "manger" if assis else "manger_debout"; act.place = table_de(o) if assis else {}
			if not act.place.is_empty(): pose_en = Vector3(act.place.p.x, act.place.y, act.place.p.y)
		"ranger": montrer_tenu(""); act.geste = "agir"
	if not assis: j.geste = act.geste
	if not assis and act.has("debout"): regarder(act.debout)
	if not assis and tr in ["tele", "radio"]: var c: Vector3 = salon.maison.objets[act.o].boite.get_center(); regarder(Vector2(c.x, c.z)); j.geste = ""
func terminer(o: Dictionary, ok: bool) -> void: # ce que l'action laisse derriere elle
	montrer_tenu(""); allumer(false); salon.joueur.geste = ""; if not o.has("a"): return
	var main: Dictionary = P.main; P.main = {}; var p := ici(); var lieu: Dictionary = salon.maison.objets.get(o.get("lieu", o.o), {})
	if o.etat == "faire" and o.a.pose == "assis" and lieu.has("acces") and not lieu.get("isole", false) and not salon.libre(p): salon.aller(lieu.acces) # on se degage de la table
	var part: float = clampf(o.get("t", 0.) / maxf(o.a.dur, .01), 0., 1.) if o.etat == "faire" else 0.
	if main.is_empty():
		if o.etat == "geste" and o.a.cout > 0: P.argent += o.a.cout # rien n'a ete servi
		return
	match o.a.trajet:
		"manger":
			var t: Dictionary = main.l[0]
			if ok or part > .85: t = {k = "assiette"}
			else: t.b = t.b.duplicate(); t.dur = maxf(4., t.dur * (1. - part)); for k: String in t.b: t.b[k] *= 1. - part
			t.erase("n"); deposer(t, o.get("place", {}) if not o.get("place", {}).is_empty() else surface(p), p); if ok: partie.son("couverts", -14.)
		"lire":
			var s := surface(p)
			if ok and (s.is_empty() or P.traces.filter(func(t: Dictionary) -> bool: return t.k == "livre").size() >= 3) and a("biblio"): # rien pour le poser : on le rapporte
				partie.file.push_front({o = "biblio", nom = "Reposer le livre"}); montrer_tenu("livre"); salon.joueur.geste = "porter"
			else: deposer(main.l[0], s, p)
		"ranger":
			var l: Array = main.l; if not ok: l = l.slice(int(part * l.size()))
			else: l = []; if o.a.has("tout") or o.lieu == "evier" and not o.o.begins_with("trace_"): P.traces = P.traces.filter(func(t: Dictionary) -> bool: return t.k != "assiette" or meuble(int(t.u)).get("id", "") != "evier")
			P.main = {k = main.k, l = l}; tout_poser(p); if ok and main.k == "livre": partie.son("page", -14.)
	montrer()
