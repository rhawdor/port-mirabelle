class_name Tons extends RefCounted
# Ce qu'on se dit quand le ton change : taquineries, reproches, excuses, sentiments, et les conversations des voisins entre eux
const TAQUINER := { # [toi, s'il en rit, sinon]
	basile = [["Vous avez capté des extraterrestres, cette nuit ?", "Un seul. Il demandait la météo marine. Je l’ai renvoyé vers Lila.", "Je ne plaisante pas avec les fréquences. À vous."], ["Avouez, vous parlez à vos radios.", "Elles, au moins, ne coupent jamais la parole.", "Elles me répondent mieux que certaines personnes."]],
	gus = [["Votre chapeau, il tient avec des clous ?", "Deux vis et de la bonne volonté. Rigole, va.", "Il a plus d’années de service que ta blague."], ["Votre gouttière siffle mieux que vous.", "Normal, c’est moi qui l’ai accordée.", "Laisse ma gouttière en dehors de ça."]],
	lila = [["Alors, toujours deux auditeurs ?", "Trois ! Il y a aussi un monsieur qui s’est trompé de bouton.", "C’est petit, ça. Comme mon audience. Mais c’est petit."], ["Ta mère a encore appelé l’antenne ?", "Elle a demandé si je mangeais. En direct. Pendant les infos.", "Ne mêle pas maman à ça, s’il te plaît."]],
	odette = [["Tu disparais encore, ou tu restes dîner ?", "Je reste dîner. Je disparaîtrai au moment de la vaisselle.", "Trois semaines ! On ne va pas en parler trois ans."], ["Tu as encore caché une clé dans le jardin ?", "Une seule ? Tu me sous-estimes, mon petit.", "Un peu de respect pour mes méthodes."]],
	regis = [["Vous dormez en cravate ?", "En nœud papillon. La cravate, c’est pour la sieste. … C’était de l’humour. Notez la date.", "Mon sommeil est couvert par le secret des affaires."], ["Ça se loue, un sourire comme le vôtre ?", "À l’heure. Avec caution. … Vous voyez, je m’améliore.", "Vous me faites perdre onze florins par minute."]]}
const VERITES := { # [toi, sa reponse] : une dispute, une vraie
	basile = ["Vous vous cachez derrière vos silences !", "Reçu. Fin de transmission."],
	gus = ["Vous ronchonnez pour qu’on vous laisse tranquille !", "Eh bien, ça ne marche pas assez. La porte, c’est par là."],
	lila = ["Tu racontes la vie des autres à l’antenne !", "Ah oui ? Eh bien demain, je raconterai la tienne. En boucle !"],
	odette = ["Tu m’as laissé une maison en panne et une énigme !", "Et toi, tu m’as laissé des miettes sur le tapis. Nous sommes quittes."],
	regis = ["Vous achetez tout parce que vous n’aimez rien !", "… C’est très injuste. Et assez bien formulé. Sortez de ma vue."]}
const FARCES := ["Tu lui colles un poisson en papier dans le dos.", "Tu as remplacé le sucre par du sel. Le café arrive.", "Tu as posé un coussin péteur. Un modèle ancien, très expressif."]
const FARCE := { # [s'il en rit, sinon]
	basile = ["Je l’avais entendu venir. Mais je n’ai rien dit, pour ne pas gâcher.", "Je vais écrire ceci dans mon carnet. À la page des regrets."],
	gus = ["Hm. Bien exécuté. Un peu de colle en trop.", "Tu te crois malin ? J’ai un marteau et de la mémoire."],
	lila = ["NON ! Oh, tu vas me le payer. C’était parfait. Tu vas me le payer !", "Super. Très drôle. J’ai une émission dans dix minutes."],
	odette = ["Amateur ! De mon temps, on y ajoutait une chèvre.", "J’ai passé l’âge. Et pourtant, j’ai passé peu d’âges."],
	regis = ["Je… On ne m’avait jamais fait de farce. Est-ce que c’est cela, avoir des amis ?", "Mon avocat trouvera cela hilarant. Au tarif de nuit."]}
