class_name Ville extends CanvasLayer
# Se deplacer dans Port-Mirabelle : la carte, les lieux ou l'on entre a pied, et ceux qu'on y croise
# Un lieu est rebati comme une maison (memes murs, memes meubles) ; la vraie maison attend dans P.sortie.chez
# P.sortie = {} chez soi, sinon {ou: lieu, chez: la maison telle qu'on l'a laissee, station: sa radio, suit: voisin invite a la maison}
const BISTROT := [11., 23.]; const VISITES := [8., 22.]; const MARCHE := [8., 19.]
const LIEUX := { # pin : place sur la carte ; trajet en minutes ; hote : celui qui habite la ; station : la radio qu'on y entend
	place = {nom = "Place des Mirabelles", icone = "arbre", pin = Vector2(.40, .52), trajet = 4, hote = "", station = 0, rue = "Vers la rue du Port", mot = "La fontaine coule, le marché discute, et quelqu’un mesure une boule de pétanque au centimètre."},
	bistrot = {nom = "Bistrot Le Noyau", icone = "faim", pin = Vector2(.57, .74), trajet = 5, hote = "", station = 1, rue = "Vers le quai", mot = "Ça sent le café, le cidre et le bois ciré. Une chaise t’attend."},
	gus = {nom = "Chez Gus", icone = "cle", pin = Vector2(.17, .60), trajet = 3, hote = "gus", station = 0, rue = "Vers la ruelle", mot = "L’atelier sent la sciure. Il y a une barque au milieu, comme dans tous les salons de Gus."},
	lila = {nom = "Chez Lila", icone = "fun", pin = Vector2(.62, .15), trajet = 7, hote = "lila", station = 1, rue = "Vers la côte aux Ondes", mot = "Une antenne sur le toit, des disques jusqu’au plafond, et un voyant rouge qu’il ne faut pas toucher."},
	regis = {nom = "Groupe Vautour", icone = "travail", pin = Vector2(.86, .52), trajet = 6, hote = "regis", station = 0, rue = "Vers la digue", mot = "Tout est gris, propre, et légèrement penché vers la mer."}}
const JOURNEES := { # [de, a, ou] : en semaine, puis le week-end
	gus = [[[8., 12., "gus"], [12., 14., "bistrot"], [14., 18., "gus"], [18., 21., "place"]], [[9., 12., "place"], [12., 14., "bistrot"], [14., 20., "gus"]]],
	lila = [[[9., 12., "place"], [12., 16., "lila"], [16., 17., "place"], [17., 20., "lila"], [20., 22.5, "bistrot"]], [[10., 12., "place"], [12., 14., "bistrot"], [14., 20., "lila"], [20., 22.5, "bistrot"]]],
	regis = [[[9., 12., "regis"], [12., 14., "bistrot"], [14., 17., "regis"], [17., 19., "place"], [19., 22., "bistrot"]], [[10., 12., "place"], [14., 18., "regis"], [19., 22., "bistrot"]]],
	odette = [[[10., 12., "place"], [15., 18., "place"]], [[12., 14., "bistrot"], [15., 18., "place"]]],
	basile = [[[10., 12., "place"], [18., 20., "bistrot"]], [[12., 14., "bistrot"], [15., 17., "place"]]]}
const PLATS := ["Plat du jour : moules au cidre", "Plat du jour : soupe de roche", "Plat du jour : gratin de la digue", "Plat du jour : lapin aux mirabelles", "Plat du jour : fritures du port", "Plat du jour : cotriade", "Plat du jour : rôti du dimanche"]
const CADEAU := { # quand on offre un pot de confiture
	gus = ["De la mirabelle ? … Pose ça là. Non, plus près.", 9], lila = ["Oh ! Je vais en parler à l’antenne. Mes deux auditeurs vont pleurer.", 9], regis = ["Un cadeau. Sans contrat. Je ne sais pas où signer.", 7], odette = ["C’est ma recette. Tu as payé pour ma recette. Je suis très fière.", 8], basile = ["De la confiture. Bien reçu. Très bien reçu. À vous.", 9]}
const VERRE := {
	gus = "Bon. Un petit. Et on ne trinque pas à la santé, on trinque au beau temps.", lila = "Un diabolo mirabelle ! Tu connais mes faiblesses.", regis = "Vous m’invitez ? D’habitude, on m’envoie la facture.", odette = "Volontiers. J’ai trois semaines de soif à rattraper.", basile = "Affirmatif. Un petit verre, et je vous écoute. À vous."}
const CAFE := {
	gus = "Il est de ce matin. Ou d’hier. Il tient chaud, c’est ce qu’on lui demande.", lila = "Attention à la table de mixage. La dernière tasse a eu droit à sa minute d’antenne.", regis = "Machine italienne, tasse suisse, sucre en supplément. Je plaisante. Pour cette fois."}
const ANNONCES := ["« Perdu : une boule de pétanque. Elle répond au nom de Ginette. »", "« Cherche auditeurs. Radio Noyau, 98.7. Urgent. »", "« Le groupe Vautour recrute des gens enthousiastes. » Quelqu’un a barré « enthousiastes ».", "« Concours de tartes dimanche. Odette n’a pas le droit de participer. » Signé : tout le monde.", "« Vends échelle, peu servi, tombé une fois. »"]
const VOEUX := ["La pièce fait « plouf ». C’est plutôt bon signe.", "La pièce rebondit sur un nénuphar. Tu demandes à revoir le règlement.", "Un poisson rouge te regarde. Il sait ce que tu as demandé.", "Tu as fait un vœu raisonnable. La fontaine a l’air déçue."]
# ---------- plans et meubles ----------
const MEUBLES := {
	place = [["banc", -3.2, -.7, 0.], ["banc", 1.6, 1.3, PI], ["banc", 6.4, 3.3, PI], ["bac", -.4, -4.9, 0.], ["bac", 8.9, -2.4, PI / 2]],
	bistrot = [["ronde", -2.7, .5, 0.], ["chaise", -3.36, .5, PI / 2], ["chaise", -2.04, .5, -PI / 2], ["ronde", -2.7, -1.2, 0.], ["chaise", -3.36, -1.2, PI / 2], ["chaise", -2.04, -1.2, -PI / 2], ["ronde", 2.8, .7, 0.], ["chaise", 2.14, .7, PI / 2], ["chaise", 3.46, .7, -PI / 2], ["ronde", 2.8, -1., 0.], ["chaise", 2.14, -1., PI / 2], ["chaise", 3.46, -1., -PI / 2], ["juke", 4.33, -3.2, -PI / 2],
		["wc", 6.5, -3.82, 0.], ["lavabo", 6.8, -1.6, -PI / 2], ["miroir", 7.04, -1.6, -PI / 2, 1.52], ["suspension", -2.7, -.4, 0.], ["suspension", .4, -2.2, 0.], ["suspension", 2.8, -.2, 0.], ["suspension", 5.9, -1.2, 0.], ["ronde", 5.6, 3.9, 0.], ["chaise", 4.94, 3.9, PI / 2], ["chaise", 6.26, 3.9, -PI / 2], ["bac", -3., 2.4, 0.]],
	gus = [["poele", 3.7, -.86, 0.], ["canape", 4.7, 1.13, PI], ["bergere", 5.9, -.35, -PI / 2], ["tableau_g", 5., -1.2, 0., 1.6], ["wc", 5.6, -3.22, 0.], ["lavabo", 6.2, -2.1, -PI / 2], ["miroir", 6.44, -2.1, -PI / 2, 1.52], ["malle", 1.72, -3.25, 0.], ["suspension", -1.6, -2.2, 0.], ["suspension", 0., .8, 0.], ["suspension", 4.6, .1, 0.], ["suspension", 4.4, -2.5, 0.], ["gnome", 4.6, 3.4, .3]],
	lila = [["biblio", 1.4, -3.19, 0.], ["canape", -3.1, -.2, PI / 2], ["tapis", -1.5, -.2, PI / 2], ["table_b", -1.6, -.2, PI / 2], ["bergere", .6, -.3, -PI / 2 + .1], ["yucca", -3.2, -2.9, 0.], ["lampadaire", -3.2, 1.45, 0.], ["ronde", 4.4, .5, 0.], ["chaise", 3.74, .5, PI / 2], ["chaise", 5.06, .5, -PI / 2], ["plante", 5.9, 1.5, 0.], ["wc", 5.4, -3.02, 0.], ["lavabo", 6., -1.9, -PI / 2], ["suspension", -1.4, -1.8, 0.], ["suspension", 4.4, .5, 0.], ["suspension", 4.2, -2.2, 0.], ["flamant", 5.4, 3.7, -.5]],
	regis = [["grande", 1.9, -2.5, 0.], ["chaise", 1.9, -3.2, 0.], ["fauteuil", -3.5, .9, PI / 2], ["fauteuil", 3.2, .7, -PI / 2], ["aquarium", -3.4, -3.58, 0.], ["plante", 3.5, -3.45, 0.], ["plante", -3.7, -.6, 0.], ["liseuse", 3.45, -1.1, 0.], ["wc", 5.7, -3.42, 0.], ["lavabo", 6.4, -1.9, -PI / 2], ["miroir", 6.64, -1.9, -PI / 2, 1.52], ["suspension", -1.2, -1., 0.], ["suspension", 1.9, -1.6, 0.], ["suspension", 5.3, -1.6, 0.]]}
