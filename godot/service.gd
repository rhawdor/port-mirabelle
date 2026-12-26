class_name Service extends RefCounted
# Au travail, une fois par semaine ouvree environ, il faut trancher. Memes cartes que les imprevus, et ils se partagent le calendrier
const RYTHME := [6, 10] # jours entre deux decisions : le reste du temps, la journee file
const HISTOIRES := {gazette = ["maire", "faute"], port = ["raccourci", "outil"], bistrot = ["critique", "client"]}; const PARTOUT := ["collegue", "heures", "chef"]
var partie: Partie; var P: Dictionary:
	get: return partie.P
var I: Imprevus:
	get: return partie.imprevus
func _init(p: Partie) -> void: partie = p
func suivre() -> void: # au milieu de la journee de travail
	if partie.simule or I.essai or not partie.travaille() or partie.act.t < partie.act.a.dur * .45 or partie.act.has("decide"): return
	partie.act.decide = 1; if not P.f.has("service"): P.f.service = partie.jourN() + 2
	if partie.jourN() < int(P.f.service): return
	var l: Array = (HISTOIRES[P.job.id] + PARTOUT).filter(func(k: String) -> bool: return k != str(P.f.get("service_vu", ""))); lancer(l.pick_random())
func lancer(k: String) -> void:
	P.f.service = partie.jourN() + randi_range(RYTHME[0], RYTHME[1]); P.f.service_vu = k; P.imprevu.prochain = maxf(float(P.imprevu.get("prochain", 0.)), P.t + 2880.) # jamais deux cartes de suite
	if partie.vitesse != 1: partie.vit(1)
	var q := histoire(k); partie.son("avis"); partie.carte.montrer(q[0], q[1], q[2].map(func(x: Array) -> Array: return [x[0], I.conclure.bind(q[0], x[1]), x[2] if x.size() > 2 else ""]))