const EXCUSES := {tu = "J’ai dépassé les bornes. Je te demande pardon.", vous = "Je regrette ce que j’ai dit. Je vous demande pardon."}
const TUTOYER := ["lila", "odette"]
const PARDON := { # [accepte, pas encore]
	basile = ["Bien reçu. La ligne est rétablie. À vous.", "Il y a encore de la friture. Réessayez plus tard."],
	gus = ["Ça va, ça va. On ne va pas en faire une charpente.", "Je n’ai pas fini de bouder. Reviens."],
	lila = ["Oh, viens là. De toute façon, je ne sais pas être fâchée plus d’un disque.", "Pas maintenant. J’ai encore deux chansons tristes à écouter."],
	odette = ["N’en parlons plus. Enfin si, un peu, mais demain.", "Laisse-moi être vexée encore un peu. J’y prends goût."],
	regis = ["Excuses acceptées. Sans intérêts de retard. C’est exceptionnel.", "Votre demande est à l’étude. Le délai est de rigueur."]}
const FROID := {
	basile = ["Je vous reçois. Mal.", "Silence radio, aujourd’hui."],
	gus = ["Quoi, encore ?", "J’ai des clous à trier. Seul."],
	lila = ["Ah. C’est toi.", "On est en pause publicitaire, là. Une longue."],
	odette = ["Tiens. Quelqu’un parle ? Ce doit être le vent.", "Je ne boude pas. Je médite dans ta direction."],
	regis = ["Je ne reçois pas. Surtout pas vous.", "Adressez-vous à mon absence de secrétaire."]}
const FLIRT := { # [toi, si cela prend, sinon]
	gus = [["Vous avez de beaux yeux, sous ce chapeau.", "Ils voient de moins en moins. Mais là, ils voient très bien.", "Tu dois avoir de la sciure dans les tiens."], ["Je casserais bien un robinet, pour vous revoir.", "Pas la peine de casser. Tu frappes, et j’ouvre.", "Laisse ce robinet tranquille."], ["Vous dansez, Gus ?", "Mal. Mais avec toi, je veux bien être ridicule.", "J’ai un genou. Il dit non."]],
	lila = [["Ta voix, la nuit, c’est mieux que le phare.", "Oh. Attends, redis-le, j’allume le micro. Non. C’est juste pour moi.", "C’est gentil, mais tu dis ça à toutes les radios."], ["Je pourrais t’écouter jusqu’à la fin des programmes.", "Il n’y a pas de fin des programmes. Je dis ça, je ne dis rien.", "Houlà. On va mettre un disque, plutôt."], ["Tu me passes une chanson ?", "Elle commence par ton prénom. Je l’ai écrite sur un ticket de bus.", "Les dédicaces, c’est le jeudi."]],
	regis = [["Sans votre attaché-case, vous êtes presque charmant.", "Il est vide, vous savez. Je le porte pour avoir quelque chose à tenir.", "Mon attaché-case et moi sommes très unis."], ["Vous avez déjà regardé la mer sans la vendre ?", "Une fois. À l’instant. Mais je crois que je ne regardais pas la mer.", "La mer n’est pas constructible. Je le regrette."], ["Je vous offre un café. Sans facture.", "Personne ne m’a rien offert depuis mon premier parking. J’accepte.", "Je ne mélange pas les affaires et le café."]]}