const SOLS := {place = [], bistrot = [[0., 0., "damier_r"], [6., 0., "damier_n"]], gus = [[0., 1., "dalles"], [4.6, 0., "parquet_f"], [4.4, -2.4, "tomettes"]], lila = [[0., 1., "parquet"], [4.4, 1., "parquet_c"], [4.4, -2.2, "mosaique"]], regis = [[0., 1., "parquet_c"], [5.3, 0., "dalles"]]}
const OBST := { # ce qui n'est pas un meuble du catalogue mais barre le passage
	place = [Rect2(.3, -3.7, 2.6, 2.6), Rect2(-4.5, -4.9, 2.6, 1.), Rect2(5.2, -4.75, 1.4, .3), Rect2(-4.8, 1.6, .5, .5), Rect2(9.2, -4.6, .5, .5)], bistrot = [Rect2(-2.3, -3.2, 4.2, .6), Rect2(-2.3, -4.2, 4.2, 1.)], gus = [Rect2(-3.3, -3.6, 2.8, .65), Rect2(-3.4, -1.35, 3.8, 1.5)], lila = [Rect2(-2.5, -3.4, 2.2, .75), Rect2(8.6, -4.6, 1., 1.)], regis = [Rect2(-2.2, -1.6, 2., 1.2)]}
const COINS := {
	place = [[Vector2(-3.4, -3.3), PI], [Vector2(-1.9, -3.4), PI], [Vector2(-.3, -2.4), PI / 2], [Vector2(3.4, -2.2), -PI / 2], [Vector2(5., -3.6), PI], [Vector2(4.1, 2.1), 2.2], [Vector2(8.4, 2.4), -2.4], [Vector2(-.6, 2.6), 2.6], [Vector2(1.7, 3.6), -2.6]],
	bistrot = [[Vector2(-1.5, -2.2), PI], [Vector2(1.5, -2.2), PI], [Vector2(3.3, -3.2), PI / 2], [Vector2(.4, -.6), PI], [Vector2(-.6, .9), -PI / 2], [Vector2(.6, 3.4), .4]],
	gus = [[Vector2(-1.2, -2.55), PI], [Vector2(-2.6, .75), PI], [Vector2(1.2, -1.), -PI / 2], [Vector2(3.1, .1), PI / 2], [Vector2(1.2, .9), -2.2]],
	lila = [[Vector2(-1.4, -2.3), PI], [Vector2(.3, -2.5), PI / 2], [Vector2(1.6, .9), -2.2], [Vector2(-.8, 1.3), PI], [Vector2(3.2, 1.3), 2.]],
	regis = [[Vector2(-1.2, .2), PI], [Vector2(.4, -1.), -PI / 2], [Vector2(1.9, -1.6), PI], [Vector2(-2.6, -2.6), PI], [Vector2(1.2, .9), -2.4]]}
static func mur_(m: Array, ax: float, az: float, bx: float, bz: float, f: Array, o := []) -> void: m.append({u = m.size() + 1, a = [ax, az], b = [bx, bz], f = f, o = o})
static func murs(ou: String) -> Array: # face 0 : sud ou ouest du mur ; face 1 : nord ou est
	var m := []
	match ou:
		"bistrot":
			var W := -4.08; var X := 4.72; var E := 7.12; var N := -4.28; var S := 1.92; var F := "brique"; var J := "soubassement"
			mur_(m, W, N, X, N, [J, F]); mur_(m, X, N, E, N, ["metro", F], [Plan.f_("petite", 1., "", "rouge")]); mur_(m, W, N, W, S, [F, J], [Plan.f_("grande", 3.4, "bordeaux", "rouge")])
			mur_(m, W, S, X, S, [F, J], [Plan.f_("baie", 1.9, "", "rouge"), Plan.p_("double", 4.7, "rouge"), Plan.f_("grande", 7.3, "", "rouge")]); mur_(m, X, S, E, S, [F, "metro"]); mur_(m, X, N, X, S, [J, "metro"], [Plan.p_("panneaux", 4.1, "bois")]); mur_(m, E, N, E, S, ["metro", F])
		"gus":
			var W := -4.08; var X := 2.32; var E := 6.52; var N := -3.68; var C := -1.28; var S := 1.72; var F := "bardage"
			mur_(m, W, N, X, N, ["brique", F], [Plan.f_("classique", 5.1, "", "bois")]); mur_(m, X, N, E, N, ["sauge", F], [Plan.f_("petite", 1.4, "", "bois")]); mur_(m, W, N, W, S, [F, "brique"], [Plan.f_("grande", 2.9, "", "bois")]); mur_(m, W, S, X, S, [F, "brique"], [Plan.f_("grande", 1.7, "", "bois"), Plan.p_("double", 4.6, "bois")]); mur_(m, X, S, E, S, [F, "jaune"], [Plan.f_("classique", 2.3, "ocre", "bois")])
			mur_(m, X, N, X, C, ["brique", "sauge"], [Plan.p_("pleine", 1.4, "bois")]); mur_(m, X, C, X, S, ["brique", "jaune"], [Plan.p_("arche", 1.6, "bois")]); mur_(m, X, C, E, C, ["jaune", "sauge"]); mur_(m, E, N, E, C, ["sauge", F]); mur_(m, E, C, E, S, ["jaune", F])
		"lila":
			var W := -3.68; var X := 2.52; var E := 6.32; var N := -3.48; var C := -1.08; var S := 1.92; var F := "crepi_r"
			mur_(m, W, N, X, N, ["losanges_n", F]); mur_(m, X, N, E, N, ["bleu", F], [Plan.f_("petite", 1.1, "", "jaune")]); mur_(m, W, N, W, S, [F, "prune"], [Plan.f_("haute", 3.3, "voile", "jaune")]); mur_(m, W, S, X, S, [F, "prune"], [Plan.f_("haute", 1.4, "voile", "jaune"), Plan.p_("entree", 4.4, "jaune")]); mur_(m, X, S, E, S, [F, "rayures_r"], [Plan.f_("classique", 1.9, "rose", "jaune")])
			mur_(m, X, N, X, C, ["prune", "bleu"], [Plan.p_("panneaux", 1.5)]); mur_(m, X, C, X, S, ["prune", "rayures_r"], [Plan.p_("arche", 1.6)]); mur_(m, X, C, E, C, ["rayures_r", "bleu"]); mur_(m, E, N, E, C, ["bleu", F]); mur_(m, E, C, E, S, ["rayures_r", F], [Plan.f_("carree", 1.5, "", "jaune")])
		"regis":
			var W := -4.08; var X := 3.92; var E := 6.72; var N := -3.88; var S := 1.72; var F := "bardage_b"
			mur_(m, W, N, X, N, ["perle", F], [Plan.f_("baie", 3., "", "noir"), Plan.f_("baie", 5.8, "", "noir")]); mur_(m, X, N, E, N, ["metro", F]); mur_(m, W, N, W, S, [F, "perle"]); mur_(m, W, S, X, S, [F, "perle"], [Plan.f_("baie", 1.9, "", "noir"), Plan.p_("vitree", 5., "noir")]); mur_(m, X, S, E, S, [F, "metro"], [Plan.f_("petite", 1.4, "", "noir")]); mur_(m, X, N, X, S, ["perle", "metro"], [Plan.p_("pleine", 3.9, "noir")]); mur_(m, E, N, E, S, ["metro", F])
	return m
static func depart(ou: String) -> Dictionary: # un lieu tout neuf : il ne garde rien d'une visite a l'autre
	var m := murs(ou); return {maison = {v = 1, uid = m.size(), murs = m, sols = SOLS[ou].duplicate(true)}, meubles = Meubles.depart(MEUBLES[ou], 9301), casse = {}, flaques = {}, traces = [], mieux = {}}
static func changer(Q: Dictionary, ou: String) -> void: # vide : on rentre chez soi
	var S: Dictionary = Q.sortie; if S.get("ou", "") == ou: return
	var chez := {}; var suit := ""; var station: Variant = Q.f.get("station", 0)
	if S.is_empty(): for k: String in Partie.DOMICILE: chez[k] = Q[k]
	else: chez = S.chez; suit = S.get("suit", ""); station = S.get("station", 0)
	var la: Dictionary = chez if ou == "" else depart(ou); for k: String in Partie.DOMICILE: Q[k] = la.get(k, {})
	Q.sortie = {} if ou == "" else {ou = ou, chez = chez, station = station, suit = suit}; Q.f.station = station if ou == "" else LIEUX[ou].station
	Q.main = {}; Q.feu = {}; Q.pos = [Maison.PORTAIL.x - .5, Maison.PORTAIL.y - .2]
	var qui: Dictionary = Q.vis.get("qui", {}); for id: String in qui: qui[id].ou = "" # les visiteurs ne restent pas seuls chez toi
	if ou != "" or not Q.vis.has("qui"): return
	if suit != "": qui[suit] = {ou = "vient", motif = "invite", fin = Q.t + 10., revoir = 0.}
	if Q.f.has("fin") and not qui.has("odette"): qui.odette = {ou = "ici", motif = "cafe", fin = Q.t + 150., revoir = 0.} # elle est revenue pendant ton absence

var partie: Partie; var figurants := []; var sortants := {}; var ferme_ := false
var salon: Node3D:
	get: return partie.salon
var P: Dictionary:
	get: return partie.P
func _init(p: Partie) -> void: partie = p
func ici() -> String: return P.sortie.get("ou", "")
func hote() -> String: return "" if ici() == "" else LIEUX[ici()].hote
func neuf(k: String) -> bool: return int(P.f.get(k, -1)) != partie.jourN() # une fois par jour
func nom(q: String) -> String: return Voisin.QUI[q].nom
# ---------- qui est ou ? ----------
func ou_est(q: String, plus := 0.) -> String: # d'apres son emploi du temps ; vide : quelque part, tranquille
	if q == "odette" and (not P.f.has("fin") or salon.visites.loin(q)): return ""
	var T: float = P.t + plus; var h := fmod(T / 60., 24.)
	for c: Array in JOURNEES[q][1 if int(T / 1440.) % 7 > 4 else 0]: if h >= c[0] and h < c[1]: return c[2]
	return ""
