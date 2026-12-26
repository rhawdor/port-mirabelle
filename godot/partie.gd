class_name Partie extends CanvasLayer
# Regles du jeu : horloge, besoins, actions, travail, factures, missions. 1 seconde = 1 minute de jeu a vitesse normale
const BESOINS := {faim = ["Faim", .09], energie = ["Énergie", .075], vessie = ["Vessie", .14], hygiene = ["Hygiène", .07], confort = ["Confort", .07], fun = ["Fun", .07], social = ["Social", .05], decor = ["Cadre", 0.]}
const COMP := {cuisine = "Cuisine", mecanique = "Mécanique", charisme = "Charisme"}
const SEUILS := [0, 120, 300, 560, 900, 1400]
const METIERS := {
	gazette = {nom = "La Gazette", comp = "charisme", h = [9, 15], rangs = ["Distribution des journaux", "Pige locale", "Grand reportage", "Rédaction en chef"], paie = [70, 110, 175, 270]},
	port = {nom = "Atelier du port", comp = "mecanique", h = [7, 14], rangs = ["Balayage des quais", "Graissage", "Réparation navale", "Direction d’atelier"], paie = [80, 120, 180, 265]},
	bistrot = {nom = "Bistrot Le Noyau", comp = "cuisine", h = [15, 22], rangs = ["Plonge", "Commis de cuisine", "Second de cuisine", "Chef du bistrot"], paie = [68, 112, 185, 285]}}
const EXIGENCES := [[1, 0, 0], [2, 1, 35], [4, 2, 50]] # pour monter : niveau, nombre d'amis, amitie requise
const PANNES := {douche = .07, wc = .05, lavabo = .02, gaziniere = .04}
const LIBRE := {faim = ["frigo", "Grignoter des restes"], vessie = ["wc", "Utiliser les toilettes"], energie = ["canape", "Se détendre"], confort = ["canape", "Se détendre"], hygiene = ["lavabo", "Se rafraîchir"], fun = ["biblio", "Lire un roman de gare"]}
const JOURS := ["Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi", "Dimanche"]
const AIDE_MOBILE := "Toucher : agir, parler, marcher\nGarder le doigt posé : voir le nom\nGlisser : déplacer la vue\nDeux doigts : pincer pour zoomer, pivoter pour tourner\nMe suivre : ramener la vue sur ton personnage\nAménager : meubles, murs, portes, papiers peints, sols\nLa cabine, dans la rue : un taxi pour la place, le bistrot, les voisins\nLe chemin du port, au portail : travail, balades"
const AIDE := "Clic : agir, parler, marcher\nZQSD, flèches ou glisser : déplacer la vue\nA et E, ou clic droit glissé : tourner\nMolette, pincer, ou R et F : zoomer\nC : suivre ton personnage\nEspace : pause     1, 2, 3 : vitesse     Échap : menu\nAménager : meubles, murs, portes, papiers peints, sols\nLa cabine, dans la rue (ou V) : un taxi pour la place, le bistrot, les voisins\nLe chemin du port, au portail : travail, balades"
const PUBS := ["Une publicité : « Vautour Plaza, votre futur vous surplombe. »", "Une facture d’eau de 1987. Odette l’avait encadrée.", "Un catalogue de nains de jardin, page 12 cornée.", "Rien. Même les factures ont pitié."]
const LETTRE := [["", "« Si tu lis ceci, c’est que je suis partie un peu vite. Ne t’inquiète pas. Enfin, pas tout de suite. »"], ["", "« Mange quelque chose, prends une douche, fais la connaissance de Gus. Et surtout : ne vends JAMAIS la maison à Vautour. Odette »"], ["Toi", "Vautour ? Ça ne sent pas bon. À moins que ce soit moi. Quinze heures de bus, quand même."]]
const INTRO := [["", "Port-Mirabelle, terminus du bus. Trois rues, un phare éteint, et des mirabelles partout."], ["", "Ta grand-tante Odette t’a confié sa maison. Puis elle a disparu, il y a trois semaines, sans prévenir personne."], ["Toi", "Bon. Une maison gratuite, une tante évaporée, et des voisins déjà installés au salon. Commençons par la boîte aux lettres."]]
static var MISSIONS: Array = DEBUT + Histoire.MISSIONS + Chapitre2.MISSIONS + Chapitre3.MISSIONS
static var CH2: int = DEBUT.size() + Histoire.MISSIONS.size() # premiere mission du chapitre deux
static var CH3: int = CH2 + Chapitre2.MISSIONS.size()
const DOMICILE := ["maison", "meubles", "casse", "flaques", "traces", "mieux"] # ce qui appartient a une maison, et reste sur place quand on prend le bateau
const DEBUT := [
	{id = "lettre", titre = "Une lettre au soleil", buts = ["Lire la lettre dans la boîte aux lettres du jardin"]},
	{id = "reprendre", titre = "Reprendre forme humaine", buts = ["Manger quelque chose", "Prendre une douche"], fin = [["Toi", "Propre, le ventre plein, et une poignée de florins. Le frigo se vide et les factures vont tomber."], ["Toi", "Il me faut un travail. Le téléphone d’Odette marche encore."]]},
	{id = "emploi", titre = "Gagner sa croûte", buts = ["Trouver un emploi au téléphone"]},
	{id = "gus", titre = "Le voisin ronchon", buts = ["Atteindre 35 d’amitié avec Gus", "Lui parler d’Odette"], prime = 120, fin = [["Gus", "Tiens. Elle m’avait confié cette enveloppe pour toi. Dépense pas tout en clous."], ["Régis Vautour", "Pardonnez l’intrusion. Odette me doit 450 florins de « taxe de vue sur mer ». Sans paiement, cette maison devient un parking à trottinettes."], ["Régis Vautour", "Vous avez cinq jours. Avec un peu de charisme, on pourrait presque s’entendre."]]},
	{id = "taxe", titre = "La taxe Vautour", buts = ["Payer Régis, ou négocier (charisme niveau 2)"], fin = [["", "Vautour s’éloigne en sifflotant. Au village, on commence à parler de toi."], ["", "Lila t’observe du coin de l’œil. Elle ne se confie qu’aux gens qui ont fait leurs preuves ici."]]},
	{id = "promo", titre = "Faire ses preuves", buts = ["Obtenir une promotion : bon moral au travail et compétence du métier"], prime = 60, fin = [["Lila", "Une promotion ? Alors c’est officiel, tu restes. Tant mieux : la nuit, je capte quelque chose de bizarre."], ["Lila", "Je te raconterai ça chez toi. Mais pas dans ce décor, on dirait une salle d’attente. Arrange un peu la maison !"]]}]
var salon: Node3D; var P := neuve(); var file: Array[Dictionary] = []; var act := {}; var vitesse := 1; var oisif := 0.; var simule := false; var actif := true; var journal := []; var etapes := Etapes.new(self); var caractere := Caractere.new(self); var relations := Relations.new(self); var imprevus := Imprevus.new(self); var jeux := Jeux.new(self); var defi := Defi.new(self); var envies := Envies.new(self); var foyer := Foyer.new(self); var saisons := Saisons.new(self); var service := Service.new(self); var chat: Chat; var carte := Carte.new() # etapes : aller, prendre, s'asseoir, laisser
static func neuve() -> Dictionary: return {t = 600., m = 0, f = {}, b = {faim = 34., energie = 58., vessie = 38., hygiene = 22., confort = 30., fun = 45., social = 34., decor = 50.}, comp = {cuisine = 0., mecanique = 0., charisme = 0.}, argent = 60, job = {}, facture = {}, jour = 0, casse = {}, flaques = {}, vaisselle = 0, traces = [], main = {}, plat = 0., jeune = 0., pos = [], meubles = Meubles.depart(), maison = Plan.neuf(), deco = 1, mieux = {}, uid = 0, feu = {}, vis = {}, lieu = "port", ailleurs = {}, sortie = {}, traits = [], liens = {entre = {}, froid = {}, coeur = {}, couple = "", jour = {}}, imprevu = {}, defi = 1, envies = {l = [], pts = 0, total = 0, av = [], serie = 0, jour = -1, vus = []}, foyer = {avec = "", ile = 0, t = 0., marie = 0, faim = 70., tendre = 90., menage = -1, paie = -1}, chat = {}} # ailleurs : l'autre maison, telle qu'on l'a laissee ; sortie : voir ville.gd
func lire(o: Variant) -> void: # une sauvegarde incomplete garde les valeurs de depart
	if o is Dictionary: for k: String in P: if o.has(k):
		if P[k] is Dictionary and o[k] is Dictionary: P[k].merge(o[k], true)
		elif typeof(o[k]) in [TYPE_INT, TYPE_FLOAT] and typeof(P[k]) in [TYPE_INT, TYPE_FLOAT]: P[k] = type_convert(o[k], typeof(P[k]))
		elif typeof(o[k]) == typeof(P[k]): P[k] = o[k]
	if o is Dictionary and not o.has("deco") and o.get("meubles") is Array: P.meubles = Meubles.depart() + o.meubles # partie d'avant l'editeur de maison
	Etapes.convertir(P, o is Dictionary and not o.has("traces"))
func rel() -> Dictionary: return salon.causerie.S.rel if not simule else P.f.get_or_add("amities", {})
func sur_ile() -> bool: return P.lieu == "ile"
func en_ville() -> bool: return not P.sortie.is_empty() # hors de chez soi : voir ville.gd
static func changer_lieu(Q: Dictionary, ou: String) -> void: # echange les deux maisons
	if Q.lieu == ou: return
	var neuf: bool = Q.ailleurs.is_empty(); var la: Dictionary = Ile.depart() if neuf else Q.ailleurs; var ici := {}
	for k: String in DOMICILE: ici[k] = Q[k]; Q[k] = la.get(k, {}) # tout est present dans une maison rangee ici
	Q.ailleurs = ici; Q.lieu = ou; Q.main = {}; Q.feu = {}; Q.pos = [Maison.PORTAIL.x - .5, Maison.PORTAIL.y - .2]; Q.f.station = 0
	for id: String in Q.vis.get("qui", {}): Q.vis.qui[id].ou = "" # chacun rentre chez soi
	if neuf: Q.b.decor = minf(Q.b.decor, 45.) # le Cadre du port ne suit pas dans la valise
	if neuf and Q.vis.has("qui"): Q.vis.qui.odette = {ou = "ici", fin = Q.t + 180., motif = "cafe", revoir = 0.} # elle attend devant la maison
var voyage := false
func voyager(ou: String) -> void: # le monde est rebati a l'arrivee, depuis la sauvegarde
	if simule: changer_lieu(P, ou); return
	if voyage: return
	var Q := P.duplicate(true); changer_lieu(Q, ou); demenager(Q, "En mer", "Cap sur l’île de la Quetsche…" if ou == "ile" else "Cap sur Port-Mirabelle…")
func demenager(Q: Dictionary, nom: String, texte: String) -> void: # sauve la partie Q, puis rebatit le monde d'apres elle
	salon.causerie.S.p = Q; salon.causerie.sauver_partie(); voyage = true
	recit_ouvert = true; voile.visible = true; voile.color.a = 1.; rn.visible = true; rn.text = nom; rt.text = texte; for b: Button in voile.find_children("*", "Button", true, false): b.visible = false
	for k in 3: await get_tree().process_frame
	systeme.partir("res://salon.tscn")
func sauver() -> void: if not simule and not voyage: P.pos = [salon.joueur.position.x, salon.joueur.position.z] if not occupe() and salon.bal_ == null else P.pos; salon.causerie.S.p = P; salon.causerie.sauver_partie()
func heure() -> float: return fmod(P.t / 60., 24.)
func jourN() -> int: return int(P.t / 1440.)
func weekend() -> bool: return jourN() % 7 > 4
func niv(c: String) -> int:
	var n := 0; while n < 5 and P.comp[c] >= SEUILS[n + 1]: n += 1
	return n
func ajouter(k: String, n: float) -> void: P.b[k] = clampf(P.b[k] + n, 0., 100.)
func progres(c: String) -> float: # part du chemin faite vers le niveau suivant
	var n := niv(c); return 1. if n >= 5 else clampf((P.comp[c] - SEUILS[n]) / float(SEUILS[n + 1] - SEUILS[n]), 0., 1.)
func humeur() -> float:
	var s := 0.; var m := 100.; var bas := 0
	for v: float in P.b.values(): s += v; m = minf(m, v); bas += 1 if v < 20. else 0
	return clampf(s / 8. * .75 + m * .25 - bas * 4. + caractere.moral() + foyer.moral(), 0., 100.)
func son(n: String, vol := -10.) -> void: if not simule: salon.bruit(n, Vector3.INF, vol)
var feu: Dictionary:
	get: return P.feu