const AMOUR := {
	gus = {demande = ["Gus, et si on réparait tout ça à deux ?", "Il m’a fallu soixante-huit ans pour finir l’atelier. Je peux bien commencer autre chose."], tendre = [["Restez encore un peu.", "Je n’avais pas prévu de partir. J’ai même apporté mes pantoufles."], ["À quoi vous pensez ?", "À rien. Et je le fais très bien, à côté de toi."]], jaloux = "Je ne dis rien. Mais je le dis très fort.", rompre = ["Gus, je crois qu’on ferait mieux d’en rester là.", "Hm. Les bonnes choses aussi, ça se démonte. Laisse-moi ranger mes outils."]},
	lila = {demande = ["Lila, tu veux bien être ma fréquence préférée ?", "Oui ! Oui oui oui. Attends, il faut que j’appelle maman. Et mon autre auditeur."], tendre = [["Mets un disque et ne dis rien.", "Ne rien dire ? Moi ? Bon. Pour toi, je peux tenir une chanson."], ["À quoi tu penses ?", "À nous, en grandes ondes."]], jaloux = "Ah, d’accord. Tu diffuses sur plusieurs canaux, toi.", rompre = ["Lila, je crois qu’on devrait arrêter là.", "Oh. Alors ce soir, je ne passerai que des chansons où il pleut."]},
	regis = {demande = ["Régis, je vous propose une association. Sans contrat.", "Sans contrat ? Mais c’est terriblement risqué. … Où dois-je ne pas signer ?"], tendre = [["Posez ce téléphone.", "Voilà. Il sonne. Je n’y vais pas. C’est vertigineux."], ["À quoi pensez-vous ?", "À un terrain que je ne vendrai jamais. Nous y sommes assis."]], jaloux = "Je croyais avoir l’exclusivité. C’était pourtant implicite.", rompre = ["Régis, il vaut mieux nous arrêter là.", "Bien. Je vais classer le dossier. Tout en haut, là où je ne peux pas l’atteindre."]}}
