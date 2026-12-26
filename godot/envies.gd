class_name Envies extends RefCounted
# Ce que ton personnage veut, la, maintenant : un defi du jour a finir avant 23 h et deux envies sans delai. Les etoiles gagnees s'echangent contre des avantages durables
# P.envies : l (envies en cours), pts, total, av (avantages acquis), serie (defis reussis d'affilee), jour, vus (dernieres envies, pour varier)
const AVANTAGES := { # nom, prix, ce que cela change
	vessie = ["Vessie de marin", 5, "La vessie baisse presque deux fois moins vite."],
	estomac = ["Estomac d’acier", 6, "La faim baisse d’un quart moins vite."],
	bricole = ["Coup de main", 7, "Deux fois moins de pannes, et des réparations plus sûres."],
	sourire = ["Sourire désarmant", 7, "Chaque amitié gagnée en conversation compte un tiers de plus."],
	comptable = ["Œil de comptable", 8, "Les factures baissent de 30 %."],
	memoire = ["Mémoire d’éléphant", 8, "Les compétences montent un tiers plus vite."],
	sommeil = ["Sommeil de plomb", 9, "Une nuit complète prend un quart de temps en moins."],
	patron = ["Chouchou du patron", 10, "Chaque journée de travail rapporte un quart de plus."]}
const PLUS := {maniaque = "Astiquer ce qui brille déjà", gourmand = "Composer un festin de restes", farceur = "Faire un canular téléphonique", solitaire = "Relire le même livre, sans témoin", fetard = "Danser comme si personne ne regardait", paresseux = "Ne rien faire, avec méthode", bricoleur = "Démonter la machine, pour voir", charmeur = "Répéter ton regard de braise"}
const LOIN := ["achat", "comp", "ami", "epargne", "promo", "coeur", "recolte", "fete"] # trop long pour une seule journee
var partie: Partie; var P: Dictionary:
	get: return partie.P
var E: Dictionary:
	get: return partie.P.envies
var verif := -1e9; var essai := Array(OS.get_cmdline_user_args()).any(func(q: String) -> bool: return q != "--mobile"); var tete: Button; var lignes := Label.new()
func _init(p: Partie) -> void: partie = p
func a(k: String) -> bool: return E.av.has(k)
func perte(k: String) -> float: return .6 if k == "vessie" and a("vessie") else (.75 if k == "faim" and a("estomac") else 1.)
func nom(id: String) -> String: return Voisin.QUI[id].nom.get_slice(" ", 0)
func a_meuble(id: String) -> bool: return P.meubles.any(func(m: Dictionary) -> bool: return m.id == id)
# ---------- ce qu'on peut vouloir ----------
func possibles() -> Array: # selon le moment, le caractere, les gens et la maison : [quoi, sujet, nombre, etoiles]
	var l := [["plat", "", 0, 1], ["etude", "", 0, 1], ["serein", "", 60, 2], ["gain", "", 60 + 20 * int(P.job.get("rang", 0)), 1]]
	for t: String in P.traits: l.append(["acte", PLUS[t], 0, 1]); l.append(["acte", PLUS[t], 0, 1])
	if partie.ordre() < 70.: l.append(["range", "", 75, 1])
	for c: String in Partie.COMP: if partie.niv(c) < 5: l.append(["comp", c, partie.niv(c) + 1, 2 + partie.niv(c) / 2])
	if not P.job.is_empty() and int(P.job.rang) < 3: l.append(["promo", "", int(P.job.rang) + 1, 4])
	l.append(["epargne", "", int(ceilf((P.argent + 150) / 100.)) * 100, 2])
	for id: String in Meubles.C: # quelque chose d'un peu trop cher, qui serve vraiment
		var pr: int = Meubles.C[id][1]; if (Meubles.USAGE.has(id) or Meubles.niveau(id) > 0) and pr >= 90 and pr > P.argent * .4 and pr < P.argent * 2.5 + 250 and not a_meuble(id) and Meubles.bloque(id, P.m) == "": l.append(["achat", id, 0, 2 + pr / 400])
	if not partie.simule: l += voisinage()
	return l
func voisinage() -> Array:
	var l := []; var R: Relations = partie.relations
	for id: String in partie.salon.voisins:
		if partie.salon.visites.loin(id) or partie.foyer.habite(id): continue
		var n: int = partie.amis_(id); l.append(["visite", id, 0, 1]); if n < 100: l.append(["ami", id, mini(100, (n / 20 + 1) * 20 if n >= 0 else 10), 2])
		for m: String in ["babyfoot", "echecs"]: if a_meuble(m): l.append(["jeu", id, m, 1])
		if Tons.FLIRT.has(id) and P.liens.couple == "" and n >= 20: l.append(["coeur", id, mini(100, R.coeur(id) + 15), 2])
	if partie.salon.voisins.size() >= 3: l.append(["fete", "", 3, 2])
	if P.f.has("canne"): l.append(["acte", "Pêcher au bout du ponton" if partie.sur_ile() else "Pêcher au bout du quai", 0, 1])
	if a_meuble("potager"): l.append(["recolte", "", 0, 2])
	return l