func gagner(n: int, t: String) -> void: P.argent += n; envies.gagne(n); son("argent", -13.); toast("%s : +%d ƒ" % [t, n], true)
func mission() -> String: return MISSIONS[P.m].id if P.m < MISSIONS.size() else ""
static func lieu_de(id: String) -> String: # ou se joue cette mission ; vide : partout
	for m: Dictionary in MISSIONS: if m.id == id: return m.get("lieu", "")
	return ""
func occupe() -> bool: return act.get("etat", "") == "faire"
func travaille() -> bool: return occupe() and act.nom == "Travailler"
func progresser(c: String, n: float) -> void:
	var a := niv(c); P.comp[c] += n * (.45 + humeur() / 125.) * caractere.talent(c) * (1.33 if envies.a("memoire") else 1.)
	if niv(c) > a: son("niveau"); toast("%s niveau %d !" % [COMP[c], niv(c)], true)
# ---------- ce que propose chaque objet ----------
func A(nom: String, dur: float, b := {}, plus := {}) -> Dictionary: var d := {nom = nom, dur = dur, b = b, pose = "agir", cout = 0, si = ""}; d.merge(plus, true); return d
func modele(id: String) -> String: # le modele exact de cet objet : une version superieure sert mieux
	if simule or not is_inside_tree(): return id
	return salon.maison.objets.get(id, {}).get("type", id)
func gamme(id: String) -> int: return Meubles.niveau(modele(id))
func role(id: String) -> String: # a quoi sert un objet, quel que soit son exemplaire
	if id.begins_with("m_"): for m: Dictionary in P.meubles: if int(m.u) == int(id.substr(2)): return Meubles.role(m.id)
	return "" if id.begins_with("m_") else id
func actions(id: String) -> Array: # ce que l'objet propose, moins ce que le moral ou le ciel interdisent
	var l := proposees(id); var q := "" if P.casse.has(id) else saisons.refus(role(id) if role(id) != "" else modele(id))
	for a: Dictionary in l: if a.si == "": a.si = defi.refus(a); if a.si == "" and q != "" and not a.nom.begins_with("Creuser") and not a.nom.begins_with("Choisir") and not a.nom.begins_with("Récolter"): a.si = q
	return l
func proposees(id: String) -> Array:
	if en_ville() and id != "portail": return ville.actions(id)
	var l := []; var quoi := role(id)
	if P.casse.has(id):
		l.append(A("Réparer", 50, {fun = -6, hygiene = -10}, {comp = ["mecanique", 1.], fin = reparer.bind(id)})); l.append(A("Faire venir Gus", 8, {}, {cout = 55, pose = "debout", fin = func() -> void: P.casse.erase(id); toast("Gus grogne, frappe un coup sec, et ça remarche.")})); return l
	if id.begins_with("flaque_"): return [A("Éponger", 15, {fun = -3}, {fin = func() -> void: P.flaques.erase(id.substr(7)); decors()})]
	if id.begins_with("trace_"): return etapes.actions(id)
	if id == "chat": return Chat.actions(self)
	if id == "feu": return [A("Éteindre les flammes", 9, {energie = -6, hygiene = -12}, {fin = eteindre.bind("Le feu est éteint. La cuisine sent le caramel et la honte.")})]
	if quoi == "":
		for m: Dictionary in P.meubles: if int(m.u) == int(id.substr(2)): return jeux.potager(int(m.u)) if m.id == "potager" else meuble(m.id)
		return []
	match quoi:
		"chemin": l = chemin_du_port() if sur_ile() or simule else chemin_du_port() + ville.trajets()
		"cabine": l = ville.cabine()
		"quetschier":
			var si: String = "" if P.f.get("quetsches", 0) <= P.t else "les fruits repoussent"
			l = [A("Cueillir et vendre les quetsches", 75, {energie = -9, hygiene = -14, fun = -6}, {pose = "cueillir", si = si, fin = func() -> void: P.f.quetsches = P.t + 2400; gagner(45, "Un cageot de quetsches vendu")}), A("Manger des quetsches", 12, {faim = 22}, {pose = "cueillir", si = si, fin = func() -> void: P.f.quetsches = P.t + 600; P.f.mange = 1})]
			if mission() == "lentille" and not P.f.has("eclat"): l.append(A("Creuser entre les racines", 45, {energie = -16, hygiene = -34, fun = 5}, {si = "" if P.b.energie >= 25. else "trop de fatigue", fin = func() -> void: recit(Chapitre2.ECLAT, func() -> void: P.f.eclat = 1)}))
			if mission() == "tarte" and not P.f.has("quetsches_t"): l.append(A("Choisir des quetsches pour la tarte", 20, {fun = 4, hygiene = -4}, {pose = "cueillir", fin = func() -> void: P.f.quetsches_t = 1; toast("Les plus belles quetsches de l’île. Le vent avait déjà fait le tri.", true)}))
		"phare_ile":
			if mission() == "feu" and not P.f.has("montee"): l.append(A("Monter la lentille", 120, {energie = -20, hygiene = -16, fun = 10}, {pose = "absent", comp = ["mecanique", .8], si = "" if niv("mecanique") >= 3 else "mécanique niveau 3", fin = func() -> void: P.f.montee = 1; toast("La lentille est en place. Elle attend la nuit.", true)}))
			elif mission() == "feu" and not P.f.has("feu_ile"): l.append(A("Allumer le phare", 60, {fun = 40, social = 30}, {pose = "absent", si = "il faut d’abord prévenir Lila" if not P.f.has("annonce") else ("" if heure() >= 21. or heure() < 4. else "la nuit, de 21 h à 4 h"), fin = func() -> void: recit(Chapitre2.FEU, func() -> void: P.f.feu_ile = 1)}))
			l.append(A("Regarder l’horizon de là-haut", 45, {fun = 30, energie = -8}, {pose = "absent", fin = func() -> void: toast(["Cent six marches. Tu les as toutes senties.", "On voit Port-Mirabelle. Quelqu’un a laissé la cuisine allumée.", "Un cargo passe, très loin. Tu lui fais signe quand même."].pick_random())}))
		"lit": l = [A("Dormir", [480, 400, 330][gamme(id)] * (.75 if P.mieux.has("literie") else 1.) * (.75 if envies.a("sommeil") else 1.), {energie = 104, confort = [60, 85, 100][gamme(id)], fun = [0, 6, 20][gamme(id)]}, {pose = "couche", plein = "energie"}.merged({fin = func() -> void: P.f.nuit_ile = 1} if sur_ile() else {})), A("Faire la sieste", 90, {energie = 35, confort = 25}, {pose = "couche"})]
		"biblio": l = [A("Étudier la mécanique", 60, {fun = -5}, {comp = ["mecanique", 1.], pose = "lire", trajet = "lire"}), A("Étudier la cuisine", 60, {fun = -4}, {comp = ["cuisine", 1.], pose = "lire", trajet = "lire"}), A("Lire un roman de gare", 50, {fun = 42}, {pose = "lire", trajet = "lire"})] + ([A("Chercher le journal du gardien", 20, {fun = 8}, {pose = "agir", fin = func() -> void: recit(Chapitre2.JOURNAL, func() -> void: P.f.journal = 1)})] if mission() == "journal" and sur_ile() and not P.f.has("journal") else []) + ([A("Reposer le livre", 2, {}, {pose = "porter", outil = "livre"})] if file_dit("Reposer le livre") else [])
		"douche": l = [A("Prendre une douche", [25, 16, 10][gamme(id)], {hygiene = 110, confort = [0, 18, 40][gamme(id)], fun = [0, 0, 14][gamme(id)]}, {pose = "laver", fin = func() -> void: P.f.douche = 1})]
		"wc": l = [A("Utiliser les toilettes", 7, {vessie = 110}, {pose = "assis"})]
		"lavabo": l = [A("Se parler avec assurance", 60, {fun = -6}, {comp = ["charisme", 1.], pose = "parler"}), A("Se rafraîchir", 10, {hygiene = 28})]
		"frigo": l = [A("Grignoter des restes", 15, {faim = [45, 66][gamme(id)]}, {cout = 6, fin = mange, trajet = "manger", plat = "Restes"})] + ([A("Finir la soupe de Gus", 15, {faim = 60, fun = 5}, {trajet = "manger", plat = "Soupe de Gus", fin = func() -> void: P.f.soupe = P.t + 1080; mange()})] if P.argent < 14 and P.f.get("soupe", 0) <= P.t else [])
		"gaziniere": l = [] if not feu.is_empty() else [A("Cuisiner un bon plat", [45, 32, 22][gamme(id)], {}, {cout = 14, comp = ["cuisine", .8], fin = cuisiner})] + fourneaux()
		"chaise":
			l.append(A("S’asseoir un moment", 25, {confort = 35}, {pose = "assis", si = "déjà pris" if not simule and etapes.occupe(id) else ""}))
		"evier": if not etapes.sales().is_empty(): l = [etapes.tout()]
		"bureau": l = [A("Écrire un article", 120, {fun = -20, confort = -8, energie = -6}, {comp = ["charisme", .3], pose = "assis", geste = "taper", si = "" if P.f.get("article", 0) <= P.t else "un article par jour", fin = func() -> void: P.f.article = P.t + 1080; gagner(28 + niv("charisme") * 12, "Article vendu")})]
		"canape": l = [A("Se détendre", [40, 28][gamme(id)], {confort = [80, 100][gamme(id)], fun = [20, 30][gamme(id)], energie = 8}, {pose = "assis"})]
		"fauteuil": l = [A("S’affaler avec style", 40, {confort = 90, fun = 15, energie = 8}, {pose = "assis", si = "déjà pris" if not simule and etapes.occupe(id) else ""})]
		"lampe": l = [A("Éteindre les lampes" if not simule and salon.allume else "Allumer les lampes", 1, {}, {fin = func() -> void: if not simule: salon.eclairer(not salon.allume)})]
		"radio": l = radio()
		"telephone":
			if P.job.is_empty():
				for k: String in METIERS: var M: Dictionary = METIERS[k]; l.append(A("Postuler : %s, %d h à %d h, %d ƒ" % [M.nom, M.h[0], M.h[1], M.paie[0]], 10, {}, {pose = "parler", fin = embaucher.bind(k)}))
			else: l.append(A("Partir travailler", 1, {}, {si = peut_partir(), fin = partir})); l.append(A("Démissionner", 5, {}, {pose = "parler", fin = func() -> void: P.job = {}; toast("Démission envoyée.")}))
			l.append(A("Appeler un proche", 25, {social = 42}, {cout = 4, pose = "parler"})); if not simule: l.append_array(salon.visites.appels()); if P.chat.is_empty() and P.m >= 3 and not en_ville(): l.append(A("Adopter un chat", 6, {}, {pose = "parler", si = "il te manque %d ƒ" % (Chat.PRIX - P.argent) if P.argent < Chat.PRIX else "", fin = Chat.adopter.bind(self)}))
		"boite":
			if not P.f.has("lettre"): l.append(A("Lire la lettre d’Odette", 3, {}, {pose = "lire", outil = "papier", fin = func() -> void: recit(LETTRE, func() -> void: P.f.lettre = 1)}))
			else:
				if mission() == "carte" and not sur_ile(): l.append(A("Lire la carte postale", 3, {}, {pose = "lire", outil = "papier", fin = func() -> void: recit(Chapitre2.CARTE, func() -> void: P.f.carte = 1)}))
				if not P.facture.is_empty(): l.append(A("Payer les factures (%d ƒ)" % P.facture.montant, 5, {}, {cout = int(P.facture.montant), fin = func() -> void: toast("Factures réglées."); P.facture = {}}))
				l.append(A("Relever le courrier", 3, {fun = 1}, {pose = "lire", outil = "papier", fin = func() -> void: toast(PUBS.pick_random())}))
		"mirabellier": var si: String = "" if P.f.get("cueilli", 0) <= P.t else "les fruits repoussent"; l = [A("Cueillir et vendre les fruits", 75, {energie = -9, hygiene = -14, fun = -6}, {pose = "cueillir", si = si, fin = func() -> void: P.f.cueilli = P.t + 2400; gagner(35, "Un panier de mirabelles vendu")}), A("Manger des mirabelles", 12, {faim = 22}, {pose = "cueillir", si = si, fin = func() -> void: P.f.cueilli = P.t + 600; P.f.mange = 1})] + ([A("Creuser entre les racines", 45, {energie = -16, hygiene = -34, fun = 5}, {si = "" if P.b.energie >= 25. else "trop de fatigue", fin = func() -> void: P.f.coffret = 1; recit(Histoire.COFFRET)})] if mission() == "arbre" and not P.f.has("coffret") else []) + ([A("Choisir des mirabelles pour la tarte", 20, {fun = 4, hygiene = -4}, {pose = "cueillir", fin = func() -> void: P.f.mirabelles_t = 1; toast("Un plein bol de mirabelles. Tu n’en as presque pas mangé.", true)})] if mission() == "tarte" and not P.f.has("mirabelles_t") else [])
		"portail": if not P.job.is_empty(): l = [A("Travailler", maxf(60., (METIERS[P.job.id].h[1] - heure()) * 60.), {energie = -14, fun = -4, hygiene = -10, social = 30, confort = 4, vessie = 46, faim = 16}, {pose = "absent", fin = fin_service})]
	return l + caractere.plus(quoi)
