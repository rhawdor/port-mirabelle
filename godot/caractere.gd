class_name Caractere extends RefCounted
# Le caractere du joueur : deux traits, qui changent les besoins, le moral, les talents, et ce qu'il fait quand on le laisse tranquille
const COMBIEN := 2; const CONTRAIRES := {solitaire = "fetard", fetard = "solitaire"}
const TRAITS := { # nom, ce que cela change ; perte : vitesse a laquelle un besoin baisse ; talent : vitesse d'apprentissage
	maniaque = {nom = "Maniaque", dit = "Rayonne dans une maison rangée, dépérit dans le désordre. Se salit vite, du moins à son avis.", perte = {hygiene = 1.3}},
	gourmand = {nom = "Gourmand", dit = "A toujours un peu faim, mais savoure ses plats et apprend vite à cuisiner.", perte = {faim = 1.25}, talent = {cuisine = 1.35}},
	farceur = {nom = "Farceur", dit = "Réussit mieux ses farces et ses blagues. S’ennuie très vite.", perte = {fun = 1.25}},
	solitaire = {nom = "Solitaire", dit = "Se passe longtemps de compagnie. À partir de deux invités, compte les minutes.", perte = {social = .5}},
	fetard = {nom = "Fêtard", dit = "Adore une maison pleine. Supporte mal le silence.", perte = {social = 1.4}},
	paresseux = {nom = "Paresseux", dit = "Un rien suffit à son confort et à son bonheur. L’énergie, elle, fond.", perte = {energie = 1.2, confort = .6, fun = .85}},
	bricoleur = {nom = "Bricoleur", dit = "Apprend vite la mécanique, répare mieux, et tout casse moins. Cuisine comme on soude.", talent = {mecanique = 1.35, cuisine = .8}},
	charmeur = {nom = "Charmeur", dit = "Les mots doux lui viennent tout seuls. Remarque un cheveu de travers à dix mètres.", perte = {hygiene = 1.15}, talent = {charisme = 1.35}}}
const FEMININ := {gourmand = "Gourmande", farceur = "Farceuse", fetard = "Fêtarde", paresseux = "Paresseuse", bricoleur = "Bricoleuse", charmeur = "Charmeuse"}
const ENVIES := { # laisse a lui-meme, il fait cela
	maniaque = [["evier", "Laver la vaisselle"], ["lavabo", "Astiquer ce qui brille déjà"]], gourmand = [["frigo", "Composer un festin de restes"]], farceur = [["telephone", "Faire un canular téléphonique"]], solitaire = [["biblio", "Relire le même livre, sans témoin"]],
	fetard = [["radio", "Danser comme si personne ne regardait"]], paresseux = [["canape", "Ne rien faire, avec méthode"]], bricoleur = [["bureau", "Démonter la machine, pour voir"]], charmeur = [["lavabo", "Répéter ton regard de braise"]]}
var partie: Partie; var choisis := []
func _init(p: Partie) -> void: partie = p
func a(k: String) -> bool: return partie.P.traits.has(k)
func perte(k: String) -> float:
	var n := 1.; for t: String in partie.P.traits: n *= float(TRAITS.get(t, {}).get("perte", {}).get(k, 1.))
	return n
func talent(c: String) -> float:
	var n := 1.; for t: String in partie.P.traits: n *= float(TRAITS.get(t, {}).get("talent", {}).get(c, 1.))
	return n
func moral() -> float: # ce que la situation du moment lui fait, en bien ou en mal
	if partie.simule or partie.P.traits.is_empty(): return 0.
	var n := 0.; var gens: int = partie.salon.visites.parmi(["ici"]).size() if not partie.en_ville() else 0; var o := partie.ordre(); if partie.foyer.ici() and partie.salon.visites.chez(partie.foyer.avec()): gens -= 1 # celui qui vit la n'est pas un invite
	if a("maniaque") and not partie.en_ville(): n += 7. if o >= 75. else (-10. if o < 45. else 0.)
	if a("solitaire"): n += -9. if gens >= 2 else (4. if gens == 0 else 0.)
	if a("fetard"): n += 10. if gens >= 2 else (-3. if gens == 0 else 0.)
	return n
