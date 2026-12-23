class_name Plan extends RefCounted
# La maison comme donnee : murs (axes), ouvertures, revetements, sols. Tout est reconstruit a partir de D
# Mur : {u, a: [x, z], b: [x, z], f: [papier cote normale, papier cote oppose], o: [ouvertures]} ; a < b, normale = (-dz, dx)
# Ouverture : {t: "p" porte ou "f" fenetre, s: style, p: distance depuis a, c: couleur, r: rideau}
const E := .16; const H := 2.7; const PAS := .2; const O := Vector2(-3.68, -2.88)
const TERRAIN := Rect2(-5.28, -6.48, 15.2, 11.6); const MARCHE := Rect2(-5.1, -6.3, 15., 12.6)
const PORTES := { # nom, prix, largeur, hauteur
	panneaux = ["Porte à panneaux", 45, .9, 2.08], pleine = ["Porte lisse", 30, .9, 2.08], vitree = ["Porte vitrée", 70, .9, 2.08], entree = ["Porte d’entrée", 85, 1., 2.1], double = ["Double porte vitrée", 130, 1.6, 2.1], arche = ["Passage ouvert", 25, 1.2, 2.2]}
const FENETRES := { # nom, prix, largeur, appui, hauteur
	classique = ["Fenêtre classique", 50, 1.3, .92, 1.38], grande = ["Grande fenêtre", 65, 1.75, .92, 1.38], haute = ["Fenêtre haute", 75, 1.5, .55, 1.75], cuisine = ["Fenêtre de cuisine", 40, 1.1, 1.18, .98], carree = ["Fenêtre carrée", 45, 1.25, 1.2, .95], petite = ["Lucarne", 25, .6, 1.5, .62], etroite = ["Fenêtre étroite", 40, .6, .5, 1.8], baie = ["Baie vitrée", 140, 2.3, .12, 2.15]}
const COULEURS := {blanc = ["Blanc", Color(.93, .92, .88)], creme = ["Crème", Color(.86, .77, .58)], bois = ["Bois", Color(.36, .20, .10)], port = ["Bleu port", Color(.09, .24, .42)], canard = ["Vert canard", Color(.16, .30, .30)], menthe = ["Menthe", Color(.42, .62, .54)], rouge = ["Rouge phare", Color(.58, .09, .07)], jaune = ["Mirabelle", Color(.88, .60, .13)], rose = ["Vieux rose", Color(.72, .42, .42)], noir = ["Noir", Color(.045, .045, .05)]}
const RIDEAUX := {"": ["Sans rideau", Color(.3, .4, .55)], "voile": ["Voile", Color(.95, .91, .82)], "bleu": ["Bleu", Color(.16, .30, .52)], "ocre": ["Ocre", Color(.80, .50, .16)], "bordeaux": ["Bordeaux", Color(.45, .10, .12)], "sauge": ["Sauge", Color(.45, .56, .40)], "rose": ["Rose", Color(.82, .52, .52)]}
const PAPIERS := { # nom, prix au metre, famille, motif, couleurs... ; suffixe "_c" : credence ou soubassement carrele
	papier = ["Feuillage d’Odette", 3, "Papiers peints", "tex", "papier", Color(1.12, 1.12, 1.08)], rose = ["Feuillage rosé", 3, "Papiers peints", "tex", "papier", Color(1.2, 1.0, 1.02)], feuille_bleu = ["Feuillage bleu", 3, "Papiers peints", "tex", "papier", Color(.62, .84, 1.25)], feuille_or = ["Feuillage doré", 4, "Papiers peints", "tex", "papier", Color(1.35, 1.02, .55)],
	rayures = ["Rayures bleu marine", 3, "Papiers peints", "rayures", Color(.90, .88, .80), Color(.17, .28, .45)], rayures_r = ["Rayures framboise", 3, "Papiers peints", "rayures", Color(.93, .86, .78), Color(.66, .22, .26)], rayures_v = ["Rayures sauge", 3, "Papiers peints", "rayures", Color(.90, .89, .80), Color(.46, .57, .42)],
	losanges = ["Losanges moutarde", 4, "Papiers peints", "losanges", Color(.80, .58, .18), Color(.88, .72, .38)], losanges_n = ["Losanges nuit", 4, "Papiers peints", "losanges", Color(.07, .13, .24), Color(.15, .24, .38)], fleurs = ["Fleurettes", 4, "Papiers peints", "fleurs", Color(.92, .88, .78), Color(.74, .32, .30)], fleurs_b = ["Fleurettes bleues", 4, "Papiers peints", "fleurs", Color(.90, .90, .86), Color(.22, .38, .62)],
	platre = ["Blanc cassé", 1, "Peintures", "tex", "platre", Color(1.0, .98, .93)], jaune = ["Jaune beurre", 2, "Peintures", "tex", "platre", Color(.98, .88, .62)], bleu = ["Bleu d’eau", 2, "Peintures", "tex", "platre", Color(.66, .82, .86)], sauge = ["Vert sauge", 2, "Peintures", "tex", "platre", Color(.62, .72, .56)], terre = ["Terracotta", 2, "Peintures", "tex", "platre", Color(.86, .46, .30)], prune = ["Prune", 2, "Peintures", "tex", "platre", Color(.44, .24, .36)], nuit = ["Bleu nuit", 2, "Peintures", "tex", "platre", Color(.14, .22, .36)], perle = ["Gris perle", 2, "Peintures", "tex", "platre", Color(.70, .71, .72)], lilas = ["Vieux rose", 2, "Peintures", "tex", "platre", Color(.88, .66, .64)],
	jaune_c = ["Jaune et crédence", 4, "Carrelages et bois", "bande", "jaune", "faience", .85, 1.35], bleu_c = ["Bleu et faïence", 5, "Carrelages et bois", "bande", "bleu", "faience", 0., 1.44], metro = ["Carreaux métro", 5, "Carrelages et bois", "briques", Color(.88, .88, .85), Color(.60, .60, .57), .14], faience_b = ["Damier bleu", 5, "Carrelages et bois", "carreaux", Color(.86, .87, .85), Color(.24, .42, .60)], lambris = ["Lambris blanc", 5, "Carrelages et bois", "lames", Color(.90, .88, .82)], lambris_v = ["Lambris vert d’eau", 5, "Carrelages et bois", "lames", Color(.50, .64, .58)], lambris_b = ["Lambris bois", 6, "Carrelages et bois", "lames", Color(.46, .27, .14)], soubassement = ["Lambris bas et feuillage", 5, "Carrelages et bois", "bande", "papier", "lambris", 0., 1.0], soubassement_b = ["Lambris bas et blanc", 4, "Carrelages et bois", "bande", "platre", "lambris_v", 0., 1.0],
	crepi = ["Crépi crème", 2, "Façades", "tex", "platre", Color(1.05, .98, .88)], crepi_r = ["Crépi rose", 2, "Façades", "tex", "platre", Color(.92, .62, .52)], crepi_b = ["Crépi bleu pâle", 2, "Façades", "tex", "platre", Color(.62, .74, .84)], brique = ["Briques rouges", 5, "Façades", "briques", Color(.52, .20, .13), Color(.62, .57, .50), .9], granit = ["Granit de l’île", 5, "Façades", "briques", Color(.43, .42, .40), Color(.66, .62, .54), .92], bardage = ["Bardage bleu", 5, "Façades", "bardage", Color(.22, .38, .50)], bardage_b = ["Bardage blanc", 5, "Façades", "bardage", Color(.88, .87, .82)]}