# ---------- les voisins entre eux ----------
const AFFINITES := {"gus|lila": 25, "gus|odette": 60, "gus|regis": -45, "basile|gus": 20, "lila|odette": 45, "lila|regis": -35, "basile|lila": 35, "odette|regis": -40, "basile|odette": 70, "basile|regis": -10} # au premier jour ; noms dans l'ordre alphabetique
const ENTRE := { # bien : une causette ; mal : une dispute
	"gus|lila": {bien = [[["lila", "Gus, mon antenne penche encore."], ["gus", "C’est la maison qui penche. L’antenne, elle, est droite."]], [["gus", "J’ai écouté ton émission. Par accident."], ["lila", "Pendant deux heures ?"], ["gus", "C’était un long accident."]]], mal = [["gus", "Baisse ta musique, on n’entend plus les clous !"], ["lila", "Tes clous chantent faux, Gus !"]]},
	"gus|odette": {bien = [[["odette", "Tu as maigri, Gus."], ["gus", "C’est la veste. Elle a pris du poids."]], [["gus", "Ta porte grince toujours."], ["odette", "Elle ne grince pas, elle me prévient."]]], mal = [["gus", "Tu aurais pu me dire que tu partais !"], ["odette", "Et tu aurais voulu venir, vieux clou !"]]},
	"gus|regis": {bien = [[["regis", "Votre atelier, vous le vendriez combien ?"], ["gus", "Le prix d’un coup de marteau. Tu veux un devis ?"]], [["gus", "Ton costume a un fil qui dépasse."], ["regis", "Merci. … Pourquoi êtes-vous gentil ?"], ["gus", "C’est le fil qui m’énervait."]]], mal = [["regis", "Votre cabane gâche la vue de mes futurs clients !"], ["gus", "Et ta tête gâche la vue de ma cabane !"]]},
	"basile|gus": {bien = [[["basile", "Votre établi est très bien rangé."], ["gus", "Personne ne me l’avait jamais dit."]], [["gus", "Un transistor, ça se répare ?"], ["basile", "Tout se répare. Sauf les gens pressés."]]], mal = [["gus", "Vous avez touché à ma clé de douze !"], ["basile", "Elle était à la place de la treize. J’ai rétabli l’ordre."]]},
	"lila|odette": {bien = [[["lila", "Odette, une interview ? Juste une petite !"], ["odette", "D’accord, mais je mentirai sur tout."]], [["odette", "Tu manges, au moins ?"], ["lila", "Tu parles comme maman."], ["odette", "Ta mère a raison."]]], mal = [["lila", "Tu m’as laissée capter tes chiffres sans rien me dire !"], ["odette", "Tu l’aurais annoncé entre deux chansons !"]]},
	"lila|regis": {bien = [[["regis", "Combien, pour une publicité dans votre émission ?"], ["lila", "Pour vous ? Je la lirai en éternuant."]], [["lila", "Vous fredonniez, là."], ["regis", "Je calculais à voix haute. En do majeur."]]], mal = [["lila", "Vous vouliez raser ma radio pour des trottinettes !"], ["regis", "Des trottinettes électriques, mademoiselle. Un peu de rigueur !"]]},
	"basile|lila": {bien = [[["lila", "Basile, vous diriez « Radio Noyau » avec votre voix grave ?"], ["basile", "Radio Noyau. À vous."], ["lila", "J’ai des frissons."]], [["basile", "Votre émission a deux secondes de retard."], ["lila", "C’est moi qui ai deux secondes de retard."]]], mal = [["basile", "Vous avez parlé par-dessus mon silence."], ["lila", "C’est la radio, Basile ! Le silence, c’est une panne !"]]},
	"odette|regis": {bien = [[["odette", "Tu volais mieux les mirabelles que les terrains, Régis."], ["regis", "J’avais sept ans. Et de meilleures chaussures."]], [["regis", "Ce café est remarquable."], ["odette", "C’est de la chicorée."], ["regis", "Alors je n’ai rien dit."]]], mal = [["regis", "Votre jardin vaut une fortune, et vous y plantez des nains !"], ["odette", "Ils ont plus de conversation que toi !"]]},
	"basile|odette": {bien = [[["odette", "Vous vous souvenez de la tempête ?"], ["basile", "Laquelle ? Il y en avait une par semaine. Vous en étiez deux."]], [["basile", "Un long, deux courts."], ["odette", "Moi aussi, vieux phare."]]], mal = [["odette", "Cinquante ans, Basile ! Une carte postale, c’était trop ?"], ["basile", "J’en ai écrit quarante. Je n’avais plus de timbres. Ni de courage."]]},
	"basile|regis": {bien = [[["regis", "Cela rapporte, la réparation de radios ?"], ["basile", "Des nouvelles. De temps en temps."]], [["basile", "Votre montre avance de quatre secondes."], ["regis", "Elle avance toujours. C’est pour gagner."]]], mal = [["regis", "Un phare sans rendement, c’est une bougie prétentieuse !"], ["basile", "Et un homme sans silence, c’est un parasite sur la ligne."]]}}
static func paire(a: String, b: String) -> String: return a + "|" + b if a < b else b + "|" + a
static func recenser(note: Callable) -> void: # toutes les repliques, pour l'enregistrement des voix : note.call(qui, texte)
	for id: String in TAQUINER:
		for e: Array in TAQUINER[id] + FLIRT.get(id, []): note.call("moi", e[0]); note.call(id, e[1]); note.call(id, e[2])
		note.call("moi", VERITES[id][0]); note.call(id, VERITES[id][1])
		for t: String in FARCE[id] + PARDON[id] + FROID[id]: note.call(id, t)
	for t: String in EXCUSES.values(): note.call("moi", t)
	for id: String in AMOUR:
		var q: Dictionary = AMOUR[id]; for e: Array in [q.demande, q.rompre] + q.tendre: note.call("moi", e[0]); note.call(id, e[1])
		note.call(id, q.jaloux)
	for k: String in ENTRE: for l: Array in ENTRE[k].bien + [ENTRE[k].mal]: for e: Array in l: note.call(e[0], e[1])