func a_la_maison(q: String) -> bool: return ici() == "" and salon.visites.e(q).ou in ["ici", "porte", "vient"] # chez toi, ou en route
func presents(ou: String) -> Array: return salon.voisins.keys().filter(func(q: String) -> bool: return doit_etre(q, ou) and not a_la_maison(q))
func doit_etre(q: String, ou: String) -> bool: return ou != "" and (ou == ici() and hote() == q or ou_est(q) == ou and not (ici() != "" and ou != ici() and hote() == q)) # qui recoit reste avec toi
func ferme(ou: String) -> String: # pourquoi on ne peut pas y aller maintenant
	if not partie.feu.is_empty(): return "éteins d’abord le feu"
	var h := partie.heure(); var q: String = LIEUX[ou].hote
	if ou == "bistrot" and (h < BISTROT[0] or h >= BISTROT[1]): return "ouvert de %d h à %d h" % [BISTROT[0], BISTROT[1]]
	if q == "": return ""
	if a_la_maison(q): return "%s est chez toi" % nom(q) if salon.visites.chez(q) else "%s est en route vers chez toi" % nom(q)
	if ou_est(q) == ou: return ""
	for k in range(1, 192): if ou_est(q, k * 15.) == ou: var T: float = P.t + k * 15.; return "%s y sera %s vers %d h" % [nom(q).get_slice(" ", 0), "demain" if int(T / 1440.) != partie.jourN() else "", int(fmod(T / 60., 24.))]
	return "personne"
func etat(ou: String) -> String: # la ligne sous chaque lieu de la carte
	if ou == ici(): return "Tu es ici"
	var non := ferme(ou).replace("  ", " "); if non != "": return non.left(1).to_upper() + non.substr(1)
	var l: Array = presents(ou).map(func(q: String) -> String: return nom(q).get_slice(" ", 0)); return ("Avec " + " et ".join([", ".join(l.slice(0, -1)), l[-1]] if l.size() > 1 else l) if l.size() > 0 else "Personne que tu connais") + " · %d min" % LIEUX[ou].trajet
func indice(q: String) -> String: var ou := ou_est(q); return "" if ou == "" or ou == ici() else str(LIEUX[ou].nom)
# ---------- aller et venir ----------
func partir(ou: String) -> void:
	if partie.simule: changer(P, ou); return
	if partie.voyage: return
	var Q := P.duplicate(true); changer(Q, ou); partie.demenager(Q, "En chemin", "Retour à la maison…" if ou == "" else "%s…" % LIEUX[ou].nom)
func adresse(ou: String) -> String: return "Prendre le taxi : " + ("chez toi" if ou == "" else str(LIEUX[ou].nom))
func trajets() -> Array: # caches du menu : c'est la carte qui les propose
	var l := []; if ici() != "": l.append(partie.A(adresse(""), LIEUX[ici()].trajet, {energie = -1, fun = 2}, {pose = "absent", cache = true, fin = partir.bind("")}))
	for ou: String in LIEUX: if ou != ici(): l.append(partie.A(adresse(ou), LIEUX[ou].trajet, {energie = -1, fun = 4}, {pose = "absent", cache = true, si = ferme(ou), fin = partir.bind(ou)}))
	return l
func cabine() -> Array: return [partie.A("Appeler un taxi", 2, {}, {pose = "parler", si = "éteins d’abord le feu" if not partie.feu.is_empty() else "", fin = ouvrir})]
func telephoner() -> void: if not partie.bloque() and salon.maison.objets.has("cabine") and not partie.amenager.visible and partie.tout_annuler(): salon.causerie.fermer(); partie.menu.visible = false; partie.enfiler("cabine", "Appeler un taxi")
func chemin() -> Array: # au bout du lieu
	return [partie.A("Rentrer à pied", LIEUX[ici()].trajet, {energie = -2}, {pose = "absent", fin = partir.bind("")})] + trajets() + partie.chemin_du_port().filter(func(a: Dictionary) -> bool: return a.nom in ["Partir travailler", "Aider Gus à l’atelier"])
func rentrer() -> void: if partie.tout_annuler(): salon.causerie.fermer(); partie.menu.visible = false; partie.enfiler("chemin", "Rentrer à pied")
func choisir(ou: String) -> void:
	fermer(); if partie.tout_annuler(): salon.causerie.fermer(); appeler_taxi(ou)
# ---------- ce qu'on y fait ----------
func amitie(q: String, n: int, t: String) -> void: partie.rel()[q] = clampi(partie.amis_(q) + n, -100, 100); partie.toast("%s, amitié +%d" % [t, n], true)
func apres_repas() -> void: partie.mange(); P.traces.clear(); partie.etapes.montrer() # ici, quelqu'un d'autre fait la vaisselle
func actions(id: String) -> Array:
	var A := partie.A; var h := partie.heure(); var j := partie.jourN(); var q := hote()
	if id == "chemin": return chemin()
	if id == "cabine": return cabine()
	if id.begins_with("trace_"): return partie.etapes.actions(id).filter(func(a: Dictionary) -> bool: return a.nom == "Manger ton plat").map(func(a: Dictionary) -> Dictionary: a.fin = apres_repas; return a)
	match id:
		"comptoir":
			var prix := func(n: int) -> int: return ceili(n * .5) if P.job.get("id", "") == "bistrot" else n # tarif de la maison
			return [A.call(PLATS[j % 7], 25, {faim = 92, fun = 14, social = 10, confort = 6}, {cout = prix.call(18), trajet = "manger", plat = "Plat du jour", fin = apres_repas}), A.call("Manger une part de tarte aux mirabelles", 12, {faim = 38, fun = 18}, {cout = prix.call(8), trajet = "manger", plat = "Part de tarte", fin = apres_repas}), A.call("Boire un café au comptoir", 12, {energie = 14, fun = 8, social = 10, vessie = -8}, {cout = prix.call(4), pose = "debout"}),
				A.call("Aider à la plonge", 60, {energie = -10, hygiene = -14, fun = -4}, {comp = ["cuisine", .8], si = "" if neuf("plonge") else "la vaisselle du jour est faite", fin = func() -> void: P.f.plonge = partie.jourN(); partie.gagner(26, "Un coup de main au Noyau")})]
		"etal":
			var si := "" if h >= MARCHE[0] and h < MARCHE[1] else "marché de %d h à %d h" % [MARCHE[0], MARCHE[1]]
			return [A.call("Acheter un pot de confiture, à offrir", 4, {social = 4}, {cout = 12, si = si, fin = func() -> void: P.f.confiture = int(P.f.get("confiture", 0)) + 1; partie.toast("Un pot de confiture dans ton sac (%d). Il fera plaisir à quelqu’un." % P.f.confiture, true)}), A.call("Manger une crêpe", 10, {faim = 34, fun = 8}, {cout = 6, pose = "debout", si = si, fin = partie.mange}),
				A.call("Tenir l’étal", 90, {energie = -10, social = 22, fun = -4}, {comp = ["charisme", .6], pose = "parler", si = si if si != "" else ("" if neuf("etal") else "une fois par jour"), fin = func() -> void: P.f.etal = partie.jourN(); partie.gagner(30, "Une matinée derrière l’étal" if partie.heure() < 13. else "Un après-midi derrière l’étal")})]
		"fontaine": return [A.call("Jeter une pièce et faire un vœu", 4, {fun = 12}, {cout = 1, pose = "debout", fin = func() -> void: partie.toast(VOEUX.pick_random())}), A.call("Se rafraîchir à la fontaine", 6, {hygiene = 16, fun = 4})]
		"panneau": return [A.call("Lire les annonces", 8, {fun = 10, social = 4}, {pose = "debout", fin = func() -> void: partie.toast(ANNONCES.pick_random())})]
		"petanque":
			var l := [A.call("S’entraîner à la pétanque", 30, {fun = 34, energie = -5}, {})]
			for x: String in presents("place"): l.append(A.call("Jouer à la pétanque avec " + nom(x), 45, {fun = 52, social = 34, energie = -8}, {si = "la revanche, c’est demain" if not neuf("boules_" + x) else "", fin = func() -> void: P.f["boules_" + x] = partie.jourN(); amitie(x, 5, ["Tu gagnes de deux centimètres", "Belle partie, belle défaite", "Match nul, et personne n’est d’accord"].pick_random())}))
			return l
		"etabli": return [A.call("Bricoler avec Gus", 60, {fun = 6, social = 16, hygiene = -10, energie = -6}, {comp = ["mecanique", 1.3], fin = ensemble.bind("gus", "Gus hoche la tête")})]
		"barque": return [A.call("Poncer la coque", 40, {fun = 10, hygiene = -12, energie = -8}, {comp = ["mecanique", .7], fin = func() -> void: partie.toast("La coque est douce. Tes mains, moins.")})]
		"antenne": return [A.call("Passer à l’antenne avec Lila", 60, {fun = 34, social = 26, energie = -5}, {comp = ["charisme", 1.3], pose = "parler", si = "en direct de 17 h à 20 h" if h < 17. or h >= 20. else "", fin = ensemble.bind("lila", "Trois auditeurs ce soir")}), A.call("Écouter ses vinyles", 30, {fun = 46, confort = 8}, {pose = "debout"})]
		"plaza": return [A.call("Négocier pour s’entraîner", 60, {social = 14, fun = -4}, {comp = ["charisme", 1.3], pose = "parler", fin = ensemble.bind("regis", "Régis admire la manœuvre")}), A.call("Déplacer un petit arbre sur la maquette", 6, {fun = 24}, {fin = func() -> void: partie.toast("Le parking est maintenant un parc. Régis n’a rien vu.")})]
	match salon.maison.objets.get(id, {}).get("type", ""):
		"canape": return [A.call("Se détendre", 40, {confort = 70, fun = 14, energie = 6}, {pose = "assis", si = pris(id)})]
		"bergere", "fauteuil": return [A.call("S’installer un moment", 30, {confort = 70, fun = 10}, {pose = "assis", si = pris(id)})]
		"chaise": return [A.call("S’asseoir un moment", 25, {confort = 35, social = 8 if ici() == "bistrot" else 0}, {pose = "assis", si = pris(id)})]
		"banc": return [A.call("Regarder passer les gens", 35, {confort = 55, fun = 26, social = 14}, {pose = "assis", si = pris(id)})]
		"wc": return [A.call("Utiliser les toilettes", 7, {vessie = 110}, {pose = "assis"})]
		"lavabo": return [A.call("Se rafraîchir", 10, {hygiene = 28})]
		"biblio": return [A.call("Fouiller dans les disques", 25, {fun = 34}, {pose = "debout"})] if q == "lila" else []
		"juke": return [A.call("Écouter un disque du juke-box", 20, {fun = 48, social = 10, energie = -3}, {cout = 2, pose = "debout"})]
		"poele": return [A.call("Se réchauffer au coin du feu", 25, {confort = 60, fun = 12}, {pose = "debout"})]
		"aquarium": return [A.call("Observer les poissons", 20, {fun = 30, confort = 8}, {pose = "debout"})]
		"gnome": return [A.call("Saluer le gnome", 2, {fun = 8})]
		"flamant": return [A.call("Saluer le flamant", 3, {fun = 8, social = 3})]
	return []