const SOLS := { # nom, prix au metre carre, bruit de pas, motif
	parquet = ["Parquet d’Odette", 3, "bois", "tex", "parquet", Color(1.18, 1.12, 1.05), 2.4], parquet_f = ["Parquet foncé", 3, "bois", "tex", "parquet", Color(.52, .44, .40), 2.4], parquet_c = ["Parquet blanchi", 4, "bois", "tex", "parquet", Color(1.75, 1.85, 1.9), 2.4], damier = ["Damier vert", 3, "carreau", "carreaux", Color(.80, .77, .68), Color(.30, .42, .36), 1.2], damier_n = ["Damier noir et blanc", 4, "carreau", "carreaux", Color(.86, .85, .82), Color(.06, .06, .07), 1.2], damier_r = ["Damier rouge", 4, "carreau", "carreaux", Color(.86, .80, .68), Color(.50, .12, .09), 1.2],
	mosaique = ["Mosaïque bleue", 4, "carreau", "mosaique", Color(.82, .85, .86), Color(.62, .74, .78), 1.], tomettes = ["Tomettes", 3, "carreau", "carreaux", Color(.58, .26, .15), Color(.50, .22, .13), 1.], dalles = ["Dalles de pierre", 3, "carreau", "carreaux", Color(.60, .57, .50), Color(.55, .53, .48), 2.], moquette_b = ["Moquette bleue", 2, "herbe", "tex", "toile", Color(.20, .32, .50), .5], moquette_r = ["Moquette bordeaux", 2, "herbe", "tex", "toile", Color(.42, .12, .13), .5], moquette_c = ["Moquette crème", 2, "herbe", "tex", "toile", Color(.80, .72, .58), .5]}
var salon: Node3D; var D := {}; var T := {}; var cles := {}; var faits := {}; var barres: Array[Rect2] = []; var pleins: Array[Rect2] = []; var seuils: Array[Vector2] = []; var degages: Array[Rect2] = []; var sol_: Node3D; var plafond_: Node3D; var entiers := false
func _init(s: Node3D) -> void: salon = s
static func neuf() -> Dictionary: # la maison d'Odette
	var m := []; var n := func(ax: float, az: float, bx: float, bz: float, f: Array, o := []) -> void: m.append({u = m.size() + 1, a = [ax, az], b = [bx, bz], f = f, o = o})
	var W := -3.68; var X := 3.68; var R := 6.68; var Z := 8.68; var N := -2.88; var C := -.02; var S := 2.88
	n.call(W, N, X, N, ["papier", ""], [f_("grande", 2.68, "voile")]); n.call(X, N, R, N, ["jaune_c", ""], [f_("cuisine", 1.52)]); n.call(R, N, Z, N, ["bleu_c", ""], [f_("petite", 1.02)])
	n.call(Z, N, Z, C, ["bleu_c", ""]); n.call(Z, C, Z, S, ["rose", ""], [f_("carree", 1.77)]); n.call(W, S, X, S, ["", "papier"], [p_("entree", 4.88, "canard")]); n.call(X, S, Z, S, ["", "rose"]); n.call(W, N, W, S, ["", "papier"], [f_("haute", 2.93, "voile")])
	n.call(X, N, X, C, ["papier", "jaune"], [p_("panneaux", 1.68)]); n.call(X, C, X, S, ["papier", "rose"], [p_("panneaux", 1.47)]); n.call(X, C, R, C, ["rose", "jaune"]); n.call(R, C, Z, C, ["rose", "bleu"], [p_("panneaux", 1.02)]); n.call(R, N, R, C, ["jaune", "bleu"])
	return {v = 1, uid = m.size(), murs = m, sols = [[0., 0., "parquet"], [5.2, -1.4, "damier"], [7.7, -1.4, "mosaique"], [6., 1.5, "parquet"]]}