func chemin_du_port() -> Array:
	var l := []; var h := heure()
	if not P.job.is_empty(): l.append(A("Partir travailler", 1, {}, {si = peut_partir(), fin = partir}))
	if P.f.has("bateau"):
		if sur_ile(): l.append(A("Prendre le bateau pour Port-Mirabelle", 60, {energie = -4, fun = 8}, {pose = "absent", fin = voyager.bind("port")}))
		else: l.append(A("Embarquer pour l’île", 60, {energie = -4, fun = 8}, {pose = "absent", fin = voyager.bind("ile") if not P.ailleurs.is_empty() else func() -> void: recit(Chapitre2.TRAVERSEE, voyager.bind("ile"))}))
	if P.f.has("cle") and not P.f.has("phare"): l.append(A("Monter au phare", 90, {energie = -8, fun = 20}, {pose = "absent", si = "" if h >= 21. or h < 4. else "la nuit, de 21 h à 4 h", fin = func() -> void: recit(Histoire.PHARE, func() -> void: P.f.phare = 1)}))
	if P.f.get("atelier", 0) == -1: l.append(A("Aider Gus à l’atelier", 120, {social = 24, hygiene = -24, energie = -14}, {pose = "absent", comp = ["mecanique", .8], fin = func() -> void: P.f.atelier = P.t + 1080; rel().gus = mini(100, rel().gus + 8); gagner(40, "Gus te paie ta part, amitié +8")}))
	if P.f.has("canne"): l.append(A("Pêcher au bout du ponton" if sur_ile() else "Pêcher au bout du quai", 60, {fun = 26, energie = -6, confort = -6, hygiene = -6}, {pose = "absent", fin = pecher}))
	if not sur_ile(): l.append_array(quai())
	if sur_ile(): l.append(A("Faire le tour de l’île", 45, {fun = 34, social = 8, energie = -8, confort = -4}, {pose = "absent", fin = func() -> void: toast(["Vingt minutes. Tu as fait le tour, puis tu l’as refait dans l’autre sens.", "Le goéland de la traversée habite ici. Il ne t’a pas dit bonjour.", "Sur un rocher, deux initiales gravées : O et B.", "La marée a déposé une bouteille. Vide. Tu as quand même vérifié."].pick_random())})); return l
	l.append(A("Se promener sur le port", 60, {fun = 32, social = 22, energie = -8, confort = -6}, {pose = "absent", fin = func() -> void: toast(["Les mouettes t’ont suivi jusqu’au bout de la digue.", "Le vieux bus attend au terminus. Il attend toujours.", "Quelqu’un a peint « Vive Odette » sur le quai.", "Un pêcheur t’explique la mer pendant une heure. Elle est grande."].pick_random())})); return l
func quai() -> Array: # ce qui se passe du cote de la conserverie
	var l := []; var h := heure(); var m := mission(); var soir := "" if h >= 20. else "de 20 h à minuit"
	if m == "bateau_nord" and not P.f.has("venu"): l.append(A("Attendre le premier bateau", 60, {fun = 6, confort = -8}, {pose = "absent", si = "" if h >= 6. and h < 11. else "de 6 h à 11 h", fin = func() -> void: recit(Chapitre3.ARRIVEE, debarquer)}))
	if m == "quai" and P.f.has("quai") and int(P.f.get("deblai", 0)) < 3: l.append(A("Déblayer le quai (%d sur 3)" % (int(P.f.get("deblai", 0)) + 1), 90, {energie = -22, hygiene = -26, social = 12}, {pose = "absent", comp = ["mecanique", .5], si = "" if P.b.energie >= 30. else "trop de fatigue", fin = deblayer}))
	if m == "bal": l.append(A("Descendre au bal", 120, {fun = 60, social = 60, energie = -14}, {pose = "absent", si = "il te faut quelqu’un pour ouvrir le bal" if not P.f.has("cavalier") else soir, fin = func() -> void: recit(Chapitre3.OUVERTURE + Chapitre3.DANSE[P.f.cavalier] + Chapitre3.MINUIT, func() -> void: P.f.bal = 1)}))
	if P.f.has("bal"): l.append(A("Danser sur le quai", 90, {fun = 60, social = 45, energie = -14, hygiene = -8}, {pose = "absent", si = soir if jourN() % 7 == 5 else "le samedi soir", fin = func() -> void: toast(["Un, deux, trois. Un, deux, pied. Gus fait semblant de ne pas regarder.", "Régis a ouvert le bal. Il était en avance de quarante minutes.", "La sirène a joué juste, ce soir. Tout le monde a été un peu déçu.", "Odette a usé un quatrième partenaire. Basile compte les points."].pick_random())}))
	return l
func debarquer() -> void: P.f.venu = 1; if not simule: salon.inviter("basile")
func deblayer() -> void:
	P.f.deblai = int(P.f.get("deblai", 0)) + 1
	toast(["", "Régis est venu avec sa brouette. Il l’a poussée à vide, pour le plaisir.", "Gus déplace les pierres une par une. Il leur parle.", "On voit le sol ! Lila a déjà dansé dessus."][mini(P.f.deblai, 3)], true)
func pecher() -> void:
	if mission() == "sacoche" and sur_ile() and not P.f.has("sacoche"): # deux bottes, puis le sac postal
		var n := int(P.f.get("lignes", 0)); P.f.lignes = n + 1
		if n < Chapitre3.RATES.size(): toast(Chapitre3.RATES[n])
		else: recit(Chapitre3.SACOCHE, func() -> void: P.f.sacoche = 1)
		return
	if randf() < .18: toast(Chapitre3.VIDES.pick_random()); return
	var q := Chapitre3.tirer(Chapitre3.prises(sur_ile(), heure())); var c: Dictionary = P.f.get_or_add("poissons", {}); c[q[0]] = int(c.get(q[0], 0)) + 1
	gagner(q[2], "%s (carnet : %d sur %d)" % [q[1], c.size(), Chapitre3.PRISES.size()])
	if c.size() == Chapitre3.PRISES.size() and not P.f.has("carnet"): P.f.carnet = 1; gagner(300, "Carnet de pêche complet")
func fourneaux() -> Array: # recettes du chapitre trois
	var l := []; var m := mission(); var n := int(P.f.get("fournees", 0))
	if m == "tarte" and not P.f.has("tarte"): l.append(A("Cuire la tarte aux deux prunes", 60, {fun = 8}, {cout = 10, comp = ["cuisine", .8], si = "il faut des mirabelles et des quetsches" if not (P.f.has("mirabelles_t") and P.f.has("quetsches_t")) else ("" if niv("cuisine") >= 2 else "cuisine niveau 2"), fin = func() -> void: P.f.tarte = 1; toast("Moitié dorée, moitié violette. Personne ne pourra dire que tu as pris parti.", true)}))
	if m == "orchestre" and n < 3: l.append(A("Cuire de la confiture (%d sur 3)" % (n + 1), 60, {hygiene = -8, fun = 6}, {cout = 12, comp = ["cuisine", .8], fin = func() -> void: P.f.fournees = n + 1; toast(["Première fournée. La cuisine colle.", "Deuxième fournée. Tu colles aussi.", "Troisième fournée. Il y a de la confiture au plafond, et elle est très bonne."][n], true)}))
	if P.f.has("bal"): l.append(A("Vendre de la confiture au marché", 60, {hygiene = -8, fun = 4}, {cout = 12, comp = ["cuisine", .8], si = "" if P.f.get("marche", 0) <= P.t else "une fournée par jour", fin = func() -> void: P.f.marche = P.t + 1080; gagner(34 + niv("cuisine") * 9, "Pots de confiture vendus")}))
	return l
func meuble(id: String) -> Array: # ce qu'on peut faire avec un meuble achete
	match id:
		"babyfoot", "echecs", "bar", "cheminee", "etabli", "potager": return jeux.actions(id)
		"gnome": return [A("Arroser le gnome", 5, {fun = 14}, {pose = "porter", outil = "arrosoir", fin = func() -> void: toast("Le gnome ne dit rien. Mais il a l’air content.")})]
		"flamant": return [A("Saluer le flamant", 3, {fun = 8, social = 3})]
		"plante": return [A("Arroser la plante", 6, {fun = 12}, {pose = "porter", outil = "arrosoir"})]
		"fleurs": return [A("Respirer un grand coup", 5, {fun = 12, confort = 6}, {pose = "debout"})]
		"poele": return [A("Se réchauffer au coin du feu", 25, {confort = 70, fun = 14, energie = 6}, {pose = "debout"})]
		"hamac": return [A("Se balancer dans le hamac", 45, {confort = 95, fun = 26, energie = 18}, {pose = "assis"})]
		"malle": return [A("Fouiller la malle", 15, {fun = 18}, {si = "" if P.f.get("malle", 0) <= P.t else "tu as déjà tout retourné aujourd’hui", fin = func() -> void: P.f.malle = P.t + 1080; gagner(randi_range(8, 30), ["Un vieux florin d’argent", "Une boussole qui indique le sud", "Trois boutons d’uniforme", "Une bouteille avec un bateau dedans"].pick_random())})]
		"sabot": return [A("Prendre un bain moussant", 40, {hygiene = 104, confort = 60, fun = 22}, {pose = "assis", si = "la baignoire a déjà un occupant" if not simule and etapes.siege_pris(id) else ""})]
		"longue_vue": var nuit := heure() >= 21. or heure() < 5.; return [A("Observer les étoiles" if nuit else "Scruter l’horizon", 30, {fun = 62 if nuit else 40, confort = 5}, {pose = "debout", fin = func() -> void: toast(["Une étoile filante. Tu as fait un vœu. Il concerne la plomberie.", "Quelqu’un, sur un cargo, te regarde aussi avec une longue-vue."][0 if nuit else 1])})]
		"globe": return [A("Faire tourner le globe", 10, {fun = 26}, {pose = "agir", fin = func() -> void: toast(["Ton doigt s’arrête au milieu de l’océan. Encore.", "Port-Mirabelle n’y figure pas. L’île non plus. Tant mieux.", "Ton doigt tombe sur le Nord. Quelqu’un y répare des radios."].pick_random())})]
		"juke": return [A("Écouter un disque du juke-box", 30, {fun = 75, social = 14, energie = -4}, {pose = "debout"})]
		"planetaire": return [A("Mettre les planètes en marche", 25, {fun = 55, confort = 12}, {pose = "agir", comp = ["mecanique", .5]})]
		"bain": return [A("Se prélasser dans l’eau chaude", 50, {hygiene = 60, confort = 104, fun = 50, energie = 10}, {pose = "assis", si = "il y a déjà quelqu’un" if not simule and etapes.siege_pris(id) else ""})]
		"confiturier": return [A("Goûter une confiture", 8, {faim = 16, fun = 12}, {pose = "debout"})]
		"gramophone": return [A("Danser au son du gramophone", 25, {fun = 58, social = 8, energie = -6}, {pose = "debout"})]
		"emetteur": return [A("Appeler le large", 30, {social = 50, fun = 20}, {pose = "parler", comp = ["charisme", .4], fin = func() -> void: toast(["Un cargo te répond. Il transporte des parapluies et du vague à l’âme.", "Quelqu’un, au Nord, a bien reçu. Il demande des nouvelles de Basile.", "« Ici personne. » C’était Lila."].pick_random())})]
		"phares": return [A("Faire un long, deux courts", 15, {fun = 34, social = 16}, {pose = "agir", fin = func() -> void: toast("Dehors, quelqu’un répond. Un long, deux courts." if heure() >= 21. or heure() < 5. else "Les deux petites lampes se répondent. Les grandes attendent la nuit.")})]
		"maquette": return [A("Rêver un peu", 12, {fun = 20}, {pose = "debout"})]
		"fauteuil": return [A("S’installer au fond", 40, {confort = 100, fun = 20, energie = 12}, {pose = "assis", si = "déjà pris" if not simule and etapes.siege_pris(id) else ""})]
		"banc": return [A("Prendre l’air", 40, {confort = 70, fun = 30, energie = 10}, {pose = "assis"})]
		"tele_b": return [A("Regarder un grand film", 45, {fun = 96, confort = 8}, {pose = "debout", trajet = "tele"})]
		"tele": return [A("Regarder la télévision", 60, {fun = 70}, {pose = "debout", trajet = "tele"})]
		"aquarium": return [A("Observer les poissons", 20, {fun = 32, confort = 8}, {pose = "debout"})]
		"piano": return [A("Jouer du piano", 44, {fun = 60, confort = 10}, {pose = "assis", geste = "taper", comp = ["charisme", .6]})]
		"barbecue": return [A("Faire des grillades", 25, {fun = 16, social = 8}, {cout = 12, fin = servir.bind("Grillades", {faim = 85, fun = 4, confort = 6})})]
		"chevalet": return [A("Peindre un tableau", 120, {fun = 30, energie = -6}, {comp = ["charisme", .4], si = "" if P.f.get("tableau", 0) <= P.t else "la peinture sèche encore", fin = func() -> void: P.f.tableau = P.t + 1080; gagner(randi_range(20, 45) + niv("charisme") * 10, "Tableau vendu")})]
	return []