func pris(id: String) -> String: return "" if partie.simule or not partie.etapes.occupe(id) else "déjà pris"
func ensemble(q: String, t: String) -> void: # un moment passe avec son hote rapproche, une fois par jour
	if neuf("moment_" + q): P.f["moment_" + q] = partie.jourN(); amitie(q, 5, t)
func boutons(q: String) -> Array: # ajoutes a la conversation : [texte, effet, impossible]
	var l := []; var c: Causerie = salon.causerie
	var offrir := func(cle: String, moi_: String, lui_: String, n: int, effet: Callable) -> void: P.f[cle] = partie.jourN(); effet.call(); c.dire([["moi", moi_], [q, lui_]], func() -> void: c.lien(n); partie.sauver(); c.menu(lui_))
	var pots := int(P.f.get("confiture", 0)); if pots > 0: l.append(["Offrir un pot de confiture" + ("" if neuf("cadeau_" + q) else " · demain"), offrir.bind("cadeau_" + q, "Tiens, c’est pour toi." if q in ["lila", "odette"] else "Tenez, c’est pour vous.", CADEAU[q][0], CADEAU[q][1], func() -> void: P.f.confiture = pots - 1), not neuf("cadeau_" + q)])
	if ici() == "bistrot": l.append(["Offrir un verre (6 ƒ)" + ("" if neuf("verre_" + q) else " · demain"), offrir.bind("verre_" + q, "Je t’offre un verre ?" if q in ["lila", "odette"] else "Je vous offre un verre ?", VERRE[q], 6, func() -> void: P.argent -= 6; partie.ajouter("social", 14); partie.ajouter("fun", 10)), P.argent < 6 or not neuf("verre_" + q)])
	if ici() == "place": l.append(["Proposer une pétanque" + ("" if neuf("boules_" + q) else " · demain"), func() -> void: c.fermer(); rejoindre_jeu(q); partie.enfiler("petanque", "Jouer à la pétanque avec " + nom(q)), not neuf("boules_" + q)])
	if hote() == q: l.append(["Accepter un café" + ("" if neuf("cafe_" + q) else " · demain"), offrir.bind("cafe_" + q, "Avec plaisir.", CAFE[q], 3, func() -> void: partie.ajouter("energie", 12); partie.ajouter("social", 10)), not neuf("cafe_" + q)])
	var suit: bool = P.sortie.get("suit", "") == q; var occupe: bool = salon.visites.pris(q) != ""
	l.append([("La faire venir" if q in Visites.ELLE else "Le faire venir") + " chez toi" + (" · c’est convenu" if suit else (" · en plein travail" if occupe else "")), func() -> void: convenir(q), suit or occupe]); return l
func convenir(q: String) -> void: # il ou elle arrivera chez toi juste apres toi
	if not salon.visites.accord(q): partie.toast("%s ne peut pas venir aujourd’hui." % nom(q)); salon.causerie.fermer(); return
	P.sortie.suit = q; salon.causerie.fermer(); partie.toast("%s passera chez toi dès ton retour." % nom(q), true); partie.sauver()
func rejoindre_jeu(q: String) -> void: var w: Voisin = salon.voisins[q]; w.lever_si(); w.arreter(); w.chemin = salon.trouver(w.ici(), Vector2(4.1, 2.1), w); w.face = PI / 2; w.attente = 60.
# ---------- les gens du lieu ----------
func peupler() -> void: # a l'arrivee ; appele par Visites.demarrer()
	var places: Array = salon.coins_.duplicate(); places.shuffle()
	for q: String in salon.voisins:
		var w: Voisin = salon.voisins[q]; salon.visites.rentrer(w); if not doit_etre(q, ici()): continue
		w.absent = false; w.visible = true; var c: Array = places.pop_back() if places.size() > 0 else [Maison.PORTAIL + Vector2(-2., 0.), PI]; w.position = Vector3(c[0].x, 0, c[0].y); w.rotation.y = c[1]; w.face = c[1]
	for f: Array in {bistrot = [["moussa", Vector2(-.2, -3.7), 0.]], place = [["jeanne", Vector2(-3.2, -5.4), 0.]] + ([] if Mobile.leger() else [["andre", Vector2(8.7, .9), -PI / 2]])}.get(ici(), []):
		var g := Humain.new(); g.p = Galerie.personne(f[0]); salon.add_child(g); g.construire(); g.position = Vector3(f[1].x, 0, f[1].y); g.rotation.y = f[2]; figurants.append(g)
func accueillir() -> void: # une fois la partie prete
	partie.toast(LIEUX[ici()].mot); var q := hote()
	if q != "" and neuf("visite_" + q): P.f["visite_" + q] = partie.jourN(); if partie.amis_(q) > -20: amitie(q, 3, "Ta visite fait plaisir à %s" % nom(q))
func suivre() -> void: # chacun son emploi du temps, meme pendant que tu es la
	if ici() == "place": var on := partie.heure() >= MARCHE[0] - .5 and partie.heure() < MARCHE[1] + .5; for g: Humain in figurants: g.visible = on
	if partie.recit_ouvert or partie.voyage: return
	for q: String in salon.voisins:
		var w: Voisin = salon.voisins[q]; var la := doit_etre(q, ici())
		if la and sortants.has(q): sortants.erase(q)
		elif la and w.absent: w.absent = false; w.visible = true; w.position = Vector3(Maison.PORTAIL.x, 0, Maison.PORTAIL.y); var c: Array = salon.coins_.pick_random(); w.chemin = salon.trouver(w.ici(), c[0], w); w.face = c[1]; w.attente = 10.; partie.toast("%s arrive." % nom(q))
		elif not la and not w.absent and not w.occupe and not sortants.has(q): sortants[q] = 1; partie.toast("%s s’en va." % nom(q)); if w.chemin.size() > 0 or w.ami: w.arreter()
	var h := partie.heure(); var fini := (h >= BISTROT[1] or h < BISTROT[0]) if ici() == "bistrot" else (hote() != "" and (h >= VISITES[1] or h < VISITES[0]))
	if not fini or partie.travaille() or salon.causerie.v != null: return
	if not ferme_: ferme_ = true; partie.toast("Le Noyau ferme ses volets." if hote() == "" else "Il se fait tard : %s te raccompagne à la porte." % nom(hote())); partie.file.clear(); partie.maj_file(); partie.vit(mini(partie.vitesse, 1))
	if partie.act.is_empty() and salon.chemin.is_empty(): partie.enfiler("chemin", "Rentrer à pied")
func conduire(w: Voisin, dt: float) -> bool: # vrai s'il est absent, ou en train de partir
	if w.absent: return true
	if not sortants.has(w.id) or w.occupe or w.place > 0.: return false
	if w.ami: w.quitter_ami()
	if w.assise: w.attente = 0.; return false
	if w.ici().distance_to(Maison.PORTAIL) < .45: sortants.erase(w.id); salon.visites.rentrer(w); return true
	if w.chemin.is_empty(): w.chemin = salon.trouver(w.ici(), Maison.PORTAIL, w)
	if w.chemin.is_empty(): sortants.erase(w.id); salon.visites.rentrer(w); return true
	w.marcher(dt); return true
# ---------- decor ----------
func dehors() -> void: # paves, facades autour ; elles s'effacent quand la camera passe derriere, comme les murs
	var s := salon; var o := Moule.new(401); var paves: StandardMaterial3D = Maison.carreaux(Color(.50, .48, .44), Color(.44, .42, .39), Color(.27, .26, .23), 8, .8); o.pave(paves, Vector3(0, -.115, -5.2), Vector3(60, .2, 33.6), .01, 1.9, Basis(), 0, true)
	o.pave(s.M.pierre, Vector3(0, -2.2, 11.55), Vector3(60, 4., .1), .01, 1.5)
	for x in 46: o.pave(s.M.pierre, Vector3(-20. + x * 1.25, .03, 11.6), Vector3(1.22, .14, .22), .02) # le bord du quai
	for k in 7: o.tour(s.M.fonte, Vector3(-14. + k * 5., .08, 11.3), [[.14, 0], [.11, .08], [.1, .3], [.17, .36], [.15, .44], [0, .46]], 20) # bittes d'amarrage
	o.finir(s).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var al := RandomNumberGenerator.new(); al.seed = 40 + LIEUX.keys().find(ici()); var teintes := ["crepi", "crepi_r", "crepi_b", "jaune", "bardage", "brique", "crepi", "sauge"]; var volets := ["port", "menthe", "rouge", "canard", "creme"]
	for cote in 2:
		var r := Moule.new(410 + cote); var x := -13. if cote == 0 else -9.; var fin := 17. if cote == 0 else 8.
		while x < fin:
			var l := al.randf_range(3.4, 5.); var h := al.randf_range(4.2, 6.2); facade(r, cote == 1, x + l / 2., l - .04, h, s.plan.mat(teintes[al.randi() % 8]), s.plan.peinture(volets[al.randi() % 5]), al); x += l
		var g := r.finir(s); g.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; var n := Vector3(0, 0, 1) if cote == 0 else Vector3(1, 0, 0)
		s.murs["facade%d" % cote] = {g = g, n = n, p = Vector3(0, 0, -9.2) if cote == 0 else Vector3(-9., 0, 0), dedans = [false, false], u = -1 - cote, long = 1., mailles = [g]}
