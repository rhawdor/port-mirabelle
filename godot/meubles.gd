class_name Meubles extends RefCounted
# Catalogue unique : meubles d'Odette et nouveautes. Chaque modele est bati a l'origine, dos vers -Z, devant vers +Z
# nom, prix, emprise au sol, charme, acces (distance devant, ou points au choix), rayon, genre, role, hauteur (plateau d'un meuble, ou objet mural)
const RAYONS := ["Salon", "Cuisine", "Salle de bains", "Chambre", "Loisirs", "Décoration", "Éclairage", "Jardin", "Trésors de l’île", "Souvenirs du bal"]
const C := {
	canape = ["Vieux canapé", 180, Vector2(2.2, .95), 6, .65, "Salon", "", "canape"], canape_b = ["Canapé profond", 460, Vector2(2.3, 1.02), 16, .69, "Salon", "", "canape"], bergere = ["Fauteuil d’Odette", 95, Vector2(1., 1.), 5, .66, "Salon", "", "fauteuil"], fauteuil = ["Fauteuil club", 130, Vector2(.84, .84), 12, .78, "Salon", "", ""],
	table_b = ["Table basse", 70, Vector2(1.36, .84), 5, 0., "Salon", "", "", .4225], buffet = ["Buffet", 110, Vector2(1.32, .5), 6, 0., "Salon", "", "", .72], biblio = ["Bibliothèque", 160, Vector2(1.8, .4), 9, .65, "Salon", "", "biblio"], cheminee = ["Cheminée", 540, Vector2(1.4, .44), 24, [Vector2(-.36, .78), Vector2(.36, .78)], "Salon", "", ""], telephone = ["Téléphone", 45, Vector2(.38, .38), 2, .52, "Salon", "", "telephone"], radio = ["Radio d’Odette", 0, Vector2(.54, .25), 6, .68, "Unique", "pose", "radio"],
	frigo = ["Frigo", 190, Vector2(.70, .66), 3, .61, "Cuisine", "", "frigo"], frigo_b = ["Frigo américain", 540, Vector2(.92, .70), 9, .63, "Cuisine", "", "frigo"], gaziniere = ["Gazinière", 170, Vector2(.62, .62), 3, .62, "Cuisine", "", "gaziniere"], gaziniere_b = ["Piano de cuisson", 620, Vector2(.92, .62), 11, .62, "Cuisine", "", "gaziniere"], gaziniere_d = ["Fourneau de grand chef", 1250, Vector2(.92, .62), 24, .62, "Cuisine", "", "gaziniere"], evier = ["Plan de travail et évier", 140, Vector2(1.46, .62), 4, [Vector2(-.36, .64), Vector2(.3, .64)], "Cuisine", "", "evier"], etagere = ["Étagère à vaisselle", 30, Vector2(.74, .22), 4, 0., "Cuisine", "mur", "", .3], ronde = ["Table ronde", 60, Vector2(.72, .72), 4, 0., "Cuisine", "", "", .736], grande = ["Grande table", 120, Vector2(1.5, .8), 6, 0., "Cuisine", "", "", .755], bar = ["Bar", 380, Vector2(1.5, .5), 14, [Vector2(0, .62), Vector2(0, -.62)], "Cuisine", "", ""],
	chaise = ["Chaise", 25, Vector2(.42, .44), 1, [Vector2(.49, .13), Vector2(-.49, .13), Vector2(0, .62), Vector2(0, -.6)], "Cuisine", "", "chaise"],
	douche = ["Douche", 210, Vector2(.80, .82), 3, [Vector2(-.09, .64)], "Salle de bains", "", "douche"], douche_b = ["Douche à jets", 480, Vector2(.80, .82), 9, [Vector2(-.09, .64)], "Salle de bains", "", "douche"], douche_d = ["Colonne hammam", 980, Vector2(.80, .82), 20, [Vector2(-.09, .64)], "Salle de bains", "", "douche"], wc = ["Toilettes", 110, Vector2(.44, .74), 1, .62, "Salle de bains", "", "wc"], lavabo = ["Lavabo", 80, Vector2(.58, .44), 2, .53, "Salle de bains", "", "lavabo"], miroir = ["Miroir", 35, Vector2(.54, .03), 4, 0., "Salle de bains", "mur", "", .72], tapis_b = ["Tapis de bain", 12, Vector2(.75, .5), 1, 0., "Salle de bains", "plat", ""],
	lit = ["Lit d’Odette", 240, Vector2(1.52, 2.04), 6, [Vector2(-1., .55), Vector2(1., .55), Vector2(0., 1.3)], "Chambre", "", "lit"], lit_b = ["Grand lit à ressorts", 520, Vector2(1.72, 2.1), 14, [Vector2(-1.1, .55), Vector2(1.1, .55), Vector2(0., 1.33)], "Chambre", "", "lit"], lit_d = ["Lit à baldaquin", 1150, Vector2(1.72, 2.1), 30, [Vector2(-1.1, .55), Vector2(1.1, .55), Vector2(0., 1.33)], "Chambre", "", "lit"], chevet = ["Table de nuit", 35, Vector2(.34, .42), 2, 0., "Chambre", "", "", .548], commode = ["Commode", 85, Vector2(1., .48), 6, 0., "Chambre", "", "", .84], armoire = ["Armoire normande", 150, Vector2(1.2, .58), 9, 0., "Chambre", "", ""], bureau = ["Bureau et machine", 150, Vector2(1.2, 1.14), 6, [Vector2(.5, .75), Vector2(-.6, .75), Vector2(.85, .3), Vector2(-.85, .3)], "Chambre", "", "bureau"],
	piano = ["Piano droit", 390, Vector2(1.45, 1.15), 22, .92, "Loisirs", "", ""], tele = ["Télévision", 230, Vector2(1.0, .44), 9, 1.15, "Loisirs", "", ""], tele_b = ["Grand écran", 560, Vector2(1.3, .44), 14, 1.3, "Loisirs", "", ""], chevalet = ["Chevalet", 110, Vector2(.62, .60), 10, .72, "Loisirs", "", ""], aquarium = ["Aquarium", 165, Vector2(.86, .40), 18, .65, "Loisirs", "", ""], babyfoot = ["Baby-foot", 320, Vector2(1.42, .80), 10, [Vector2(0, .68), Vector2(0, -.68)], "Loisirs", "", ""], echecs = ["Table d’échecs", 190, Vector2(1.64, .64), 12, [Vector2(-.62, .58), Vector2(-.62, -.58)], "Loisirs", "", ""],
	tapis_o = ["Tapis d’Odette", 90, Vector2(3.3, 2.2), 8, 0., "Décoration", "plat", ""], tapis = ["Tapis bleu", 85, Vector2(2.0, 1.4), 14, 0., "Décoration", "plat", ""], tapis_c = ["Tapis de chambre", 45, Vector2(1.9, 1.25), 5, 0., "Décoration", "plat", ""], tableau = ["Petite marine", 40, Vector2(.70, .035), 5, 0., "Décoration", "mur", "", .54], tableau_g = ["Grande marine", 75, Vector2(1.06, .035), 9, 0., "Décoration", "mur", "", .78], horloge = ["Horloge", 35, Vector2(.36, .06), 5, 0., "Décoration", "mur", "", .36],
	yucca = ["Plante d’Odette", 55, Vector2(.42, .42), 7, .65, "Décoration", "", ""], plante = ["Grande plante", 48, Vector2(.46, .46), 9, .65, "Décoration", "", ""], fleurs = ["Guéridon fleuri", 58, Vector2(.42, .42), 11, .6, "Décoration", "", ""], vase = ["Bouquet", 20, Vector2(.18, .18), 4, 0., "Décoration", "pose", ""], maquette = ["Phare miniature", 75, Vector2(.34, .34), 13, .6, "Décoration", "", ""],
	liseuse = ["Grand lampadaire", 70, Vector2(.42, .42), 5, .72, "Éclairage", "", "lampe"], lampadaire = ["Lampadaire", 64, Vector2(.36, .36), 9, .6, "Éclairage", "", "lampe"], lampe_t = ["Lampe de table", 35, Vector2(.30, .30), 4, .68, "Éclairage", "pose", "lampe"], suspension = ["Suspension", 40, Vector2(.34, .34), 4, 0., "Éclairage", "plafond", ""], applique = ["Applique", 30, Vector2(.18, .16), 4, 0., "Éclairage", "mur", "", .3],
	banc = ["Banc de jardin", 90, Vector2(1.3, .55), 10, .62, "Jardin", "", ""], barbecue = ["Barbecue", 140, Vector2(.58, .50), 8, .65, "Jardin", "", ""], potager = ["Potager", 120, Vector2(1.7, .8), 8, [Vector2(0, .66), Vector2(0, -.66)], "Jardin", "", ""], etabli = ["Établi", 290, Vector2(1.4, .62), 5, .66, "Jardin", "", ""], bac = ["Bac fleuri", 40, Vector2(.9, .34), 7, 0., "Jardin", "", ""], gnome = ["Gnome assoiffé", 35, Vector2(.30, .30), 7, .55, "Jardin", "", ""], flamant = ["Flamant rose", 40, Vector2(.34, .30), 6, .55, "Jardin", "", ""],
	poele = ["Poêle à bois", 260, Vector2(.62, .56), 16, .72, "Trésors de l’île", "", ""], hamac = ["Hamac de pont", 150, Vector2(2.1, .8), 14, .72, "Trésors de l’île", "", ""], malle = ["Malle de marin", 95, Vector2(1., .54), 10, .62, "Trésors de l’île", "", "", .56],
	sabot = ["Baignoire sabot", 420, Vector2(1.6, .78), 22, .72, "Trésors de l’île", "", ""], barometre = ["Baromètre", 70, Vector2(.30, .06), 10, 0., "Trésors de l’île", "mur", "", .62], longue_vue = ["Longue-vue", 340, Vector2(.72, .72), 22, .72, "Trésors de l’île", "", ""], globe = ["Grand globe", 210, Vector2(.62, .62), 17, .68, "Trésors de l’île", "", ""],
	juke = ["Juke-box", 640, Vector2(.86, .56), 28, .8, "Trésors de l’île", "", ""], fresnel = ["Lampe de Fresnel", 460, Vector2(.52, .52), 25, .68, "Trésors de l’île", "", "lampe"], planetaire = ["Planétaire de Basile", 780, Vector2(1., 1.), 34, .85, "Trésors de l’île", "", ""], bain = ["Bain nordique", 980, Vector2(1.7, 1.7), 36, 1.12, "Trésors de l’île", "", ""],
	confiturier = ["Confiturier", 130, Vector2(.9, .36), 14, .62, "Souvenirs du bal", "", ""], poisson = ["Poisson naturalisé", 85, Vector2(.66, .07), 12, 0., "Souvenirs du bal", "mur", "", .34], lampions = ["Lampions", 60, Vector2(.34, .34), 9, 0., "Souvenirs du bal", "plafond", ""], gramophone = ["Gramophone", 290, Vector2(.52, .52), 20, .68, "Souvenirs du bal", "", ""],
	emetteur = ["Émetteur de Basile", 520, Vector2(1.04, .56), 26, .72, "Souvenirs du bal", "", ""], piste = ["Piste de danse", 360, Vector2(2.4, 2.4), 24, 0., "Souvenirs du bal", "plat", ""], phares = ["Les deux phares", 900, Vector2(.96, .46), 36, .68, "Souvenirs du bal", "", ""]}
const GAMME := { # modele de base, niveau, ce que l'on y gagne (affiche dans le catalogue)
	lit_b = ["lit", 1, "Des nuits plus courtes"], lit_d = ["lit", 2, "5 h 30 de sommeil, et de beaux rêves"], douche_b = ["douche", 1, "16 minutes, et du confort"], douche_d = ["douche", 2, "Dix minutes, et c’est un voyage"],
	gaziniere_b = ["gaziniere", 1, "Plats plus riches, moins d’incendies"], gaziniere_d = ["gaziniere", 2, "Festin express, aucun incendie"], frigo_b = ["frigo", 1, "Des restes qui nourrissent"], canape_b = ["canape", 1, "Se détendre plus vite, et mieux"], tele_b = ["tele", 1, "Une soirée de fun en 45 minutes"]}
const USAGE := {babyfoot = "À deux, avec un invité", echecs = "À deux, avec un invité", bar = "Une tournée pour tous", cheminee = "Se réchauffer à deux", potager = "Planter, arroser, récolter", etabli = "Un objet à vendre par jour"} # affiche dans le catalogue
static func famille(id: String) -> String: return GAMME[id][0] if GAMME.has(id) else id # le meuble de base dont celui-ci est une version superieure
static func niveau(id: String) -> int: return GAMME[id][1] if GAMME.has(id) else 0
const DEBLOQUE := {poele = 2, hamac = 2, malle = 2, sabot = 3, barometre = 3, longue_vue = 4, globe = 4, juke = 5, fresnel = 5, planetaire = 6, bain = 6, confiturier = 8, poisson = 9, lampions = 10, gramophone = 11, emetteur = 11, piste = 12, phares = 12} # missions a accomplir, depuis le debut du chapitre deux, avant de pouvoir l'acheter
static func bloque(id: String, m: int) -> String: # titre de la mission qui le debloque ; vide : en vente
	return "" if m >= Partie.CH2 + int(DEBLOQUE.get(id, -Partie.CH2)) else Partie.MISSIONS[Partie.CH2 + DEBLOQUE[id] - 1].titre
static func nouveautes(m: int) -> Array: return DEBLOQUE.keys().filter(func(k: String) -> bool: return Partie.CH2 + DEBLOQUE[k] == m) # ce que cette etape vient d'ouvrir
const HAUTS := ["biblio", "frigo", "frigo_b", "armoire"] # dos au mur, ils disparaissent avec lui
const TEINTES := {canard = ["Canard", Color(.10, .235, .27)], moutarde = ["Moutarde", Color(.72, .44, .10)], brique = ["Brique", Color(.50, .15, .10)], sauge = ["Sauge", Color(.36, .46, .30)], marine = ["Marine", Color(.09, .15, .30)], rose = ["Vieux rose", Color(.66, .38, .38)], prune = ["Prune", Color(.36, .20, .30)], sable = ["Sable", Color(.80, .66, .46)], gris = ["Gris", Color(.38, .39, .41)]}
const TEINTABLES := ["canape", "canape_b", "lit_b", "lit_d", "bergere", "chaise", "lit", "tapis_c", "tapis_b", "fauteuil"]
const BOIS := { # nom, pastille, teinte du veinage ; sans veinage : bois peint
	b_clair = ["Chêne clair", Color(.74, .56, .36), Color(2.1, 2., 1.75)], b_acajou = ["Acajou", Color(.42, .16, .09), Color(1.7, .8, .6)], b_ebene = ["Ébène", Color(.10, .08, .07), Color(.42, .38, .36)], b_ceruse = ["Cérusé", Color(.84, .80, .72), Color(3.1, 3.05, 2.9)],
	b_sauge = ["Peint en vert d’eau", Color(.42, .62, .54)], b_nuit = ["Peint en bleu nuit", Color(.10, .18, .32)], b_rouge = ["Peint en rouge", Color(.50, .09, .07)], b_jaune = ["Peint en jaune", Color(.82, .56, .16)], b_blanc = ["Peint en blanc", Color(.86, .84, .78)]}