# ---------- incendie ----------
func enflammer(ou := "gaziniere") -> void: P.feu = {age = 0., ou = ou}; son("souci", -4.); toast(Mobile.dit("AU FEU ! Clique vite sur les flammes !")); file.clear(); vit(1); feu_visible()
func feu_visible() -> void:
	if simule: return
	var o: Dictionary = salon.maison.objets.get(P.feu.get("ou", "gaziniere"), {}); if o.is_empty(): P.feu = {}
	salon.montrer_feu(o.g.position + (Vector3(0, .1, 0) + o.g.basis.z * .35 if o.get("type", "") == "cheminee" else Vector3(0, .92, 0)) if not o.is_empty() else Vector3.ZERO, not feu.is_empty(), o.get("acces", Vector2.INF))
func eteindre(t: String) -> void: P.feu = {}; toast(t, true); feu_visible()
func bruler(gm: float) -> void:
	if feu.is_empty() or act.get("nom", "") == "Éteindre les flammes" and occupe(): return
	P.feu.age += gm; if P.feu.age > 14. and P.feu.age - gm <= 14. and rel().gus >= 35 and heure() > 7. and heure() < 23.: ajouter("social", 8); eteindre("Gus accourt avec une couverture mouillée. Il ne dit rien, mais il te regarde longtemps."); return
	if P.feu.age > 50.: var n := mini(P.argent, 90); P.argent -= n; var ou: String = P.feu.get("ou", "gaziniere"); P.casse[ou] = 1; ajouter("hygiene", -30); P.b.decor = maxf(0., P.b.decor - 40.); etapes.salir(maxi(0, 5 - int(P.vaisselle))); eteindre("Les pompiers éteignent tout. En panne : %s, −%d ƒ." % ["gazinière" if ou == "gaziniere" else nom_objet(ou), n])
func radio() -> Array:
	var l := []; if mission() == "frequence" or P.f.has("radio"):
		if not P.f.has("radio"): l.append(A("Réparer les ondes courtes", 60, {fun = -4}, {cout = 20, comp = ["mecanique", .8], si = "" if niv("mecanique") >= 2 else "mécanique niveau 2", fin = func() -> void: P.f.radio = 1; toast("Les ondes courtes crépitent à nouveau. Ce soir, 22 h.", true)}))
		elif not P.f.has("message"): l.append(A("Chercher la fréquence fantôme", 13, {}, {pose = "debout", si = "" if heure() >= 22. or heure() < 4. else "entre 22 h et 4 h", fin = func() -> void: P.f.station = 0; recit(Histoire.MESSAGE, func() -> void: P.f.message = 1)}))
	var st := int(P.f.get("station", 0)); for i in Sons.STATIONS.size(): if st != i + 1: l.append(A("Écouter " + Sons.STATIONS[i][1], 2, {}, {fin = func() -> void: P.f.station = i + 1}))
	if st > 0: l.append(A("S’installer pour écouter", 40, {fun = 34, confort = 20}, {pose = "debout", trajet = "radio"}))
	if st > 0: l.append(A("Éteindre la radio", 1, {}, {fin = func() -> void: P.f.station = 0}))
	return l
func mange() -> void: P.f.mange = 1 # l'assiette sale reste ou l'on a mange : voir Etapes.terminer
func file_dit(nom: String) -> bool: return act.get("nom", "") == nom or file.any(func(e: Dictionary) -> bool: return e.nom == nom)
func servir(nom: String, b: Dictionary) -> void: # un plat pret : on va le manger
	if simule: for k: String in b: ajouter(k, b[k])
	if simule: mange(); return
	var p := Vector2(salon.joueur.position.x, salon.joueur.position.z); var o: Dictionary = salon.maison.objets.get(act_o, {}); etapes.poser_pret({k = "plat", nom = nom, b = b, dur = 15.}, o, p); file.push_front({o = "trace_%d" % int(P.traces.back().n), nom = "Manger ton plat"}); maj_file()
var act_o := "" # objet de l'action qui se termine
func cuisiner() -> void:
	var n := niv("cuisine"); var r := randf()
	if n < 1 and r < .5: P.plat = 45.; toast("C’est carbonisé, mais ça se mange. Étudier la cuisine aiderait.")
	else: P.plat = 85. + n * 8; toast(["Des pâtes honnêtes.", "Une tarte aux mirabelles réussie !", "Un festin digne d’Odette !"][mini(n, 2)])
	var g := gamme(act_o); if g < 2 and not P.mieux.has("cuisiniere") and r < [.16, .07, .03, .01, 0., 0.][n] * [1., .5][g] and P.t > 2400.: P.plat = 0.; enflammer(); return
	if int(P.f.get("legumes", 0)) > 0: P.f.legumes = int(P.f.legumes) - 1; P.plat += 15.; toast("Avec les légumes du potager, c’est tout de suite autre chose.")
	P.plat += [0., 14., 28.][g] + (12. if P.mieux.has("cuisiniere") else 0.)
	var f: float = P.plat; P.plat = 0.; servir("Ton plat", {faim = f, fun = 6 + n * 4 + g * 6 + (12 if caractere.a("gourmand") else 0), confort = 12})
func reparer(id: String) -> void:
	if randf() < .4 + niv("mecanique") * .22 + (.2 if caractere.a("bricoleur") else 0.) + (.2 if envies.a("bricole") else 0.) + (.15 if P.meubles.any(func(m: Dictionary) -> bool: return m.id == "etabli") else 0.): P.casse.erase(id); toast("Réparé !", true)
	elif role(id) == "gaziniere" and randf() < .4: ajouter("energie", -25); ajouter("confort", -30); ajouter("hygiene", -20); toast("Décharge électrique ! Aïe.")
	else: toast("Raté. Un peu plus de mécanique ne ferait pas de mal.")
# ---------- travail ----------
func embaucher(id: String) -> void: P.job = {id = id, rang = 0, perf = 25., abs = 0, jour = jourN() if heure() >= METIERS[id].h[0] else -1, auto = -1, prev = -1, moral = 50.}; P.f.embauche = 1; toast("Embauche : %s, %d ƒ par jour." % [METIERS[id].rangs[0], METIERS[id].paie[0]], true)
func peut_partir() -> String:
	var J: Dictionary = P.job; var d: int = METIERS[J.id].h[0]; var h := heure()
	if weekend(): return "repos le week-end"
	if int(J.jour) == jourN(): return "plus rien aujourd’hui"
	if h < d - 1 or h >= d + 1: return "départ de %d h à %d h" % [d - 1, d + 1]
	return "moral trop bas" if humeur() < 24 else ""
func partir() -> void: file.push_front({o = "portail", nom = "Travailler"}); maj_file()
func fin_service() -> void:
	var J: Dictionary = P.job; if J.is_empty(): return
	var M: Dictionary = METIERS[J.id]; var r := int(J.rang); J.perf = clampf(J.perf + (J.moral - 38.) * .85, -50., 100.); gagner(roundi(M.paie[r] * (1.25 if envies.a("patron") else 1.)), "Journée finie")
	if J.perf <= -40.: P.job = {}; toast("Trop de journées bâclées : c’est le renvoi."); return
	if J.perf < 100. or r >= EXIGENCES.size(): return
	var e: Array = EXIGENCES[r]; var potes := rel().values().filter(func(v: int) -> bool: return v >= e[2]).size()
	if niv(M.comp) < e[0]: toast("Promotion en vue : il manque %s niveau %d." % [COMP[M.comp].to_lower(), e[0]]); return
	if potes < e[1]: toast("Promotion en vue : il faut %d ami(s) à %d." % [e[1], e[2]]); return
	J.rang = r + 1; J.perf = 25.; P.f.promo = 1; gagner(M.paie[r + 1], "Prime de promotion"); toast("Promotion : %s !" % M.rangs[r + 1], true)
func quotidien() -> void:
	etapes.vieillir(); defi.quotidien(); saisons.quotidien()
	var j := jourN(); var h := heure()
	if j >= 2 and (j - 2) % 3 == 0 and h >= 8. and int(P.f.get("facture", -1)) != j: P.f.facture = j; P.facture = {montant = defi.facture() + int(P.facture.get("montant", 0)), limite = P.t + 2880.}; toast("Factures dans la boîte aux lettres : %d ƒ" % P.facture.montant)
	if not P.facture.is_empty() and P.t > P.facture.limite: P.facture = {}; saisie("L’huissier")
	if mission() == "taxe" and not P.f.has("taxe"):
		if not P.f.has("echeance"): P.f.echeance = P.t + 7200.; P.f.du = 450
		elif P.t > P.f.echeance: P.f.echeance = P.t + 4320.; P.f.du = mini(int(P.f.du) + 50, 600); saisie("Vautour"); toast("Retard ! La taxe passe à %d ƒ." % P.f.du)
	var J: Dictionary = P.job; if J.is_empty() or int(J.jour) == j or weekend(): return
	var d: int = METIERS[J.id].h[0]
	if h >= d - 1 and h < d and int(J.prev) != j: J.prev = j; toast("Travail dans une heure : %s." % METIERS[J.id].nom); if vitesse > 1: vit(1)
	if h >= d and h < d + 1 and int(J.auto) != j and not travaille() and feu.is_empty():
		J.auto = j
		if humeur() < 24: toast("Moral au plus bas : impossible de se motiver pour aller travailler.")
		else:
			if not simule: salon.causerie.fermer(); vit(mini(vitesse, 3))
			finir(false); file.clear(); partir()
	if h >= d + 1 and act.get("nom", "") != "Travailler":
		J.jour = j; J.abs = int(J.abs) + 1; J.perf -= 25.; toast("Deuxième absence : c’est le renvoi." if J.abs > 1 else "Absence au travail ! À la prochaine, c’est la porte.")
		if J.abs > 1: P.job = {}