func facade(o: Moule, ouest: bool, x: float, l: float, h: float, mur: Material, volet: Material, al: RandomNumberGenerator) -> void: # une maison de la rue, vue de face
	var M: Dictionary = salon.M; var de := Vector3(0, 0, -9.2) if not ouest else Vector3(-9., 0, 0); var place := func(p: Vector3) -> Vector3: return de + (Vector3(p.x, p.y, p.z) if not ouest else Vector3(p.z, p.y, -p.x))
	var b := func(m: Material, p: Vector3, t: Vector3, r := .008, ech := 1.5) -> void: o.pave(m, place.call(p), t if not ouest else Vector3(t.z, t.y, t.x), r, ech, Basis(), 0, true)
	b.call(mur, Vector3(x, h / 2., -1.5), Vector3(l, h, 3.)); b.call(M.pierre, Vector3(x, .2, .02), Vector3(l, .4, .06)); b.call(M.blanc, Vector3(x, h, .06), Vector3(l + .06, .14, .22))
	var tuile: Material = salon.maison.teinte([Color(.40, .17, .10), Color(.22, .25, .29), Color(.46, .21, .12)][al.randi() % 3], .8); var ax := Vector3.RIGHT if not ouest else Vector3.BACK
	var pente := Basis(ax, .62) if not ouest else Basis(ax, -.62); o.pave(tuile, place.call(Vector3(x, h + .62, -.75)), Vector3(l + .1, .1, 2.1) if not ouest else Vector3(2.1, .1, l + .1), .02, 1, pente)
	b.call(M.crepi, Vector3(x + l * .3, h + 1.5, -1.3), Vector3(.5, .9, .5)); var n := 2 if l > 4. else 1; var porte := al.randi() % 2; var noir: Material = salon.maison.teinte(Color(.06, .08, .10), .08)
	for etage in 2: for k in n + 1:
		var c := x + (float(k) + .5) / (n + 1) * l - l / 2.; var y := 1.55 if etage == 0 else 3.55
		if y + .8 > h: continue
		if etage == 0 and k == porte: b.call(M.blanc, Vector3(c, 1.1, .02), Vector3(1.02, 2.2, .06)); b.call(volet, Vector3(c, 1.04, .05), Vector3(.86, 2.06, .06)); b.call(noir, Vector3(c, 1.68, .083), Vector3(.5, .5, .01)); continue
		b.call(M.blanc, Vector3(c, y, .02), Vector3(.86, 1.26, .06)); b.call(noir, Vector3(c, y, .05), Vector3(.72, 1.12, .02)); b.call(M.blanc, Vector3(c, y, .065), Vector3(.04, 1.12, .02)); b.call(M.blanc, Vector3(c, y + .1, .065), Vector3(.72, .04, .02))
		for q: float in [-1., 1.]: b.call(volet, Vector3(c + q * .62, y, .03), Vector3(.36, 1.22, .05))
		if al.randf() < .5: b.call(M.terre, Vector3(c, y - .7, .16), Vector3(.7, .16, .2)); for j in 12: salon.feuille(o, M.feuillage if j % 3 else M.coussinC, place.call(Vector3(c + al.randf_range(-.3, .3), y - .62, .16)), Vector3(al.randf_range(-.6, .6), 1., al.randf_range(-.6, .6)), al.randf_range(.12, .22), .05, .3)
func reverbere(o: Moule, p: Vector3) -> void:
	var M: Dictionary = salon.M; o.tour(M.fonte, p, [[.15, 0], [.15, .06], [.08, .12], [.055, .4], [.04, .5], [.035, 2.6], [.07, 2.64], [.02, 2.68]], 18)
	salon.abat(o, p + Vector3(0, 2.68, 0), .09, .16, .3); o.tour(M.fonte, p + Vector3(0, 2.98, 0), [[.2, 0], [.13, .1], [.02, .16], [0, .2]], 18)
	var l := OmniLight3D.new(); l.position = p + Vector3(0, 2.6, 0); l.light_color = Color(1., .72, .42); l.omni_range = 7.; l.omni_attenuation = 1.2; l.set_meta("e", 2.4); l.light_energy = 0.; salon.add_child(l); salon.lampes.append(l)
func arbre(o: Moule, p: Vector3, graine: int, fruits: bool) -> void:
	var M: Dictionary = salon.M; var al := RandomNumberGenerator.new(); al.seed = graine; o.tour(M.ecorce, p, [[.17, -.1], [.12, .1], [.09, .8], [.08, 1.4], [.05, 1.8]], 16, .5)
	for k in 10:
		var a := k * 2.4; var d := Vector3(cos(a), al.randf_range(.5, 1.4), sin(a)).normalized(); var l := al.randf_range(.6, 1.05); var de := p + Vector3(0, 1.4 + k * .03, 0); o.tour(M.ecorce, de, [[.04, 0], [.014, l]], 7, .5, Basis(Quaternion(Vector3.UP, d))); var b := de + d * l
		for j in 60: var e := Vector3(al.randfn(), al.randfn() * .7, al.randfn()) * .27; salon.feuille(o, M.feuillage, b + e, Vector3(al.randfn(), al.randf_range(-.4, .6), al.randfn()), al.randf_range(.12, .2), .05, .3)
		if fruits: for j in 5: o.tour(M.prune, b + Vector3(al.randfn() * .28, al.randf_range(-.34, .1), al.randfn() * .28), [[0, 0], [.016, .005], [.024, .022], [.018, .04], [0, .045]], 10)
func enseigne(t: String, p: Vector3, c: Color, taille := 60, a := 0.) -> Label3D:
	var l := Label3D.new(); l.text = t; l.font = Style.police(true, true); l.font_size = taille; l.pixel_size = .005; l.modulate = c; l.outline_size = 0; l.position = p; l.rotation.y = a; l.double_sided = false; l.shaded = true; salon.add_child(l); return l