static func f_(s: String, p: float, r := "", c := "blanc") -> Dictionary: return {t = "f", s = s, p = p, c = c, r = r}
static func p_(s: String, p: float, c := "blanc") -> Dictionary: return {t = "p", s = s, p = p, c = c, r = ""}
# ---------- geometrie ----------
static func A(w: Dictionary) -> Vector2: return Vector2(w.a[0], w.a[1])
static func B(w: Dictionary) -> Vector2: return Vector2(w.b[0], w.b[1])
static func long(w: Dictionary) -> float: return A(w).distance_to(B(w))
static func dir(w: Dictionary) -> Vector2: return (B(w) - A(w)).normalized()
static func normale(w: Dictionary) -> Vector2: var d := dir(w); return Vector2(-d.y, d.x)
static func large(o: Dictionary) -> float: return PORTES[o.s][2] if o.t == "p" else FENETRES[o.s][2]
static func tranche(w: Dictionary, t0: float, t1: float, e := E / 2) -> Rect2: var p := A(w) + dir(w) * t0; var q := A(w) + dir(w) * t1; var n := normale(w).abs() * e; return Rect2(p.min(q) - n, (q - p).abs() + n * 2.)
static func boite(w: Dictionary) -> Rect2: return tranche(w, -E / 2, long(w) + E / 2)
static func analyser(murs: Array) -> Dictionary: # grille faite des bords de murs : pieces fermees et dehors
	var xs := [TERRAIN.position.x - 3., TERRAIN.end.x + 3.]; var zs := [TERRAIN.position.y - 3., TERRAIN.end.y + 4.]; var rs: Array[Rect2] = []
	for w: Dictionary in murs: var r := boite(w); rs.append(r); xs.append_array([r.position.x, r.end.x]); zs.append_array([r.position.y, r.end.y])
	xs = tri_(xs); zs = tri_(zs); var nx := xs.size() - 1; var nz := zs.size() - 1; var cel := PackedInt32Array(); cel.resize(nx * nz); cel.fill(-2)
	for r in rs:
		for j in nz:
			var z: float = (zs[j] + zs[j + 1]) / 2.; if z < r.position.y or z > r.end.y: continue
			for i in nx: var x: float = (xs[i] + xs[i + 1]) / 2.; if x > r.position.x and x < r.end.x: cel[j * nx + i] = -1
	var n := 0
	for k in cel.size():
		if cel[k] != -2: continue
		var pile := [k]; cel[k] = n
		while not pile.is_empty():
			var q: int = pile.pop_back(); for v: int in voisines(q, nx, nz): if cel[v] == -2: cel[v] = n; pile.append(v)
		n += 1
	var sol := cel.duplicate(); var file := []; for k in sol.size(): if sol[k] > 0: file.append(k)
	while not file.is_empty(): # le sol passe sous les murs
		var q: int = file.pop_front(); for v: int in voisines(q, nx, nz): if sol[v] == -1: sol[v] = sol[q]; file.append(v)
	return {xs = PackedFloat64Array(xs), zs = PackedFloat64Array(zs), nx = nx, nz = nz, cel = cel, sol = sol, n = n}
static func tri_(l: Array) -> Array:
	l.sort(); var o := []; for v: float in l: if o.is_empty() or v - o[-1] > .002: o.append(v)
	return o
static func voisines(q: int, nx: int, nz: int) -> Array:
	var o := []; var i := q % nx; var j := q / nx
	if i > 0: o.append(q - 1)
	if i < nx - 1: o.append(q + 1)
	if j > 0: o.append(q - nx)
	if j < nz - 1: o.append(q + nx)
	return o
static func ou(t: Dictionary, p: Vector2, quoi := "cel") -> int: # 0 dehors, 1... pieces, -1 dans un mur
	var i: int = clampi(t.xs.bsearch(p.x) - 1, 0, t.nx - 1); var j: int = clampi(t.zs.bsearch(p.y) - 1, 0, t.nz - 1); return t[quoi][j * t.nx + i]
static func rects(t: Dictionary, r: int, quoi := "sol") -> Array[Rect2]: # surface d'une piece en grands rectangles ; r = -9 : toutes
	var o: Array[Rect2] = []; var g: PackedInt32Array = t[quoi]; var nx: int = t.nx; var pris := {}; var bon := func(k: int) -> bool: return not pris.has(k) and (g[k] == r or (r == -9 and g[k] > 0))
	for j: int in t.nz:
		for i in nx:
			if not bon.call(j * nx + i): continue
			var a := i; while a + 1 < nx and bon.call(j * nx + a + 1): a += 1
			var b := j; while b + 1 < t.nz and range(i, a + 1).all(func(x: int) -> bool: return bon.call((b + 1) * nx + x)): b += 1
			for y in range(j, b + 1): for x in range(i, a + 1): pris[y * nx + x] = 1
			o.append(Rect2(t.xs[i], t.zs[j], t.xs[a + 1] - t.xs[i], t.zs[b + 1] - t.zs[j]))
	return o