func texte(e: Dictionary) -> String:
	match e.k:
		"plat": return "Manger un vrai plat, cuisiné"
		"etude": return "Étudier au moins une heure"
		"serein": return "Avoir tous tes besoins au-dessus de %d" % e.n
		"gain": return "Gagner %d ƒ" % e.n
		"acte": return e.x
		"range": return "Vivre dans une maison impeccable"
		"comp": return "%s niveau %d" % [Partie.COMP[e.x], e.n]
		"promo": return "Décrocher une promotion"
		"epargne": return "Mettre %d ƒ de côté" % e.n
		"achat": return "T’offrir : %s (%d ƒ)" % [Meubles.C[e.x][0].left(1).to_lower() + Meubles.C[e.x][0].substr(1), Meubles.C[e.x][1]]
		"visite": return "Recevoir %s chez toi" % nom(e.x)
		"ami": return "Atteindre %d d’amitié avec %s" % [e.n, nom(e.x)]
		"jeu": return ("Une partie de baby-foot contre %s" if e.n is String and e.n == "babyfoot" else "Une partie d’échecs contre %s") % nom(e.x)
		"coeur": return "Faire chavirer un peu %s" % nom(e.x)
		"fete": return "Réunir trois invités chez toi"
		"recolte": return "Récolter tes légumes"
	return ""
func faite(e: Dictionary) -> bool:
	if e.ok: return true
	match e.k:
		"serein": return Partie.BESOINS.keys().all(func(k: String) -> bool: return k == "decor" or P.b[k] >= float(e.n))
		"range": return not partie.en_ville() and partie.ordre() >= float(e.n)
		"comp": return partie.niv(e.x) >= int(e.n)
		"promo": return not P.job.is_empty() and int(P.job.rang) >= int(e.n)
		"epargne": return P.argent >= int(e.n)
		"achat": return a_meuble(e.x)
		"ami": return partie.amis_(e.x) >= int(e.n)
		"coeur": return partie.relations.coeur(e.x) >= int(e.n) or P.liens.couple == e.x
		"visite": return not partie.simule and e.x in partie.jeux.invites()
		"fete": return partie.jeux.invites().size() >= int(e.n)
	return false
func acte(o: Dictionary) -> void: # une action vient de se terminer
	for e: Dictionary in E.l:
		match e.k:
			"plat": if o.nom == "Manger ton plat" or partie.simule and o.nom == "Cuisiner un bon plat": e.ok = 1
			"etude": if o.nom.begins_with("Étudier"): e.ok = 1
			"acte": if o.nom == e.x: e.ok = 1
			"jeu": if o.a.get("avec", "") == e.x and (("baby-foot" if str(e.n) == "babyfoot" else "échecs") in o.nom): e.ok = 1
			"recolte": if o.nom.begins_with("Récolter"): e.ok = 1
func gagne(n: int) -> void: # de l'argent rentre
	for e: Dictionary in E.l: if e.k == "gain": e.base = int(e.base) + n; if int(e.base) >= int(e.n): e.ok = 1
# ---------- le fil des jours ----------
func suivre() -> void:
	if P.t < verif and verif - P.t < 10. or P.m < 2 or essai: return
	verif = P.t + 2.; avancer()
func avancer() -> void:
	var j := partie.jourN()
	for e: Dictionary in E.l.duplicate():
		if faite(e): reussir(e)
		elif float(e.fin) > 0. and P.t > float(e.fin): E.l.erase(e); E.serie = 0; partie.toast("Défi du jour manqué : %s." % minuscule(texte(e)))
	if int(E.jour) != j and partie.heure() >= 7. and partie.heure() < 20.: E.jour = j; ajouter(true)
	if E.l.filter(func(e: Dictionary) -> bool: return float(e.fin) == 0.).size() < 2 and P.t >= float(E.get("repos", 0.)): ajouter(false)
