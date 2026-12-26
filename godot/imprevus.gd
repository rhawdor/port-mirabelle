class_name Imprevus extends RefCounted
# Ce que personne n'avait prevu : tous les deux jours environ, un evenement et un choix a faire
# Une histoire : [titre, texte, condition, choix] ; un choix : [texte, effet qui rend ce qui s'est passe, raison du refus]
const RYTHME := [5760., 8640.] # quatre a six jours : plus souvent, ca lasse
const IDS := ["raton", "nain", "fete", "voleur", "mouette", "colis", "coupure", "concours", "rumeur", "lettre", "vendeur", "touriste"]
var partie: Partie; var essai := Array(OS.get_cmdline_user_args()).any(func(a: String) -> bool: return a != "--mobile"); var en_cours := ""
var P: Dictionary:
	get: return partie.P
var R: Relations:
	get: return partie.relations
func _init(p: Partie) -> void: partie = p
func suivre() -> void: # a chaque image, quand le temps passe
	if essai or partie.simule: return
	var I: Dictionary = P.imprevu; if not I.has("prochain"): I.prochain = P.t + randf_range(RYTHME[0], RYTHME[1]); I.get_or_add("vus", {})
	if P.t < float(I.prochain) or P.m < 3: return
	I.prochain = P.t + 20.; if not calme(): return
	var l := IDS.filter(func(k: String) -> bool: return possible(k) and P.t - float(I.vus.get(k, -99999.)) > 28800.) # pas deux fois en vingt jours
	if l.is_empty(): return
	I.prochain = P.t + randf_range(RYTHME[0], RYTHME[1]); lancer(l.pick_random())
func calme() -> bool: # rien d'autre n'occupe le joueur
	return not partie.en_ville() and not partie.bloque() and P.feu.is_empty() and partie.salon.causerie.v == null and not partie.amenager.visible and partie.salon.bal_ == null and partie.act.get("a", {}).get("pose", "") != "absent" and not partie.menu.visible
func dort() -> bool: return partie.occupe() and partie.act.a.pose == "couche"
func a_meuble(id: String) -> bool: return P.meubles.any(func(m: Dictionary) -> bool: return m.id == id)
func possible(k: String) -> bool:
	var h := partie.heure(); var nuit := h >= 23. or h < 5.; var jour := h >= 9. and h < 20.
	if dort() != (k == "voleur"): return false # seul le voleur reveille
	match k:
		"voleur": return nuit and P.argent >= 60
		"raton": return P.chat.is_empty() and h >= 19. or h < 1.
		"fete": return h >= 18. and h < 22. and not R.froid("lila") and not partie.sur_ile() and partie.salon.visites.pris("lila") == "" and not partie.salon.visites.chez("lila")
		"coupure": return h >= 19.5 and h < 23.5
		"mouette": return jour
		"nain", "colis", "concours", "rumeur", "touriste": return jour and not partie.sur_ile()
		"lettre": return jour and Tons.AMOUR.keys().any(func(q: String) -> bool: return R.coeur(q) >= 15 or partie.amis_(q) >= 40) and P.liens.couple == ""
	return jour
func lancer(k: String) -> void:
	P.imprevu.get_or_add("vus", {})[k] = P.t; en_cours = k; if dort(): partie.finir(false)
	if partie.vitesse != 1: partie.vit(1)
	var q := histoire(k); partie.son("sonnette" if k in ["colis", "vendeur", "touriste", "concours"] else "souci", -10.)
	partie.carte.montrer(q[0], q[1], q[2].map(func(x: Array) -> Array: return [x[0], conclure.bind(q[0], x[1]), x[2] if x.size() > 2 else ""]))
func conclure(titre: String, effet: Callable) -> void: # ce qui s'ensuit, puis la vie reprend
	var r: String = effet.call(); en_cours = ""; partie.decors(); partie.carte.montrer(titre, r, [["Continuer", func() -> void: partie.carte.fermer(); partie.sauver()]])
# ---------- effets ----------
func payer(n: int) -> int: var x := mini(n, P.argent); P.argent -= x; return x
func toucher(n: int) -> void: P.argent += n; partie.son("argent", -13.)
func bien(l: Dictionary) -> void: for k: String in l: partie.ajouter(k, l[k])
func panne(k: String) -> bool:
	if not partie.salon.maison.objets.has(k) or P.casse.has(k): return false
	P.casse[k] = 1; return true