func saisie(qui: String) -> void: var n := mini(90, roundi(P.argent * .4)); P.argent -= n; toast("%s se sert dans ta tirelire : −%d ƒ." % [qui, n])
func amis_(q: String) -> int: return int(rel().get(q, 0))
func extras(q: String) -> Array: # boutons ajoutes aux conversations : [texte, effet, impossible]
	var scene := func(l: Array, k: String, v: Variant) -> void: salon.causerie.dire(l.duplicate(true), func() -> void: P.f[k] = v; salon.causerie.fermer(); avancer_histoire(); sauver())
	var conte := func(l: Array, k: String, v: Variant) -> void: salon.causerie.fermer(); recit(l, func() -> void: P.f[k] = v) # plusieurs voix : le recit prend la suite
	var suite := chapitre3(q, scene, conte); if not suite.is_empty() and q != "gus": return suite
	if q == "odette" and mission() == "journal" and P.f.has("journal") and not P.f.has("basile"): return [["Lui montrer le journal", scene.bind(Chapitre2.BASILE, "basile", 1), false]]
	if q == "lila" and mission() == "feu" and not P.f.has("annonce"): return [["Lui demander d’ouvrir l’antenne", scene.bind(Chapitre2.ANTENNE, "annonce", 1), false]]
	if q == "regis" and mission() == "lentille" and not P.f.has("prisme"):
		var payer := func() -> void: salon.causerie.dire(Chapitre2.REGIS_ACHAT.duplicate(true), func() -> void: P.argent -= Chapitre2.PRIX; P.f.prisme = 1; salon.causerie.fermer(); avancer_histoire(); sauver())
		return [["Racheter son presse-papiers (%d ƒ)" % Chapitre2.PRIX, payer, P.argent < Chapitre2.PRIX], ["Lui parler du phare de l’île" + ("" if amis_("regis") >= 40 else " · amitié 40"), scene.bind(Chapitre2.REGIS_DON, "prisme", 1), amis_("regis") < 40]]
	if q == "gus":
		var l := suite; if mission() == "traversee" and not P.f.has("bateau"): l.append(["Lui demander un bateau", scene.bind(Chapitre2.BATEAU, "bateau", 1), false])
		if mission() == "lentille" and not P.f.has("lentille"): var pret: bool = P.f.has("eclat") and P.f.has("prisme"); l.append(["Lui confier les morceaux" + ("" if pret else " · il en manque"), scene.bind(Chapitre2.GUS, "lentille", 1), not pret])
		if mission() == "phare" and not P.f.has("cle"): l.append(["Lui montrer la clé" + ("" if amis_("gus") >= 45 else " · amitié 45"), scene.bind(Histoire.CLE, "cle", 1), amis_("gus") < 45])
		var pris: bool = P.f.get("atelier", 0) > P.t; l.append(["Aider à l’atelier (40 ƒ)" + (" · demain" if pris else ("" if amis_("gus") >= 20 else " · amitié 20")), func() -> void: P.f.atelier = -1; salon.causerie.partir(); salon.visites.partir("gus"); enfiler("chemin", "Aider Gus à l’atelier"), pris or amis_("gus") < 20]); return l
	if q == "lila" and mission() == "antenne" and not P.f.has("antenne"): return [["Lui révéler la voix de la nuit" + ("" if amis_("lila") >= 50 else " · amitié 50"), scene.bind(Histoire.ANTENNE, "antenne", 1), amis_("lila") < 50]]
	if q == "regis" and mission() == "antenne" and P.f.has("antenne"): return [["Lui opposer l’acte de 1874", scene.bind(Histoire.REGIS_LOI, "fin", "loi"), false], ["Lui parler de la conserverie" + ("" if amis_("regis") >= 40 else " · amitié 40"), scene.bind(Histoire.REGIS_AMI, "fin", "ami"), amis_("regis") < 40]]
	if q != "regis" or mission() != "taxe" or P.f.has("taxe"): return []
	var du := int(P.f.get("du", 450)); var r := roundi(du * .6); var n := niv("charisme") >= 2; var solde := func(c: int) -> void: P.argent -= c; P.f.taxe = 1; sauver()
	return [["Payer la taxe (%d ƒ)" % du, func() -> void: solde.call(du); salon.causerie.dire([["regis", "Le compte y est. En pièces. Collantes. C’est… de la mirabelle ?"]], salon.causerie.fermer), P.argent < du], ["Négocier (%d ƒ)" % r if n else "Négocier · charisme niveau 2", func() -> void: solde.call(r); salon.causerie.dire([["moi", "Une taxe sur la vue, avec un phare éteint ? Ça mérite une ristourne."], ["regis", "… Moins quarante pour cent. Et vous ne racontez ça à personne."]], salon.causerie.fermer), not n or P.argent < r]]
func chapitre3(q: String, scene: Callable, conte: Callable) -> Array:
	var m := mission()
	if q == "basile" and m == "bateau_nord" and not P.f.has("reste"): return [["Le retenir", scene.bind(Chapitre3.RESTER, "reste", 1), false]]
	if q in ["odette", "basile"] and m == "tarte" and P.f.has("tarte"):
		var autre := "basile" if q == "odette" else "odette"; var pret: bool = salon.visites.chez(q) and salon.visites.chez(autre); return [["Servir la tarte" + ("" if pret else " · il manque " + Voisin.QUI[autre].nom), conte.bind(Chapitre3.TABLE, "servie", 1), not pret]]
	if q == "gus" and m == "sacoche" and not P.f.has("canne"): return [["Lui emprunter sa canne à pêche", scene.bind(Chapitre3.CANNE, "canne", 1), false]]
	if q == "basile" and m == "sacoche" and P.f.has("sacoche"): return [["Lui remettre les lettres", conte.bind(Chapitre3.LETTRES, "lettres", 1), false]]
	if q == "regis" and m == "quai" and not P.f.has("quai"):
		if P.f.get("fin", "") == "ami": return [["Lui demander le quai", scene.bind(Chapitre3.QUAI_AMI, "quai", 1), false]]
		var louer := func() -> void: salon.causerie.dire(Chapitre3.QUAI_LOYER.duplicate(true), func() -> void: P.argent -= Chapitre3.LOCATION; P.f.quai = 1; salon.causerie.fermer(); avancer_histoire(); sauver())
		return [["Louer le quai (%d ƒ)" % Chapitre3.LOCATION, louer, P.argent < Chapitre3.LOCATION], ["Lui parler de sa brique" + ("" if amis_("regis") >= 40 else " · amitié 40"), scene.bind(Chapitre3.QUAI_BRIQUE, "quai", 1), amis_("regis") < 40]]
	if m == "orchestre":
		if q == "lila" and not P.f.has("micro"): return [["Lui confier le micro", scene.bind(Chapitre3.MICRO, "micro", 1), false]]
		if q == "basile" and not P.f.has("orchestre"): return [["Lui demander un orchestre" + ("" if amis_("basile") >= 25 else " · amitié 25"), scene.bind(Chapitre3.ORCHESTRE, "orchestre", 1), amis_("basile") < 25]]
		if q == "gus" and not P.f.has("valse"): return [["Lui demander une leçon de valse", scene.bind(Chapitre3.VALSE, "valse", 1), false]]
	if m == "bal" and not P.f.has("cavalier") and Chapitre3.CAVALIER.has(q): return [["Ouvrir le bal ensemble" + ("" if amis_(q) >= 40 else " · amitié 40"), scene.bind(Chapitre3.CAVALIER[q], "cavalier", q), amis_(q) < 40]]
	return []
func apres_sujet(s: String) -> void: vivre(8.); ajouter("social", 10. if s == "compliment" else 20.); ajouter("fun", 8. if s == "blague" else 5.)
# ---------- missions ----------
func faits() -> Array:
	match mission():
		"lettre": return [P.f.has("lettre")]
		"reprendre": return [P.f.has("mange"), P.f.has("douche")]
		"emploi": return [P.f.has("embauche")]
		"gus": var s: bool = salon.causerie.S.vu.has("secret_gus"); return [s or rel().gus >= 35, s]
		"taxe": return [P.f.has("taxe")]
		"promo": return [P.f.has("promo")]
		"chez": return [P.f.has("achat"), P.b.decor >= 72.]
		"frequence": return [salon.causerie.S.vu.has("secret_lila"), P.f.has("radio"), P.f.has("message")]
		"arbre": return [P.f.has("coffret")]
		"phare": return [P.f.has("cle"), P.f.has("phare")]
		"antenne": return [P.f.has("antenne"), P.f.has("fin")]
		"carte": return [P.f.has("carte")]
		"traversee": return [P.f.has("bateau"), sur_ile()]
		"refuge": return [P.f.has("remis"), P.f.has("nuit_ile"), sur_ile() and P.b.decor >= 72.]
		"journal": return [P.f.has("journal"), P.f.has("basile")]
		"lentille": return [P.f.has("eclat"), P.f.has("prisme"), P.f.has("lentille")]
		"feu": return [P.f.has("montee"), P.f.has("annonce"), P.f.has("feu_ile")]
		"bateau_nord": return [P.f.has("venu"), P.f.has("reste")]
		"tarte": return [P.f.has("mirabelles_t"), P.f.has("quetsches_t"), P.f.has("tarte"), P.f.has("servie")]
		"sacoche": return [P.f.has("canne"), P.f.has("sacoche"), P.f.has("lettres")]
		"quai": return [P.f.has("quai"), int(P.f.get("deblai", 0)) >= 3]
		"orchestre": return [P.f.has("micro"), P.f.has("orchestre"), P.f.has("valse"), int(P.f.get("fournees", 0)) >= 3]
		"bal": return [P.f.has("cavalier"), P.f.has("bal")]
		"reves": return [not P.job.is_empty() and int(P.job.rang) >= 3, rel().values().filter(func(v: int) -> bool: return v >= 70).size() >= 3, P.argent >= 2000, P.b.decor >= 95., COMP.keys().any(func(c: String) -> bool: return niv(c) >= 5)]
	return []
func cible() -> String: # vers qui, ou vers quoi, pointe le repere
	var c := but_(); if en_ville(): return c if salon.voisins.has(c) and not salon.voisins[c].absent else ("chemin" if c != "" else "")
	return "telephone" if not simule and salon.voisins.has(c) and salon.voisins[c].absent and salon.maison.objets.has("telephone") else c
func but_() -> String:
	var ou := lieu_de(mission()); if ou == "ile" and not sur_ile() or ou == "port" and sur_ile(): return "chemin" # la suite est de l'autre cote de l'eau
	match mission():
		"lettre", "carte": return "boite"
		"traversee": return "chemin" if P.f.has("bateau") else "gus"
		"refuge": return P.casse.keys()[0] if not P.f.has("remis") and not P.casse.is_empty() else ("" if P.f.has("nuit_ile") else "lit")
		"journal": return "odette" if P.f.has("journal") else "biblio"
		"lentille": return "quetschier" if not P.f.has("eclat") else ("gus" if P.f.has("prisme") else "regis")
		"feu": return "lila" if not P.f.has("annonce") else ("phare_ile" if P.f.has("montee") or niv("mecanique") >= 3 else "biblio")
		"bateau_nord": return "basile" if P.f.has("venu") else "chemin"
		"tarte":
			if not P.f.has("mirabelles_t") and not sur_ile(): return "mirabellier"
			if not P.f.has("quetsches_t") and sur_ile(): return "quetschier"
			if not (P.f.has("mirabelles_t") and P.f.has("quetsches_t")): return "chemin"
			if not P.f.has("tarte"): return "gaziniere" if niv("cuisine") >= 2 else "biblio"
			return "basile" if salon.visites.present("odette") and not salon.visites.present("basile") else "odette" # l'un puis l'autre
		"sacoche": return "gus" if not P.f.has("canne") else ("basile" if P.f.has("sacoche") else "chemin")
		"quai": return "chemin" if P.f.has("quai") else "regis"
		"orchestre": return "lila" if not P.f.has("micro") else ("basile" if not P.f.has("orchestre") else ("gus" if not P.f.has("valse") else "gaziniere"))
		"bal": return "chemin" if P.f.has("cavalier") else Chapitre3.CAVALIER.keys().reduce(func(a: String, b: String) -> String: return b if amis_(b) > amis_(a) else a) # le meilleur ami des trois
		"reprendre": return "douche" if P.f.has("mange") else "frigo"
		"emploi": return "telephone"
		"gus": return "gus"
		"frequence": return "lila" if not salon.causerie.S.vu.has("secret_lila") else ("biblio" if not P.f.has("radio") and niv("mecanique") < 2 else "radio")
		"arbre": return "mirabellier"
		"phare": return "chemin" if P.f.has("cle") else "gus"
		"antenne": return "regis" if P.f.has("antenne") else "lila"
		"taxe": return "regis" if P.argent >= (int(P.f.get("du", 450)) * (.6 if niv("charisme") >= 2 else 1.)) else ""
	return ""
func avancer_histoire() -> void:
	if mission() == "refuge" and sur_ile() and P.casse.is_empty(): P.f.remis = 1 # une panne de plus tard ne compte pas
	var f := faits(); if f.is_empty() or f.has(false): return
	var m: Dictionary = MISSIONS[P.m]; P.m += 1; son("mission", -8.); journal.append([m.id, P.t]); toast("Mission accomplie : %s" % m.titre, true)
	if m.has("prime"): gagner(m.prime, "Récompense")
	var neufs := Meubles.nouveautes(P.m); if not neufs.is_empty(): toast("Nouveau dans Aménager, rayon « %s » : " % Meubles.C[neufs[0]][5] + "%s." % ", ".join(neufs.map(func(k: String) -> String: return Meubles.C[k][0])), true)
	if m.has("fin"): recit(m.fin)
	if m.id == "antenne": recit(Histoire.EPILOGUE[P.f.fin], ville.partir.bind("") if en_ville() else Callable()); if not simule and not en_ville(): salon.inviter("odette") # en ville, on rentre et elle est la
	if m.id == "reves" and not simule and salon.voisins.has("odette"): salon.visites.partir("odette")
	sauver()