func batir() -> void: # appele par Maison.batir() : le lieu, moins les murs et les meubles
	var m: Maison = salon.maison; var M: Dictionary = salon.M; var o := Moule.new(420); var ou := ici(); var U := m.teinte
	arbre(o, Vector3(-1.5, 0, 4.7), 12, ou == "place"); o.tour(M.pierre, Vector3(-1.5, -.02, 4.7), [[.5, 0], [.5, .1], [.42, .1], [.42, .05], [0, .05]], 28); reverbere(o, Vector3(2.9, 0, 5.2)) # la ou sont l'arbre et la boite aux lettres d'Odette
	o.pave(M.noyer, Vector3(6.6, .8, 6.6), Vector3(.08, 1.7, .08), .01); o.pave(M.menthe, Vector3(6.6, 1.5, 6.62), Vector3(.95, .26, .05), .02); enseigne("RUE DU PORT", Vector3(6.6, 1.5, 6.65), Color(.95, .93, .85), 18)
	match ou:
		"place":
			var c := Vector3(1.6, 0, -2.4); o.tour(M.pierre, c, [[1.2, -.02], [1.2, .42], [1.24, .46], [1.24, .54], [1.02, .54], [1.02, .12], [0, .12]], 48); o.tour(M.pierre, c, [[.3, .1], [.2, .3], [.13, .5], [.12, 1.1], [.2, 1.2], [.62, 1.34], [.64, 1.42], [.56, 1.42], [.2, 1.3], [.08, 1.34], [.07, 1.7], [.12, 1.76], [0, 1.9]], 36); o.tour(m.eau(), c, [[1.02, .44], [0, .442]], 40); o.tour(m.eau(), c, [[.56, 1.39], [0, 1.392]], 28)
			for k in 8: var a := k * TAU / 8.; o.nappe(m.eau(), func(u: float, v: float) -> Vector3: var w := (u - .5) * .1; return c + Vector3(cos(a + w) * (.62 + v * .22), 1.4 - v * v * .95, sin(a + w) * (.62 + v * .22)), 3, 10)
			m.objet("fontaine", "Fontaine", c + Vector3(0, .8, 0), Vector3(2.4, 1.6, 2.4), Vector2(1.6, -.85), PI)
			var e := Vector3(-3.2, 0, -4.4); o.pave(M.clair, e + Vector3(0, .42, 0), Vector3(2.3, .8, .8), .01); o.pave(M.clair, e + Vector3(0, .85, 0), Vector3(2.5, .05, .95), .01); var al := RandomNumberGenerator.new(); al.seed = 9
			for x: float in [-1.2, 1.2]: for z: float in [-1.5, .45]: o.tour(M.blanc, e + Vector3(x, 0, z), [[.03, 0], [.03, 2.5 if z < 0. else 2.2], [0, 2.5 if z < 0. else 2.2]], 10)
			for k in 10: o.pave(M.rouge if k % 2 else M.blanc, e + Vector3(-1.17 + k * .26, 2.36, -.5), Vector3(.26, .02, 2.25), .004, 1, Basis(Vector3.RIGHT, .15)); o.pave(M.rouge if k % 2 else M.blanc, e + Vector3(-1.17 + k * .26, 2.09, .61), Vector3(.25, .2, .015), .006)
			for k in 4:
				var q := e + Vector3(-.9 + k * .52, .88, .1); o.pave(M.noyer, q + Vector3(0, .04, 0), Vector3(.46, .1, .6), .008); var f: Material = [M.prune, U.call(Color(.55, .10, .07), .4), U.call(Color(.30, .42, .12), .5), U.call(Color(.20, .10, .24), .4)][k]
				for i in 22: o.tour(f, q + Vector3(al.randf_range(-.18, .18), .08 + al.randf() * .03, al.randf_range(-.25, .25)), [[0, 0], [.03, .012], [.036, .034], [.026, .058], [0, .064]], 10)
			for k in 6: o.tour(U.call(Color(.75, .35, .05), .15), e + Vector3(1., .875, -.3 + k * .12), [[0, 0], [.04, 0], [.042, .08], [.034, .09]], 14); o.tour(M.blanc, e + Vector3(1., .965, -.3 + k * .12), [[.038, 0], [.038, .018], [0, .02]], 14)
			m.objet("etal", "Marché", e + Vector3(0, 1.1, -.3), Vector3(2.5, 2.2, 1.5), Vector2(-3.2, -3.55), PI); enseigne("CONFITURES · CRÊPES", e + Vector3(0, .5, .42), Color(.30, .14, .06), 34)
			o.pave(M.noyer, Vector3(5.9, 1.3, -4.6), Vector3(1.3, .95, .07), .01); o.pave(U.call(Color(.62, .46, .30), .95), Vector3(5.9, 1.3, -4.56), Vector3(1.18, .83, .02), .004); for x: float in [5.3, 6.5]: o.pave(M.noyer, Vector3(x, .95, -4.6), Vector3(.08, 1.9, .08), .01)
			for k in 7: o.pave([M.page, M.blanc, U.call(Color(.95, .85, .45), .9)][k % 3], Vector3(5.45 + (k % 4) * .29, 1.48 - (k / 4) * .36, -4.545), Vector3(.2, .28, .004), .001, 1, Basis(Vector3.BACK, al.randf_range(-.12, .12)))
			m.objet("panneau", "Panneau d’affichage", Vector3(5.9, 1.1, -4.6), Vector3(1.4, 1.8, .3), Vector2(5.9, -3.9), PI)
			o.pave(U.call(Color(.62, .52, .36), 1.), Vector3(6.6, -.012, .7), Vector3(5.6, .04, 2.6), .005); for z: float in [-.65, 2.05]: o.pave(M.noyer, Vector3(6.6, .04, z), Vector3(5.8, .12, .1), .01)
			for x: float in [3.75, 9.45]: o.pave(M.noyer, Vector3(x, .04, .7), Vector3(.1, .12, 2.7), .01)
			o.tour(M.rouge, Vector3(7.4, .008, .8), [[0, 0], [.016, .006], [.02, .02], [.014, .034], [0, .038]], 14); for k in 6: o.tour(M.inox if k % 2 else M.gris, Vector3(7.4 + al.randf_range(-.7, .6), .008, .8 + al.randf_range(-.6, .6)), [[0, 0], [.03, .008], [.042, .038], [.03, .068], [0, .076]], 18)
			m.objet("petanque", "Terrain de pétanque", Vector3(6.9, .2, .8), Vector3(3., .4, 1.8), Vector2(4.4, .7), PI / 2); arbre(o, Vector3(-4.55, 0, 1.85), 5, true); arbre(o, Vector3(9.45, 0, -4.35), 8, true); reverbere(o, Vector3(-4.6, 0, -1.6)); reverbere(o, Vector3(8.6, 0, -1.2))
		"bistrot":
			var c := Vector3(-.2, 0, -2.9); o.pave(M.noyer, c + Vector3(0, .52, 0), Vector3(4.1, 1.04, .5), .015); o.pave(M.inox, c + Vector3(0, 1.07, 0), Vector3(4.3, .06, .66), .02); o.pave(M.laiton, c + Vector3(0, .2, .33), Vector3(4., .035, .035), .015)
			for k in 7: o.pave(M.noyer, c + Vector3(-1.77 + k * .59, .58, .255), Vector3(.5, .74, .02), .008)
			for k in 4: var t := Vector3(-1.75 + k * 1.05, 0, -2.38); if k == 1 or k == 2: continue; o.tour(M.laiton, t, [[.17, 0], [.17, .02], [.03, .05], [.025, .7], [.14, .72]], 18); o.tour(M.coussinC, t, [[0, .72], [.17, .72], [.18, .76], [.15, .8], [0, .8]], 22)
			var k0 := c + Vector3(1.4, 1.1, -.02); o.pave(M.inox, k0 + Vector3(0, .2, 0), Vector3(.62, .4, .4), .03); for x: float in [-.15, .15]: o.tour(M.noir, k0 + Vector3(x, .12, .22), [[.035, 0], [.035, .05], [0, .05]], 14); o.pave(M.rouge, k0 + Vector3(0, .34, .205), Vector3(.5, .08, .01), .004)
			for k in 3: o.tour(M.faience, c + Vector3(.2 + k * .16, 1.1, .1), [[0, 0], [.03, 0], [.04, .05], [.036, .05], [.026, .008], [0, .008]], 16)
			o.tour(M.faience, c + Vector3(-1., 1.1, 0), [[0, 0], [.08, 0], [.05, .02], [.04, .1], [.17, .13], [.17, .14], [0, .13]], 26); o.tour(U.call(Color(.86, .55, .16), .4), c + Vector3(-1., 1.235, 0), [[.15, 0], [.14, .035], [0, .04]], 24)
			m.objet("comptoir", "Comptoir", c + Vector3(0, .8, -.4), Vector3(4.3, 1.9, 1.5), Vector2(-.2, -2.25), PI)
			o.pave(U.call(Color(.10, .13, .11), .7), Vector3(3.2, .5, 3.1), Vector3(.6, 1., .05), .01, 1, Basis(Vector3.RIGHT, -.16)); enseigne("MENU", Vector3(3.2, .82, 3.09), Color(.95, .92, .82), 24).rotation.x = -.16; enseigne(PLATS[partie.jourN() % 7].trim_prefix("Plat du jour : ").replace(" ", "\n"), Vector3(3.2, .5, 3.14), Color(.95, .92, .82), 16).rotation.x = -.16
		"gus":
			var c := Vector3(-1.9, 0, -3.28); o.pave(M.clair, c + Vector3(0, .88, 0), Vector3(2.7, .08, .6), .012); for x: float in [-1.2, 0., 1.2]: for z: float in [-.22, .22]: o.pave(M.clair, c + Vector3(x, .43, z), Vector3(.09, .86, .09), .008)
			o.pave(M.clair, c + Vector3(0, .22, 0), Vector3(2.5, .04, .5), .006); o.pave(M.gris, c + Vector3(1., .99, .1), Vector3(.14, .16, .3), .02); o.pave(M.inox, c + Vector3(1., 1.05, .3), Vector3(.18, .1, .05), .01); for k in 3: o.pave([M.rouge, M.menthe, M.bleu][k], c + Vector3(-.9 + k * .45, .34, 0), Vector3(.38, .22, .34), .02)
			o.pave(M.noyer, c + Vector3(-.4, .94, .05), Vector3(.9, .035, .12), .004, 1, Basis(Vector3.UP, .2)); o.pave(M.rouge, c + Vector3(.3, .95, .12), Vector3(.3, .05, .05), .015, 1, Basis(Vector3.UP, -.5)); m.objet("etabli", "Établi de Gus", c + Vector3(0, .65, 0), Vector3(2.7, 1.2, .7), Vector2(-1.9, -2.6), PI)
			Ile.barque(o, M, Vector3(-1.5, .52, -.6)); for x: float in [-2.6, -.5]: o.pave(M.clair, Vector3(x, .47, -.6), Vector3(.1, .08, 1.3), .01); for z: float in [-1.1, -.1]: o.pave(M.clair, Vector3(x, .22, z), Vector3(.08, .5, .08), .008)
			m.objet("barque", "Barque en réparation", Vector3(-1.5, .7, -.6), Vector3(3.8, .8, 1.4), Vector2(-1.5, .5), PI); for k in 5: o.pave(M.clair, Vector3(-3.9 + k * .02, .06 + k * .07, 3.2 + (k % 2) * .06), Vector3(1.8, .06, .2), .006, 1, Basis(Vector3.UP, k * .04))
		"lila":
			var c := Vector3(-1.4, 0, -3.05); o.pave(M.noyer, c + Vector3(0, .72, 0), Vector3(2.1, .06, .66), .012); for x: float in [-.95, .95]: o.pave(M.noyer, c + Vector3(x, .36, 0), Vector3(.06, .7, .6), .008)
			o.pave(M.noir, c + Vector3(-.25, .8, .02), Vector3(1., .09, .46), .02, 1, Basis(Vector3.RIGHT, .14)); for k in 8: o.pave(M.inox, c + Vector3(-.66 + k * .117, .86, .1), Vector3(.03, .02, .05), .004); o.tour([M.rouge, M.prune, M.blanc][k % 3], c + Vector3(-.66 + k * .117, .865, -.08), [[.018, 0], [.016, .02], [0, .022]], 12)
			o.pave(M.noyer, c + Vector3(.72, .8, 0), Vector3(.44, .1, .42), .015); o.tour(M.noir, c + Vector3(.7, .852, 0), [[.17, 0], [.17, .01], [0, .012]], 32); o.tour(M.coussinA, c + Vector3(.7, .863, 0), [[.055, 0], [0, .002]], 18)
			o.tour(M.inox, c + Vector3(-.25, .75, .3), [[.05, 0], [.05, .02], [.01, .03], [.01, .5], [0, .5]], 14); o.tour(M.noir, c + Vector3(-.25, 1.22, .3), [[0, 0], [.035, .01], [.045, .06], [.04, .12], [0, .14]], 18); o.pave(m.lueur(Color(.9, .06, .03), 2.), c + Vector3(.2, 1.02, -.24), Vector3(.3, .14, .08), .02); m.objet("antenne", "Studio de Radio Noyau", c + Vector3(0, .75, .05), Vector3(2.1, 1.4, .8), Vector2(-1.4, -2.35), PI)
			var a := Vector3(9.1, 0, -4.1); for x: float in [-1., 1.]: for z: float in [-1., 1.]: o.tour(M.rouge, a + Vector3(x * .42, 0, z * .42), [[.035, 0], [.02, 6.6], [0, 6.6]], 8, 1, Basis(Quaternion(Vector3.UP, Vector3(-x * .06, 1, -z * .06).normalized())))
			for k in 9: var w := .8 - k * .085; for z: float in [-.5, .5]: o.pave(M.blanc, a + Vector3(0, .5 + k * .7, z * w), Vector3(w, .03, .03), .004); o.pave(M.blanc, a + Vector3(z * w, .5 + k * .7, 0), Vector3(.03, .03, w), .004)
			o.tour(m.lueur(Color(1., .1, .05), 4.), a + Vector3(0, 6.6, 0), [[0, 0], [.09, .06], [.07, .14], [0, .17]], 16)
		"regis":
			var c := Vector3(-1.2, 0, -1.); o.pave(M.blanc, c + Vector3(0, .4, 0), Vector3(1.8, .8, 1.), .01); o.pave(U.call(Color(.55, .60, .50), .9), c + Vector3(0, .82, 0), Vector3(2., .05, 1.2), .008); o.pave(U.call(Color(.12, .30, .40), .1), c + Vector3(0, .848, .42), Vector3(1.98, .01, .34), .002); var al := RandomNumberGenerator.new(); al.seed = 5
			for k in 9: var h := al.randf_range(.1, .3); o.pave(M.blanc if k % 3 else M.gris, c + Vector3(-.8 + (k % 5) * .36, .845 + h / 2., -.4 + (k / 5) * .34), Vector3(.2, h, .18), .004)
			o.pave(m.lueur(Color(.35, .55, .75), .5), c + Vector3(.1, 1.12, .02), Vector3(.2, .56, .2), .01); for k in 14: o.tour(M.feuillage, c + Vector3(al.randf_range(-.9, .9), .845, al.randf_range(-.5, .2)), [[.004, 0], [.004, .03], [.026, .035], [0, .1]], 8)
			m.objet("plaza", "Maquette du Vautour Plaza", c + Vector3(0, .8, 0), Vector3(2., 1.3, 1.2), Vector2(-1.2, .0), PI); o.pave(M.noir, Vector3(1.9, .79, -2.6), Vector3(.5, .02, .34), .004); o.pave(M.page, Vector3(2.35, .765, -2.4), Vector3(.22, .02, .3), .002); o.tour(U.call(Color(.55, .75, .85), .05), Vector3(1.4, .755, -2.45), [[0, 0], [.05, 0], [.02, .07], [0, .1]], 6)
	o.finir(salon)