static func aire(t: Dictionary, r: int) -> float:
	var s := 0.; for q in rects(t, r, "cel"): s += q.get_area()
	return s
# ---------- modifier les murs : chaque fonction rend {murs} ou {non = raison} ----------
static func aimanter(murs: Array, p: Vector2) -> Vector2: # d'abord les murs existants, puis la grille
	var q := O + ((p - O) / PAS).round() * PAS; var bx := .22; var bz := .22
	for w: Dictionary in murs:
		var a := A(w); var b := B(w)
		for e: Vector2 in [a, b]: if e.distance_to(p) < .28: return e
		if absf(a.x - b.x) < .01 and absf(p.x - a.x) < bx and p.y > a.y - .2 and p.y < b.y + .2: bx = absf(p.x - a.x); q.x = a.x
		if absf(a.y - b.y) < .01 and absf(p.y - a.y) < bz and p.x > a.x - .2 and p.x < b.x + .2: bz = absf(p.y - a.y); q.y = a.y
	return q.clamp(TERRAIN.position, TERRAIN.end)
static func manquants(murs: Array, a: Vector2, b: Vector2) -> Array: # portions pas encore baties entre a et b
	if a.x > b.x + .001 or a.y > b.y + .001: var c := a; a = b; b = c
	var L := a.distance_to(b); if L < .05: return []
	var d := (b - a) / L; var trous := [[0., L]]
	for w: Dictionary in murs:
		if absf(dir(w).dot(d)) < .9 or absf((A(w) - a).cross(d)) > .02: continue
		var t0 := (A(w) - a).dot(d); var t1 := (B(w) - a).dot(d); var reste := []
		for q: Array in trous:
			if t0 > q[0] + .001: reste.append([q[0], minf(q[1], t0)])
			if t1 < q[1] - .001: reste.append([maxf(q[0], t1), q[1]])
		trous = reste.filter(func(q: Array) -> bool: return q[1] - q[0] > .03)
	return trous.map(func(q: Array) -> Array: return [a + d * q[0], a + d * q[1]])
func ajouter(traits: Array) -> Dictionary: # traits : [[a, b]...]
	var l: Array = D.murs.duplicate(true); var uid := int(D.uid); var m := 0.
	for tr: Array in traits:
		if absf(tr[0].x - tr[1].x) > .01 and absf(tr[0].y - tr[1].y) > .01: return {non = "Les murs sont droits."}
		for q: Array in manquants(l, tr[0], tr[1]):
			var w := {u = uid + 1, a = [q[0].x, q[0].y], b = [q[1].x, q[1].y], f = ["", ""], o = []}; uid += 1; m += long(w)
			for x: Dictionary in l:
				if absf(dir(x).dot(dir(w))) < .9: continue
				var e := absf((A(x) - A(w)).cross(dir(w))); var t0 := (A(x) - A(w)).dot(dir(w)); if e > .02 and e < .7 and minf(t0 + long(x), long(w)) - maxf(t0, 0.) > .1: return {non = "Trop près d’un autre mur."}
			l.append(w)
	if m < .15: return {non = "Il y a déjà un mur ici."}
	l = couper(l, uid); if l.is_empty(): return {non = "Une porte ou une fenêtre gêne à la jonction."}
	var non := verifier(l); return {non = non} if non != "" else {murs = l, m = m}
static func couper(l: Array, uid: int) -> Array: # un mur est decoupe a chaque jonction : chaque troncon borde une seule piece par cote
	var o := []; var points := []; for w: Dictionary in l: points.append_array([A(w), B(w)])
	for w: Dictionary in l:
		var ts := [0., long(w)]; var a := A(w); var d := dir(w)
		for p: Vector2 in points: var t := (p - a).dot(d); if absf((p - a).cross(d)) < .02 and t > .02 and t < long(w) - .02: ts.append(t)
		for x: Dictionary in l:
			if absf(dir(x).dot(d)) > .1: continue
			var t := (A(x) - a).dot(d); var v := (a + d * t - A(x)).dot(dir(x)); if t > .02 and t < long(w) - .02 and v > .02 and v < long(x) - .02: ts.append(t)
		ts = tri_(ts)
		if ts.size() == 2: o.append(w); continue
		for c: Dictionary in w.o: for t: float in ts: if absf(t - c.p) < large(c) / 2 + .1: return []
		for k in ts.size() - 1:
			var p: Vector2 = a + d * ts[k]; var q: Vector2 = a + d * ts[k + 1]; uid += 1 if k > 0 else 0; var n := {u = w.u if k == 0 else uid, a = [p.x, p.y], b = [q.x, q.y], f = w.f.duplicate(), o = []}
			for c: Dictionary in w.o: if c.p > ts[k] and c.p < ts[k + 1]: var c2 := c.duplicate(); c2.p = c.p - ts[k]; n.o.append(c2)
			o.append(n)
	return o