# ---------- le temps passe ----------
func perte(k: String) -> float: return BESOINS[k][1] * minf(1.5, caractere.perte(k) * defi.usure(k) * saisons.perte(k)) * envies.perte(k) # au-dela, tout s'enchaine et on ne remonte plus
func ordre() -> float: return clampf(60. + minf(40., Meubles.charme(P.meubles) * .55) - etapes.desordre() - P.flaques.size() * 12. - P.casse.size() * 6., 0., 100.)
func vivre(gm: float) -> void:
	P.t += gm; var pose: String = act.get("a", {}).get("pose", "") if occupe() else ""; var dort := pose == "couche"
	for k: String in BESOINS:
		var p := perte(k)
		if dort: p *= 0. if k == "energie" else .4
		if k == "confort" and (dort or pose == "assis"): p = 0.
		ajouter(k, -p * gm)
	if int(P.f.get("station", 0)) > 0 and not dort and pose != "absent": ajouter("fun", .035 * gm) # la radio egaie la maison
	if not en_ville(): P.b.decor += (ordre() - P.b.decor) * minf(1., gm / 40.)
	if P.b.vessie <= 0.: ajouter("vessie", 100); P.b.hygiene = 0.; ajouter("social", -15); toast("Trop tard… On n’en parlera plus jamais.")
	if P.b.energie <= 0. and not dort and not travaille(): finir(false); file.clear(); toast("Panne sèche. Tu t’endors là où tu es."); P.t += 240.; ajouter("energie", 36); ajouter("hygiene", -20); ajouter("confort", -60); maj_file()
	if P.b.faim <= 0.:
		P.jeune += gm
		if P.jeune > 300.: var n := mini(120, P.argent); P.jeune = 0.; P.b.faim = 50.; P.b.energie = maxf(P.b.energie, 40.); P.argent -= n; toast("Tu t’évanouis de faim. Le médecin repart avec %d ƒ." % n)
	else: P.jeune = 0.
	foyer.vivre(gm); Chat.vivre(self, gm); bruler(gm); quotidien(); relations.quotidien(); avancer_histoire()
func enfiler(o: String, nom: String) -> void:
	if file.size() >= 5: toast("La liste est pleine."); return
	file.append({o = o, nom = nom}); oisif = 0.; maj_file()
func trouver_action(o: String, nom: String) -> Dictionary:
	for a: Dictionary in actions(o): if a.nom == nom: return a
	return {}
func lancer() -> void: # premiere action de la liste : on y va
	act = file.pop_front(); act.etat = "aller"; oisif = 0.; maj_file(); if simule: return
	if not salon.maison.objets.has(act.o) or salon.maison.objets[act.o].get("isole", false): toast("Impossible d’y accéder."); act = {}; maj_file(); return
	var ob: Dictionary = salon.maison.objets[act.o]; salon.ecarter(ob.acces); salon.aller(ob.acces, "acte")
	if salon.chemin.is_empty() and Vector2(salon.joueur.position.x, salon.joueur.position.z).distance_to(ob.acces) > .4: toast("Impossible d’y accéder."); act = {}; maj_file()
func arrive() -> void: # devant l'objet : on commence si c'est encore possible
	if act.is_empty(): return
	if act.has("pas"): etapes.arrive(); return
	var a := trouver_action(act.o, act.nom); var non := "Ce n’est plus possible." if a.is_empty() else ("Pour l’instant : %s." % a.si if a.si != "" else ("Pas assez d’argent." if P.argent < a.cout else ""))
	if non != "": toast(non); act = {}; maj_file(); return
	P.argent -= a.cout; act.a = a; act.b0 = P.b.duplicate(); if act.nom == "Travailler": P.job.jour = jourN(); P.job.moral = humeur()
	if simule or not etapes.preparer(act): commencer()
func commencer() -> void: # tout est en place
	act.etat = "faire"; act.t = 0.; if simule: return
	var lieu: String = act.get("lieu", act.o); if act.get("siege", false): act.a.pose = "assis"
	if not salon.maison.objets.has(lieu): # elle etait en main : on fait sur place
		if act.a.pose == "assis": toast("Ce n’est plus possible."); finir(false); return
		salon.joueur.geste = act.a.pose
	else: salon.poser(lieu, act.a.pose)
	salon.sons.debut(act.o if act.o == "biblio" else lieu if act.a.get("trajet", "") == "ranger" else act.o, act.nom); etapes.commencer(act)
func faire(gm: float) -> void:
	var a: Dictionary = act.a; var d := minf(gm, a.dur - act.t); act.t += d
	for k: String in a.b: ajouter(k, a.b[k] * d / a.dur)
	if a.has("comp"): progresser(a.comp[0], a.comp[1] * d)
	if act.t >= a.dur - .001 or (a.has("plein") and P.b[a.plein] >= 99.9): finir(true)
func finir(ok: bool) -> void:
	if act.is_empty(): return
	var o := act; act = {}; act_o = o.o; if not simule:
		if o.etat == "faire": salon.reprendre(o.get("lieu", o.o), o.a.pose); salon.sons.fin(ok)
		etapes.terminer(o, ok)
	if ok and vitesse > 1 and o.a.pose in ["couche", "absent"]: vit(1) # on reprend la main au reveil et au retour
	if ok:
		var gains := []; for k: String in o.a.b: if P.b[k] - o.b0[k] >= 3.: gains.append("%s +%d" % [BESOINS[k][0], P.b[k] - o.b0[k]])
		if gains.size() > 0 and not simule: toast(", ".join(gains), true)
		if not en_ville() and PANNES.has(role(o.o)) and o.nom != "Faire venir Gus" and not P.casse.has(o.o) and o.t > 5. and o.nom != "Réparer" and randf() < PANNES[role(o.o)] * [1., .5, .25][gamme(o.o)] * (.5 if P.mieux.has("plomberie") else 1.) * (.5 if caractere.a("bricoleur") else 1.) * (.5 if envies.a("bricole") else 1.) and feu.is_empty(): P.casse[o.o] = 1; son("souci"); toast("En panne : %s." % nom_objet(o.o)); if role(o.o) != "gaziniere": P.flaques[o.o] = 1; decors()
		if o.a.has("fin"): o.a.fin.call()
		envies.acte(o); if o.a.has("avec") and foyer.habite(o.a.avec): foyer.cajoler(30.)
		avancer_histoire(); sauver()
	maj_file()
func nom_objet(id: String) -> String: return id if simule or not salon.maison.objets.has(id) else salon.maison.objets[id].nom
func autonome(gm: float) -> void:
	oisif += gm; if oisif < 20.: return
	oisif = 0.; if not simule: caractere.proposer()
	var pire := ""; for k: String in LIBRE: if P.b[k] < 30. and (simule or salon.maison.objets.has(LIBRE[k][0]) and not salon.maison.objets[LIBRE[k][0]].isole) and (pire == "" or P.b[k] < P.b[pire]): pire = k
	if pire != "" and not P.casse.has(LIBRE[pire][0]) and not (en_ville() and trouver_action(LIBRE[pire][0], LIBRE[pire][1]).is_empty()): enfiler(LIBRE[pire][0], LIBRE[pire][1])
	elif pire == "": caractere.envie()
var garde := 0.
func _notification(q: int) -> void: if q in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED] and actif and not simule and is_inside_tree(): sauver()
func allure() -> float: # une longue action ne dure jamais longtemps devant l'ecran : 1 h en 14 s, une nuit en 30 s, avec les memes effets
	var d: float = act.a.dur; return 1. if not salon.visites.parmi(["porte"]).is_empty() else maxf(1., d / (6. + 1.1 * sqrt(d)))
func _process(dt: float) -> void:
	if simule: return
	if not actif: afficher(); return
	if not en_ville(): jeux.suivre(dt); foyer.suivre()
	if not salon.fige: saisons.suivre(dt)
	var gm := dt
	if vitesse == 12 and (occupe() or (act.is_empty() and salon.chemin.is_empty())): gm *= 3.
	if occupe(): gm *= allure()
	if salon.causerie.v: gm = 0. # on lit et on choisit sans que la journee file
	gm += salon.causerie.ecouler(dt)
	if bloque(): gm = 0.
	garde += dt; if garde > 30. and not occupe() and salon.causerie.v == null: garde = 0.; sauver()
	if gm > 0.:
		vivre(gm); imprevus.suivre(); envies.suivre(); service.suivre()
		if occupe(): faire(gm)
		elif act.get("etat", "") == "geste": etapes.avancer(gm)
		elif act.is_empty() and salon.causerie.v == null:
			if not file.is_empty(): lancer()
			elif salon.chemin.is_empty() and salon.but == "": autonome(gm)
	afficher()
# ---------- affichage ----------
var amenager := Amenager.new(); var ville := Ville.new(self); var systeme := Systeme.new(); var recit_ouvert := false; var barres := {}; var horloge := Label.new(); var bourse := Label.new(); var etat := Label.new(); var titre := Label.new(); var buts := Label.new(); var liste := HBoxContainer.new(); var avis := VBoxContainer.new(); var menu := PanelContainer.new(); var menul := VBoxContainer.new(); var voile := ColorRect.new(); var rt := Label.new(); var rn := Label.new(); var rac := Control.new(); var vites := {}; var repere := MeshInstance3D.new(); var cadre: PanelContainer; var jauges: PanelContainer; var ombres := {}; var aide := Label.new()
const APPRENDRE := {cuisine = "Cuisiner, étudier à la bibliothèque, aider à la plonge du Noyau", mecanique = "Réparer, étudier à la bibliothèque, bricoler avec Gus", charisme = "Se parler au miroir, écrire, passer à l’antenne avec Lila"}
var fiche: PanelContainer; var lignes_ := {}; var cours: PanelContainer; var cours_ := []; var hud := 0. # competences : la fiche, et la jauge de celle qu'on travaille
var plie := false; var moral := Label.new(); var metier := Label.new(); var niveaux := {}; var portrait: Style.Portrait; var but_box := VBoxContainer.new(); var notice: PanelContainer; var plier_: Button; var points := {}; var jour_ := Label.new(); var perf := ProgressBar.new()
func boite(c := Style.CREME, m := 12) -> StyleBoxFlat: return Style.cadre(c, Style.LAITON, m)
func panneau(v: Control, anc: Vector2, dec: Vector2, ou: Control = rac) -> PanelContainer:
	var p := PanelContainer.new(); ou.add_child(p); p.anchor_left = anc.x; p.anchor_right = anc.x; p.anchor_top = anc.y; p.anchor_bottom = anc.y; p.offset_left = dec.x; p.offset_right = dec.x; p.offset_top = dec.y; p.offset_bottom = dec.y; p.grow_horizontal = Control.GROW_DIRECTION_BEGIN if anc.x == 1 else (Control.GROW_DIRECTION_BOTH if anc.x == .5 else Control.GROW_DIRECTION_END); p.grow_vertical = Control.GROW_DIRECTION_BEGIN if anc.y == 1 else Control.GROW_DIRECTION_END; p.add_child(v); return p
func touche(t: String, f: Callable) -> Button: var b := Button.new(); b.text = t; b.focus_mode = Control.FOCUS_NONE; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.pressed.connect(f); return b
func outil_(t: String, ic: String, f: Callable, aide_ := "") -> Button: var b := touche(t, f); Style.poser_icone(b, ic); b.tooltip_text = aide_; b.add_theme_font_size_override("font_size", 14); return b
func besoin(k: String) -> Control: # une icone, un nom, une jauge et une fleche quand il remonte
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 7); var i := Style.dessin(k, Style.LAITON_CLAIR, 24); h.add_child(i); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 1); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(v); var h2 := HBoxContainer.new(); h2.add_theme_constant_override("separation", 3); v.add_child(h2); var l := Style.etiquette(BESOINS[k][0], "", 14); h2.add_child(l); var fl := Style.dessin("hausse", Color("9ccf7c"), 12); h2.add_child(fl)
	var pb := ProgressBar.new(); pb.custom_minimum_size = Vector2(104, 10); pb.show_percentage = false; pb.mouse_filter = Control.MOUSE_FILTER_IGNORE; var f := Style.rond(Style.FEUILLE); pb.add_theme_stylebox_override("fill", f); v.add_child(pb); h.mouse_filter = Control.MOUSE_FILTER_PASS; barres[k] = [pb, f, l, P.b[k], fl, i, h]; return h
func jauge_(t: Vector2) -> ProgressBar: var pb := ProgressBar.new(); pb.custom_minimum_size = t; pb.max_value = 1.; pb.step = .001; pb.show_percentage = false; pb.mouse_filter = Control.MOUSE_FILTER_IGNORE; pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER; pb.add_theme_stylebox_override("fill", Style.rond(Style.MIRABELLE)); return pb
func fiche_() -> Control: # ou en est chaque competence, et comment progresser
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); v.add_child(Style.etiquette("Compétences", "Titre", 20))
	for c: String in COMP:
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); var t := Style.etiquette(COMP[c], "Gras", 16); t.custom_minimum_size.x = 100; h.add_child(t); var pb := jauge_(Vector2(170, 10)); h.add_child(pb); var n := Style.etiquette("", "", 14); n.custom_minimum_size.x = 170; h.add_child(n); v.add_child(h); lignes_[c] = [pb, n]
		var q := Style.etiquette(APPRENDRE[c], "Pale", 14); v.add_child(q)
	var d := VBoxContainer.new(); d.add_theme_constant_override("separation", 8); d.add_child(Style.etiquette("Caractère", "Titre", 20)); var hc := HBoxContainer.new(); hc.add_theme_constant_override("separation", 10); d.add_child(hc); moi_.size_flags_horizontal = Control.SIZE_EXPAND_FILL; hc.add_child(moi_); hc.add_child(touche("Changer", func() -> void: fiche.visible = false; caractere.ouvrir()))
	d.add_child(Style.etiquette("Relations", "Titre", 20)); gens_.add_theme_font_size_override("font_size", 14); gens_.add_theme_constant_override("line_spacing", 4); gens_.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; gens_.custom_minimum_size.x = 400; d.add_child(gens_)
	var h2 := HBoxContainer.new(); h2.add_theme_constant_override("separation", 26); h2.add_child(v); h2.add_child(d); return h2