func installer() -> void: # apres les meubles : ce qui tient aux murs, et rien de cliquable qui ne serve a rien
	var o := Moule.new(430); var M: Dictionary = salon.M; var pend := ""
	match ici():
		"bistrot":
			pend = "m1"; var al := RandomNumberGenerator.new(); al.seed = 3
			for y: float in [1.35, 1.75, 2.15]:
				o.pave(M.noyer, Vector3(-.2, y, -4.08), Vector3(3.8, .03, .24), .006)
				for k in 24: var h := al.randf_range(.17, .28); var v: Material = salon.maison.teinte([Color(.08, .20, .08), Color(.40, .16, .03), Color(.55, .40, .08), Color(.35, .06, .07), Color(.20, .32, .38)][al.randi() % 5], .08); o.tour(v, Vector3(-1.98 + k * .155, y + .015, -4.08), [[0, 0], [.036, 0], [.038, h * .6], [.013, h * .78], [.013, h], [0, h]], 14)
			var st := Moule.new(431)
			for k in 12: st.pave(M.rouge if k % 2 else M.blanc, Vector3(-3.4 + k * .3, 2.42, 2.55), Vector3(.3, .025, 1.2), .004, 1, Basis(Vector3.RIGHT, .3))
			salon.accrocher("m4", st.finir(salon, false)) # le store disparait avec sa facade
			var e := enseigne("LE NOYAU", Vector3(.6, 2.5, 2.03), Color(.95, .78, .35), 70); salon.accrocher("m4", e)
		"gus":
			pend = "m1"; o.pave(M.clair, Vector3(-2.2, 1.62, -3.58), Vector3(1.9, .9, .03), .006)
			for k in 7: var x := -2.95 + k * .25; o.pave(M.noyer, Vector3(x, 1.46, -3.54), Vector3(.035, .26, .03), .01); o.pave(M.inox if k % 2 else M.gris, Vector3(x, 1.7 + (k % 3) * .04, -3.54), Vector3([.14, .05, .09][k % 3], .22 if k % 3 else .07, .025), .008)
		"regis": var e := enseigne("GROUPE VAUTOUR", Vector3(1.2, 2.5, 1.83), Color(.1, .1, .11), 60); salon.accrocher("m4", e)
		"lila": var e := enseigne("RADIO NOYAU 98.7", Vector3(-1.6, 2.42, 2.03), Color(.98, .72, .2), 46); salon.accrocher("m4", e)
	if pend != "": salon.accrocher(pend, o.finir(salon, false))
	for w: Dictionary in salon.murs.values(): w.erase("etat")
	for k: String in salon.maison.objets.keys(): if salon.maison.objets[k].has("type") and actions(k).is_empty(): salon.maison.objets.erase(k)
# ---------- la rue : la cabine et le taxi ----------
const ARRET := Vector3(7.9, 0, 9.4); var taxi: Node3D; var course := ""; var etape := ""; var patience := 0.
func rue() -> void: # devant la maison comme en ville ; appele par Maison.batir()
	var m: Maison = salon.maison; var M: Dictionary = salon.M; var o := Moule.new(440); var y := 0. if ici() != "" else -.1; var U := m.teinte
	o.pave(U.call(Color(.13, .13, .135), .95), Vector3(0, y - .05, 9.4), Vector3(60, .11, 2.6), .01); for z: float in [8.05, 10.75]: o.pave(M.pierre, Vector3(0, y, z), Vector3(60, .18, .16), .02)
	for k in 20: o.pave(M.blanc, Vector3(-28.5 + k * 3., y + .007, 9.4), Vector3(1.3, .004, .09), .001)
	var c := Vector3(9.15, 0, 6.78); var r: Material = U.call(Color(.55, .06, .05), .35); var v: StandardMaterial3D = salon.uni(Color(.75, .88, .92, .22), .05); v.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	o.pave(M.pierre, c + Vector3(0, .0, 0), Vector3(1., .1, 1.), .02); o.pave(r, c + Vector3(0, 2.3, 0), Vector3(1., .26, 1.), .03); o.pave(M.blanc, c + Vector3(0, 2.31, -.505), Vector3(.84, .15, .01), .004)
	for x: float in [-.44, .44]: for z: float in [-.44, .44]: o.pave(r, c + Vector3(x, 1.1, z), Vector3(.08, 2.2, .08), .012)
	for h: float in [.32, .95, 1.55, 2.12]: o.pave(r, c + Vector3(0, h, .44), Vector3(.84, .05, .05), .01); for x: float in [-.44, .44]: o.pave(r, c + Vector3(x, h, 0), Vector3(.05, .05, .84), .01)
	o.pave(v, c + Vector3(0, 1.2, .44), Vector3(.82, 1.85, .012), .002); for x: float in [-.44, .44]: o.pave(v, c + Vector3(x, 1.2, 0), Vector3(.012, 1.85, .82), .002)
	o.pave(M.noir, c + Vector3(0, 1.32, .33), Vector3(.3, .42, .13), .02); o.pave(M.inox, c + Vector3(.03, 1.3, .258), Vector3(.13, .16, .02), .005); o.tour(M.noir, c + Vector3(-.11, 1.2, .25), [[.03, 0], [.018, .05], [.018, .17], [.03, .22], [0, .22]], 12); o.pave(M.noyer, c + Vector3(0, .98, .33), Vector3(.6, .035, .2), .008)
	o.finir(salon).gi_mode = GeometryInstance3D.GI_MODE_DISABLED; enseigne("TÉLÉPHONE", c + Vector3(0, 2.31, -.515), Color(.45, .05, .04), 26, PI)
	m.objet("cabine", "Cabine téléphonique", c + Vector3(0, 1.2, 0), Vector3(1., 2.4, 1.), Vector2(9.1, 6.), 0.)