static func recoller(l: Array) -> Array: # deux troncons alignes et pareils redeviennent un seul mur
	var fini := false
	while not fini:
		fini = true
		for w: Dictionary in l:
			for x: Dictionary in l:
				if is_same(w, x) or B(w).distance_to(A(x)) > .02 or dir(w).dot(dir(x)) < .9 or str(w.f) != str(x.f): continue
				if l.filter(func(y: Dictionary) -> bool: return A(y).distance_to(B(w)) < .02 or B(y).distance_to(B(w)) < .02).size() != 2: continue
				var d := long(w); w.b = x.b; for c: Dictionary in x.o: c.p += d; w.o.append(c)
				l.erase(x); fini = false; break
			if not fini: break
	return l
func demolir(u: int) -> Dictionary:
	var l: Array = D.murs.duplicate(true).filter(func(w: Dictionary) -> bool: return int(w.u) != u); l = recoller(l); var non := verifier(l); return {non = non} if non != "" else {murs = l}
func verifier(l: Array) -> String:
	var t := analyser(l); for r: Rect2 in Maison.OBST:
		if ou(t, r.get_center()) != 0: return "L’arbre et la boîte aux lettres restent dehors."
		for w: Dictionary in l: if boite(w).intersects(r.grow(.1)): return "Pas à travers le jardin."
	return ""
func place(w: Dictionary, o: Dictionary, sauf := -1) -> String: # pourquoi cette ouverture ne tient pas la
	var l := large(o) / 2; if o.p - l < .22 or o.p + l > long(w) - .22: return "Le mur est trop court ici."
	for k: int in w.o.size(): if k != sauf and absf(w.o[k].p - o.p) < l + large(w.o[k]) / 2 + .16: return "Trop près d’une autre ouverture."
	return ""
func mur(u: int) -> Dictionary:
	for w: Dictionary in D.murs: if int(w.u) == u: return w
	return {}
func bord(w: Dictionary, cote: int) -> int: # la piece de ce cote du mur
	return ou(T, (A(w) + B(w)) / 2 + normale(w) * (E / 2 + .03) * (1. if cote == 0 else -1.))
func faces(r: int) -> Array: # toutes les faces de mur d'une piece
	var o := []; for w: Dictionary in D.murs: for c in 2: if bord(w, c) == r: o.append([w, c])
	return o
func sol_de(r: int) -> String:
	for s: Array in D.sols: if ou(T, Vector2(s[0], s[1])) == r: return s[2]
	return "parquet"
func sol_sous(p: Vector2) -> String: var r := ou(T, p, "sol"); return ("carreau" if salon.partie.en_ville() else "herbe") if r <= 0 else SOLS[sol_de(r)][2]
func appliquer(murs: Array) -> void: # nouveaux murs : les pieces coupees ou reunies gardent leur sol
	var vieux := T; var avant := {}; for r in range(1, vieux.n): avant[r] = sol_de(r)
	var t := analyser(murs); var s := []
	for r in range(1, t.n):
		var g := Rect2(); for q in rects(t, r, "cel"): if q.get_area() > g.get_area(): g = q
		var c := g.get_center(); var sol: String = avant.get(ou(vieux, c), "")
		if sol == "": for q: Array in D.sols: if ou(t, Vector2(q[0], q[1])) == r: sol = q[2]
		s.append([c.x, c.y, sol if sol != "" else "parquet"])
	for q: Array in D.sols: if ou(t, Vector2(q[0], q[1])) <= 0: s.append(q) # une piece ouverte puis refermee retrouve son sol
	D.murs = murs; D.uid = murs.reduce(func(a: int, w: Dictionary) -> int: return maxi(a, int(w.u)), 0); D.sols = s; T = t
# ---------- matieres ----------
var mats := {}
func mat(id: String) -> Material:
	if not mats.has(id): mats[id] = matiere(PAPIERS[id].slice(3))
	return mats[id]
func mat_sol(id: String) -> Material:
	if not mats.has("s_" + id): mats["s_" + id] = matiere(SOLS[id].slice(3))
	return mats["s_" + id]
func peinture(c: String) -> Material:
	if c == "blanc": return salon.M.blanc
	if not mats.has("c_" + c): mats["c_" + c] = salon.pbr("noyer", Color(1.15, 1.1, 1.05)) if c == "bois" else salon.uni(COULEURS[c][1], .42)
	return mats["c_" + c]
func rideau(c: String) -> Material:
	if c == "voile": return salon.M.voile
	if not mats.has("r_" + c): var m: StandardMaterial3D = salon.tissu(RIDEAUX[c][1], .6); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.backlight_enabled = true; m.backlight = RIDEAUX[c][1] * .5; mats["r_" + c] = m
	return mats["r_" + c]