var moi_ := Style.etiquette("", "Gras", 16); var gens_ := Label.new()
func texte_niveau(c: String) -> String: return "Niveau 5, au sommet" if niv(c) >= 5 else "Niveau %d · %d %% vers le %d" % [niv(c), int(progres(c) * 100.), niv(c) + 1]
func trait_() -> Control: var c := ColorRect.new(); c.color = Color(Style.LAITON, .45); c.custom_minimum_size.x = 1; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; return c
func _ready() -> void:
	if simule: return
	rac.set_anchors_preset(Control.PRESET_FULL_RECT); rac.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(rac)
	rac.theme = Style.theme()
	# la mission, en haut a gauche : une carte qui se replie
	var g := VBoxContainer.new(); g.add_theme_constant_override("separation", 6); var gt := HBoxContainer.new(); gt.add_theme_constant_override("separation", 8); gt.add_child(Style.dessin("etoile", Style.MIRABELLE, 20)); titre.theme_type_variation = "Titre"; titre.add_theme_font_size_override("font_size", 18); titre.size_flags_horizontal = Control.SIZE_EXPAND_FILL; gt.add_child(titre)
	plier_ = touche("", func() -> void: plie = not plie; but_box.visible = not plie; Style.poser_icone(plier_, "deplier" if plie else "plier"); cadre.reset_size()); plier_.flat = true; plier_.tooltip_text = "Replier ou déplier la mission"; Style.poser_icone(plier_, "plier"); gt.add_child(plier_); g.add_child(gt); g.add_child(but_box); but_box.custom_minimum_size.x = 290; buts.add_theme_font_size_override("font_size", 15); buts.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; but_box.add_child(buts); envies.boite(but_box); cadre = panneau(g, Vector2(0, 0), Vector2(16 + Mobile.bord(), 16)); cadre.add_theme_stylebox_override("panel", Style.papier(10))
	# la console, en bas
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 16)
	var vp := VBoxContainer.new(); vp.add_theme_constant_override("separation", 2); portrait = Style.Portrait.new(84); portrait.mouse_filter = Control.MOUSE_FILTER_STOP; portrait.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND; portrait.gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: fiche.visible = not fiche.visible); vp.add_child(portrait); moral.theme_type_variation = "Gras"; moral.add_theme_font_size_override("font_size", 14); moral.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; vp.add_child(moral); h.add_child(vp); h.add_child(trait_())
	var gr := GridContainer.new(); gr.columns = 4; gr.add_theme_constant_override("h_separation", 12); gr.add_theme_constant_override("v_separation", 12); gr.size_flags_vertical = Control.SIZE_SHRINK_CENTER; for k: String in BESOINS: gr.add_child(besoin(k))
	h.add_child(gr); h.add_child(trait_())
	var vm := VBoxContainer.new(); vm.custom_minimum_size.x = 196; vm.add_theme_constant_override("separation", 5); vm.alignment = BoxContainer.ALIGNMENT_CENTER; metier.theme_type_variation = "Gras"; metier.add_theme_font_size_override("font_size", 15); metier.clip_text = true; metier.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; vm.add_child(metier); etat.theme_type_variation = "Pale"; vm.add_child(etat); perf.show_percentage = false; perf.custom_minimum_size.y = 6; perf.mouse_filter = Control.MOUSE_FILTER_PASS; vm.add_child(perf)
	var hn := HBoxContainer.new(); hn.add_theme_constant_override("separation", 9); vm.add_child(hn)
	for q: Array in [["cuisine", "faim"], ["mecanique", "cle"], ["charisme", "social"]]:
		var hq := HBoxContainer.new(); hq.add_theme_constant_override("separation", 4); hq.custom_minimum_size.x = 56; hq.mouse_filter = Control.MOUSE_FILTER_PASS; hq.add_child(Style.dessin(q[1], Style.LAITON_CLAIR, 20)); var ln := Style.etiquette("0", "Gras", 15); hq.add_child(ln); var vq := VBoxContainer.new(); vq.add_theme_constant_override("separation", 2); vq.mouse_filter = Control.MOUSE_FILTER_STOP; vq.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND; vq.gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: fiche.visible = not fiche.visible)
		var pq := jauge_(Vector2(56, 5)); vq.add_child(hq); vq.add_child(pq); niveaux[q[0]] = [ln, vq, pq]; hn.add_child(vq)
	if not Mobile.actif(): h.add_child(vm); h.add_child(trait_())
	else: but_box.add_child(vm); vm.theme = Style.theme() # sous la mission : la console doit tenir en largeur
	var vd := VBoxContainer.new(); vd.add_theme_constant_override("separation", 8); vd.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(vd); var hh := HBoxContainer.new(); hh.add_theme_constant_override("separation", 4); vd.add_child(hh); var vj := VBoxContainer.new(); vj.add_theme_constant_override("separation", 0); jour_.add_theme_font_size_override("font_size", 13); hh.add_child(vj); jour_.theme_type_variation = "Pale"; vj.add_child(jour_); horloge.theme_type_variation = "Titre"; horloge.add_theme_font_size_override("font_size", 24); vj.add_child(horloge); vj.custom_minimum_size.x = 86
	var pa := PanelContainer.new(); pa.add_theme_stylebox_override("panel", Style.creux(Style.VERT_FOND, 7)); pa.size_flags_horizontal = Control.SIZE_EXPAND_FILL; pa.size_flags_vertical = Control.SIZE_SHRINK_CENTER; bourse.theme_type_variation = "Titre"; bourse.add_theme_font_size_override("font_size", 19); bourse.add_theme_color_override("font_color", Style.MIRABELLE); bourse.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; pa.add_child(bourse); hh.add_child(pa)
	for q: Array in [["pause", 0, "Pause (Espace)"], ["v1", 1, "Vitesse normale (1)"], ["v3", 3, "Trois fois plus vite (2)"], ["v12", 12, "Très vite (3)"]]: var b := outil_("", q[0], vit.bind(q[1]), q[2]); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; vites[q[1]] = b; hh.add_child(b)
	var hb := HBoxContainer.new(); hb.add_theme_constant_override("separation", 6); vd.add_child(hb); hb.add_child(outil_("Rentrer", "maison", ville.rentrer, "Retourner chez toi") if en_ville() else outil_("Aménager", "maison", func() -> void: amenager.ouvrir(), "Meubles, murs, portes, papiers peints, sols"));
	hb.add_child(outil_("Me suivre", "suivre", func() -> void: salon.recentrer(), "Ramener la vue sur ton personnage (C)")); hb.add_child(outil_("Aide", "aide", func() -> void: notice.visible = not notice.visible, "Les commandes")); hb.add_child(outil_("Menu", "menu", ouvrir_systeme, "Sauvegarder, charger, réglages (Échap)"))
	jauges = panneau(h, Vector2(.5, 1), Vector2(0, -14)); jauges.theme = Style.theme(true); jauges.add_theme_stylebox_override("panel", Style.console(12))
	aide.text = AIDE_MOBILE if Mobile.actif() else AIDE; aide.add_theme_font_size_override("font_size", 15); aide.add_theme_constant_override("line_spacing", 5); var va := VBoxContainer.new(); va.add_child(Style.etiquette("Les commandes", "Titre")); va.add_child(aide); notice = panneau(va, Vector2(1, 1), Vector2(-16 - Mobile.bord(), -162)); notice.visible = false
	add_child(carte); fiche = panneau(fiche_(), Vector2(.5, 1), Vector2(0, -162)); fiche.visible = false; var hc := HBoxContainer.new(); hc.add_theme_constant_override("separation", 10); cours_ = [Style.etiquette("", "Gras", 15), jauge_(Vector2(180, 10)), Style.etiquette("", "Pale", 14)]; for x: Control in cours_: hc.add_child(x)
	cours = panneau(hc, Vector2(.5, 0), Vector2(0, 16)); cours.visible = false
	rac.add_child(liste); liste.anchor_left = .5; liste.anchor_right = .5; liste.anchor_top = 1; liste.anchor_bottom = 1; liste.offset_top = -154; liste.offset_bottom = -154; liste.grow_vertical = Control.GROW_DIRECTION_BEGIN; liste.grow_horizontal = Control.GROW_DIRECTION_BOTH; liste.add_theme_constant_override("separation", 6); liste.mouse_filter = Control.MOUSE_FILTER_IGNORE; liste.theme = Style.theme(true)
	rac.add_child(avis); avis.anchor_left = 1; avis.anchor_right = 1; avis.offset_left = -16 - Mobile.bord(); avis.offset_right = avis.offset_left; avis.offset_top = 16; avis.grow_horizontal = Control.GROW_DIRECTION_BEGIN; avis.mouse_filter = Control.MOUSE_FILTER_IGNORE; avis.add_theme_constant_override("separation", 8)
	menul.add_theme_constant_override("separation", 5); menu.add_theme_stylebox_override("panel", Style.papier(10)); menu.add_child(menul); menu.visible = false; rac.add_child(menu)
	voile.color = Color(.05, .04, .02, .45); voile.set_anchors_preset(Control.PRESET_FULL_RECT); voile.visible = false; rac.add_child(voile); var rv := VBoxContainer.new(); rv.add_theme_constant_override("separation", 10); rn.theme_type_variation = "Titre"; rv.add_child(rn); rt.add_theme_font_size_override("font_size", 20); rt.add_theme_constant_override("line_spacing", 5); rt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; rt.custom_minimum_size = Vector2(660, 84); rv.add_child(rt); var c := touche("Continuer", suite_recit); c.theme_type_variation = "Actif"; c.size_flags_horizontal = Control.SIZE_SHRINK_END; rv.add_child(c); panneau(rv, Vector2(.5, 1), Vector2(0, -40), voile).add_theme_stylebox_override("panel", Style.papier(22))
	if "--pui" in OS.get_cmdline_user_args(): add_child((load("res://outils/essai_ui.gd") as GDScript).new())
	if "--pdoigts" in OS.get_cmdline_user_args(): add_child((load("res://outils/essai_tactile.gd") as GDScript).new())
	var s := CylinderMesh.new(); s.top_radius = .10; s.bottom_radius = 0.; s.height = .22; s.radial_segments = 6; repere.mesh = s; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(1., .75, .15); mt.emission_enabled = true; mt.emission = Color(1., .6, .1); mt.emission_energy_multiplier = .8; repere.material_override = mt; repere.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; repere.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; salon.add_child(repere)
	systeme.salon = salon; systeme.partie = self; add_child(systeme); amenager.salon = salon; amenager.partie = self; add_child(amenager); amenager.installer(); add_child(ville); if en_ville(): ville.installer(); ville.accueillir.call_deferred()
	feu_visible.call_deferred(); Chat.installer.call_deferred(self); decors(); vit(1); afficher(); if not P.f.has("intro") and not salon.fige and not "--parcours" in OS.get_cmdline_user_args(): P.f.intro = 1; recit(INTRO)
func vit(v: int) -> void:
	vitesse = v; if simule: return
	salon.causerie.figer(v == 0)
	Engine.time_scale = mini(v, 4); for k: int in vites: vites[k].theme_type_variation = "Actif" if k == v else ""