func chance(p: float) -> bool: return randf() < p
func court(id: String) -> String: return Voisin.QUI[id].nom.get_slice(" ", 0)
func trop(n: int) -> String: return "" if P.argent >= n else "il te manque %d ƒ" % (n - P.argent)
func niveau(k: String, n: int) -> String: return "" if partie.niv(k) >= n else "%s niveau %d" % [Partie.COMP[k].to_lower(), n]
# ---------- les histoires ----------
func histoire(k: String) -> Array:
	match k:
		"raton": return ["Un invité dans la cuisine", "Un raton laveur est assis dans l’évier. Il a trouvé les restes, la petite cuillère et, apparemment, ses marques.", [
			["Le chasser à grands gestes", func() -> String:
				if chance(.5): bien({fun = 12, energie = -6}); return "Il sort par la fenêtre, avec la petite cuillère. Tu gardes la cuisine. C’est un match nul."
				partie.etapes.salir(3); bien({fun = -8, hygiene = -12}); return "Il a de meilleurs réflexes que toi. Trois assiettes plus tard, il part de lui-même, déçu."],
			["Lui préparer une assiette (8 ƒ)", func() -> String:
				payer(8); bien({fun = 24, social = 14}); partie.etapes.salir(1)
				if chance(.4): toucher(25); return "Il mange proprement, se lave les mains, et laisse sur la table une vieille pièce. Elle vaut 25 florins."
				return "Il mange proprement, se lave les mains et s’en va. Tu as reçu des humains moins polis.", trop(8)],
			["Fermer la porte de la cuisine et attendre", func() -> String: bien({faim = -14}); partie.etapes.salir(2); return "Il a fini le fromage, puis le beurre. Il a laissé les endives. Il a du goût."]]]
		"nain":
			if a_meuble("gnome"): return ["Disparition au jardin", "Ton nain de jardin a disparu. À sa place, un mot en lettres découpées : « Il est heureux. Ne le cherchez pas. »", [
				["Mener l’enquête auprès des voisins", func() -> String: bien({social = 22, energie = -8}); R.amitie("gus", 4); return "Gus l’a vu passer dans une brouette. La brouette venait de chez Odette. Au retour, le nain est là, face à la mer. Il a bronzé."],
				["Répondre par une lettre anonyme", func() -> String: bien({fun = 34}); return "Tu écris : « Rendez-le, ou je plante un flamant. » Le lendemain, il est revenu. Avec un petit manteau."],
				["Respecter son choix", func() -> String: bien({confort = 16, fun = 8}); return "Trois jours plus tard, tu reçois une carte postale du phare. Au dos, un tampon en forme de bonnet. Puis il rentre, comme si de rien n’était."]]]
			return ["Une apparition au jardin", "Un nain de jardin inconnu se tient devant ta porte. Il n’était pas là hier. Il a l’air de savoir des choses.", [
				["Le rendre au village", func() -> String:
					bien({social = 18}); for q: String in ["gus", "lila"]: R.amitie(q, 3)
					return "Il appartenait à tout le monde et à personne. On te remercie. On t’offre un café. On te parle de lui pendant une heure."],
				["Le revendre", func() -> String: toucher(30); bien({fun = -4}); return "Trente florins. En partant, tu jurerais qu’il a tourné la tête."],
				["Lui parler", func() -> String: bien({fun = 26, social = 10}); return "Il écoute très bien. Le lendemain, il a disparu. Il a sans doute d’autres rendez-vous."]]]
		"fete": return ["Lila n’est pas seule", "Lila est au portail avec onze personnes, un accordéon et un gâteau. « J’ai dit à l’antenne que tu faisais une fête. Tu fais une fête ? »", [
			["Ouvrir grand la porte", func() -> String:
				bien({fun = 60, social = 70, energie = -30, hygiene = -18, faim = 30}); R.amitie("lila", 10); partie.etapes.salir(5); P.t += 150.
				if partie.salon.voisins.has("gus") and not R.froid("gus") and chance(.5): R.amitie("gus", 5); R.rapprocher("gus", "lila", 6)
				if chance(.35) and panne("wc"): return "On a dansé sur le tapis, puis sur la table. Les toilettes n’ont pas survécu. Tout le monde a dit que c’était la meilleure fête de l’année."
				return "On a dansé sur le tapis, puis sur la table. Il reste cinq assiettes, trois chapeaux et une réputation."],
			["D’accord, mais une heure et sans accordéon", func() -> String: bien({fun = 25, social = 35, energie = -10}); R.amitie("lila", 3); partie.etapes.salir(2); P.t += 60.; return "L’accordéon est resté dehors. Il a joué quand même. Une soirée très correcte."],
			["Éteindre la lumière et ne plus respirer", func() -> String: R.amitie("lila", -8); bien({energie = 6}); return "« Je te VOIS », dit Lila à travers la porte. Ils vont chez Gus. On entend l’accordéon jusqu’à minuit."]]]
		"voleur": return ["Un bruit, en bas", "Il est tard. Quelqu’un marche dans le salon, sur la pointe des pieds. Il se cogne à la table basse. Il s’excuse auprès de la table.", [
			["Descendre en criant très fort", func() -> String:
				bien({energie = -14}); if chance(.6): bien({fun = 18}); return "Il a eu plus peur que toi. Il a filé en laissant son sac. Dedans : un sandwich et une lampe de poche."
				var n := payer(roundi(P.argent * .15)); return "Tu as crié. Il a crié. Vous avez crié ensemble. Puis il est parti avec %d florins." % n],
			["Lui proposer un café", func() -> String: bien({social = 25, fun = 20}); toucher(20); return "Il s’appelle Marcel. C’est sa première nuit. Il n’aime pas ça. À l’aube, il a trouvé une autre vocation et laissé 20 florins pour le café.", niveau("charisme", 2)],
			["Faire semblant de dormir", func() -> String: var n := payer(mini(140, roundi(P.argent * .3))); bien({confort = -20}); return "Tu dors très fort, avec application. Au matin, il manque %d florins. Il a fait la poussière sur la cheminée." % n]]]
		"mouette": return ["Attaque aérienne", "Une mouette vient d’entrer. Elle tient déjà ton pain et regarde ton porte-monnaie avec intérêt.", [
			["Négocier", func() -> String: bien({fun = 20, faim = -6}); return "Elle garde le pain, tu gardes le porte-monnaie. Un accord honnête. Vautour devrait prendre des leçons."],
			["Courir après elle", func() -> String:
				bien({energie = -12, fun = 14}); if chance(.45): toucher(18); return "Elle lâche tout au-dessus du jardin : ton pain, une fourchette en argent et un dentier. La fourchette vaut 18 florins."
				return "Elle vole. Tu cours. Le résultat était prévisible."],
			["Lui céder la cuisine", func() -> String: bien({hygiene = -10, faim = -10}); partie.etapes.salir(1); return "Elle repart vers midi. Elle a laissé une plume et des miettes. On dirait un pourboire."]]]
		"colis": return ["Une erreur de livraison", "Le facteur te laisse un colis et s’enfuit. L’étiquette dit : « R. Vautour. Personnel. NE PAS SECOUER. » Le colis fait un petit bruit de grelot.", [
			["Le porter à Régis", func() -> String: R.amitie("regis", 9); bien({energie = -5}); return "Il ouvre la porte, voit le colis, rougit. « Ce sont des documents. » Les documents font ding. Il te remercie deux fois."],
			["L’ouvrir, rien qu’un peu", func() -> String: bien({fun = 32}); R.amitie("regis", -7); R.amitie("lila", 4); return "Des chaussons à grelots. Taille quarante-trois. Lila en a parlé à l’antenne avant que tu refermes le carton."],
			["Le secouer", func() -> String: bien({fun = 18}); R.amitie("regis", 2); return "Ding. Ding ding. Tu recolles l’étiquette et tu le déposes à sa porte. Il ne saura jamais. Il se doutera."]]]
		"coupure": return ["Plus de lumière", "Tout s’éteint d’un coup. Dans le noir, le frigo pousse un dernier soupir. Dehors, le village entier dit « Ah ».", [
			["Réparer les plombs", func() -> String: bien({fun = 14, energie = -5}); partie.progresser("mecanique", 35.); R.amitie("gus", 4); return "Un fil, un tournevis, un gros mot. Tout se rallume. Gus, de sa fenêtre, lève un pouce.", niveau("mecanique", 1)],
			["Allumer des bougies", func() -> String: bien({confort = 24, fun = 18}); P.t += 60.; return "La maison est très belle, à la bougie. On ne voit plus la vaisselle. Le courant revient au bout d’une heure, presque à regret."],
			["Aller voir chez les voisins", func() -> String:
				bien({social = 34, energie = -6}); P.t += 60.; for q: String in ["gus", "lila"]: R.amitie(q, 3)
				return "Tout le monde est dans la rue. On parle, on regarde les étoiles. Quand la lumière revient, quelqu’un dit : « Dommage. »"]]]
		"concours":
			var n := partie.ordre(); return ["Le concours des belles maisons", "Trois personnes en imperméable attendent devant la porte, un carnet à la main. « La Gazette. Concours des belles maisons. Nous entrons, ou vous avez quelque chose à cacher ? »", [
				["Les faire entrer tout de suite", func() -> String:
					if n >= 75.: toucher(140); bien({fun = 30, social = 20}); return "Ils notent tout, même le paillasson. Premier prix : 140 florins, et une photo où tu fermes les yeux."
					if n >= 50.: toucher(35); return "« Honnête », dit le carnet. Prix d’encouragement : 35 florins. Tu te demandes ce qu’ils encouragent."
					bien({fun = -14}); R.amitie("lila", 3); return "L’article s’appelle « Vivre autrement ». Il y a une photo de l’évier. Lila l’a découpée. Elle trouve ça très courageux."],
				["Leur servir un café d’abord (12 ƒ)", func() -> String:
					payer(12); bien({social = 24}); if n >= 60. or partie.niv("charisme") >= 2: toucher(100); return "Après deux tasses, ils aimaient la maison. Après trois, ils aimaient tout le monde. Deuxième prix : 100 florins."
					return "Ils ont bu le café, repris du café, et oublié de noter la maison.", trop(12)],
				["« Elle est chez Gus, la belle maison »", func() -> String: R.amitie("gus", 6); bien({fun = 12}); return "Gus a gagné le prix du plus bel atelier. Il dit que ça ne lui fait rien. Il a encadré le diplôme."]]]
		"rumeur": return ["On parle de toi", "À la boulangerie, on se tait quand tu entres. D’après la rumeur, tu élèves en secret des homards dans la baignoire.", [
			["Démentir calmement", func() -> String:
				if chance(.35 + partie.niv("charisme") * .15): bien({social = 14}); partie.progresser("charisme", 25.); return "On te croit. On est même un peu déçu. La boulangère voulait en réserver deux."
				bien({social = -8}); return "« C’est exactement ce que dirait un éleveur de homards. »"],
			["En rajouter", func() -> String: bien({fun = 34}); R.amitie("lila", 6); R.amitie("regis", -3); return "Ils s’appellent Gérard et Monique, et ils savent compter. Lila t’invite à l’antenne. Régis demande si tu as un permis."],
			["Accuser Régis", func() -> String:
				R.amitie("regis", -10); for q: String in ["gus", "lila"]: R.amitie(q, 4); R.rapprocher(q, "regis", -4)
				return "Tout le monde trouve ça crédible. Régis passe la journée à montrer sa baignoire."]]]
		"lettre":
			var l: Array = Tons.AMOUR.keys(); l.sort_custom(func(x: String, y: String) -> bool: return R.coeur(x) * 3 + partie.amis_(x) > R.coeur(y) * 3 + partie.amis_(y)); var q: String = l[0]
			var trace_: String = {gus = "Le papier sent la sciure.", lila = "C’est écrit au dos d’une grille de programmes.", regis = "Le papier a un en-tête. On l’a découpé, mais pas assez."}[q]
			return ["Une lettre sans nom", "« Quand ta lumière est allumée, la rue est moins longue. » Pas de signature. " + trace_, [
				["Répondre, et glisser la réponse sous la bonne porte", func() -> String: R.aimer(q, 18); R.amitie(q, 6); bien({fun = 26, social = 20}); return "Tu écris une seule phrase. Le lendemain, %s te dit bonjour deux fois." % court(q)],
				["L’afficher sur la place", func() -> String: R.aimer(q, -15); R.amitie(q, -8); bien({fun = 14}); return "Tout le village admire le style. %s passe devant, très vite, en regardant ses chaussures." % court(q)],
				["La garder dans un livre", func() -> String: R.aimer(q, 6); bien({confort = 18, fun = 10}); return "Tu choisis un livre que tu relis souvent. Certaines choses n’ont pas besoin de réponse tout de suite."]]]
		"vendeur": return ["Pied dans la porte", "Un monsieur a glissé son pied dans ta porte. Le reste du monsieur suit, avec dix-huit volumes d’encyclopédie. « Tout y est, sauf la fin. »", [
			["Acheter les volumes A à C (45 ƒ)", func() -> String:
				payer(45); for x: String in Partie.COMP: partie.progresser(x, 45.)
				return "Tu sais tout sur l’abeille, le bateau et la cuisson. Tu ne sauras jamais rien du zèbre.", trop(45)],
			["Lui vendre quelque chose, à lui", func() -> String: toucher(40); partie.progresser("charisme", 30.); bien({fun = 20}); return "Il repart avec un vase d’Odette, 40 florins en moins et l’impression d’avoir fait une affaire.", niveau("charisme", 2)],
			["Fermer la porte, doucement mais complètement", func() -> String: bien({confort = 6}); return "Il a retiré son pied au dernier moment. Un professionnel. Il a laissé une chaussure."]]]
		"touriste": return ["Perdu, mais content", "Un touriste examine ta maison à la jumelle. « C’est bien le musée du nain de jardin ? J’ai fait six heures de car. »", [
			["Lui faire visiter Port-Mirabelle", func() -> String: bien({social = 34, energie = -16, fun = 12}); P.t += 90.; toucher(15); return "Trois rues, quatre heures de questions. Il a tout photographié, même le banc. Il te laisse 15 florins et son chapeau."],
			["« Oui. L’entrée est à dix florins »", func() -> String:
				toucher(10); bien({fun = 36}); if chance(.4): R.amitie("lila", 4)
				return "Il a adoré l’aile « cuisine ». Il a signé le livre d’or, qui est en réalité ta liste de courses."],
			["Lui louer le canapé pour la nuit", func() -> String: toucher(50); bien({confort = -22, hygiene = -8}); partie.etapes.salir(2); return "Cinquante florins. Il ronfle en plusieurs langues. Au petit déjeuner, il a trouvé que le musée fermait tôt."]]]
	return []