func minuscule(t: String) -> String: return t.left(1).to_lower() + t.substr(1)
func cle(k: String, x: String) -> String: return k if k in ["comp", "achat", "ami", "epargne", "serein"] else k + x
func ajouter(du_jour: bool) -> void:
	var l := possibles().filter(func(q: Array) -> bool:
		if du_jour and q[0] in LOIN or cle(q[0], q[1]) in E.vus or E.l.any(func(e: Dictionary) -> bool: return e.k == q[0] and (e.k != "acte" or e.x == q[1])): return false
		return not faite({k = q[0], x = q[1], n = q[2], ok = 0}))
	if l.is_empty(): E.vus.clear(); return
	var sortes := {}; for q: Array in l: var t: Array = sortes.get_or_add(q[0], []); t.append(q) # d'abord le genre d'envie, sinon le catalogue de meubles prendrait toute la place
	var c: Array = (sortes[sortes.keys().pick_random()] as Array).pick_random(); E.vus.append(cle(c[0], c[1])); if E.vus.size() > 6: E.vus.pop_front()
	var e := {k = c[0], x = c[1], n = c[2], pts = int(c[3]) + (1 if du_jour else 0), fin = partie.jourN() * 1440. + 1380. if du_jour else 0., base = 0, ok = 0}; E.l.insert(0 if du_jour else E.l.size(), e)
	if du_jour: partie.toast("Défi du jour, avant 23 h : %s." % minuscule(texte(e)))
func reussir(e: Dictionary) -> void:
	E.l.erase(e); E.pts = int(E.pts) + int(e.pts); E.total = int(E.total) + int(e.pts); partie.ajouter("fun", 10); partie.son("niveau")
	if float(e.fin) > 0.:
		E.serie = int(E.serie) + 1; var n := mini(75, 20 + 10 * int(E.serie)); P.argent += n; partie.toast("Défi réussi, %d d’affilée : +%d ƒ, +%d étoile%s" % [E.serie, n, e.pts, "s" if e.pts > 1 else ""], true)
	else: E.repos = P.t + 120.; partie.toast("%s : +%d étoile%s" % [texte(e), e.pts, "s" if e.pts > 1 else ""], true)
func abandonner(e: Dictionary) -> void: E.l.erase(e); E.repos = P.t + 360.; boutique()
# ---------- a l'ecran ----------
func boite(ou: VBoxContainer) -> void: # sous la mission
	tete = partie.touche("", boutique); tete.flat = true; tete.tooltip_text = "Échanger tes étoiles contre des avantages"; Style.poser_icone(tete, "etoile"); ou.add_child(tete)
	lignes.add_theme_font_size_override("font_size", 14); lignes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; lignes.custom_minimum_size.x = 290; ou.add_child(lignes)
func afficher() -> void:
	tete.visible = P.m >= 2; lignes.visible = tete.visible and not E.l.is_empty(); if not tete.visible: return
	tete.text = "Envies · %d étoile%s" % [E.pts, "s" if int(E.pts) > 1 else ""]; tete.theme_type_variation = "Actif" if AVANTAGES.keys().any(func(k: String) -> bool: return not a(k) and int(E.pts) >= AVANTAGES[k][1]) else ""
	var t := []; for e: Dictionary in E.l: t.append("• %s%s" % [texte(e), " · encore %d h" % maxi(0, ceili((float(e.fin) - P.t) / 60.)) if float(e.fin) > 0. else ""])
	var s := "\n".join(t); if lignes.text != s: lignes.text = s; partie.cadre.reset_size.call_deferred() # la hauteur du texte n'est connue qu'apres
func boutique() -> void:
	if partie.bloque() and not partie.carte.visible: return
	var l := []; for k: String in AVANTAGES:
		var q: Array = AVANTAGES[k]; if a(k): continue
		l.append(["%s, %d étoiles : %s" % q, acheter.bind(k), "" if int(E.pts) >= q[1] else "encore %d" % (q[1] - int(E.pts))])
	if l.is_empty(): l.append(["Vendre 3 étoiles pour 60 ƒ", func() -> void: E.pts = int(E.pts) - 3; partie.gagner(60, "Étoiles vendues"); boutique(), "" if int(E.pts) >= 3 else "il en faut 3"])
	for e: Dictionary in E.l: if float(e.fin) == 0.: l.append(["Renoncer à : " + minuscule(texte(e)), abandonner.bind(e)])
	l.append(["Fermer", func() -> void: partie.carte.fermer(); partie.sauver()])
	partie.carte.montrer("Tes étoiles : %d" % E.pts, "Un avantage acquis l’est pour toujours." + ("" if E.av.is_empty() else " Déjà à toi : %s." % ", ".join(E.av.map(func(k: String) -> String: return AVANTAGES[k][0].to_lower()))), l)
func acheter(k: String) -> void:
	if a(k) or int(E.pts) < AVANTAGES[k][1]: return
	E.pts = int(E.pts) - int(AVANTAGES[k][1]); E.av.append(k); partie.son("mission", -8.); partie.toast("Avantage acquis : %s" % AVANTAGES[k][0], true); boutique()