func bloque() -> bool: return carte.visible or recit_ouvert or systeme.visible or ville.visible
func ouvrir_systeme() -> void: menu.visible = false; systeme.ouvrir()
func toast(t: String, fete := false) -> void:
	if simule: journal.append([t, P.t]); return
	var souci := "panne" in t or "FEU" in t or "−" in t or "mpossible" in t; var l := PanelContainer.new(); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; l.size_flags_horizontal = Control.SIZE_SHRINK_END; var cb := Style.cadre(Style.PAPIER, Style.FEUILLE if fete else (Style.ROUGE if souci else Style.LAITON), 9, 9, 1, 7); cb.border_width_left = 6; cb.content_margin_left = 14; l.add_theme_stylebox_override("panel", cb)
	var hl := HBoxContainer.new(); hl.add_theme_constant_override("separation", 9); hl.mouse_filter = Control.MOUSE_FILTER_IGNORE; l.add_child(hl); hl.add_child(Style.dessin("etoile" if fete else ("attention" if souci else "decor" if "umière" in t else "aide"), Style.FEUILLE if fete else (Style.ROUGE if souci else Style.LAITON), 20)); var lt := Style.etiquette(t, "", 15); var la := Style.police().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x; if la > 330.: lt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; lt.custom_minimum_size.x = 330
	hl.add_child(lt); avis.add_child(l); if avis.get_child_count() > 4: avis.get_child(0).free()
	l.modulate.a = 0.; l.create_tween().set_ignore_time_scale().tween_property(l, "modulate:a", 1., .2)
	await get_tree().create_timer(5., true, false, true).timeout; if is_instance_valid(l): l.queue_free()
var pages := []; var apres := Callable()
func recit(l: Array, fin := Callable()) -> void:
	if simule: if fin.is_valid(): fin.call()
	if simule: return
	pages.append_array(l); if fin.is_valid(): apres = fin
	if not recit_ouvert: recit_ouvert = true; voile.visible = true; suite_recit()
func suite_recit() -> void:
	if voyage: return
	if pages.is_empty():
		if salon.sons: salon.sons.taire()
		recit_ouvert = false; voile.visible = false; salon.scene_ = ""; var f := apres; apres = Callable(); if f.is_valid(): f.call(); avancer_histoire(); sauver()
		return
	var p: Array = pages.pop_front(); salon.scene_ = p[2] if p.size() > 2 else ""; voile.color.a = 0. if salon.scene_ != "" else .45; rn.text = p[0]; rn.visible = p[0] != ""; rt.text = p[1]; son("page", -14.); var qui: String = {"Toi": "moi", "Gus": "gus", "Lila": "lila", "Régis Vautour": "regis", "Odette": "odette", "Basile": "basile"}.get(p[0], ""); if salon.sons: salon.sons.taire()
	if qui == "" and salon.duree_voix("odette", p[1]) > 0.: qui = "odette" # sa lettre, sa voix a la radio
	if qui != "": salon.voix(qui, p[1])
func maj_file() -> void:
	if simule or not is_inside_tree(): return
	for c in liste.get_children(): c.queue_free()
	var l: Array = ([act] if not act.is_empty() else []) + file; var premier := true
	for e: Dictionary in l: # l'action en cours porte son nom, les suivantes seulement leur icone
		var b := outil_(e.nom + "   ×" if premier else "×", Style.symbole(e.nom), annuler.bind(e), "%s\nClique pour annuler" % e.nom); b.add_theme_stylebox_override("normal", Style.cadre(Color(Style.VERT, .95), Style.MIRABELLE if premier else Style.LAITON, 8, 16, 2 if premier else 1, 6)); b.add_theme_stylebox_override("hover", Style.cadre(Style.VERT_CLAIR, Style.ROUGE, 8, 16, 2 if premier else 1, 6)); liste.add_child(b); premier = false
func annuler(e: Dictionary) -> void:
	if is_same(e, act):
		if travaille(): toast("Pas question de filer avant la fin du service."); return
		if act.etat == "aller": salon.chemin = PackedVector2Array(); salon.but = ""
		finir(false)
	else: for k in range(file.size() - 1, -1, -1): if is_same(file[k], e): file.remove_at(k)
	maj_file()
func tout_annuler() -> bool: # faux si le personnage est au travail
	if travaille(): toast("Tu es au travail jusqu’à %d h." % METIERS[P.job.id].h[1]); return false
	file.clear(); if not act.is_empty(): annuler(act)
	oisif = 0.; maj_file(); return true
func ouvrir_menu(id: String, s: Vector2) -> void:
	for c in menul.get_children(): menul.remove_child(c); c.queue_free()
	menul.add_child(Style.etiquette(salon.maison.objets[id].nom + (" · en panne" if P.casse.has(id) else ""), "Titre", 19))
	for a: Dictionary in actions(id):
		if a.has("cache"): continue
		var pauvre: bool = a.cout > P.argent; var raison: String = a.si if a.si != "" else ("il te manque %d ƒ" % (a.cout - P.argent) if pauvre else "")
		var b := outil_(a.nom + ("" if raison == "" else "\n" + raison.left(1).to_upper() + raison.substr(1)), Style.symbole(a.nom), func() -> void: menu.visible = false; enfiler(id, a.nom)); b.disabled = raison != ""; b.add_theme_font_size_override("font_size", 16); b.tooltip_text = raison; menul.add_child(b)
		var d := HBoxContainer.new(); d.add_theme_constant_override("separation", 4); d.mouse_filter = Control.MOUSE_FILTER_IGNORE; if raison != "": d.modulate.a = .6
		if a.cout > 0 and "ƒ" not in a.nom: d.add_child(Style.etiquette("%d ƒ " % a.cout, "Gras", 15))
		for k: String in a.b: if a.b[k] >= 5: d.add_child(Style.dessin(k, Style.FEUILLE, 18)); d.add_child(Style.etiquette("+%d" % mini(100, int(a.b[k])), "Pale"))
		if a.has("comp"): d.add_child(Style.dessin("livre", Style.LAITON, 18)); d.add_child(Style.etiquette(COMP[a.comp[0]], "Pale"))
		b.add_child(d); d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); d.offset_right = -12; d.alignment = BoxContainer.ALIGNMENT_END; var la := d.get_combined_minimum_size().x; b.custom_minimum_size.x = b.get_combined_minimum_size().x + (la + 26. if la > 0. else 0.)
	menu.reset_size(); menu.visible = true; menu.position = (s + Vector2(10, 10)).clamp(Vector2(8, 8), (rac.size - menu.get_combined_minimum_size() - Vector2(8, 160)).max(Vector2(8, 8)))
func afficher() -> void: # les textes et les jauges : dix fois par seconde suffisent
	var neuf := Time.get_ticks_msec() * .001; if neuf >= hud or neuf < hud - 1.: hud = neuf + .1; tableau()
	pointer()
func tableau() -> void:
	envies.afficher(); jour_.text = JOURS[jourN() % 7].left(3) + ". · " + Saisons.NOMS[saisons.saison()].to_lower(); jour_.tooltip_text = "%s, %s" % [JOURS[jourN() % 7], saisons.demain()]; horloge.text = "%02d:%02d" % [int(heure()), int(P.t) % 60]; bourse.text = "%d ƒ" % P.argent
	for k: String in barres:
		var v: float = P.b[k]; var q: Array = barres[k]; q[4].modulate.a = 1. if v > q[3] + .001 else 0.; q[3] = v; q[0].value = v; var co := Style.jauge(v); if not co.is_equal_approx(q[1].bg_color): q[1].bg_color = co
		q[5].modulate = Color(1.3, .45, .35, .55 + .45 * sin(Time.get_ticks_msec() * .006)) if v < 20. else Color.WHITE; (q[6] as Control).tooltip_text = "%s : %d sur 100" % [BESOINS[k][0], v]
	var ch := salon.causerie.v != null; var libre_: bool = not ch and salon.scene_ == "" and not amenager.visible; cadre.visible = libre_ and not recit_ouvert; liste.visible = libre_ and not recit_ouvert; jauges.visible = libre_ and not recit_ouvert; notice.visible = notice.visible and libre_; avis.visible = salon.scene_ == ""
	var hu := humeur(); var mine := 0 if hu < 25. else (1 if hu < 45. else (2 if hu < 65. else 3)); moral.text = ["Au plus bas", "Morose", "Ça va", "En forme"][mine]; var cm := Style.jauge(hu).lightened(.25); if not cm.is_equal_approx(moral.get_theme_color("font_color")): moral.add_theme_color_override("font_color", cm)
	portrait.tooltip_text = "Moral : %d sur 100\nTon caractère, tes compétences, tes relations" % hu
	if jauges.visible: portrait.montrer(salon.joueur.p, [{fache = .35}, {}, {sourire = .35}, {sourire = .9}][mine], "%s|%d" % [salon.joueur.get_instance_id(), mine])
	if P.m < MISSIONS.size():
		var f := faits(); titre.text = MISSIONS[P.m].titre; var t := ""
		for i in f.size(): t += ("\n" if i > 0 else "") + ("✓ " if f[i] else "• ") + MISSIONS[P.m].buts[i]
		buts.text = t + salon.visites.indice() + ("" if mission() != "taxe" or not P.f.has("echeance") else "\nReste : %d jours, %d ƒ" % [ceili((P.f.echeance - P.t) / 1440.), P.f.du])
	else: titre.text = "Un samedi sur le quai"; buts.text = "Deux maisons, deux phares, et un bal tous les samedis soir. Profite."
	metier.text = "Sans emploi" if P.job.is_empty() else METIERS[P.job.id].rangs[int(P.job.rang)]; metier.tooltip_text = "" if P.job.is_empty() else METIERS[P.job.id].nom; perf.visible = not P.job.is_empty(); if perf.visible: perf.value = P.job.perf; perf.tooltip_text = "Performance au travail : %d sur 100" % P.job.perf
	etat.text = "Cherche une offre au téléphone" if P.job.is_empty() else "%s, %d à %d h" % [METIERS[P.job.id].nom, METIERS[P.job.id].h[0], METIERS[P.job.id].h[1]]
	for k: String in niveaux: niveaux[k][0].text = str(niv(k)); niveaux[k][2].value = progres(k); (niveaux[k][1] as Control).tooltip_text = "%s : %s" % [COMP[k], texte_niveau(k)]; lignes_[k][0].value = progres(k); lignes_[k][1].text = texte_niveau(k)
	if fiche.visible: moi_.text = caractere.texte(); gens_.text = "\n".join(salon.voisins.keys().map(func(k: String) -> String: return "%s : %s" % [Voisin.QUI[k].nom.get_slice(" ", 0), relations.etat(k)]))
	fiche.visible = fiche.visible and libre_ and not recit_ouvert; cours.visible = libre_ and not recit_ouvert and occupe() and act.a.has("comp")
	if cours.visible: var k: String = act.a.comp[0]; cours_[0].text = COMP[k]; cours_[1].value = progres(k); cours_[2].text = texte_niveau(k)
	var c := cible(); if c != "" and not en_ville() and not salon.voisins.has(c) and not salon.maison.objets.has(c): buts.text += "\nIl te manque : %s (Aménager)" % {telephone = "un téléphone", frigo = "un frigo", douche = "une douche", biblio = "une bibliothèque", gaziniere = "une gazinière"}.get(c, c); c = ""
	cible_ = c
var cible_ := ""
func pointer() -> void: # le repere flotte : a chaque image
	var c := cible_; var ch := salon.causerie.v != null; if c != "" and not salon.voisins.has(c) and not salon.maison.objets.has(c): c = ""
	repere.visible = c != "" and not ch and not recit_ouvert and not salon.fige; if not repere.visible: return
	var q: Vector3
	if salon.voisins.has(c): var w: Voisin = salon.voisins[c]; q = w.tete() + Vector3(0, .1, 0); repere.visible = w.visible and not w.dehors()
	else: var b: AABB = salon.maison.objets[c].boite; q = b.get_center() + Vector3(0, b.size.y / 2, 0)
	repere.position = q + Vector3(0, .28 + sin(Time.get_ticks_msec() * .004) * .05, 0); repere.rotation.y = Time.get_ticks_msec() * .002
func decors() -> void: # flaques et vaisselle visibles dans la maison
	if simule or not is_inside_tree(): return
	for k: String in ombres.keys(): if k.begins_with("f"): ombres[k].queue_free(); ombres.erase(k)
	for k: String in salon.maison.objets.keys(): if k.begins_with("flaque_"): salon.maison.objets.erase(k)
	etapes.montrer()
	for k: String in P.flaques:
		if not salon.maison.objets.has(k): continue
		var a: Vector2 = salon.maison.objets[k].acces; var pied := a; for d: Vector2 in [Vector2(0, .45), Vector2(-.4, .2), Vector2(.45, 0), Vector2(-.45, 0), Vector2(0, -.45)]: if salon.relie(a + d): pied = a + d; break
		var m := StandardMaterial3D.new(); m.albedo_color = Color(.45, .58, .62, .45); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = .03; var o := Moule.new(3); o.tour(m, Vector3.ZERO, [[.36, 0], [.34, .004], [0, .005]], 40, 1, Basis(), .10, 5); var g := o.finir(salon, false); g.position = Vector3(a.x, .003, a.y); g.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; ombres["f" + k] = g; salon.maison.objet("flaque_" + k, "Flaque", Vector3(a.x, .02, a.y), Vector3(.7, .05, .7), pied, atan2(a.x - pied.x, a.y - pied.y))