func matiere(q: Array) -> Material:
	match q[0]:
		"tex": return salon.pbr(q[1], q[2])
		"bande": return mat(q[1])
		"carreaux": return Maison.carreaux(q[1], q[2], Color(.42, .40, .36))
		"mosaique": return Maison.carreaux(q[1], q[2], Color(.55, .57, .57), 8)
	var t := 512; var i := Image.create(t, t, false, Image.FORMAT_RGB8); var h := Image.create(t, t, false, Image.FORMAT_RGB8); h.fill(Color.WHITE); var rug := .85; i.fill(q[1]); var al := RandomNumberGenerator.new(); al.seed = 9
	match q[0]:
		"rayures": for k in 4: i.fill_rect(Rect2i(k * 128, 0, 52, t), q[2]); i.fill_rect(Rect2i(k * 128 + 86, 0, 6, t), q[2])
		"losanges":
			for y in t: for x in t:
				var u := absf(fposmod(x, 128) - 64.) / 64. + absf(fposmod(y, 128) - 64.) / 64.; if u < .82: i.set_pixel(x, y, q[2])
				elif u > 1.75: i.set_pixel(x, y, (q[2] as Color).lightened(.3))
		"fleurs":
			for k in 32: # deux rangees decalees ; petales, coeur, feuilles
				var c := Vector2(32 + (k % 8) * 64, 32 + (k / 8) * 128 + (64 if k % 2 else 0)); for p in 5: rond(i, c + Vector2.from_angle(p * TAU / 5 + k) * 9., 7., q[2])
				rond(i, c, 5., Color(.90, .70, .25)); for s: float in [-1., 1.]: for p in 4: rond(i, c + Vector2(s * (4 + p * 3), 20 + p * 3 - (p * p) * .4), 3.4 - p * .5, Color(.42, .52, .34))
		"briques":
			rug = q[3]; i.fill(q[2]); h.fill(Color(.2, .2, .2))
			for y in 16: for x in 5: var r := Rect2i(x * 128 - (64 if y % 2 else 0) + 3, y * 32 + 3, 122, 26); var k := al.randf_range(.88, 1.10) if x < 4 else 1.; i.fill_rect(r, (q[1] as Color) * Color(k, k, k)); h.fill_rect(r, Color.WHITE)
		"lames": for x in 8: var k := al.randf_range(.94, 1.05); i.fill_rect(Rect2i(x * 64, 0, 64, t), (q[1] as Color) * Color(k, k, k)); i.fill_rect(Rect2i(x * 64, 0, 3, t), (q[1] as Color) * .45); h.fill_rect(Rect2i(x * 64, 0, 5, t), Color.BLACK); rug = .5
		"bardage": for y in 8: var k := al.randf_range(.94, 1.05); i.fill_rect(Rect2i(0, y * 64, t, 64), (q[1] as Color) * Color(k, k, k)); i.fill_rect(Rect2i(0, y * 64, t, 4), (q[1] as Color) * .4); for v in 64: h.fill_rect(Rect2i(0, y * 64 + v, t, 1), Color(v / 64., v / 64., v / 64.)); rug = .6
	h.bump_map_to_normal_map(2.); i.generate_mipmaps(); h.generate_mipmaps(true); var m := StandardMaterial3D.new(); m.albedo_texture = ImageTexture.create_from_image(i); m.normal_enabled = true; m.normal_texture = ImageTexture.create_from_image(h); m.normal_scale = .6; m.roughness = rug; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; return m
static func rond(i: Image, c: Vector2, r: float, k: Color) -> void:
	for y in range(int(c.y - r), int(c.y + r) + 1): for x in range(int(c.x - r), int(c.x + r) + 1): if Vector2(x, y).distance_to(c) <= r: i.set_pixel(posmod(x, 512), posmod(y, 512), k)
func couches(id: String) -> Array: # [bas, haut, matiere, echelle]
	var q: Array = PAPIERS[id]; var ech := func(k: String) -> float: return {"tex": .6 if PAPIERS[k][4] is String and PAPIERS[k][4] == "papier" else 1.5, "rayures": .8, "losanges": .8, "fleurs": .9, "briques": 1.0, "carreaux": .8, "lames": .9, "bardage": 1.2}[PAPIERS[k][3]]
	if q[3] != "bande": return [[0., H, mat(id), ech.call(id)]]
	var f: Material = salon.M.faienceMur if q[5] == "faience" else mat(q[5]); var ef: float = .9 if q[5] == "faience" else ech.call(q[5]); return [[0., q[6], mat(q[4]), ech.call(q[4])], [q[6], q[7], f, ef], [q[7], H, mat(q[4]), ech.call(q[4])]].filter(func(c: Array) -> bool: return c[1] - c[0] > .01)
# ---------- construire ----------
func noeud(p: Vector2) -> Array: return D.murs.filter(func(w: Dictionary) -> bool: return A(w).distance_to(p) < .02 or B(w).distance_to(p) < .02)
func debord(w: Dictionary, p: Vector2) -> float: # on ne prolonge un mur que dans un angle
	var l := noeud(p); return E / 2 if l.size() == 2 and l.all(func(x: Dictionary) -> bool: return is_same(x, w) or absf(dir(x).dot(dir(w))) < .1) else 0.