func dispute(a: String, b: String) -> void: # deux voisins se fachent chez toi
	var v: Dictionary = P.imprevu.get_or_add("vus", {}); if essai or not calme() or P.t - float(v.get("dispute", -99999.)) < 5760.: return # entre-temps ils se fachent sans arreter le jeu
	v.dispute = P.t; montrer_dispute(a, b)
func montrer_dispute(a: String, b: String) -> void:
	var na := court(a); var nb := court(b); var S := partie.salon; if partie.vitesse != 1: partie.vit(1)
	var parti := func(pour: String, contre: String) -> String:
		R.amitie(pour, 8); R.amitie(contre, -9); R.facher(contre, 6.); if S.visites.besoin() != contre: S.visites.partir(contre)
		return "%s hoche la tête, l’air d’avoir toujours eu raison. %s prend son manteau, l’air de ne jamais revenir. Ce qui veut dire : pas avant demain." % [court(pour), court(contre)]
	var calmer := func() -> String:
		if chance(.35 + partie.niv("charisme") * .13): R.rapprocher(a, b, 14); R.amitie(a, 4); R.amitie(b, 4); bien({social = 16}); partie.progresser("charisme", 25.); return "Tu parles de la pluie, puis du beau temps, puis de Vautour Plaza. Au bout de dix minutes, tout le monde rit. Personne ne sait plus pourquoi on criait."
		R.amitie(a, -3); R.amitie(b, -3); return "« Ne te mêle pas de ça ! » disent-ils ensemble. C’est la première fois qu’ils sont d’accord. C’est un début."
	var regarder := func() -> String: R.rapprocher(a, b, -6); bien({fun = 22}); return "Tu t’installes confortablement. Il y a eu des gestes, un mot en latin, et une cuillère. Tu recommandes."
	partie.carte.montrer("Le ton monte", "%s et %s se disputent dans ta maison. Les murs sont minces, les rancunes aussi." % [na, nb], [["Donner raison à " + na, conclure.bind("Le ton monte", parti.bind(a, b))], ["Donner raison à " + nb, conclure.bind("Le ton monte", parti.bind(b, a))], ["Calmer tout le monde", conclure.bind("Le ton monte", calmer)], ["Regarder, avec quelque chose à grignoter", conclure.bind("Le ton monte", regarder)]])