func zele(n: float) -> void: P.job.perf = clampf(P.job.perf + n, -30., 100.)
func histoire(k: String) -> Array:
	var bien := I.bien; var chance := I.chance; var c: String = Partie.METIERS[P.job.id].comp; var doue: float = .3 + partie.niv(c) * .13
	match k:
		"maire": return ["Le discours du maire", "Le maire a prononcé vingt minutes de discours. Il s’est trompé de commune pendant dix-huit.", [
			["Tout imprimer, mot pour mot", func() -> String: zele(18.); bien.call({social = -8}); return "Le numéro s’arrache. Le maire ne te salue plus. Le maire d’en face, si."],
			["Corriger discrètement", func() -> String: zele(4.); I.toucher(30); return "Le maire te fait porter une bouteille et 30 florins « pour les fautes de frappe »."],
			["Ne garder que les applaudissements", func() -> String: bien.call({fun = 20}); zele(-6.); return "« Clap clap clap », page une. La rédaction est partagée. Toi, tu ris encore."]]]
		"faute": return ["Coquille en une", "Le journal est parti à l’impression avec « le phare fêtera ses cent anes ».", [
			["Courir arrêter les machines", func() -> String:
				bien.call({energie = -14}); if chance.call(doue): zele(22.); return "Tu arrives en criant. Tout s’arrête. Il n’y aura pas d’ânes."
				zele(6.); return "Trop tard de trois minutes. On a apprécié la course."],
			["Trouver des ânes", func() -> String: bien.call({fun = 24, social = 12}); zele(8.); return "Tu en trouves quatre. Personne ne compte. La fête est très réussie."],
			["Accuser le stagiaire", func() -> String: zele(-14.); return "Il n’y a pas de stagiaire. On te l’a fait remarquer."]]]
		"raccourci": return ["Le boulon de trop", "Le chalutier est remonté. Il reste un boulon dans ta main. Le capitaine attend.", [
			["Tout redémonter", func() -> String: bien.call({energie = -16, hygiene = -12}); zele(20.); return "C’était le boulon de l’hélice. Le capitaine t’offre un maquereau, et son respect."],
			["Dire que c’est une pièce de rechange", func() -> String:
				if chance.call(.5): bien.call({fun = 14}); return "Il l’a mis dans sa poche, très content du service."
				zele(-22.); return "Le chalutier est revenu à la rame. Il n’était pas content du service."],
			["Demander à voir la notice", func() -> String: zele(8. if partie.niv("mecanique") >= 2 else -4.); return "La notice est en norvégien. Tu as quand même montré le bon schéma." if partie.niv("mecanique") >= 2 else "La notice est en norvégien. Tu l’as tenue à l’envers."]]]
		"outil": return ["La clé de seize", "La clé de seize a disparu. Tout l’atelier se regarde.", [
			["En racheter une (25 ƒ)", func() -> String: I.payer(25); zele(16.); return "On retrouve l’ancienne le soir même. L’atelier a deux clés de seize, et une bonne opinion de toi.", I.trop(25)],
			["Fouiller les casiers", func() -> String: bien.call({social = -16}); zele(6.); return "Elle était dans le tien. Tu as été très digne."],
			["Travailler à la pince", func() -> String:
				if chance.call(doue): zele(14.); return "Personne n’y croyait. La pince non plus."
				zele(-8.); bien.call({confort = -14}); return "Trois écrous foirés et une ampoule au pouce. L’écrou va bien."]]]
		"critique": return ["Table quatre", "Un inconnu prend des notes entre deux bouchées. En cuisine, on murmure : « un critique ».", [
			["Lui faire ton meilleur plat", func() -> String:
				if chance.call(doue): zele(26.); I.toucher(40); return "Il a tout mangé, il a souri, et il a laissé 40 florins. C’était un représentant en stylos."
				zele(-6.); return "Il a noté quelque chose, longtemps. Tu as préféré ne pas lire."],
			["Le traiter comme tout le monde", func() -> String: zele(8.); return "Il demande l’addition et la recette. C’est la première fois qu’on les demande ensemble."],
			["Lire par-dessus son épaule", func() -> String: bien.call({fun = 18}); zele(-5.); return "« Pain, œufs, piles. » C’était sa liste de courses."]]]
		"client": return ["Une mouche dans la soupe", "Un client jure qu’il y a une mouche dans sa soupe. Il n’a pas commandé de soupe.", [
			["S’excuser et offrir le dessert", func() -> String: I.payer(8); zele(12.); return "Il reviendra demain, sans doute avec une autre mouche.", I.trop(8)],
			["Demander à voir la mouche", func() -> String: bien.call({fun = 22}); zele(4. if chance.call(.5) else -10.); return "Il la sort d’une petite boîte. Tout le bistrot applaudit."],
			["Lui servir une soupe", func() -> String: zele(9.); return "Il la trouve très bonne. La mouche aussi."]]]
		"collegue": return ["Une absence à couvrir", "Un collègue n’est pas venu. Il t’a laissé un mot : « Dis que j’ai la grippe. » Il est derrière la vitre, avec une canne à pêche.", [
			["Le couvrir", func() -> String:
				bien.call({social = 24}); if chance.call(.3): zele(-14.); return "Il est passé devant le patron avec trois truites. Tu as parlé d’une grippe de rivière."
				return "Personne n’a rien vu. Le soir, deux truites t’attendent, enveloppées dans le mot."],
			["Faire son travail en plus du tien", func() -> String: bien.call({energie = -18, fun = -10}); zele(20.); I.toucher(35); return "Double journée, et 35 florins de plus. Tes pieds demandent un avocat."],
			["Dire la vérité", func() -> String: zele(12.); bien.call({social = -20}); return "Le patron hoche la tête. À la pause, la table s’est curieusement vidée."]]]
		"heures": return ["Encore un petit effort", "Il est presque l’heure. Le patron entre, avec un sourire et une pile.", [
			["Rester (+45 ƒ)", func() -> String: bien.call({energie = -22, faim = -18, vessie = -20}); I.toucher(45); zele(10.); return "La pile est finie. Toi aussi. 45 florins, comptés deux fois."],
			["Négocier", func() -> String:
				if chance.call(.25 + partie.niv("charisme") * .15): I.toucher(30); return "Tu en fais la moitié, pour 30 florins. Il repart en se demandant ce qui s’est passé."
				zele(-8.); return "Il t’écoute avec attention, puis repose toute la pile."],
			["Partir à l’heure", func() -> String: bien.call({fun = 14, confort = 10}); zele(-7.); return "Le soleil est encore haut. La pile aussi, mais ce n’est plus ton problème."]]]
	return ["L’idée du chef", "Le chef propose que tout le monde vienne travailler en costume de poisson. « Pour l’esprit d’équipe. »", [
		["Venir en bar", func() -> String: bien.call({fun = 26, confort = -12}); zele(14.); return "Tu étais le seul poisson. Le chef a eu les larmes aux yeux."],
		["Dire que c’est une mauvaise idée", func() -> String:
			if chance.call(.3 + partie.niv("charisme") * .13): zele(18.); return "Silence. Puis : « Enfin quelqu’un d’honnête. » L’équipe respire."
			zele(-14.); return "Silence. Puis encore du silence. Il avait déjà acheté les écailles."],
		["Tomber malade ce jour-là", func() -> String: bien.call({social = -10, energie = 12}); return "Tu as raté les photos. Tu ne t’en remettras jamais, dis-tu."]]]