func construire() -> void: # ne refait que ce qui a change
	T = analyser(D.murs); barres.clear(); pleins.clear(); seuils.clear(); degages.clear(); var vus := {}
	for w: Dictionary in D.murs:
		var nom := "m%d" % int(w.u); vus[nom] = 1; var d := [debord(w, A(w)), debord(w, B(w))]; var r := [bord(w, 0), bord(w, 1)]; var f := []
		for c in 2: f.append(w.f[c] if PAPIERS.has(w.f[c]) else ("crepi" if r[c] <= 0 else "platre"))
		var cle := str([w.a, w.b, d, r[0] > 0, r[1] > 0, f, w.o]); if cles.get(nom) != cle: cles[nom] = cle; retirer(nom); batir_mur(nom, w, d, [r[0] > 0, r[1] > 0], f)
		pleins.append(boite(w)); var t := -E / 2; var ps: Array = w.o.filter(func(o: Dictionary) -> bool: return o.t == "p"); ps.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.p < b.p)
		for o: Dictionary in ps: var l := large(o) / 2; barres.append(tranche(w, t, o.p - l)); t = o.p + l; seuils.append(A(w) + dir(w) * o.p); degages.append(tranche(w, o.p - l, o.p + l, .52))
		barres.append(tranche(w, t, long(w) + E / 2))
	for n: String in cles.keys(): if not vus.has(n) and n.begins_with("m"): retirer(n); cles.erase(n)
	salon.portes = salon.portes.filter(func(p: Variant) -> bool: return is_instance_valid(p) and not p.is_queued_for_deletion())
	var c := []; for r in range(1, T.n): c.append([rects(T, r), sol_de(r)])
	if cles.get("sol") != str(c):
		cles.sol = str(c); if sol_: sol_.queue_free(); plafond_.queue_free()
		var o := Moule.new(2); var p := Moule.new(4); for q: Array in c: for r: Rect2 in q[0]: var k: Array = SOLS[q[1]]; o.dalle(mat_sol(q[1]), r, 0., k[k.size() - 1]); p.pave(salon.M.platre, Vector3(r.get_center().x, H + .06, r.get_center().y), Vector3(r.size.x, .12, r.size.y), .001)
		if o.lots.is_empty(): o.dalle(mat_sol("parquet"), Rect2(0, 0, .01, .01), -.1, 1.); p.pave(salon.M.platre, Vector3(0, -1, 0), Vector3(.01, .01, .01))
		sol_ = o.finir(salon); plafond_ = p.finir(salon); plafond_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	for g: Node3D in salon.maison.dalles: g.visible = ou(T, Vector2(g.position.x, g.position.z), "sol") <= 0 # les pas japonais ne traversent pas une nouvelle piece
	for w: Dictionary in salon.murs.values(): w.erase("etat")
func retirer(nom: String) -> void: if salon.murs.has(nom): salon.murs[nom].g.queue_free(); salon.murs.erase(nom)
func etendue() -> Rect2: # la maison entiere
	var r := Rect2(); for q in rects(T, -9): r = q if r.size == Vector2.ZERO else r.merge(q)
	return r if r.size != Vector2.ZERO else Rect2(-3.76, -2.96, 12.5, 5.9)
func batir_mur(nom: String, w: Dictionary, d: Array, dedans: Array, f: Array) -> void: # repere local : x le long du mur, face 0 en z = 0, face 1 en z = -E
	var M: Dictionary = salon.M; var g := Node3D.new(); salon.add_child(g); var n2 := normale(w); var n := Vector3(n2.x, 0, n2.y); var mi := (A(w) + B(w)) / 2; g.position = Vector3(mi.x, 0, mi.y) + n * E / 2; g.rotation.y = atan2(n.x, n.z); var L := long(w) / 2; var o := Moule.new(3)
	salon.murs[nom] = {g = g, n = n, p = g.position, dedans = dedans, u = int(w.u), long = L * 2}; var cs := [couches(f[0]), couches(f[1])]
	var bloc := func(x0: float, x1: float, y0: float, y1: float) -> void:
		if x1 - x0 < .001 or y1 - y0 < .001: return
		o.pave(M.blanc, Vector3((x0 + x1) / 2, (y0 + y1) / 2, -E / 2), Vector3(x1 - x0, y1 - y0, E), .0005, .6, Basis(), 0, true)
		for c in 2: for q: Array in cs[c]: var b0 := maxf(y0, q[0]); var b1 := minf(y1, q[1]); if b1 - b0 > .001: o.pave(q[2], Vector3((x0 + x1) / 2, (b0 + b1) / 2, .001 if c == 0 else -E - .001), Vector3(x1 - x0, b1 - b0, .006), .0005, q[3], Basis(), 0, true)
	var bords := [-L - d[0]]; var x: float = -L - d[0]; var l: Array = w.o.duplicate(); l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.p < b.p)
	for b: Dictionary in l:
		var porte: bool = b.t == "p"; var q: Array = PORTES[b.s] if porte else FENETRES[b.s]; var c: float = b.p - L; var la: float = q[2]; var y: float = 0. if porte else q[3]; var ha: float = q[3] if porte else q[4]
		bloc.call(x, c - la / 2, 0., H); bloc.call(c - la / 2, c + la / 2, 0., y); bloc.call(c - la / 2, c + la / 2, y + ha, H); x = c + la / 2; if porte: bords.append_array([c - la / 2 - .07, c + la / 2 + .07])
		var go := Node3D.new(); g.add_child(go); go.position.x = c; if dedans[1] and not dedans[0]: go.position.z = -E; go.rotation.y = PI
		var v := Moule.new(6); if porte: huisserie(v, go, nom, b, la, ha)
		else: fenetre(v, la, y, ha, peinture(b.c), rideau(b.r) if b.r != "" else null)
		v.finir(go)
	bloc.call(x, L + d[1], 0., H); bords.append(L + d[1])
	for k in range(0, bords.size(), 2):
		var la: float = bords[k + 1] - bords[k]; if la < .02: continue
		var c: float = (bords[k] + bords[k + 1]) / 2; for s in 2: if dedans[s]: var z := (.0 if s == 0 else -E); var sg := 1. if s == 0 else -1.; o.pave(M.blanc, Vector3(c, .075, z + sg * .011), Vector3(la, .15, .022), .006); o.pave(M.blanc, Vector3(c, .155, z + sg * .008), Vector3(la, .018, .016), .006)
		var bas := Moule.new(8); bas.pave(M.blanc, Vector3(c, .045, -E / 2), Vector3(la, .09, E - .01), .004); bas.finir(g).set_meta("bas", true) # reste visible quand le mur s'efface
	for s in 2: if dedans[s]: for q: Array in [[.05, .10], [.085, .05], [.125, .022]]: o.pave(M.blanc, Vector3((d[1] - d[0]) / 2, H - q[0] / 2, q[1] / 2 if s == 0 else -E - q[1] / 2), Vector3(L * 2 + d[0] + d[1], q[0], q[1]), .008)
	o.finir(g); salon.murs[nom].mailles = g.find_children("*", "MeshInstance3D", true, false).filter(func(m: Node) -> bool: return not m.has_meta("bas") and not m.get_parent() is Porte)