func plus(quoi: String) -> Array: # les actions que seul ce caractere propose
	match quoi:
		"frigo": if a("gourmand"): return [partie.A("Composer un festin de restes", 25, {faim = 62, fun = 22}, {cout = 12, fin = partie.mange, trajet = "manger", plat = "Festin de restes"})]
		"canape": if a("paresseux"): return [partie.A("Ne rien faire, avec méthode", 60, {confort = 100, fun = 42, energie = 15}, {pose = "assis"})]
		"telephone": if a("farceur"): return [partie.A("Faire un canular téléphonique", 15, {fun = 45, social = 10}, {pose = "parler", cout = 2, fin = func() -> void: partie.toast(["La poissonnerie te confirme : ils ont bien des soles, et elles ne répondent pas.", "Tu as commandé douze phares au nom de Vautour. Livraison mardi.", "Le maire a raccroché. Puis il a rappelé, pour connaître la suite."].pick_random())})]
		"biblio": if a("solitaire"): return [partie.A("Relire le même livre, sans témoin", 45, {fun = 52, confort = 14}, {pose = "lire", trajet = "lire"})]
		"radio": if a("fetard"): return [partie.A("Danser comme si personne ne regardait", 25, {fun = 56, energie = -9, hygiene = -5}, {pose = "debout"})]
		"lavabo": return ([partie.A("Astiquer ce qui brille déjà", 30, {fun = 34, hygiene = -4, decor = 8}, {})] if a("maniaque") else []) + ([partie.A("Répéter ton regard de braise", 40, {fun = 22}, {comp = ["charisme", 1.3], pose = "debout", fin = func() -> void: partie.toast(["Le miroir a rougi le premier.", "Un sourcil, puis l’autre. Le troisième essai était le bon."].pick_random())})] if a("charmeur") else [])
		"bureau": if a("bricoleur"): return [partie.A("Démonter la machine, pour voir", 60, {fun = 36, hygiene = -6}, {comp = ["mecanique", 1.2], pose = "assis", geste = "taper", fin = func() -> void: partie.toast(["Il reste deux pièces. Elle marche mieux sans.", "La touche « Z » est maintenant à la place du « E ». C’est plus moderne."].pick_random())})]
	return []
func envie() -> void: # rien ne presse : il suit son caractere, quelques fois par jour
	var P := partie.P; if P.traits.is_empty() or partie.en_ville() or P.t < float(P.f.get("envie", 0)): return
	var l := []; if a("bricoleur") and not P.casse.is_empty(): l = [[P.casse.keys()[0], "Réparer"]]
	elif a("maniaque") and not P.flaques.is_empty(): l = [["flaque_" + str(P.flaques.keys()[0]), "Éponger"]]
	else: for t: String in P.traits: l += ENVIES.get(t, [])
	l = l.filter(func(q: Array) -> bool:
		if not partie.simule and (not partie.salon.maison.objets.has(q[0]) or partie.salon.maison.objets[q[0]].get("isole", false)): return false
		var x := partie.trouver_action(q[0], q[1]); return not x.is_empty() and x.si == "" and x.cout * 8 <= P.argent)
	if not l.is_empty(): var q: Array = l.pick_random(); P.f.envie = P.t + 240.; partie.enfiler(q[0], q[1])
# ---------- le choix ----------
func nom(k: String) -> String: return FEMININ.get(k, TRAITS[k].nom) if not partie.simule and partie.salon.joueur.p.get("genre", 0.) <= .5 else TRAITS[k].nom
func texte() -> String: # « Maniaque et gourmande »
	if partie.P.traits.is_empty(): return "Pas encore décidé"
	var t := " et ".join(partie.P.traits.map(func(k: String) -> String: return nom(k).to_lower())); return t.left(1).to_upper() + t.substr(1)
func proposer() -> void: # une seule fois, des que le jeu laisse un moment de repit
	if partie.P.traits.is_empty() and not partie.P.f.has("traits") and not partie.imprevus.essai and not partie.bloque() and not partie.salon.fige: ouvrir()
func ouvrir() -> void: choisis = partie.P.traits.duplicate(); montrer()
func montrer() -> void:
	var c := partie.carte; var fini := choisis.size() == COMBIEN
	c.montrer("Quel genre de personne es-tu ?", "Choisis deux traits. Ils changent tes besoins, ton moral, tes talents, et ce que tu fais quand on te laisse tranquille.", [["C’est tout moi", valider, "" if fini else "encore %d à choisir" % (COMBIEN - choisis.size())], ["Plus tard", func() -> void: partie.P.f.traits = 1; c.fermer()]])
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 8); g.add_theme_constant_override("v_separation", 8)
	for k: String in TRAITS:
		var b := partie.touche(nom(k) + "\n" + TRAITS[k].dit, basculer.bind(k)); b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; b.custom_minimum_size = Vector2(400, 66); b.add_theme_font_size_override("font_size", 14); if k in choisis: b.theme_type_variation = "Actif"
		b.disabled = CONTRAIRES.get(k, "") in choisis; g.add_child(b)
	if fini: c.choix.get_child(0).theme_type_variation = "Actif"
	c.ajouter(g); c.panneau.reset_size()
func basculer(k: String) -> void:
	if k in choisis: choisis.erase(k)
	else: choisis.append(k); if choisis.size() > COMBIEN: choisis.pop_front()
	montrer()
func valider() -> void:
	partie.P.traits = choisis.duplicate(); partie.P.f.traits = 1; partie.carte.fermer(); partie.toast("Te voilà : %s." % texte().to_lower(), true); partie.sauver()