func fabriquer_taxi() -> Node3D: # une petite voiture ronde, couleur mirabelle ; l'avant regarde vers -X
	var n := Node3D.new(); salon.add_child(n); var o := Moule.new(441); var m: Maison = salon.maison; var M: Dictionary = salon.M; var j := m.teinte(Color(.93, .60, .09), .28); var vi := m.teinte(Color(.07, .10, .12), .06)
	o.pave(j, Vector3(0, .56, 0), Vector3(3.7, .5, 1.5), .16); o.pave(j, Vector3(.25, 1.02, 0), Vector3(2., .62, 1.34), .2); o.pave(vi, Vector3(.25, 1.06, 0), Vector3(1.7, .36, 1.36), .05); o.pave(vi, Vector3(.25, 1.06, 0), Vector3(2.02, .34, 1.12), .05); o.pave(j, Vector3(.25, 1.06, 0), Vector3(.09, .42, 1.37), .02)
	o.pave(M.inox, Vector3(-1.87, .42, 0), Vector3(.1, .13, 1.5), .04); o.pave(M.inox, Vector3(1.87, .42, 0), Vector3(.1, .13, 1.5), .04); o.pave(M.noir, Vector3(-1.84, .62, 0), Vector3(.06, .2, .7), .02); o.pave(M.blanc, Vector3(.1, 1.42, 0), Vector3(.2, .17, .56), .03)
	for z: float in [-.52, .52]: o.tour(m.lueur(Color(1., .92, .7), 1.2), Vector3(-1.82, .66, z), [[.12, 0], [.1, .04], [0, .06]], 18, 1, Basis(Vector3.BACK, PI / 2)); o.pave(m.lueur(Color(.8, .05, .03), .8), Vector3(1.84, .64, z), Vector3(.05, .12, .2), .015)
	for x: float in [-1.15, 1.15]: for z: float in [-.7, .7]: var b := Basis(Vector3.RIGHT, PI / 2); o.tour(M.noir, Vector3(x, .31, z - .1), [[0, 0], [.27, 0], [.31, .03], [.31, .17], [.27, .2], [0, .2]], 24, 1, b); o.tour(M.inox, Vector3(x, .31, z - .11), [[0, 0], [.15, 0], [.15, .22], [0, .22]], 18, 1, b)
	o.finir(n, false); for s: float in [-1., 1.]: var l := Label3D.new(); l.text = "TAXI"; l.font = Style.police(false, true); l.font_size = 26; l.pixel_size = .005; l.modulate = Color(.1, .1, .1); l.outline_size = 0; l.position = Vector3(.1 + s * .106, 1.42, 0); l.rotation.y = s * PI / 2; n.add_child(l)
	return n
func appeler_taxi(ou: String) -> void:
	if taxi: taxi.queue_free()
	course = ou; etape = "vient"; taxi = fabriquer_taxi(); taxi.position = ARRET + Vector3(24, 0. if ici() != "" else -.1, 0); partie.toast("Le taxi arrive.")
func _process(dt: float) -> void: # il arrive, attend, puis s'en va avec ou sans toi
	if taxi == null or partie.recit_ouvert and not partie.voyage or partie.systeme.visible: return
	var x := taxi.position.x - ARRET.x; var nom_ := adresse(course)
	match etape:
		"vient":
			taxi.position.x -= minf(x, dt * clampf(x * 1.5, .8, 11.)); if x < .06: etape = "la"; patience = 0.; partie.son("sonnette", -16.); partie.enfiler("chemin", nom_)
		"la":
			var parti: bool = partie.occupe() and partie.act.nom == nom_; var voulu: bool = partie.act.get("nom", "") == nom_ or partie.file.any(func(e: Dictionary) -> bool: return e.nom == nom_)
			patience = 0. if voulu else patience + dt; if parti or patience > 5.: etape = "part"; if not parti: partie.toast("Le taxi repart sans toi.")
		"part":
			taxi.position.x -= dt * clampf(-x * 1.5 + 1., 1., 11.); if x < -30.: taxi.queue_free(); taxi = null
# ---------- la carte ----------
var voile := ColorRect.new(); var plan_: Plan_; var note := Label.new()
class Plan_ extends Control: # dessin de la ville, en fractions de sa taille
	const COTE := [Vector2(0, .92), Vector2(.12, .88), Vector2(.24, .93), Vector2(.36, .86), Vector2(.50, .90), Vector2(.62, .87), Vector2(.72, .92), Vector2(.80, .80), Vector2(.93, .76), Vector2(.965, .60), Vector2(.955, .42), Vector2(.90, .30), Vector2(.91, .14), Vector2(.86, 0)]
	const RUES := [[Vector2(.15, .40), Vector2(.17, .60), Vector2(.27, .60), Vector2(.40, .54), Vector2(.60, .52), Vector2(.86, .54)], [Vector2(.40, .54), Vector2(.43, .32), Vector2(.52, .20), Vector2(.62, .17)], [Vector2(.40, .54), Vector2(.47, .72), Vector2(.57, .76), Vector2(.72, .76), Vector2(.86, .54)], [Vector2(.0, .34), Vector2(.15, .40), Vector2(.28, .30), Vector2(.43, .32)]]
	func p(q: Vector2) -> Vector2: return q * size
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("7fa9ad")); for k in 40: var q := p(Vector2(fmod(k * .377, 1.), .8 + fmod(k * .131, .2))); draw_arc(q, 7., PI * 1.15, PI * 1.85, 8, Color(1, 1, 1, .3), 1.5, true)
		var t := PackedVector2Array([Vector2.ZERO]); for q: Vector2 in COTE: t.append(p(q))
		draw_colored_polygon(t, Color("e9dcb4")); var c := PackedVector2Array(); for q: Vector2 in COTE: c.append(p(q))
		draw_polyline(c, Color("f8f0d8"), 9., true); draw_polyline(c, Color("a98d57"), 2., true)
		for r: Array in RUES:
			var l := PackedVector2Array(); for q: Vector2 in r: l.append(p(q))
			draw_polyline(l, Color("c9b27c"), 15., true); draw_polyline(l, Color("fbf5e6"), 11., true); for q in l: draw_circle(q, 5.5, Color("fbf5e6"), true, -1., true)
		var al := RandomNumberGenerator.new(); al.seed = 14
		for k in 150: # toits et arbres, hors des rues
			var q := p(Vector2(al.randf_range(.02, .92), al.randf_range(.03, .84))); var pres := false
			for r: Array in RUES: for i in r.size() - 1: if Geometry2D.get_closest_point_to_segment(q, p(r[i]), p(r[i + 1])).distance_to(q) < 19.: pres = true
			if pres or not Geometry2D.is_point_in_polygon(q + Vector2(14, 14), t): continue
			if k % 3 == 0: draw_circle(q, al.randf_range(5., 9.), Color("8fa66b"), true, -1., true)
			else: var b := Vector2(al.randf_range(13., 24.), al.randf_range(10., 15.)); draw_rect(Rect2(q - b / 2. + Vector2(1.5, 2.), b), Color(.3, .2, .1, .22)); draw_rect(Rect2(q - b / 2., b), [Color("c4785a"), Color("a9614a"), Color("8b8f95")][k % 3]); draw_line(q - Vector2(b.x / 2., 0), q + Vector2(b.x / 2., 0), Color(1, 1, 1, .25), 1.)
		var f := p(Vector2(.965, .90)); draw_circle(f, 15., Color("8a7a66"), true, -1., true); for k in 4: draw_circle(f, 11. - k * 2.6, [Color.WHITE, Color("b8432f"), Color.WHITE, Color("efa92f")][k], true, -1., true) # le phare
func _ready() -> void:
	layer = 4; visible = false; voile.theme = Style.theme(); voile.color = Color(.05, .04, .02, .5); voile.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(voile); voile.gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed: fermer())
	var cc := CenterContainer.new(); cc.set_anchors_preset(Control.PRESET_FULL_RECT); cc.mouse_filter = Control.MOUSE_FILTER_IGNORE; voile.add_child(cc); var pa := PanelContainer.new(); pa.add_theme_stylebox_override("panel", Style.papier(16)); cc.add_child(pa)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); pa.add_child(v); var h := HBoxContainer.new(); v.add_child(h); var t := Style.etiquette("Port-Mirabelle", "Titre", 26); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(t); var x := partie.touche("Fermer", fermer); Style.poser_icone(x, "croix"); h.add_child(x)
	plan_ = Plan_.new(); plan_.custom_minimum_size = Vector2(940, 400 if Mobile.actif() else 480); plan_.clip_contents = true; v.add_child(plan_); note.theme_type_variation = "Pale"; v.add_child(note)
func ouvrir() -> void:
	if visible or partie.bloque() or partie.sur_ile() or partie.amenager.visible: return
	if partie.travaille(): partie.toast("Pas question de filer avant la fin du service."); return
	salon.causerie.fermer(); partie.menu.visible = false; remplir(); visible = true
func fermer() -> void: visible = false
func remplir() -> void:
	for c in plan_.get_children(): plan_.remove_child(c); c.queue_free()
	epingle("Chez toi", "maison", Vector2(.13, .24), "Tu es ici" if ici() == "" else "Rentrer · %d min" % LIEUX[ici()].trajet, ici() == "", choisir.bind(""))
	for ou: String in LIEUX: epingle(LIEUX[ou].nom, LIEUX[ou].icone, LIEUX[ou].pin, etat(ou), ou == ici() or ferme(ou) != "", choisir.bind(ou), ou == ici())
	var l: Array = salon.visites.parmi(["ici", "vient", "porte"]) if ici() == "" else []; note.text = "Choisis où aller." if l.is_empty() else "Si tu sors, %s rentrera de son côté." % " et ".join(l.map(nom)).replace("Régis Vautour", "Régis") if l.size() == 1 else "Si tu sors, tes visiteurs rentreront chez eux."
func epingle(t: String, ic: String, ou: Vector2, sous: String, non: bool, f: Callable, la := false) -> void:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 1); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; var b := partie.outil_(t, ic, f); b.disabled = non; b.add_theme_font_size_override("font_size", 16); b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; if la: b.theme_type_variation = "Actif"
	v.add_child(b); var l := Style.etiquette(sous, "", 13); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; l.add_theme_stylebox_override("normal", Style.cadre(Color(Style.PAPIER, .94), Style.LAITON, 5, 6, 1, 0)); v.add_child(l); plan_.add_child(v)
	var m := v.get_combined_minimum_size(); v.size = m; v.position = (ou * plan_.custom_minimum_size - m / 2.).clamp(Vector2(6, 6), plan_.custom_minimum_size - m - Vector2(6, 6))
func _unhandled_input(e: InputEvent) -> void: if visible and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE: get_viewport().set_input_as_handled(); fermer()