const LAQUES := {l_creme = ["Crème", Color(.90, .85, .70)], l_menthe = ["Menthe", Color(.42, .62, .54)], l_ciel = ["Bleu ciel", Color(.42, .60, .74)], l_nuit = ["Bleu nuit", Color(.08, .15, .30)], l_rouge = ["Rouge", Color(.55, .06, .05)], l_jaune = ["Jaune", Color(.86, .60, .14)], l_rose = ["Rose", Color(.84, .50, .52)], l_noir = ["Noir", Color(.04, .04, .045)], l_blanc = ["Blanc", Color(.90, .89, .86)]}
const METAUX := {m_chrome = ["Chrome", Color(.74, .75, .77)], m_cuivre = ["Cuivre", Color(.74, .36, .22)], m_noir = ["Noir", Color(.06, .06, .065)], m_vert = ["Vert anglais", Color(.07, .20, .13)], m_rouge = ["Rouge", Color(.50, .07, .05)]}
const MATIERES := { # la matiere que la couleur remplace, dans M
	noyer = ["table_b", "buffet", "biblio", "telephone", "chevet", "commode", "armoire", "bureau", "horloge", "fleurs", "piano", "tele", "tele_b", "aquarium", "gramophone", "barometre", "globe", "longue_vue", "poisson", "planetaire", "emetteur", "juke", "babyfoot", "echecs", "bar"],
	clair = ["etagere", "ronde", "grande", "bac", "banc", "chevalet", "confiturier", "piste", "potager", "etabli"], menthe = ["frigo", "evier"], inox = ["frigo_b"], email = ["gaziniere", "wc", "lavabo"], rouge = ["gaziniere_b"], bleu = ["vase", "lampe_t", "sabot"], fonte = ["poele", "barbecue"], blanc = ["cheminee"], laiton = ["liseuse", "lampadaire", "suspension", "applique", "miroir"]}
static func matiere(id: String) -> String:
	for k: String in MATIERES: if id in MATIERES[k]: return k
	return ""
static func nuancier(id: String) -> Dictionary: # les couleurs proposees pour ce meuble
	if id in TEINTABLES: return TEINTES
	var k := matiere(id); return {} if k == "" else {noyer = BOIS, clair = BOIS, laiton = METAUX}.get(k, LAQUES)
const DEPART := [["tapis_o", -1., .15, 0.], ["canape", -1., -2.1, 0.], ["bergere", -2.85, .1, PI / 2 - .12], ["table_b", -1., 0., 0.], ["biblio", 2.45, -2.6, 0.], ["buffet", -3.18, 1.92, PI / 2], ["radio", -3.18, 2.14, PI / 2], ["lampe_t", -3.18, 1.54, PI / 2], ["yucca", 1.03, -2.3, 0.], ["liseuse", -2.52, -2.33, 0.], ["tableau", .93, -2.8, 0., 1.72], ["tableau_g", -3.6, 1.95, PI / 2, 1.62], ["telephone", 3.22, .1, -PI / 2],
	["frigo", 4.14, -2.46, 0.], ["gaziniere", 4.80, -2.47, 0.], ["evier", 5.86, -2.49, 0.], ["etagere", 4.17, -2.8, 0., 1.78], ["ronde", 5.98, -.76, 0.], ["chaise", 5.32, -.76, PI / 2], ["suspension", 5.18, -1.4, 0.], ["douche", 8.19, -2.39, 0.], ["wc", 7.34, -2.42, 0.], ["lavabo", 8.38, -1.2, -PI / 2], ["miroir", 8.6, -1.2, -PI / 2, 1.52], ["tapis_b", 7.45, -1.1, 0.], ["suspension", 7.68, -1.4, 0.],
	["lit", 7.55, 1.78, -PI / 2], ["chevet", 8.38, .80, -PI / 2], ["lampe_t", 8.37, .80, -PI / 2], ["bureau", 5.3, .66, 0.], ["tapis_c", 5.35, 1.78, 0.], ["suspension", 5.6, 1.5, 0.]]
var s: Node3D; var M: Dictionary; var mailles := {}; var tons := {}
func _init(salon: Node3D) -> void: s = salon; M = s.M
static var base := DEPART # meubles d'origine de la maison ou l'on est
static func depart(liste := DEPART, u0 := 9001) -> Array: # v : etait deja la, ne se revend presque rien
	var l := []
	for q: Array in liste:
		var m := {u = u0 + l.size(), id = q[0], x = q[1], z = q[2], r = q[3], v = 1}; l.append(m)
		if q.size() > 4: m.y = q[4]
	return l
static func charme(l: Array) -> float: # au-dela de la maison d'origine
	var n := 0.; for m: Dictionary in l: n += float(C[m.id][3]) if C.has(m.id) else 0.
	for q: Array in base: n -= float(C[q[0]][3])
	return n
static func genre(id: String) -> String: return C[id][6]
static func role(id: String) -> String: return C[id][7] if C.has(id) else ""
static func reprise(m: Dictionary) -> int: return int(C[m.id][1] * (.12 if m.has("v") else .5))
static func tourner(v: Vector2, r: float) -> Vector2: return Vector2(v.x * cos(r) + v.y * sin(r), -v.x * sin(r) + v.y * cos(r)) # repere du meuble -> maison
static func emprise(id: String, p: Vector2, r: float) -> Rect2: var t: Vector2 = C[id][2]; t = Vector2(t.y, t.x) if absf(sin(r)) > .5 else t; return Rect2(p - t / 2, t)
static func acces(id: String, p: Vector2, r: float) -> Array: # endroits d'ou l'on peut s'en servir, du meilleur au moins bon
	var a: Variant = C[id][4]; var l := []
	if a is Array: l = a
	elif C[id][6] == "pose": for k in 4: l.append(Vector2(0, a).rotated(k * PI / 2))
	else: l = [Vector2(0, a)]
	return l.map(func(v: Vector2) -> Vector2: return p + tourner(v, r))
func ton(c: String, defaut: Material) -> Material:
	if not TEINTES.has(c): return defaut
	if not tons.has(c): tons[c] = s.tissu(TEINTES[c][1])
	return tons[c]
func couleur(c: String, q: Array) -> Material:
	if not tons.has(c): tons[c] = s.pbr("noyer", q[2]) if q.size() > 2 else s.uni(q[1], .28, 1.) if c in ["m_chrome", "m_cuivre"] else s.uni(q[1], .42 if c.begins_with("b_") else .22)
	return tons[c]
func modele(id: String, ou: Node, c := "") -> MeshInstance3D:
	var g := piece(id, c, ou); if famille(id) == "lit": g.set_meta("teinte", c); g.set_meta("plat", piece("lit/plat", c, g)); var b := piece("lit/bosse", c, g); g.get_meta("plat").scale.x = 1. if id == "lit" else 1.13; b.scale.x = g.get_meta("plat").scale.x; b.visible = false; b.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; g.set_meta("bosse", b)
	if famille(id) == "douche": var b := piece("douche/rideau", "", g); b.visible = false; b.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; g.set_meta("rideau", b)
	if C[id][5] == "Éclairage" or id == "lampions": g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
	return g
func piece(id: String, c: String, ou: Node) -> MeshInstance3D: # un maillage n'est calcule qu'une fois
	var k := id + ":" + c
	if not mailles.has(k):
		var o := Moule.new(200 + C.keys().find(id)); var mt := matiere(id); var avant: Material = M.get(mt); var clair_: Material = M.clair; if mt != "" and nuancier(id).has(c): M[mt] = couleur(c, nuancier(id)[c]); if id in ["armoire", "commode"]: M.clair = M[mt] # le modele puise dans M : on y glisse la couleur, le temps du dessin
		dessiner(o, id, c); M.clair = clair_; if avant: M[mt] = avant
		mailles[k] = o.maille()
	var g := MeshInstance3D.new(); g.mesh = mailles[k]; g.gi_mode = GeometryInstance3D.GI_MODE_STATIC; ou.add_child(g); return g
func lumiere(id: String, g: Node3D) -> OmniLight3D:
	var q: Array = {liseuse = [1.5, 2.6, 6.5], lampadaire = [1.5, .9, 3.4], lampe_t = [.34, 1.6, 3.6], suspension = [-.02, 1.4, 3.6], applique = [.1, .9, 3.2], fresnel = [1.16, 3., 7.], poele = [.62, 1.3, 3.2], lampions = [-.05, 1.2, 3.8], cheminee = [.45, 1.5, 3.6]}.get(id, []); if q.is_empty(): return null
	var l := OmniLight3D.new(); l.position = Vector3(0, q[0], {applique = .12, cheminee = .4}.get(id, 0.)); l.light_color = Color(1., .68, .38); l.set_meta("e", q[1]); l.omni_range = q[2]; l.omni_attenuation = 1.3; l.light_size = .06; l.shadow_bias = .04; l.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID; g.add_child(l); return l
func pied(o: Moule, m: Material, x: float, z: float, h: float, r := .02) -> void: o.tour(m, Vector3(x, 0, z), [[0, 0], [r * .6, 0], [r, h]], 14)
func bouton(o: Moule, p: Vector3) -> void: o.tour(M.laiton, p, [[0, .024], [.013, .02], [.006, .008], [.006, 0]], 16, 1, Basis(Vector3.RIGHT, PI / 2))
func siege(o: Moule, w: float, m: Material, n: int, cous: Array) -> void:
	var iw := w - .36; o.pave(m, Vector3(0, .235, 0), Vector3(w - .06, .19, .82), .035); o.pave(m, Vector3(0, .52, -.36), Vector3(w - .1, .66, .2), .085, 1, Basis(Vector3.RIGHT, -.10), .012)
	for e: float in [-1., 1.]:
		var x := e * (w / 2 - .09); o.pave(m, Vector3(x, .36, .01), Vector3(.17, .44, .86), .05, 1, Basis(), .008); o.pave(m, Vector3(x, .585, .0), Vector3(.21, .13, .88), .063, 1, Basis(), .006)
		for z: float in [-.32, .34]: o.tour(M.noyer, Vector3(e * (w / 2 - .12), 0, z), [[0, 0], [.017, 0], [.02, .02], [.033, .15]], 16)
	for i in n: var cw := iw / n; var x := -iw / 2 + cw * (i + .5); o.pave(m, Vector3(x, .405, .06), Vector3(cw - .008, .155, .70), .045, 1, Basis(), .026); o.pave(m, Vector3(x, .67, -.215), Vector3(cw - .012, .44, .17), .06, 1, Basis(Vector3.RIGHT, -.17), .035)
	for c: Array in cous: o.pave(c[1], Vector3(c[0], .665, -.045), Vector3(.40, .40, .07), .034, 1, Basis(Vector3.BACK, c[2]) * Basis(Vector3.RIGHT, -.30), .055)
func chaise(o: Moule, p: Vector3, a: float, coussin: Material) -> void:
	var b := Basis(Vector3.UP, a); o.pave(M.clair, p + Vector3(0, .445, 0), Vector3(.40, .03, .40), .012, 1, b); o.pave(coussin, p + Vector3(0, .465, 0), Vector3(.35, .03, .35), .014, 1, b, .008)
	for x: float in [-.17, .17]: o.tour(M.clair, p + b * Vector3(x, 0, .17), [[0, 0], [.012, 0], [.019, .3], [.017, .43]], 14); o.tour(M.clair, p + b * Vector3(x, 0, -.17), [[0, 0], [.012, 0], [.019, .4], [.014, .86], [0, .87]], 14)
	for y: float in [.62, .74, .84]: o.pave(M.clair, p + b * Vector3(0, y, -.17), Vector3(.33, .045, .016), .007, 1, b)
func marine(o: Moule, t: Vector2) -> void:
	for e: float in [-1., 1.]: o.pave(M.laiton, Vector3(0, e * (t.y / 2 + .02), .016), Vector3(t.x + .08, .04, .032), .01); o.pave(M.laiton, Vector3(e * (t.x / 2 + .02), 0, .016), Vector3(.04, t.y + .08, .032), .01)
	if not tons.has("marine_"): tons.marine_ = s.pbr("tableau")
	o.nappe(tons.marine_, func(u: float, v: float) -> Vector3: return Vector3((u - .5) * t.x, (v - .5) * t.y, .014), 2, 2, Vector2(1, -1))
func rayonnage(o: Moule) -> void:
	var al := RandomNumberGenerator.new(); al.seed = 4; var w := 1.7; var h := 2.05; var d := .34
	for e: float in [-1., 0., 1.]: o.pave(M.noyer, Vector3(e * (w / 2 - .016), h / 2, 0), Vector3(.032, h, d), .004)
	o.pave(M.noyer, Vector3(0, h / 2, -d / 2 + .008), Vector3(w, h, .014), .002); o.pave(M.noyer, Vector3(0, h + .02, .01), Vector3(w + .07, .045, d + .05), .014); o.pave(M.noyer, Vector3(0, .05, 0), Vector3(w - .02, .10, d - .02), .004)
	var mats := [Color(.36, .09, .07), Color(.08, .17, .27), Color(.12, .24, .15), Color(.62, .46, .22), Color(.72, .66, .54), Color(.24, .13, .09), Color(.45, .24, .12), Color(.16, .15, .18), Color(.30, .38, .42)].map(func(c: Color) -> Material: return s.maison.teinte(c, .55))
	for e in 6:
		var y := .11 + e * .378; o.pave(M.noyer, Vector3(0, y, .004), Vector3(w - .05, .026, d - .02), .004)
		if e > 4: break
		for q: float in [-1., 1.]:
			var x := .028 if q > 0 else -w / 2 + .042; var fin := x + w / 2 - .09; var vide := al.randf() < .4; if vide: fin -= al.randf_range(.18, .32)
			while x < fin:
				var ep := al.randf_range(.018, .046); var ht := al.randf_range(.20, .30); var pr := al.randf_range(.17, .23); var pen := -.13 if x + ep * 2.2 > fin and vide else 0.; var c := Vector3(x + ep / 2 + (.02 if pen != 0 else 0.), y + .014 + ht / 2, .02 + (.23 - pr) * .3); var R := Basis(Vector3.BACK, -pen)
				o.pave(mats[al.randi() % 9], c, Vector3(ep, ht, pr), .004, 1, R); o.pave(M.page, c + Vector3(0, ht / 2 - .001, -.004), Vector3(ep - .007, .004, pr - .012), .001, 1, R)
				if al.randf() < .6: for z: float in [.32, .26, -.33]: o.pave(M.laiton, c + R * Vector3(0, ht * z, pr / 2), Vector3(ep * .9, .003, .002), .0008, 1, R)
				x += ep + .0015
			if vide: o.tour([M.faience, M.bleu, M.terre][al.randi() % 3], Vector3(fin + .13, y + .013, .03), [[0, 0], [.03, 0], [.052, .04], [.055, .075], [.03, .12], [.022, .15], [.03, .165], [.024, .165]], 28)