func huisserie(o: Moule, go: Node3D, nom: String, b: Dictionary, la: float, ha: float) -> void:
	var B: Material = peinture("blanc" if b.s != "arche" else b.c)
	for c: float in [.012, -E - .012]:
		for q: float in [-1., 1.]: o.pave(B, Vector3(q * (la / 2 + .03), ha / 2, c), Vector3(.10, ha, .03), .006)
		o.pave(B, Vector3(0, ha + .045, c), Vector3(la + .18, .10, .035), .008)
	for q: float in [-1., 1.]: o.pave(B, Vector3(q * (la / 2 - .008), ha / 2, -E / 2), Vector3(.016, ha, E + .01), .002)
	o.pave(B, Vector3(0, ha - .008, -E / 2), Vector3(la, .016, E + .01), .002)
	if b.s == "arche": return
	for s: float in ([-1., 1.] if b.s == "double" else [-1.]): var p := Porte.new(); p.fabriquer(salon, go, nom, la, ha, b.s, peinture(b.c), s); salon.portes.append(p)
func fenetre(o: Moule, w: float, y: float, h: float, m: Material, r: Material) -> void:
	var c := y + h / 2; var M: Dictionary = salon.M; var n := 3 if w > 2. else (1 if w < .8 else 2)
	for z: float in [.012, -E - .012]: for s: float in [-1., 1.]: o.pave(m, Vector3(s * (w / 2 + .035), c, z), Vector3(.09, h + .16, .03), .006)
	for s: float in [-1., 1.]: o.pave(m, Vector3(s * (w / 2 - .015), c, -.08), Vector3(.03, h, .17), .003)
	o.pave(m, Vector3(0, y + h + .045, .016), Vector3(w + .2, .10, .04), .008); o.pave(m, Vector3(0, y + h + .045, -E - .016), Vector3(w + .2, .10, .04), .008); o.pave(m, Vector3(0, y - .02, .05), Vector3(w + .22, .04, .15), .012); o.pave(m, Vector3(0, y - .02, -E - .03), Vector3(w + .16, .04, .10), .01); o.pave(m, Vector3(0, y + h - .015, -.08), Vector3(w, .03, .17), .003)
	for i in n:
		var lw := w / n; var cx := -w / 2 + lw * (i + .5)
		for k: float in [-1., 1.]: o.pave(m, Vector3(cx + k * (lw / 2 - .03), c, -.09), Vector3(.055, h, .045), .006); o.pave(m, Vector3(cx, c + k * (h / 2 - .035), -.09), Vector3(lw, .065, .045), .006)
		o.pave(m, Vector3(cx, y + h * .66, -.09), Vector3(lw, .028, .03), .005); o.pave(M.verre, Vector3(cx, c, -.09), Vector3(lw - .1, h - .1, .004), .001)
	o.pave(M.laiton, Vector3(0 if n != 1 else w / 2 - .03, c - .05, -.055), Vector3(.018, .11, .03), .007)
	if r == null: return
	var am := .40 if w > .8 else .16; var bas := .02 if y <= 1. else y - .14; o.tour(M.laiton, Vector3(-w / 2 - am - .02, y + h + .17, .11), [[0, 0], [.013, 0], [.013, w + am * 2 + .04], [0, w + am * 2 + .04]], 12, 1., Basis(Vector3.BACK, -PI / 2))
	for s: float in [-1., 1.]:
		o.tour(M.laiton, Vector3(s * (w / 2 + am + .04), y + h + .17, .11), [[0, -.028], [.02, -.02], [.028, 0], [.02, .02], [0, .028]], 16)
		var hr := y + h + .15; var lr := am + .10; o.nappe(r, func(u: float, v: float) -> Vector3: var res := lerpf(1., .78, sin(PI * minf(v * 1.25, 1.))); var pl := .032 * (.5 + v * .6); return Vector3(s * (w / 2 + am - u * lr * res), lerpf(hr, bas, v), .11 + sin(u * TAU * 5. + sin(v * 3.)) * pl + sin(u * 19.) * .008), 60, 12, Vector2(2.4, 10))