func dessiner(o: Moule, id: String, c: String) -> void:
	var U := func(q: Color, r := .5) -> Material: return s.maison.teinte(q, r)
	match id:
		"canape_b": siege(o, 2.27, ton(c, M.fauteuil), 3, [[-.80, M.coussinB, .25], [-.50, M.coussinA, -.2], [.50, M.coussinC, .2], [.80, M.coussinB, -.3]]); o.pave(ton(c, M.fauteuil), Vector3(0, .50, .10), Vector3(1.86, .06, .78), .03, 1, Basis(), .02)
		"canape": siege(o, 2.15, ton(c, M.canape), 3, [[-.72, M.coussinA, .25], [-.42, M.coussinB, -.2], [.72, M.coussinC, -.3]])
		"bergere": siege(o, .92, ton(c, M.fauteuil), 1, [[.05, M.coussinA, .1]])
		"table_b":
			o.pave(M.noyer, Vector3(0, .405, 0), Vector3(1.25, .035, .66), .014); o.pave(M.noyer, Vector3(0, .15, 0), Vector3(1.08, .022, .5), .008); o.pave(M.noyer, Vector3(0, .36, 0), Vector3(1.1, .06, .52), .006)
			for x: float in [-1., 1.]: for z: float in [-1., 1.]: o.tour(M.noyer, Vector3(x * .53, 0, z * .25), [[.0, 0.], [.014, 0.], [.018, .02], [.026, .30], [.028, .39]], 18)
			s.livre(o, Vector3(-.36, .4225, .04), Vector3(.24, .032, .17), Color(.35, .08, .07), .18); s.livre(o, Vector3(-.35, .4545, .045), Vector3(.21, .026, .15), Color(.10, .20, .28), -.12); s.livre(o, Vector3(.2, .161, .02), Vector3(.28, .04, .2), Color(.62, .45, .2), .1)
			o.tour(M.faience, Vector3(.30, .4225, .12), [[0, .006], [.03, .004], [.036, .01], [.039, .05], [.039, .088], [.035, .088], [.034, .05], [.03, .014], [0, .012]], 28); o.tour(U.call(Color(.10, .045, .02), .1), Vector3(.30, .497, .12), [[.035, 0], [0, .0005]], 24)
			o.nappe(M.faience, func(u: float, v: float) -> Vector3: var a := (u - .5) * 3.4; var q := Vector3(.30 + .037 + cos(a) * .024, .4725 + sin(a) * .026, .12); return q + Vector3(cos(a), sin(a), 0) * cos(v * TAU) * .005 + Vector3(0, 0, sin(v * TAU) * .007), 14, 8)
		"vase": o.tour(M.bleu, Vector3.ZERO, [[0, 0], [.04, 0], [.06, .03], [.066, .075], [.052, .13], [.028, .17], [.026, .19], [.034, .205], [.028, .205], [.02, .18]], 32); s.bouquet(o, Vector3(0, .1875, 0))
		"buffet":
			o.pave(M.noyer, Vector3(0, .44, 0), Vector3(1.25, .50, .44), .008); o.pave(M.noyer, Vector3(0, .705, .005), Vector3(1.30, .03, .47), .012)
			for e: float in [-1., 1.]:
				o.pave(M.noyer, Vector3(e * .305, .44, .224), Vector3(.585, .455, .02), .006); o.pave(M.noyer, Vector3(e * .305, .44, .232), Vector3(.45, .32, .014), .006); bouton(o, Vector3(e * .05, .47, .24))
				for z: float in [-.16, .16]: o.tour(M.noyer, Vector3(e * .55, 0, z), [[0, 0], [.014, 0], [.027, .2]], 16)
		"radio":
			o.pave(M.clair, Vector3(0, .165, 0), Vector3(.52, .32, .23), .055); o.pave(M.noyer, Vector3(0, .012, 0), Vector3(.54, .024, .25), .008); o.pave(M.fauteuil, Vector3(-.10, .18, .113), Vector3(.24, .20, .012), .005)
			for k in 6: o.pave(M.clair, Vector3(-.20 + k * .04, .18, .121), Vector3(.009, .20, .010), .004)
			var cad: StandardMaterial3D = s.uni(Color(1., .78, .42), .3); cad.emission_enabled = true; cad.emission = Color(1., .62, .25); cad.emission_energy_multiplier = 1.4; o.pave(cad, Vector3(.13, .225, .114), Vector3(.17, .075, .008), .003)
			for k in 7: o.pave(M.noir, Vector3(.06 + k * .023, .225, .1185), Vector3(.002, .04 if k % 2 else .025, .002), .0005)
			for x: float in [.08, .18]: o.tour(M.laiton, Vector3(x, .11, .112), [[.026, 0], [.026, .018], [.022, .024], [0, .024]], 24, 1, Basis(Vector3.RIGHT, PI / 2))
		"biblio": rayonnage(o)
		"yucca":
			var al := RandomNumberGenerator.new(); al.seed = 100; o.tour(M.terre, Vector3.ZERO, [[0, 0], [.13, 0], [.145, .02], [.185, .29], [.205, .295], [.208, .34], [.185, .34], [.175, .30]], 40); o.tour(U.call(Color(.06, .035, .02), 1.), Vector3(0, .305, 0), [[.178, 0], [0, .012]], 24)
			for i in 13: var a := i * 2.4; var h := al.randf_range(.45, 1.25); var ec := al.randf_range(.10, .34); var f := Vector3(cos(a) * ec, .3 + h, sin(a) * ec); o.nappe(M.feuille, func(u: float, v: float) -> Vector3: var q := Vector3(cos(a) * ec * v * v, .3 + h * v, sin(a) * ec * v * v); return q + Vector3(cos(u * TAU), 0, sin(u * TAU)) * .006, 6, 8); s.feuille(o, M.feuille, f, Vector3(cos(a), al.randf_range(.1, .6), sin(a)), al.randf_range(.30, .42), al.randf_range(.10, .14), .55)
		"telephone":
			o.pave(M.noyer, Vector3(0, .73, 0), Vector3(.36, .025, .36), .01); o.tour(M.noyer, Vector3.ZERO, [[0, 0], [.13, 0], [.135, .02], [.03, .05], [.02, .3], [.03, .6], [.07, .72]], 24)
			o.pave(M.noir, Vector3(0, .785, 0), Vector3(.20, .08, .17), .03); o.pave(M.noir, Vector3(0, .855, -.02), Vector3(.25, .035, .045), .016); for x: float in [-.105, .105]: o.tour(M.noir, Vector3(x, .815, -.02), [[0, 0], [.03, 0], [.032, .03], [0, .04]], 18)
			o.tour(M.email, Vector3(0, .80, .07), [[.05, 0], [.05, .006], [.018, .008], [0, .008]], 28, 1, Basis(Vector3.RIGHT, .9))
		"frigo": o.pave(M.menthe, Vector3(0, .80, 0), Vector3(.66, 1.52, .60), .07); o.pave(M.menthe, Vector3(0, 1.28, .305), Vector3(.63, .46, .05), .03); o.pave(M.menthe, Vector3(0, .55, .305), Vector3(.63, .94, .05), .03); o.pave(M.inox, Vector3(-.24, 1.2, .345), Vector3(.03, .22, .035), .012); o.pave(M.inox, Vector3(-.24, .84, .345), Vector3(.03, .28, .035), .012); o.pave(M.fonte, Vector3(0, .03, 0), Vector3(.58, .06, .5), .004)
		"frigo_b":
			o.pave(M.inox, Vector3(0, .92, 0), Vector3(.90, 1.76, .62), .04); for x: float in [-1., 1.]: o.pave(M.inox, Vector3(x * .222, 1.18, .325), Vector3(.435, 1.18, .05), .02); o.pave(M.fonte, Vector3(x * .035, 1.15, .37), Vector3(.022, .62, .03), .01)
			o.pave(M.inox, Vector3(0, .33, .325), Vector3(.88, .46, .05), .02); o.pave(M.fonte, Vector3(0, .50, .37), Vector3(.62, .022, .03), .01); o.pave(M.noir, Vector3(-.24, 1.32, .353), Vector3(.18, .28, .01), .008); o.pave(M.fonte, Vector3(0, .04, 0), Vector3(.86, .08, .56), .004)
		"gaziniere":
			o.pave(M.email, Vector3(0, .44, 0), Vector3(.60, .84, .58), .02); o.pave(M.fonte, Vector3(0, .875, 0), Vector3(.60, .03, .58), .008); o.pave(M.noir, Vector3(0, .42, .292), Vector3(.40, .26, .012), .01); o.pave(M.inox, Vector3(0, .62, .32), Vector3(.44, .022, .022), .01); o.pave(M.email, Vector3(0, 1.0, -.27), Vector3(.60, .24, .04), .015)
			for x: float in [-.14, .14]: for z: float in [-.13, .13]: o.tour(M.fonte, Vector3(x, .89, z), [[.085, 0], [.095, .004], [.095, .014], [.07, .014], [.07, .004], [.03, .004], [.03, .016], [0, .016]], 24)
			for k in 5: o.tour(M.fonte, Vector3(-.2 + k * .1, .77, .29), [[.022, 0], [.02, .022], [0, .024]], 16, 1, Basis(Vector3.RIGHT, PI / 2))
			o.tour(M.rouge, Vector3(.14, .905, -.13), [[0, 0], [.09, 0], [.1, .02], [.1, .12], [.104, .125], [.095, .125], [.092, .02], [0, .01]], 32)
		"gaziniere_b", "gaziniere_d":
			var chef := id == "gaziniere_d"; var tole: Material = M.fonte if chef else M.rouge; o.pave(tole, Vector3(0, .46, 0), Vector3(.90, .82, .58), .02); o.pave(M.inox if chef else M.fonte, Vector3(0, .885, 0), Vector3(.92, .03, .60), .008); for x: float in [-.40, .40]: for z: float in [-.23, .23]: pied(o, M.laiton, x, z, .06, .02)
			for x: float in [-.22, .22]: o.pave(M.noir, Vector3(x, .40, .292), Vector3(.28, .28, .012), .01); o.pave(M.laiton if chef else M.inox, Vector3(x, .60, .325), Vector3(.36, .022, .022), .01)
			for x: float in [-.29, 0., .29]: for z: float in [-.13, .13]: o.tour(M.fonte, Vector3(x, .90, z), [[.095, 0], [.105, .004], [.105, .016], [.075, .016], [.075, .004], [.03, .004], [.03, .018], [0, .018]], 24)
			for k in 7: o.tour(M.laiton, Vector3(-.33 + k * .11, .78, .29), [[.024, 0], [.02, .024], [0, .026]], 16, 1, Basis(Vector3.RIGHT, PI / 2))
			o.tour(M.laiton, Vector3(.29, .915, -.13), [[0, 0], [.09, 0], [.1, .02], [.1, .12], [.104, .125], [.095, .125], [.092, .02], [0, .01]], 32)
			if chef: o.pave(M.inox, Vector3(0, 1.72, -.10), Vector3(.92, .10, .42), .015); o.pave(M.inox, Vector3(0, 1.92, -.19), Vector3(.40, .34, .22), .02); o.pave(M.inox, Vector3(0, 1.25, -.295), Vector3(.92, .72, .02), .004); o.pave(M.laiton, Vector3(0, 1.69, .115), Vector3(.86, .02, .02), .006); for k in 4: o.pave(M.fonte, Vector3(-.3 + k * .2, 1.58, .10), Vector3(.012, .16, .012), .003)
		"evier":
			o.pave(M.menthe, Vector3(0, .44, -.01), Vector3(1.44, .78, .54), .008); o.pave(M.clair, Vector3(0, .865, 0), Vector3(1.48, .04, .60), .012); o.pave(M.fonte, Vector3(0, .04, 0), Vector3(1.40, .08, .48), .004)
			for k in 3: o.pave(M.menthe, Vector3(-.48 + k * .48, .48, .268), Vector3(.45, .66, .02), .008); o.pave(M.menthe, Vector3(-.48 + k * .48, .48, .276), Vector3(.33, .52, .012), .006); bouton(o, Vector3(-.33 + k * .48, .6, .28))
			o.pave(M.inox, Vector3(-.36, .884, .01), Vector3(.52, .012, .40), .005); o.pave(M.gris, Vector3(-.36, .889, .02), Vector3(.42, .006, .30), .003); o.tour(M.inox, Vector3(-.36, .885, -.2), [[.02, 0], [.014, .02], [.011, .24], [0, .25]], 18); o.tour(M.inox, Vector3(-.36, 1.12, -.2), [[.010, 0], [.010, .17], [0, .17]], 14, 1, Basis(Vector3.RIGHT, PI / 2 + .25)); o.pave(M.clair, Vector3(.36, .9, .06), Vector3(.34, .022, .24), .006)
			for k in 3: o.tour(M.prune, Vector3(.30 + k * .055, .911, .04 + (k % 2) * .05), [[0, 0], [.018, .006], [.024, .022], [.017, .04], [0, .045]], 16); o.tour([M.faience, M.bleu, M.terre][k], Vector3(.52 + k * .075, .885, -.2), [[0, 0], [.034, 0], [.036, .01], [.036, .12 - k * .02], [.03, .125 - k * .02], [0, .13 - k * .02]], 22)
		"etagere": o.pave(M.clair, Vector3(0, -.06, .11), Vector3(.74, .028, .22), .006); for k in 6: o.tour([M.faience, M.bleu, M.terre][k % 3], Vector3(-.30 + k * .12, -.046, .11), [[0, 0], [.028, 0], [.045, .03], [.046, .07], [.04, .07], [.036, .03], [0, .012]], 22)
		"ronde": o.tour(M.clair, Vector3(0, .70, 0), [[0, 0], [.33, 0], [.35, .012], [.35, .028], [.34, .036], [0, .036]], 48); o.tour(M.noyer, Vector3.ZERO, [[0, 0], [.17, 0], [.18, .02], [.05, .06], [.035, .3], [.05, .55], [.09, .70]], 28); o.tour(M.faience, Vector3(.08, .736, .1), [[0, .004], [.06, .002], [.10, .018], [.10, .022], [.06, .01], [0, .009]], 32)
		"grande": o.pave(M.clair, Vector3(0, .735, 0), Vector3(1.5, .04, .8), .012); o.pave(M.clair, Vector3(0, .67, 0), Vector3(1.34, .09, .64), .006); for x: float in [-.67, .67]: for z: float in [-.32, .32]: pied(o, M.clair, x, z, .70, .034)
		"chaise": chaise(o, Vector3.ZERO, 0., ton(c, M.coussinC))
		"douche":
			o.pave(M.email, Vector3(0, .05, 0), Vector3(.80, .10, .80), .02); o.pave(M.verre, Vector3(-.39, 1.05, 0), Vector3(.012, 1.9, .78), .002); for z: float in [-.39, .39]: o.pave(M.inox, Vector3(-.39, 1.05, z), Vector3(.025, 1.92, .025), .006)
			o.tour(M.inox, Vector3(.34, .9, -.1), [[.011, 0], [.011, 1.1], [0, 1.1]], 14); o.pave(M.inox, Vector3(.24, 2.0, -.1), Vector3(.22, .02, .02), .008); o.tour(M.inox, Vector3(.13, 1.95, -.1), [[0, 0], [.085, 0], [.08, .015], [.02, .035], [.012, .06]], 24); o.pave(M.inox, Vector3(.35, 1.05, -.1), Vector3(.05, .05, .16), .015); o.tour(M.inox, Vector3(-.39, 2.0, .39), [[.01, 0], [.01, .78], [0, .78]], 12, 1, Basis(Vector3.BACK, -PI / 2))
		"douche_b", "douche_d":
			var spa := id == "douche_d"; var sol: Material = M.pierre if spa else M.email; o.pave(sol, Vector3(0, .05, 0), Vector3(.80, .10, .80), .02); o.pave(M.verre, Vector3(-.39, 1.05, 0), Vector3(.012, 1.9, .78), .002); for z: float in [-.39, .39]: o.pave(M.laiton if spa else M.inox, Vector3(-.39, 1.05, z), Vector3(.025, 1.92, .025), .006)
			var me: Material = M.laiton if spa else M.inox; o.pave(M.bleu if spa else M.inox, Vector3(.365, 1.1, -.05), Vector3(.05, 1.7, .26), .015); for k in 5: o.tour(me, Vector3(.335, .55 + k * .25, -.05), [[.034, 0], [.03, .018], [0, .02]], 18, 1, Basis(Vector3.BACK, PI / 2))
			o.pave(me, Vector3(.18, 2.02, -.05), Vector3(.40, .025, .03), .008); o.pave(me, Vector3(0, 1.98, -.05), Vector3(.34, .03, .34), .01); o.pave(me, Vector3(-.39, 2.0, 0), Vector3(.02, .02, .78), .004)
			if spa: o.pave(M.clair, Vector3(.10, .42, -.27), Vector3(.52, .04, .22), .01); for x: float in [-.10, .30]: o.pave(M.clair, Vector3(x, .25, -.27), Vector3(.04, .32, .20), .008)
		"douche/rideau": o.nappe(M.voile, func(u: float, v: float) -> Vector3: return Vector3(-.39 + u * .79, 1.98 - v * 1.86, .405 + sin(u * TAU * 6) * .02 * (.6 + v * .6)), 80, 10, Vector2(2, 5))
		"wc": o.tour(M.email, Vector3(0, 0, .02), [[0, 0], [.12, 0], [.115, .06], [.10, .16], [.14, .28], [.185, .37], [.19, .40], [.15, .40], [.12, .30], [0, .22]], 36); o.pave(M.email, Vector3(0, .62, -.24), Vector3(.40, .40, .18), .035); o.pave(M.email, Vector3(0, .84, -.24), Vector3(.43, .035, .21), .012); o.pave(M.email, Vector3(0, .30, -.17), Vector3(.22, .34, .2), .03); o.tour(M.clair, Vector3(0, .402, .02), [[.115, 0], [.195, 0], [.2, .012], [.19, .022], [.12, .022], [.115, 0]], 40); o.pave(M.clair, Vector3(0, .62, -.125), Vector3(.37, .40, .022), .01, 1, Basis(Vector3.RIGHT, -.12)); o.tour(M.inox, Vector3(0, .857, -.24), [[.025, 0], [.022, .012], [0, .014]], 18)
		"lavabo": o.tour(M.email, Vector3.ZERO, [[0, 0], [.11, 0], [.10, .03], [.06, .1], [.055, .6], [.09, .72]], 28); o.pave(M.email, Vector3(0, .80, 0), Vector3(.56, .14, .42), .05); o.tour(M.gris, Vector3(0, .868, .02), [[0, 0], [.13, .002], [.15, .004]], 32); o.tour(M.inox, Vector3(0, .86, -.14), [[.018, 0], [.012, .02], [.01, .12], [0, .125]], 16); o.pave(M.inox, Vector3(0, .97, -.09), Vector3(.018, .016, .11), .006)
		"miroir": o.pave(M.laiton, Vector3(0, 0, .013), Vector3(.54, .72, .025), .01); o.pave(M.miroir, Vector3(0, 0, .026), Vector3(.46, .64, .008), .002)
		"tapis_b": o.pave(ton(c, M.coussinA), Vector3(0, .012, 0), Vector3(.75, .024, .5), .01, 1, Basis(), .006)
		"lit":
			o.pave(M.noyer, Vector3(0, .24, 0), Vector3(1.42, .16, 1.98), .02); o.pave(M.noyer, Vector3(0, .60, -.99), Vector3(1.50, 1.05, .06), .025); o.pave(M.noyer, Vector3(0, .38, .99), Vector3(1.50, .55, .05), .02); for z: float in [-.94, .94]: for x: float in [-.66, .66]: o.tour(M.noyer, Vector3(x, 0, z), [[0, 0], [.02, 0], [.03, .17]], 14)
			o.pave(M.drap, Vector3(0, .42, 0), Vector3(1.38, .22, 1.92), .07, 1, Basis(), .02); for x: float in [-.34, .34]: o.pave(M.drap, Vector3(x, .575, -.70), Vector3(.60, .13, .40), .06, 1, Basis(Vector3.RIGHT, .12), .05)
		"lit/plat": o.pave(ton(c, M.edredon), Vector3(0, .505, .31), Vector3(1.52, .13, 1.34), .06, 1, Basis(), .03)
		"lit/bosse", "lit/autre", "lit/deux": o.nappe(ton(c, M.edredon), func(u: float, v: float) -> Vector3: var x := -.78 + v * 1.56; var q := (exp(-pow((x + .32) / .27, 4.)) if id != "lit/autre" else 0.) + (exp(-pow((x - .36) / .27, 4.)) if id != "lit/bosse" else 0.); var b := .575 + .28 * q * smoothstep(0., .12, 1. - u) - maxf(0., .06 - v) * 4. - maxf(0., v - .94) * 4.; return Vector3(x, b + sin(u * 9) * .006, -.34 + u * 1.32), 30, 44, Vector2(2, 2))
		"lit_b", "lit_d":
			var beau := id == "lit_d"; var bois: Material = M.noyer if beau else M.clair; o.pave(bois, Vector3(0, .24, 0), Vector3(1.62, .16, 2.02), .02); o.pave(M.drap, Vector3(0, .42, 0), Vector3(1.58, .24, 1.96), .08, 1, Basis(), .02); o.pave(bois, Vector3(0, .38, 1.02), Vector3(1.70, .55, .05), .02)
			for x: float in [-.39, .39]: o.pave(M.drap, Vector3(x, .59, -.70), Vector3(.68, .15, .42), .07, 1, Basis(Vector3.RIGHT, .12), .05); o.pave(ton(c, M.edredon), Vector3(x, .66, -.52), Vector3(.46, .13, .30), .06, 1, Basis(Vector3.RIGHT, .3), .05)
			if not beau: o.pave(bois, Vector3(0, .62, -1.01), Vector3(1.72, 1.1, .06), .025); for k in 4: o.pave(ton(c, M.edredon), Vector3(-.6 + k * .4, .80, -.965), Vector3(.38, .58, .07), .035)
			else:
				o.pave(bois, Vector3(0, .75, -1.01), Vector3(1.70, 1.35, .06), .025); for x: float in [-.80, .80]: for z: float in [-.99, 1.0]: o.tour(bois, Vector3(x, 0, z), [[0, 0], [.035, 0], [.045, .04], [.03, .2], [.045, .6], [.028, .7], [.028, 1.9], [.05, 1.98], [0, 2.0]], 18); o.tour(M.laiton, Vector3(x, 2.0, z), [[.02, 0], [.045, .04], [.02, .1], [0, .11]], 16)
				for x: float in [-.80, .80]: o.pave(bois, Vector3(x, 1.97, 0), Vector3(.05, .06, 2.0), .008)
				for z: float in [-.99, 1.0]: o.pave(bois, Vector3(0, 1.97, z), Vector3(1.6, .06, .05), .008)
				for x: float in [-1., 1.]: o.nappe(M.voile, func(u: float, v: float) -> Vector3: return Vector3(x * (.80 + sin(u * TAU * 4) * .025), 1.95 - v * 1.75, -.97 + u * (.42 - .2 * sin(v * PI))), 40, 14, Vector2(1, 4))
		"chevet": o.pave(M.noyer, Vector3(0, .27, 0), Vector3(.32, .50, .40), .01); o.pave(M.noyer, Vector3(0, .535, 0), Vector3(.35, .025, .44), .01); o.pave(M.noyer, Vector3(0, .38, .2), Vector3(.27, .16, .014), .004); bouton(o, Vector3(0, .38, .205))
		"commode":
			o.pave(M.noyer, Vector3(0, .44, 0), Vector3(.96, .74, .44), .01); o.pave(M.noyer, Vector3(0, .825, .005), Vector3(1.0, .03, .48), .01); for x: float in [-.42, .42]: for z: float in [-.17, .17]: pied(o, M.noyer, x, z, .09, .03)
			for y in 3: o.pave(M.clair, Vector3(0, .20 + y * .235, .224), Vector3(.88, .21, .016), .006); for x: float in [-.26, .26]: bouton(o, Vector3(x, .20 + y * .235, .23))
		"armoire":
			o.pave(M.noyer, Vector3(0, 1.0, 0), Vector3(1.12, 1.86, .52), .01); o.pave(M.noyer, Vector3(0, 1.97, .01), Vector3(1.22, .08, .58), .025); o.pave(M.noyer, Vector3(0, .06, 0), Vector3(1.16, .12, .54), .008)
			for x: float in [-1., 1.]: o.pave(M.clair, Vector3(x * .275, 1.02, .265), Vector3(.53, 1.76, .02), .006); for q: Array in [[.62, .72], [1.44, .72]]: o.pave(M.clair, Vector3(x * .275, q[0], .278), Vector3(.38, q[1], .014), .007)
			for x: float in [-.045, .045]: bouton(o, Vector3(x, 1.02, .275))
		"bureau":
			o.pave(M.noyer, Vector3(0, .735, -.28), Vector3(1.16, .035, .54), .012); o.pave(M.noyer, Vector3(.40, .42, -.28), Vector3(.32, .60, .48), .008); for k in 3: o.pave(M.noyer, Vector3(.40, .22 + k * .19, -.035), Vector3(.28, .165, .016), .005); bouton(o, Vector3(.40, .22 + k * .19, -.03))
			for z: float in [-.50, -.06]: o.tour(M.noyer, Vector3(-.53, 0, z), [[0, 0], [.014, 0], [.024, .72]], 14)
			o.pave(M.gris, Vector3(-.1, .80, -.31), Vector3(.34, .10, .30), .03); o.pave(M.fonte, Vector3(-.1, .865, -.40), Vector3(.40, .045, .06), .02); o.pave(M.page, Vector3(-.1, .96, -.415), Vector3(.21, .20, .003), .001, 1, Basis(Vector3.RIGHT, -.2))
			for a in 3: for k in 9: o.tour(M.email, Vector3(-.22 + k * .03 + a * .006, .815 + (2 - a) * .014, -.25 + a * .028), [[0, .014], [.0095, .013], [.0095, .009], [.003, .008], [.003, 0]], 10)
			chaise(o, Vector3(-.1, 0, .34), PI, ton(c, M.coussinC))
		"tapis_o":
			o.nappe(s.pbr("tapis", Color(1.25, 1.2, 1.15)), func(u: float, v: float) -> Vector3: return Vector3((u - .5) * 3.3, .017 + .003 * sin(u * 9) * sin(v * 7), (.5 - v) * 2.2), 40, 30); o.pave(M.coussinC, Vector3(0, .005, 0), Vector3(3.29, .010, 2.19), .004)
		"tapis": o.nappe(s.maison.bleu_tapis(), func(u: float, v: float) -> Vector3: return Vector3((u - .5) * 2., .010, (.5 - v) * 1.4), 10, 10)
		"tapis_c": o.nappe(s.pbr("tapis", (TEINTES[c][1] as Color) * 3. if TEINTES.has(c) else Color(.9, .75, .8)), func(u: float, v: float) -> Vector3: return Vector3((u - .5) * 1.9, .014, (.5 - v) * 1.25), 10, 10)
		"tableau": marine(o, Vector2(.62, .46))
		"tableau_g": marine(o, Vector2(.98, .70))
		"horloge":
			var b := Basis(Vector3.RIGHT, PI / 2); o.tour(M.noyer, Vector3.ZERO, [[0, 0], [.18, 0], [.18, .035], [.165, .045], [.15, .03], [0, .03]], 40, 1, b); o.tour(M.page, Vector3(0, 0, .031), [[.152, 0], [0, .001]], 36, 1, b); for k in 12: var a := k * TAU / 12; o.pave(M.noir, Vector3(sin(a) * .125, cos(a) * .125, .034), Vector3(.008, .022, .002), .0005, 1, Basis(Vector3.BACK, -a))
			for q: Array in [[.075, .012, -1.0], [.11, .007, .9]]: var r := Basis(Vector3.BACK, q[2]); o.pave(M.noir, Vector3(0, 0, .037) + r * Vector3(0, q[0] / 2, 0), Vector3(q[1], q[0], .003), .001, 1, r)
		"liseuse": o.tour(M.laiton, Vector3.ZERO, [[0, 0], [.14, 0], [.145, .012], [.12, .024], [.02, .034], [.011, .06], [.011, .75], [.018, .76], [.018, .78], [.011, .79], [.011, 1.45]], 36); s.abat(o, Vector3(0, 1.38, 0), .23, .14, .27)
		"lampadaire": o.tour(M.laiton, Vector3.ZERO, [[0, 0], [.15, 0], [.155, .015], [.03, .035], [.011, .06], [.011, 1.40], [0, 1.41]], 32); s.abat(o, Vector3(0, 1.36, 0), .18, .11, .26)
		"lampe_t": o.tour(M.bleu, Vector3.ZERO, [[0, 0], [.05, 0], [.055, .012], [.075, .07], [.07, .13], [.03, .19], [.016, .22], [.012, .30]], 32); s.abat(o, Vector3(0, .25, 0), .155, .10, .19)
		"suspension": o.tour(M.laiton, Vector3.ZERO, [[.004, .12], [.004, .35]], 8); s.abat(o, Vector3.ZERO, .17, .07, .13)
		"applique": o.pave(M.laiton, Vector3(0, -.04, .012), Vector3(.07, .16, .024), .01); o.pave(M.laiton, Vector3(0, -.03, .055), Vector3(.014, .014, .08), .005); s.abat(o, Vector3(0, -.03, .09), .08, .055, .13)
		"bac":
			o.pave(M.clair, Vector3(0, .16, 0), Vector3(.9, .32, .34), .012); o.pave(U.call(Color(.06, .035, .02), 1.), Vector3(0, .30, 0), Vector3(.84, .05, .28), .004); var al := RandomNumberGenerator.new(); al.seed = 21
			for k in 26: var p := Vector3(al.randf_range(-.38, .38), .32, al.randf_range(-.11, .11)); var h := al.randf_range(.12, .26); s.feuille(o, M.feuille, p, Vector3(al.randfn() * .5, 1, al.randfn() * .5), h, .03, .3); if k % 2 == 0: o.tour(U.call([Color(.82, .30, .22), Color(.90, .72, .20), Color(.80, .45, .60)][k % 3], .8), p + Vector3(0, h * .95, 0), [[0, 0], [.014, .004], [.034, .016], [.030, .024], [.010, .018], [0, .022]], 12)
		"gnome":
			o.tour(U.call(Color(.10, .22, .42)), Vector3.ZERO, [[0, 0], [.13, .0], [.145, .05], [.13, .16], [.085, .25], [0, .26]], 28); o.tour(U.call(Color(.75, .50, .38)), Vector3(0, .24, 0), [[0, 0], [.055, .015], [.068, .06], [.05, .11], [0, .12]], 24); o.tour(U.call(Color(.62, .08, .06)), Vector3(0, .315, -.005), [[.078, 0], [.07, .02], [.045, .10], [.012, .21], [0, .22]], 26)
			o.tour(U.call(Color(.86, .85, .80), .9), Vector3(0, .13, .055), [[0, 0], [.03, .04], [.055, .10], [.05, .14], [0, .15]], 20); o.tour(U.call(Color(.78, .42, .32)), Vector3(0, .285, .068), [[0, -.016], [.015, 0], [0, .016]], 12); o.pave(M.laiton, Vector3(0, .105, 0), Vector3(.05, .035, .30), .008); for x: float in [-.05, .05]: o.pave(M.noir, Vector3(x, .02, .10), Vector3(.075, .045, .13), .02)
		"flamant":
			var rs: Material = U.call(Color(.86, .32, .38)); o.tour(rs, Vector3(0, .56, 0), [[0, -.10], [.08, -.06], [.105, 0], [.08, .06], [0, .11]], 26, 1, Basis(Vector3.RIGHT, 1.35).scaled(Vector3(.8, .85, 1.35))); for x: float in [-.03, .03]: o.tour(M.noir, Vector3(x, 0, 0), [[.006, 0], [.006, .5]], 8)
			var an := Vector3(0, .60, .10); for k in 15: var a := k / 14.; var q := Vector3(0, .60 + .34 * a, .11 + .075 * sin(a * 5.6)); o.tour(rs, (an + q) / 2, [[0, -.022], [.021 - .006 * a, -.014], [.021 - .006 * a, .014], [0, .022]], 12, 1, Basis(Quaternion(Vector3.UP, (q - an).normalized() if q.distance_to(an) > .001 else Vector3.UP))); an = q
			o.tour(rs, an + Vector3(0, .01, .01), [[0, -.03], [.03, 0], [0, .035]], 16); o.tour(M.noir, an + Vector3(0, -.002, .035), [[.014, 0], [.008, .035], [0, .05]], 10, 1, Basis(Vector3.RIGHT, 2.0)); o.tour(M.pierre, Vector3.ZERO, [[.11, 0], [.10, .02], [0, .024]], 20)
		"plante":
			o.tour(M.terre, Vector3.ZERO, [[0, 0], [.13, 0], [.17, .28], [.185, .28], [.185, .33], [.16, .33], [.15, .29], [0, .29]], 32); var al := RandomNumberGenerator.new(); al.seed = 7
			for k in 13: var a := k * 2.4; var h := .5 + k * .06; var b := Vector3(cos(a) * .10, .3 + h * .62, sin(a) * .10); o.tour(M.ecorce, Vector3(cos(a) * .03, .28, sin(a) * .03), [[.007, 0], [.004, h * .66]], 6, 1, Basis(Quaternion(Vector3.UP, Vector3(cos(a) * .16, 1, sin(a) * .16).normalized()))); s.feuille(o, M.feuille, b, Vector3(cos(a), .75 - k * .02, sin(a)), al.randf_range(.30, .42), .11, .35)
		"fleurs":
			o.tour(M.noyer, Vector3.ZERO, [[0, 0], [.14, 0], [.145, .02], [.03, .05], [.022, .35], [.03, .62], [.18, .68], [.20, .69], [.20, .71], [0, .715]], 32); o.tour(M.bleu, Vector3(0, .715, 0), [[0, 0], [.045, 0], [.075, .07], [.06, .14], [.032, .18], [.042, .21], [.034, .21], [.02, .17]], 28); var al := RandomNumberGenerator.new(); al.seed = 5
			for k in 17: var d := Vector3(al.randfn() * .10, .30 + al.randf() * .14, al.randfn() * .10); var fl: Material = U.call([Color(.88, .72, .22), Color(.82, .30, .22), Color(.90, .86, .78)][k % 3], .8); o.tour(fl, Vector3(0, .69, 0) + d, [[0, 0], [.014, .004], [.034, .016], [.030, .024], [.010, .018], [0, .022]], 12); s.feuille(o, M.feuille, Vector3(0, .90, 0) + d * .3, d.normalized(), .13, .03, .3)
		"poele": # fonte noire, porte vitree, braises et tuyau
			for x: float in [-.2, .2]: for z: float in [-.17, .17]: o.tour(M.fonte, Vector3(x, 0, z), [[.018, 0], [.03, .16]], 12)
			o.pave(M.fonte, Vector3(0, .46, 0), Vector3(.54, .62, .46), .03); o.pave(M.fonte, Vector3(0, .79, 0), Vector3(.60, .05, .52), .015); o.pave(M.laiton, Vector3(0, .22, .24), Vector3(.44, .025, .02), .006)
			o.pave(M.noir, Vector3(0, .50, .235), Vector3(.40, .38, .02), .01); o.pave(s.maison.lueur(Color(1., .36, .07), 2.4), Vector3(0, .49, .243), Vector3(.31, .27, .014), .02); for k in 3: o.pave(M.fonte, Vector3(-.09 + k * .09, .49, .252), Vector3(.012, .29, .01), .003)
			o.tour(M.laiton, Vector3(.17, .52, .25), [[0, 0], [.012, 0], [.018, .04], [0, .05]], 14, 1, Basis(Vector3.RIGHT, PI / 2)); o.tour(M.fonte, Vector3(0, .81, -.08), [[.075, 0], [.065, .02], [.065, 1.78], [.09, 1.80], [.09, 1.86]], 22)
			o.tour(M.rouge, Vector3(.14, .815, .08), [[0, 0], [.08, 0], [.095, .04], [.075, .10], [.03, .125], [0, .13]], 24); o.tour(M.laiton, Vector3(.14, .945, .08), [[.008, 0], [.014, .014], [0, .026]], 12)
		"hamac": # toile rayee entre deux chevalets de bois
			var creux := func(u: float) -> float: return .40 + .52 * pow(absf(2. * u - 1.), 2.)
			for f: float in [0., 1.]: for k in 7: o.nappe(M.drap if k % 2 else M.bleu, func(uu: float, v: float) -> Vector3: var u := absf(f - uu); var z := (k + v) / 7. - .5; return Vector3((u - .5) * 1.66, creux.call(clampf(u, 0., 1.)) - .006 * f + .16 * z * z * 4. * (1. - .4 * absf(2. * u - 1.)), z * .66 * (1. - .35 * pow(absf(2. * u - 1.), 3.))), 26, 3)
			for e: float in [-1., 1.]:
				for z: float in [-.3, .3]: o.tour(M.noyer, Vector3(e * 1.0, 0, z), [[0, 0], [.028, 0], [.024, 1.06], [0, 1.07]], 14, 1, Basis(Vector3.RIGHT, -signf(z) * .26))
				o.pave(M.noyer, Vector3(e * 1., 1.0, 0), Vector3(.06, .06, .16), .015); for z: float in [-.18, 0., .18]: var de := Vector3(e * .82, .92, z); var a := Vector3(e * .98, 1., 0); o.tour(M.corde if M.has("corde") else M.drap, de, [[.006, 0], [.006, de.distance_to(a)]], 8, 1, Basis(Quaternion(Vector3.UP, (a - de).normalized())))
			o.pave(M.noyer, Vector3(0, .05, 0), Vector3(1.96, .05, .07), .01); o.pave(M.coussinA, Vector3(-.60, .77, 0), Vector3(.30, .10, .38), .04, 1, Basis(Vector3.BACK, -.6), .03)
		"malle":
			var cuir: Material = U.call(Color(.22, .11, .06), .55); o.pave(cuir, Vector3(0, .20, 0), Vector3(.94, .38, .48), .015); o.pave(cuir, Vector3(0, .475, 0), Vector3(.96, .15, .50), .05)
			for x: float in [-.32, .32]: o.pave(M.clair, Vector3(x, .28, 0), Vector3(.06, .57, .515), .02)
			for y: float in [.02, .385]: o.pave(M.laiton, Vector3(0, y, .246), Vector3(.95, .025, .01), .003)
			o.pave(M.laiton, Vector3(0, .40, .255), Vector3(.10, .13, .02), .008); for x: float in [-1., 1.]: o.pave(M.noir, Vector3(x * .485, .28, 0), Vector3(.02, .03, .20), .008)
			for x: float in [-.46, .46]: for z: float in [-.22, .22]: o.pave(M.laiton, Vector3(x, .04, z), Vector3(.06, .07, .06), .012)
		"sabot": # email, dossier releve, pieds de laiton et beaucoup de mousse
			var bord := func(a: float) -> Vector3: return Vector3(cos(a) * .76, .60 + .17 * pow(maxf(0., -cos(a)), 2.), sin(a) * .36)
			var coque := func(k: float, y0: float) -> Callable: return func(u: float, v: float) -> Vector3: var b: Vector3 = bord.call(u * TAU); var q := sin(clampf(v, 0., 1.) * PI / 2.); return Vector3(b.x * k * (.30 + .70 * q), lerpf(y0, b.y, 1. - cos(clampf(v, 0., 1.) * PI / 2.) * 1.), b.z * k * (.30 + .70 * q))
			o.nappe(M.bleu, coque.call(1., .14), 48, 14); var dedans: Callable = coque.call(.95, .18); o.nappe(M.email, func(u: float, v: float) -> Vector3: return dedans.call(1. - u, v), 48, 14); o.nappe(M.email, func(u: float, v: float) -> Vector3: return Vector3(cos(u * TAU) * .70 * v, .56, sin(u * TAU) * .325 * v), 40, 3); o.nappe(M.email, func(u: float, v: float) -> Vector3: return Vector3(cos(u * TAU) * .70 * (1. - v), .56, sin(u * TAU) * .325 * (1. - v)), 40, 3)
			o.nappe(M.email, func(u: float, v: float) -> Vector3: var b: Vector3 = bord.call(u * TAU); var w := v * TAU; return b * Vector3(.975, 1., .975) + Vector3(cos(u * TAU) * cos(w), sin(w), sin(u * TAU) * cos(w)) * .022, 48, 10)
			for x: float in [-.42, .42]: for z: float in [-.17, .17]: o.tour(M.laiton, Vector3(x, 0, z), [[0, 0], [.035, .01], [.03, .05], [.018, .09], [.035, .20], [0, .21]], 16)
			var al := RandomNumberGenerator.new(); al.seed = 5; for k in 46: var a := al.randf() * TAU; var r := sqrt(al.randf()) * .86; var t := al.randf_range(.045, .085); o.tour(M.email, Vector3(cos(a) * r * .66, .53, sin(a) * r * .29), [[0, 0], [t * .8, t * .4], [t, t], [t * .7, t * 1.7], [0, t * 2.]], 12)
			o.tour(M.laiton, Vector3(.70, .60, 0), [[.016, 0], [.016, .24], [0, .25]], 12); o.pave(M.laiton, Vector3(.62, .83, 0), Vector3(.18, .03, .03), .012); for z: float in [-.08, .08]: o.pave(M.laiton, Vector3(.70, .76, z), Vector3(.03, .03, .09), .01)
		"barometre":
			var av := Basis(Vector3.RIGHT, PI / 2); o.pave(M.noyer, Vector3(0, .02, .012), Vector3(.10, .58, .024), .012); o.tour(M.noyer, Vector3(0, -.13, .004), [[0, 0], [.14, 0], [.148, .02], [.135, .034], [0, .034]], 36, 1, av); o.tour(M.laiton, Vector3(0, -.13, .03), [[.125, 0], [.125, .012], [.108, .016]], 36, 1, av); o.tour(M.faience, Vector3(0, -.13, .036), [[.11, 0], [0, .002]], 36, 1, av)
			for k in 9: var a := -2. + k * .5; o.pave(M.noir, Vector3(sin(a) * .088, -.13 + cos(a) * .088, .041), Vector3(.005, .018, .003), .001, 1, Basis(Vector3.BACK, -a))
			o.pave(M.noir, Vector3(.022, -.098, .044), Vector3(.007, .09, .003), .001, 1, Basis(Vector3.BACK, -.6)); o.tour(M.laiton, Vector3(0, -.13, .038), [[.01, 0], [.008, .012], [0, .013]], 14, 1, av); o.pave(M.faience, Vector3(0, .15, .027), Vector3(.045, .22, .006), .004); o.pave(M.rouge, Vector3(0, .11, .032), Vector3(.008, .13, .005), .002); o.tour(M.laiton, Vector3(0, .31, .012), [[0, 0], [.02, .01], [.008, .03], [.014, .045], [0, .055]], 16)
		"longue_vue": # laiton et noyer, pointee vers le large
			for k in 3: var a := k * TAU / 3 + PI / 2; var bas := Vector3(cos(a) * .32, 0, sin(a) * .32); var haut := Vector3(cos(a) * .04, 1.16, sin(a) * .04); o.tour(M.noyer, bas, [[0, 0], [.014, 0], [.022, bas.distance_to(haut)]], 12, 1, Basis(Quaternion(Vector3.UP, (haut - bas).normalized())))
			o.tour(M.laiton, Vector3(0, 1.12, 0), [[0, 0], [.055, 0], [.055, .05], [.025, .07], [.02, .14]], 20); var ax := Basis(Vector3.RIGHT, -PI / 2 + .24); var c0 := Vector3(0, 1.28, 0); o.tour(M.noyer, c0 + ax * Vector3(0, -.12, 0), [[.055, 0], [.062, .42]], 28, 1, ax)
			o.tour(M.laiton, c0 + ax * Vector3(0, .30, 0), [[.062, 0], [.074, .01], [.074, .06], [.066, .07]], 28, 1, ax); o.tour(M.miroir, c0 + ax * Vector3(0, .355, 0), [[.068, 0], [0, .008]], 24, 1, ax); o.tour(M.laiton, c0 + ax * Vector3(0, -.32, 0), [[.036, 0], [.036, .20], [.055, .21]], 24, 1, ax); o.tour(M.laiton, c0 + ax * Vector3(0, -.44, 0), [[0, 0], [.03, 0], [.036, .02], [.024, .04], [.024, .13]], 20, 1, ax)
		"globe":
			for k in 4: var a := k * TAU / 4 + PI / 4; pied(o, M.noyer, cos(a) * .22, sin(a) * .22, .46, .024)
			o.tour(M.noyer, Vector3(0, .46, 0), [[.24, 0], [.295, 0], [.30, .02], [.295, .035], [.262, .035], [.24, 0]], 44); var inc := Basis(Vector3.BACK, .41); var mer: Material = U.call(Color(.10, .24, .32), .35); var terre: Material = U.call(Color(.62, .50, .26), .5); var R := .235; var cg := Vector3(0, .66, 0)
			o.nappe(mer, func(u: float, v: float) -> Vector3: var la := (v - .5) * PI; return cg + inc * Vector3(cos(u * TAU) * cos(la), sin(la), sin(u * TAU) * cos(la)) * R, 40, 24)
			for q: Array in [[.2, .5, .42, .5], [.5, -.35, .26, .46], [1.7, .75, .75, .42], [2.3, .1, .3, .3], [3.1, -.45, .32, .22], [4.4, .7, .5, .45], [5., -.3, .26, .55], [5.6, 1.15, .4, .16]]: # continents de fantaisie, colles a la sphere
				o.nappe(terre, func(u: float, v: float) -> Vector3: var a := u * TAU; var k := v * (1. + .16 * sin(a * 3. + q[0]) + .1 * sin(a * 5.)); var la: float = q[1] + sin(a) * k * q[3]; var lo: float = q[0] + cos(a) * k * q[2] / maxf(.35, cos(q[1])); return cg + inc * Vector3(cos(lo) * cos(la), sin(la), sin(lo) * cos(la)) * (R + .0035), 30, 6)
			o.nappe(M.laiton, func(u: float, v: float) -> Vector3: var a := u * TAU; var w := v * TAU; return cg + Vector3(cos(a), sin(a), 0) * (R + .02 + cos(w) * .008) + Vector3(0, 0, sin(w) * .012), 48, 8); o.tour(M.laiton, cg + inc * Vector3(0, R, 0), [[.012, 0], [.012, .03], [0, .045]], 12, 1, inc)
		"juke": # arche lumineuse, tubes de couleur et disques
			o.pave(M.noyer, Vector3(0, .52, -.02), Vector3(.76, 1.04, .46), .03); o.tour(M.noyer, Vector3(0, 1.04, -.25), [[0, 0], [.38, 0], [.38, .46], [0, .46]], 44, 1, Basis(Vector3.RIGHT, PI / 2))
			for q: Array in [[.345, Color(1., .42, .08)], [.29, Color(.95, .10, .22)], [.24, Color(.15, .65, .95)]]:
				var lum: Material = s.maison.lueur(q[1], 1.5); o.nappe(lum, func(u: float, v: float) -> Vector3: var a := PI * u; var w := v * TAU; return Vector3(cos(a), sin(a), 0) * (q[0] + cos(w) * .02) + Vector3(0, 1.04, .222 + sin(w) * .02), 36, 8); for e: float in [-1., 1.]: o.tour(lum, Vector3(e * q[0], .30, .222), [[.02, 0], [.02, .74]], 12)
			o.pave(M.noir, Vector3(0, 1.0, .21), Vector3(.40, .30, .02), .01); for k in 7: o.tour(M.rouge if k % 2 else M.laiton, Vector3(-.15 + k * .05, 1.01, .225), [[0, 0], [.055, 0], [.055, .006], [0, .006]], 24, 1, Basis(Vector3.UP, 1.1) * Basis(Vector3.RIGHT, PI / 2))
			o.pave(M.inox, Vector3(0, .80, .245), Vector3(.42, .05, .09), .012); for k in 8: o.pave(M.faience if k % 3 else M.rouge, Vector3(-.17 + k * .049, .83, .25), Vector3(.034, .016, .05), .004)
			o.pave(M.laiton, Vector3(0, .50, .215), Vector3(.40, .42, .015), .02); for k in 6: o.pave(M.noyer, Vector3(-.15 + k * .06, .50, .225), Vector3(.018, .36, .012), .004); o.pave(M.noir, Vector3(0, .06, 0), Vector3(.80, .12, .50), .02)
		"fresnel": # une petite optique de phare montee en lampe
			o.tour(M.laiton, Vector3.ZERO, [[0, 0], [.24, 0], [.25, .02], [.20, .05], [.05, .08], [.035, .14], [.035, .72], [.10, .80], [.19, .82], [.20, .85], [0, .86]], 40); o.tour(s.maison.lueur(Color(1., .80, .45), 3.4), Vector3(0, .98, 0), [[0, 0], [.045, .02], [.06, .12], [.05, .26], [0, .32]], 24)
			var verre: Material = s.maison.eau(); for k in 11: var h := (k - 5) / 5.; var r := .17 * sqrt(1. - .55 * h * h); o.tour(verre, Vector3(0, 1.14 + h * .27, 0), [[r - .02, -.024], [r + .012, 0], [r - .02, .024]], 36)
			for k in 6: var a := k * TAU / 6; o.tour(M.laiton, Vector3(cos(a) * .19, .84, sin(a) * .19), [[.007, 0], [.007, .62]], 8)
			o.tour(M.laiton, Vector3(0, 1.44, 0), [[0, .10], [.03, .09], [.12, .05], [.205, .015], [.205, 0], [0, 0]], 40); o.tour(M.laiton, Vector3(0, 1.53, 0), [[.008, 0], [.02, .02], [0, .05]], 14)
		"planetaire": # soleil, sept planetes et leurs bras de laiton
			for k in 3: var a := k * TAU / 3; pied(o, M.noyer, cos(a) * .28, sin(a) * .28, .70, .03)
			o.tour(M.noyer, Vector3(0, .70, 0), [[0, 0], [.42, 0], [.45, .02], [.43, .05], [0, .05]], 48); o.tour(M.laiton, Vector3(0, .75, 0), [[.40, 0], [.40, .006], [.33, .008], [.33, 0]], 48); o.tour(M.laiton, Vector3(0, .75, 0), [[.05, 0], [.03, .04], [.014, .06], [.014, .36], [0, .37]], 20)
			var boule := func(m: Material, p: Vector3, r: float) -> void: o.nappe(m, func(u: float, v: float) -> Vector3: var la := (v - .5) * PI; return p + Vector3(cos(u * TAU) * cos(la), sin(la), sin(u * TAU) * cos(la)) * r, 24, 14)
			boule.call(s.maison.lueur(Color(1., .66, .16), 2.6), Vector3(0, 1.18, 0), .085); var pl := [[.14, .016, Color(.5, .45, .4)], [.19, .026, Color(.8, .62, .3)], [.24, .028, Color(.12, .32, .55)], [.29, .021, Color(.62, .2, .1)], [.355, .055, Color(.72, .52, .36)], [.43, .044, Color(.80, .68, .42)], [.485, .032, Color(.35, .62, .68)]]
			for k in pl.size():
				var a := k * 2.2 + .4; var r: float = pl[k][0]; var y := .86 + k * .028; var d := Vector3(cos(a), 0, sin(a)); o.tour(M.laiton, Vector3(0, y, 0), [[.005, 0], [.005, r]], 8, 1, Basis(Quaternion(Vector3.UP, d))); o.tour(M.laiton, Vector3(0, y, 0) + d * r, [[.004, 0], [.004, 1.18 - y]], 8); boule.call(U.call(pl[k][2], .3), Vector3(0, 1.18, 0) + d * r, pl[k][1])
				if k == 5: o.tour(M.laiton, Vector3(0, 1.18, 0) + d * r, [[.058, 0], [.078, .001], [.058, .002]], 32, 1, Basis(Vector3.BACK, .4))
		"bain": # cuve de bois cerclee, eau chaude et marchepied
			var bois: Material = s.pbr("noyer", Color(1.5, 1.25, 1.)); for k in 30: var a := k * TAU / 30; o.pave(bois, Vector3(cos(a) * .76, .42, sin(a) * .76), Vector3(.045, .84, .157), .008, 1, Basis(Vector3.UP, -a))
			for y: float in [.16, .66]: o.tour(M.laiton, Vector3(0, y, 0), [[.785, 0], [.80, .004], [.80, .036], [.785, .04]], 60)
			o.tour(bois, Vector3(0, .04, 0), [[.74, 0], [0, .001]], 40); o.tour(s.maison.eau(), Vector3(0, .70, 0), [[.735, 0], [0, .002]], 44); o.tour(U.call(Color(.05, .16, .18), .3), Vector3(0, .50, 0), [[.735, 0], [0, .002]], 44)
			o.nappe(bois, func(u: float, v: float) -> Vector3: var a := u * TAU; return Vector3(cos(a) * (.70 + v * .12), .855 + .012 * sin(v * PI), sin(a) * (.70 + v * .12)), 60, 4); o.pave(bois, Vector3(0, .16, .80), Vector3(.60, .04, .22), .01); for x: float in [-.25, .25]: o.pave(bois, Vector3(x, .07, .80), Vector3(.04, .14, .20), .008)
			o.tour(M.fonte, Vector3(-.62, .84, -.42), [[.05, 0], [.05, .62], [.075, .64], [0, .72]], 18)
		"confiturier": # etagere etroite, pots de toutes les prunes, couvre-pots de tissu
			for x: float in [-.43, .43]: o.pave(M.clair, Vector3(x, .62, 0), Vector3(.03, 1.24, .32), .008)
			o.pave(M.clair, Vector3(0, .62, -.15), Vector3(.86, 1.22, .014), .003); o.pave(M.clair, Vector3(0, 1.25, .01), Vector3(.94, .035, .36), .012)
			var gelees := [Color(.86, .50, .06), Color(.30, .06, .20), Color(.62, .10, .06)]
			for e in 4:
				var y := .09 + e * .29; o.pave(M.clair, Vector3(0, y, 0), Vector3(.86, .024, .31), .005)
				for k in 6: var x := -.35 + k * .14; var g: Color = gelees[(k + e) % 3]; o.tour(U.call(g, .12), Vector3(x, y + .012, .03), [[0, 0], [.045, 0], [.05, .012], [.05, .10], [.04, .118], [0, .118]], 20); o.tour([M.coussinB, M.coussinC, M.bleu][(k + e * 2) % 3], Vector3(x, y + .128, .03), [[.058, -.014], [.047, 0], [.045, .012], [0, .016]], 20); o.pave(M.page, Vector3(x, y + .065, .079), Vector3(.045, .032, .004), .002)
		"poisson": # un bar sur sa planche, l'air surpris
			o.pave(M.noyer, Vector3(0, 0, .012), Vector3(.66, .30, .024), .012); o.pave(M.laiton, Vector3(0, -.115, .026), Vector3(.17, .036, .004), .002)
			var dos: Material = U.call(Color(.20, .30, .34), .25); var ventre: Material = U.call(Color(.70, .72, .68), .25); var couche := Basis(Vector3.BACK, -PI / 2)
			o.tour(ventre, Vector3(-.23, .02, .05), [[0, 0], [.022, .02], [.048, .10], [.056, .19], [.042, .30], [.018, .39], [.014, .42], [0, .42]], 24, 1, couche); o.tour(dos, Vector3(-.225, .034, .05), [[0, 0], [.018, .02], [.042, .10], [.048, .19], [.036, .30], [.014, .39], [0, .41]], 24, 1, couche)
			for q: Array in [[Vector3(.205, .055, .05), .75], [Vector3(.205, -.015, .05), -.75]]: o.pave(dos, q[0], Vector3(.10, .03, .008), .004, 1, Basis(Vector3.BACK, q[1]))
			for q: Array in [[Vector3(-.03, .083, .05), .12, -.10], [Vector3(-.02, -.045, .05), .06, .35]]: o.pave(dos, q[0], Vector3(q[1], .035, .006), .003, 1, Basis(Vector3.BACK, q[2]))
			o.tour(M.page, Vector3(-.185, .035, .078), [[0, 0], [.014, 0], [.011, .008], [0, .010]], 16, 1, Basis(Vector3.RIGHT, PI / 2)); o.tour(M.noir, Vector3(-.185, .035, .086), [[0, 0], [.006, 0], [0, .005]], 12, 1, Basis(Vector3.RIGHT, PI / 2))
		"lampions": # trois lanternes de papier, a des hauteurs differentes
			for q: Array in [[Vector3(-.09, 0, .04), Color(1., .52, .14), .11], [Vector3(.10, .06, .05), Color(.95, .22, .20), .09], [Vector3(.01, -.10, -.09), Color(1., .80, .36), .10]]:
				var p: Vector3 = q[0]; var r: float = q[2]; o.tour(M.noir, p, [[.003, r], [.003, .35 - p.y]], 6)
				o.nappe(s.maison.lueur(q[1], 1.1), func(u: float, v: float) -> Vector3: var la := (v - .5) * PI * .86; var k := r * (1. + .035 * cos(v * PI * 14.)); return p + Vector3(cos(u * TAU) * cos(la) * k, sin(la) * r * .92, sin(u * TAU) * cos(la) * k), 28, 42)
				for e: float in [-1., 1.]: o.tour(M.noyer, p + Vector3(0, e * r * .90 - .008, 0), [[0, 0], [r * .30, 0], [r * .30, .016], [0, .016]], 18)
		"gramophone": # gueridon, caisse, disque et grand pavillon de laiton
			o.tour(M.noyer, Vector3.ZERO, [[0, 0], [.17, 0], [.18, .02], [.04, .05], [.03, .32], [.05, .58], [.22, .62], [.235, .625], [.235, .645], [0, .65]], 36); o.pave(M.noyer, Vector3(0, .72, .02), Vector3(.34, .14, .34), .014); o.pave(M.laiton, Vector3(0, .665, .02), Vector3(.355, .014, .355), .004)
			o.tour(M.noir, Vector3(0, .792, .04), [[0, 0], [.135, 0], [.135, .008], [.045, .009], [0, .009]], 40); o.tour(M.rouge, Vector3(0, .801, .04), [[.042, 0], [0, .001]], 24); o.tour(M.laiton, Vector3(.17, .72, .04), [[.007, 0], [.007, .07], [0, .07]], 10, 1, Basis(Vector3.BACK, -PI / 2)); o.pave(M.noyer, Vector3(.24, .695, .04), Vector3(.018, .06, .018), .006)
			o.tour(M.laiton, Vector3(0, .79, -.13), [[.02, 0], [.014, .02], [.014, .26], [0, .27]], 16); var ax := Basis(Vector3.RIGHT, .95); o.pave(M.laiton, Vector3(.0, .85, -.03), Vector3(.012, .012, .20), .004, 1, Basis(Vector3.RIGHT, .35))
			o.nappe(M.laiton, func(u: float, v: float) -> Vector3: var a := u * TAU; var r := .018 + .23 * pow(v, 2.3) * (1. + .05 * cos(a * 8.) * v); return Vector3(0, 1.03, -.14) + ax * Vector3(cos(a) * r, v * .42, sin(a) * r), 64, 24); o.nappe(M.laiton, func(u: float, v: float) -> Vector3: var a := -u * TAU; var r := .014 + .23 * pow(v, 2.3) * (1. + .05 * cos(a * 8.) * v); return Vector3(0, 1.03, -.14) + ax * Vector3(cos(a) * r, v * .42, sin(a) * r), 64, 24)
		"emetteur": # deux bras de metal, cadrans, lampes, manipulateur et antenne
			o.pave(M.noyer, Vector3(0, .735, 0), Vector3(1.04, .035, .56), .010); for x: float in [-.46, .46]: for z: float in [-.22, .22]: pied(o, M.noyer, x, z, .72, .026)
			o.pave(U.call(Color(.22, .29, .27), .45), Vector3(-.08, .955, -.10), Vector3(.76, .40, .30), .018); o.pave(M.gris, Vector3(-.08, .955, .053), Vector3(.70, .34, .010), .004); var av := Basis(Vector3.RIGHT, PI / 2)
			for q: Array in [[-.33, 1.04, .062], [-.15, 1.04, .062]]: o.tour(M.laiton, Vector3(q[0], q[1], .056), [[q[2] + .010, 0], [q[2] + .008, .010], [q[2], .010]], 32, 1, av); o.tour(s.maison.lueur(Color(1., .80, .48), .9), Vector3(q[0], q[1], .058), [[q[2], 0], [0, .001]], 32, 1, av); o.pave(M.noir, Vector3(q[0] + .012, q[1] + .015, .064), Vector3(.004, .055, .002), .001, 1, Basis(Vector3.BACK, -.6))
			for k in 5: o.tour(M.noir, Vector3(-.35 + k * .085, .87, .056), [[.024, 0], [.021, .022], [0, .024]], 20, 1, av); o.pave(M.page, Vector3(-.35 + k * .085, .888, .080), Vector3(.003, .012, .002), .0005)
			for k in 3: o.tour(s.maison.lueur([Color(1., .30, .10), Color(1., .66, .16), Color(.30, .85, .40)][k], 2.2), Vector3(.02 + k * .05, 1.08, .056), [[0, .012], [.009, .008], [.011, 0]], 14, 1, av)
			for k in 8: o.pave(M.noir, Vector3(.11 + k * .018, .94, .060), Vector3(.007, .14, .004), .002)
			for k in 3: o.tour(M.verre, Vector3(-.30 + k * .10, 1.155, -.12), [[.024, 0], [.028, .03], [.026, .07], [.010, .095], [0, .10]], 18); o.tour(s.maison.lueur(Color(1., .45, .12), 2.6), Vector3(-.30 + k * .10, 1.16, -.12), [[0, 0], [.008, .01], [.008, .05], [0, .055]], 10)
			o.pave(M.noir, Vector3(.40, .762, .12), Vector3(.13, .018, .20), .006); o.pave(M.laiton, Vector3(.40, .792, .10), Vector3(.016, .010, .16), .003, 1, Basis(Vector3.RIGHT, .06)); o.tour(M.noir, Vector3(.40, .794, .175), [[0, 0], [.022, .002], [.024, .012], [0, .016]], 18)
			o.tour(M.inox, Vector3(.24, 1.15, -.18), [[.010, 0], [.008, .04], [.003, .06], [.002, .78], [.007, .785], [0, .80]], 10, 1, Basis(Vector3.BACK, -.12))
		"piste": # parquet demontable a damier, bord de laiton
			for x in 6: for z in 6: o.pave(M.clair if (x + z) % 2 else M.noyer, Vector3(-1. + x * .4 - .0, .006, -1. + z * .4), Vector3(.396, .012, .396), .002, 1, Basis(Vector3.UP, PI / 2 * ((x + z) % 2)))
			for e: float in [-1., 1.]: o.pave(M.laiton, Vector3(e * 1.205, .006, 0), Vector3(.016, .014, 2.42), .003); o.pave(M.laiton, Vector3(0, .006, e * 1.205), Vector3(2.42, .014, .016), .003)
		"phares": # les deux lumieres face a face, au-dessus d'une mer de verre
			o.pave(M.noyer, Vector3(0, .36, 0), Vector3(.94, .72, .42), .014); for x: float in [-.235, .235]: o.pave(M.noyer, Vector3(x, .36, .213), Vector3(.43, .60, .014), .006); bouton(o, Vector3(x * .15, .40, .222))
			o.pave(U.call(Color(.04, .17, .22), .08), Vector3(0, .735, 0), Vector3(.92, .03, .40), .008); for k in 9: o.nappe(M.verre, func(u: float, v: float) -> Vector3: return Vector3((u - .5) * .86, .752 + .006 * sin(u * 34. + k) + .004 * sin(v * PI), -.17 + k * .042 + (v - .5) * .03), 40, 3)
			for e: float in [-1., 1.]:
				var x := e * .33; o.tour(M.pierre, Vector3(x, .748, 0), [[.115, 0], [.10, .03], [.06, .05], [0, .05]], 14); for k in 5: var a := .052 - k * .006; o.tour((M.rouge if e < 0. else M.bleu) if k % 2 else M.blanc, Vector3(x, .79 + k * .066, 0), [[a, 0], [a - .006, .066]], 28)
				o.tour(M.noir, Vector3(x, 1.12, 0), [[0, 0], [.038, 0], [.038, .008], [0, .008]], 22); o.tour(s.maison.lueur(Color(1., .82, .45), 2.6), Vector3(x, 1.128, 0), [[0, 0], [.020, 0], [.020, .042], [0, .042]], 18); o.tour(M.rouge if e < 0. else M.bleu, Vector3(x, 1.17, 0), [[.030, 0], [.019, .018], [0, .036]], 22)
			o.pave(M.noyer, Vector3(.02, .770, .03), Vector3(.075, .016, .026), .006); o.pave(M.noyer, Vector3(.02, .80, .03), Vector3(.004, .055, .004), .001); o.pave(M.drap, Vector3(.034, .805, .03), Vector3(.026, .036, .002), .001) # le bateau, entre les deux
		"maquette":
			o.pave(M.noyer, Vector3(0, .30, 0), Vector3(.32, .60, .32), .012); o.tour(M.pierre, Vector3(0, .60, 0), [[.14, 0], [.12, .03], [.07, .05], [0, .05]], 14); for k in 5: var a := .062 - k * .007; o.tour(M.rouge if k % 2 else M.blanc, Vector3(0, .645 + k * .062, 0), [[a, 0], [a - .007, .062]], 26)
			o.tour(M.noir, Vector3(0, .955, 0), [[0, 0], [.042, 0], [.042, .008], [0, .008]], 22); o.tour(s.maison.lueur(Color(1., .82, .45), 2.2), Vector3(0, .963, 0), [[0, 0], [.021, 0], [.021, .04], [0, .04]], 18); o.tour(M.rouge, Vector3(0, 1.003, 0), [[.032, 0], [.02, .018], [0, .035]], 22)
		"babyfoot": # caisse, terrain, huit barres et leurs joueurs
			for x: float in [-.56, .56]: for z: float in [-.28, .28]: o.pave(M.noyer, Vector3(x, .34, z), Vector3(.09, .68, .09), .01)
			o.pave(M.noyer, Vector3(0, .74, 0), Vector3(1.32, .16, .72), .012); o.pave(U.call(Color(.12, .34, .17), .8), Vector3(0, .825, 0), Vector3(1.22, .012, .62), .002)
			for z: float in [-.345, .345]: o.pave(M.noyer, Vector3(0, .90, z), Vector3(1.36, .18, .035), .01)
			for x: float in [-.66, .66]: o.pave(M.noyer, Vector3(x, .90, 0), Vector3(.035, .18, .72), .01); o.pave(M.noir, Vector3(x * .972, .875, 0), Vector3(.012, .09, .20), .002)
			o.pave(M.page, Vector3(0, .8325, 0), Vector3(.008, .002, .62), .0005); o.tour(M.page, Vector3(0, .832, 0), [[.09, 0], [.09, .002], [.084, .002]], 32); o.tour(M.faience, Vector3(.07, .832, .09), [[0, 0], [.014, .006], [.017, .017], [.014, .028], [0, .034]], 14)
			var nb := [1, 2, 3, 5, 5, 3, 2, 1]; for k in 8:
				var x := -.525 + k * .15; var eq: int = [0, 0, 1, 0, 1, 0, 1, 1][k]; var cote := 1. if eq == 0 else -1.; o.tour(M.inox, Vector3(x, .945, -.47), [[.007, 0], [.007, .94]], 10, 1, Basis(Vector3.RIGHT, PI / 2)); o.tour(M.noir, Vector3(x, .945, cote * .40), [[0, 0], [.016, 0], [.019, .05], [.016, .10], [0, .10]], 14, 1, Basis(Vector3.RIGHT, cote * PI / 2))
				for j: int in nb[k]: var z: float = (j - (nb[k] - 1) / 2.) * .56 / maxf(nb[k], 2.); var mj: Material = M.rouge if eq == 0 else M.bleu; o.pave(mj, Vector3(x, .925, z), Vector3(.022, .10, .04), .006); o.tour(M.clair, Vector3(x, .975, z), [[0, 0], [.014, .008], [.014, .022], [0, .03]], 10); o.pave(M.noir, Vector3(x, .862, z), Vector3(.035, .025, .036), .005)
		"echecs": # gueridon marquete, deux tabourets, une partie en cours
			o.tour(M.noyer, Vector3.ZERO, [[0, 0], [.20, 0], [.205, .025], [.06, .06], [.035, .14], [.045, .36], [.03, .56], [.10, .68], [0, .68]], 32); o.pave(M.noyer, Vector3(0, .70, 0), Vector3(.60, .04, .60), .012)
			for a in 8: for b in 8: o.pave(M.page if (a + b) % 2 else M.noir, Vector3((a - 3.5) * .06, .7215, (b - 3.5) * .06), Vector3(.0595, .003, .0595), .0005, 1, Basis(), 0, true)
			var pions := [[0, 0, .075], [0, 2, .07], [0, 3, .09], [0, 4, .10], [1, 1, .05], [2, 2, .05], [1, 5, .05], [3, 3, .05], [1, 6, .05], [2, 5, .07], [0, 7, .075]]; for e in 2: for q: Array in pions:
				var h: float = q[2]; var p := Vector3((q[0] - 3.5) * .06, .723, (q[1] - 3.5) * .06) * (Vector3(1, 1, 1) if e == 0 else Vector3(-1, 1, 1)); o.tour(M.faience if e == 0 else M.fonte, p, [[0, 0], [.019, 0], [.019, .008], [.009, .018], [.007, h * .6], [.013, h * .68], [.008, h * .74], [.012, h * .88], [0, h]], 12)
			for x: float in [-.62, .62]: o.tour(M.noyer, Vector3(x, 0, 0), [[0, 0], [.15, 0], [.155, .02], [.04, .05], [.03, .38], [.16, .42], [.165, .435], [0, .435]], 28); o.tour(M.coussinC, Vector3(x, .435, 0), [[.155, 0], [.165, .015], [.15, .035], [0, .042]], 28)
		"bar": # comptoir, barre de laiton, bouteilles et verres
			o.pave(M.noyer, Vector3(0, .51, 0), Vector3(1.40, 1.02, .38), .012); o.pave(M.noyer, Vector3(0, 1.045, 0), Vector3(1.5, .05, .50), .018); o.pave(M.fonte, Vector3(0, .04, 0), Vector3(1.42, .08, .40), .006)
			for e: float in [-1., 1.]:
				for k in 4: o.pave(M.noyer, Vector3(-.51 + k * .34, .54, e * .192), Vector3(.28, .72, .014), .012); o.pave(M.laiton, Vector3(-.51 + k * .34, .54, e * .1985), Vector3(.16, .012, .006), .002)
				o.tour(M.laiton, Vector3(-.68, .20, e * .245), [[0, 0], [.013, 0], [.013, 1.36], [0, 1.36]], 14, 1, Basis(Vector3.BACK, -PI / 2)); for x: float in [-.55, 0., .55]: o.pave(M.laiton, Vector3(x, .20, e * .215), Vector3(.02, .02, .06), .004)
			var vins := [Color(.10, .28, .12), Color(.42, .16, .04), Color(.55, .06, .08), Color(.70, .50, .14), Color(.12, .22, .40)]; for k in 5: var p := Vector3(-.62 + k * .095, 1.07, -.10 + .05 * (k % 2)); o.tour(U.call(vins[k], .12), p, [[0, 0], [.034, 0], [.036, .02], [.036, .16], [.013, .21], [.013, .26], [0, .26]], 20); o.pave(M.page, p + Vector3(0, .09, .0345), Vector3(.04, .06, .004), .001); o.tour(M.laiton, p + Vector3(0, .26, 0), [[.015, 0], [.015, .02], [0, .022]], 12)
			for k in 4: o.tour(M.verre, Vector3(.10 + k * .095, 1.07, .04 * (k % 2)), [[.028, 0], [.028, .004], [.005, .008], [.005, .06], [.03, .09], [.034, .13]], 18)
			o.tour(M.inox, Vector3(.60, 1.07, 0), [[0, 0], [.075, 0], [.095, .15], [.10, .155], [.09, .15], [.07, .02]], 28); for k in 5: o.pave(M.verre, Vector3(.57 + .03 * (k % 3), 1.20, -.03 + .03 * (k % 2)), Vector3(.035, .035, .035), .004, 1, Basis(Vector3(1, 1, 0).normalized(), k))
		"cheminee": # manteau, atre de brique, buches et flammes
			var brique: Material = U.call(Color(.36, .15, .09), .9); for e: float in [-1., 1.]: o.pave(M.blanc, Vector3(e * .54, .50, .02), Vector3(.24, 1.0, .36), .012); o.pave(M.blanc, Vector3(e * .54, .06, .03), Vector3(.28, .12, .40), .01); o.pave(M.blanc, Vector3(e * .54, .52, .205), Vector3(.14, .66, .016), .008)
			o.pave(M.blanc, Vector3(0, .93, .02), Vector3(1.32, .24, .36), .012); o.pave(M.blanc, Vector3(0, .93, .205), Vector3(.62, .12, .016), .008); o.pave(M.blanc, Vector3(0, 1.075, .0), Vector3(1.40, .06, .44), .016); o.pave(brique, Vector3(0, .42, -.17), Vector3(.88, .84, .06), .004); o.pave(M.pierre, Vector3(0, .02, .02), Vector3(1.36, .04, .42), .008)
			for e: float in [-1., 1.]: for k in 7: o.pave(brique, Vector3(e * .425, .10 + k * .105, .01), Vector3(.03, .095, .32), .006)
			for x: float in [-.24, .24]: o.pave(M.fonte, Vector3(x, .09, .02), Vector3(.02, .10, .28), .004); o.tour(M.laiton, Vector3(x, .04, .16), [[.012, 0], [.012, .16], [.022, .18], [0, .21]], 12)
			for q: Array in [[0., .16, .07, .05], [.02, .16, -.05, -.06], [-.02, .25, .01, .18]]: o.tour(M.ecorce, Vector3(-.30, q[1], q[2]), [[0, 0], [.05, 0], [.052, .30], [.047, .60], [0, .60]], 14, 1, Basis(Vector3.UP, q[3]) * Basis(Vector3.BACK, -PI / 2))
			o.pave(s.maison.lueur(Color(1., .20, .02), 1.3), Vector3(0, .075, .02), Vector3(.50, .05, .22), .02); for k in 7: var h: float = [.20, .30, .38, .44, .34, .28, .18][k]; o.tour(s.maison.lueur([Color(1., .22, .02), Color(1., .42, .05)][k % 2], 1.3), Vector3(-.21 + k * .07, .22, .03 * (k % 3) - .03), [[0, 0], [.036, .04], [.03, h * .45], [.012, h * .8], [0, h]], 12, 1, Basis(Vector3.BACK, .12 * sin(k * 2.)))
			o.tour(M.bleu, Vector3(-.52, 1.105, 0), [[0, 0], [.045, 0], [.06, .06], [.03, .14], [.04, .17], [.03, .16]], 24); o.tour(M.laiton, Vector3(.50, 1.105, 0), [[0, 0], [.05, 0], [.05, .01], [.012, .03], [.012, .14], [.025, .15], [0, .15]], 20); o.tour(M.page, Vector3(.50, 1.255, 0), [[.011, 0], [.011, .10], [0, .10]], 12); o.pave(M.noyer, Vector3(0, 1.19, 0), Vector3(.20, .17, .09), .02); o.tour(M.faience, Vector3(0, 1.195, .044), [[.06, 0], [0, .004]], 28, 1, Basis(Vector3.RIGHT, PI / 2))
		"potager":
			for z: float in [-.37, .37]: for k in 2: o.pave(M.clair, Vector3(0, .07 + k * .14, z), Vector3(1.66, .13, .04), .006)
			for x: float in [-.82, .82]: for k in 2: o.pave(M.clair, Vector3(x, .07 + k * .14, 0), Vector3(.04, .13, .74), .006)
			for x: float in [-.82, .82]: for z: float in [-.37, .37]: o.pave(M.clair, Vector3(x, .17, z), Vector3(.06, .34, .06), .008)
			var tr: Material = U.call(Color(.17, .095, .05), 1.); o.pave(tr, Vector3(0, .12, 0), Vector3(1.60, .20, .70), .01); for z: float in [-.22, 0., .22]: o.pave(tr, Vector3(0, .225, z), Vector3(1.54, .07, .15), .034)
		"potager/1", "potager/2", "potager/3": # jeunes pousses, feuillage, puis tomates, choux et carottes
			var n := int(id.right(1)); var al := RandomNumberGenerator.new(); al.seed = 31
			for r in 3: for k in 7:
				var p := Vector3(-.66 + k * .22 + al.randf_range(-.015, .015), .25, (r - 1) * .22)
				if n == 1: for e: float in [-1., 1.]: s.feuille(o, M.feuille, p, Vector3(e, 1.2, .2), .07, .025, .3)
				elif r == 0: # tomates tuteurees, au fond
					var h := .34 if n == 2 else .58; o.tour(M.ecorce, p, [[.006, 0], [.005, h + .06]], 6); for j in 5 + n * 2: var a := j * 2.4; s.feuille(o, M.feuille, p + Vector3(0, h * (j + 1) / (6. + n * 2.), 0), Vector3(cos(a), .5, sin(a)), .13, .045, .3)
					if n == 3: for j in 3: var a := j * 2.1 + k; o.tour(M.rouge, p + Vector3(cos(a) * .05, .16 + j * .13, sin(a) * .05 + .02), [[0, 0], [.024, .008], [.032, .026], [.022, .046], [0, .05]], 14)
				elif r == 1: # choux
					for j in 8 if n == 3 else 5: var a := j * TAU / (8. if n == 3 else 5.); s.feuille(o, M.feuille, p, Vector3(cos(a), .7, sin(a)), .14 if n == 3 else .09, .07, .5)
					if n == 3: o.tour(U.call(Color(.46, .60, .30), .7), p, [[0, 0], [.045, .015], [.06, .05], [.045, .09], [0, .105]], 18)
				else: # carottes
					for j in 5: var a := j * 1.3; s.feuille(o, M.feuille, p, Vector3(cos(a) * .35, 1, sin(a) * .35), .10 + n * .035, .018, .2)
					if n == 3: o.tour(U.call(Color(.86, .32, .06), .6), p + Vector3(0, -.02, 0), [[.022, 0], [.024, .03], [.012, .042], [0, .044]], 12)
		"etabli": # plateau epais, etau, panneau d'outils
			o.pave(M.clair, Vector3(0, .87, .02), Vector3(1.40, .07, .56), .008); for x: float in [-.60, .60]: for z: float in [-.20, .24]: o.pave(M.clair, Vector3(x, .42, z), Vector3(.08, .84, .08), .008)
			o.pave(M.clair, Vector3(0, .22, .02), Vector3(1.24, .03, .46), .006); o.pave(M.clair, Vector3(-.30, .75, .24), Vector3(.46, .14, .04), .008); o.pave(M.fonte, Vector3(-.30, .75, .265), Vector3(.10, .02, .02), .005); o.pave(M.clair, Vector3(0, 1.24, -.28), Vector3(1.36, .66, .03), .006)
			o.pave(M.fonte, Vector3(.52, .95, .22), Vector3(.12, .10, .08), .012); o.pave(M.fonte, Vector3(.52, .96, .33), Vector3(.13, .10, .035), .008); o.tour(M.inox, Vector3(.52, .93, .24), [[.012, 0], [.012, .16], [0, .16]], 12, 1, Basis(Vector3.RIGHT, PI / 2)); o.tour(M.inox, Vector3(.45, .93, .40), [[.006, 0], [.006, .14]], 8, 1, Basis(Vector3.BACK, -PI / 2))
			o.pave(M.rouge, Vector3(-.52, 1.26, -.252), Vector3(.035, .26, .025), .008); o.pave(M.inox, Vector3(-.52, 1.41, -.25), Vector3(.13, .045, .04), .006) # marteau
			o.pave(M.inox, Vector3(-.18, 1.30, -.258), Vector3(.34, .10, .004), .001, 1, Basis(Vector3.BACK, .12)); o.pave(M.noyer, Vector3(-.38, 1.28, -.25), Vector3(.10, .13, .022), .02, 1, Basis(Vector3.BACK, .12)) # scie
			for k in 4: o.pave([M.rouge, M.bleu, M.laiton, M.noir][k], Vector3(.16 + k * .08, 1.40, -.25), Vector3(.026, .09, .026), .01); o.pave(M.inox, Vector3(.16 + k * .08, 1.29 - k * .01, -.25), Vector3(.009, .13 + k * .02, .009), .002)
			o.pave(M.inox, Vector3(.56, 1.33, -.25), Vector3(.03, .26, .012), .005); o.tour(M.inox, Vector3(.56, 1.46, -.256), [[.03, 0], [.038, 0], [.038, .012], [.03, .012]], 18, 1, Basis(Vector3.RIGHT, PI / 2)); o.pave(M.rouge, Vector3(.24, .30, .04), Vector3(.40, .14, .24), .015); o.pave(M.noir, Vector3(.24, .39, .04), Vector3(.16, .025, .03), .008)
			o.pave(M.clair, Vector3(-.05, .945, .05), Vector3(.20, .08, .14), .004); o.pave(M.clair, Vector3(-.05, 1.0, .05), Vector3(.24, .02, .11), .004, 1, Basis(Vector3.RIGHT, .5)); for k in 6: o.pave(M.ecorce, Vector3(-.28 + k * .05, .91, .10 + .04 * (k % 3)), Vector3(.03, .006, .02), .002, 1, Basis(Vector3.UP, k))
		"banc":
			for z in 4: o.pave(M.clair, Vector3(0, .43, -.12 + z * .10), Vector3(1.28, .025, .085), .008)
			for y in 3: o.pave(M.clair, Vector3(0, .57 + y * .12, -.215 - y * .02), Vector3(1.28, .085, .022), .008, 1, Basis(Vector3.RIGHT, -.16))
			for x: float in [-.52, .52]: o.pave(M.fonte, Vector3(x, .21, .17), Vector3(.045, .42, .045), .01); o.pave(M.fonte, Vector3(x, .42, -.21), Vector3(.045, .84, .045), .01, 1, Basis(Vector3.RIGHT, -.10)); o.pave(M.fonte, Vector3(x, .395, -.02), Vector3(.04, .03, .42), .008); o.pave(M.fonte, Vector3(x, .62, .0), Vector3(.05, .03, .42), .01)
		"chevalet":
			for x: float in [-.20, .20]: o.pave(M.clair, Vector3(x * .7, .80, .02), Vector3(.028, 1.62, .022), .005, 1, Basis(Vector3.BACK, x * .35) * Basis(Vector3.RIGHT, -.10))
			o.pave(M.clair, Vector3(0, .76, -.18), Vector3(.026, 1.55, .02), .005, 1, Basis(Vector3.RIGHT, .16)); o.pave(M.clair, Vector3(0, .80, .07), Vector3(.52, .03, .06), .006); o.pave(M.blanc, Vector3(0, 1.12, .035), Vector3(.52, .62, .022), .004, 1, Basis(Vector3.RIGHT, -.10))
			for k in 4: var h := .11; o.pave(U.call([Color(.45, .62, .78), Color(.72, .78, .80), Color(.12, .33, .42), Color(.40, .48, .22)][k], .7), Vector3(0, 1.32 - k * .13, .049 + (1.32 - k * .13 - 1.12) * -.10), Vector3(.47, .125, .004), .001, 1, Basis(Vector3.RIGHT, -.10))
			o.pave(M.rouge, Vector3(.12, 1.16, .056), Vector3(.03, .20, .004), .001, 1, Basis(Vector3.RIGHT, -.10))
		"fauteuil":
			var cu: Material = ton(c, U.call(Color(.26, .115, .055), .42)); o.pave(cu, Vector3(0, .24, .0), Vector3(.60, .26, .74), .05); o.pave(cu, Vector3(0, .40, .06), Vector3(.52, .13, .58), .05, 1, Basis(), .03); o.pave(cu, Vector3(0, .60, -.30), Vector3(.64, .62, .19), .08, 1, Basis(Vector3.RIGHT, -.14), .02)
			for x: float in [-.35, .35]: o.pave(cu, Vector3(x, .36, .02), Vector3(.17, .46, .76), .075); for z: float in [-.28, .30]: o.tour(M.noyer, Vector3(x * .85, 0, z), [[.018, 0], [.027, .12]], 14)
		"barbecue":
			o.tour(M.fonte, Vector3(0, .62, 0), [[0, 0], [.12, .02], [.22, .10], [.25, .19], [.255, .20], [.24, .20], [.21, .11], [0, .05]], 36); for a in 3: var d := Vector3(cos(a * TAU / 3 + .5), 0, sin(a * TAU / 3 + .5)); o.tour(M.inox, d * .22, [[.011, 0], [.011, .68]], 10, 1, Basis(Quaternion(Vector3.UP, (Vector3.UP * .66 - d * .10).normalized())))
			for k in 11: o.pave(M.inox, Vector3(-.2 + k * .04, .805, 0), Vector3(.007, .007, 2. * sqrt(maxf(.0, .0575 - pow(-.2 + k * .04, 2)))), .002)
			for k in 4: o.pave(U.call(Color(.42, .15, .08), .5), Vector3(-.10 + k * .065, .825, .02 * (k % 2)), Vector3(.032, .032, .15), .015)
		"aquarium":
			o.pave(M.noyer, Vector3(0, .32, 0), Vector3(.84, .62, .38), .012); for x: float in [-.2, .2]: o.pave(M.noyer, Vector3(x, .32, .19), Vector3(.37, .52, .012), .006); o.tour(M.laiton, Vector3(x * .15, .34, .195), [[.01, 0], [.01, .018], [0, .02]], 12, 1, Basis(Vector3.RIGHT, PI / 2))
			o.pave(U.call(Color(.55, .46, .32), .9), Vector3(0, .66, 0), Vector3(.76, .05, .32), .01); o.pave(s.maison.eau(), Vector3(0, .84, 0), Vector3(.775, .33, .335), .003); o.pave(M.noir, Vector3(0, 1.055, 0), Vector3(.80, .035, .36), .008); o.pave(M.noir, Vector3(0, .64, 0), Vector3(.80, .02, .36), .005); var al := RandomNumberGenerator.new(); al.seed = 3
			for k in 7: var fl: Material = U.call([Color(.95, .42, .08), Color(.92, .75, .15), Color(.2, .45, .85)][k % 3], .3); var q := Vector3(al.randf_range(-.30, .30), al.randf_range(.76, .96), al.randf_range(-.09, .10)); o.tour(fl, q, [[0, -.032], [.013, -.012], [.012, .008], [.002, .024], [.014, .040]], 12, 1, Basis(Vector3.BACK, PI / 2 * (1 if k % 2 else -1)))
			for k in 9: s.feuille(o, M.feuille, Vector3(al.randf_range(-.34, .34), .68, al.randf_range(-.12, .02)), Vector3(al.randfn() * .1, 1, 0), al.randf_range(.12, .24), .025, .1)
		"tele_b":
			o.pave(M.noyer, Vector3(0, .24, 0), Vector3(1.28, .30, .40), .012); for x: float in [-.56, .56]: for z: float in [-.14, .14]: o.tour(M.laiton, Vector3(x, 0, z), [[.010, 0], [.016, .10]], 12)
			o.pave(M.noir, Vector3(0, .41, 0), Vector3(.40, .03, .24), .01); o.pave(M.noir, Vector3(0, .46, -.02), Vector3(.10, .10, .05), .01); o.pave(M.noir, Vector3(0, .84, 0), Vector3(1.18, .70, .06), .015); o.pave(s.maison.ecran(), Vector3(0, .84, .032), Vector3(1.12, .64, .006), .003)
		"tele":
			o.pave(M.noyer, Vector3(0, .26, 0), Vector3(.98, .34, .40), .012); for x: float in [-.42, .42]: for z: float in [-.14, .14]: o.tour(M.noyer, Vector3(x, 0, z), [[.012, 0], [.02, .10]], 12)
			o.pave(M.noir, Vector3(-.0, .70, -.02), Vector3(.72, .52, .34), .035); o.pave(M.noyer, Vector3(0, .70, .145), Vector3(.76, .55, .03), .012); o.pave(s.maison.ecran(), Vector3(-.07, .71, .163), Vector3(.52, .42, .012), .03); for k in 3: o.tour(M.laiton, Vector3(.29, .84 - k * .09, .16), [[.026, 0], [.024, .018], [0, .02]], 18, 1, Basis(Vector3.RIGHT, PI / 2))
			for x: float in [-.35, .35]: o.tour(M.inox, Vector3(0, .96, -.05), [[.004, 0], [.003, .42]], 8, 1, Basis(Vector3.BACK, -x * 1.6))
		"piano":
			o.pave(M.noyer, Vector3(0, .60, -.40), Vector3(1.42, 1.16, .32), .015); o.pave(M.noyer, Vector3(0, 1.19, -.39), Vector3(1.46, .03, .36), .01); o.pave(M.noyer, Vector3(0, .66, -.15), Vector3(1.42, .10, .26), .012); o.pave(M.email, Vector3(0, .722, -.10), Vector3(1.24, .018, .14), .003); for x: float in [-.67, .67]: o.pave(M.noyer, Vector3(x, .33, -.08), Vector3(.07, .62, .07), .012); o.pave(M.noyer, Vector3(x, .74, -.14), Vector3(.08, .08, .26), .012)
			for k in 35: if k % 7 not in [2, 6]: o.pave(M.noir, Vector3(-.60 + k * .0354, .738, -.125), Vector3(.015, .018, .09), .002)
			for k in 34: o.pave(M.gris, Vector3(-.602 + k * .0354, .7315, -.10), Vector3(.0016, .0015, .14), .0004)
			o.pave(M.page, Vector3(0, .92, -.225), Vector3(.34, .24, .004), .001, 1, Basis(Vector3.RIGHT, -.18)); for x: float in [-.05, .05]: o.pave(M.laiton, Vector3(x, .05, -.20), Vector3(.05, .012, .10), .005)
			o.pave(M.coussinB, Vector3(0, .46, .36), Vector3(.54, .06, .32), .025); for x: float in [-.22, .22]: for z: float in [.24, .48]: o.tour(M.noyer, Vector3(x, 0, z), [[.013, 0], [.02, .43]], 12)
