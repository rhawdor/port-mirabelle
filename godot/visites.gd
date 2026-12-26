class_name Visites extends CanvasLayer
# Qui est chez toi, et pourquoi : les voisins vivent leur vie, passent dans le chemin, viennent si on les invite, et sonnent de temps en temps
const RUE := 7.4; const BOUTS := [-9., 15.] # le chemin, de l'autre cote de la cloture
const DUREE := [90., 180.]; const ATTENTE := 25.; const TRAJET := [15., 35.] # en minutes de jeu
const EMPLOI := { # [jours, de, a, motif] : pris a ces heures-la
	gus = [[[0, 1, 2, 3, 4], 8., 12., "Gus est à l’atelier jusqu’à midi."]],
	lila = [[[0, 1, 2, 3, 4, 5, 6], 17., 20., "Lila est à l’antenne jusqu’à 20 h."]],
	regis = [[[0, 1, 2, 3, 4], 9., 12., "Régis est en réunion jusqu’à midi."], [[0, 1, 2, 3, 4], 14., 17., "Régis est en réunion jusqu’à 17 h."]],
	basile = [[[0, 1, 2, 3, 4], 14., 17., "Basile soude jusqu’à 17 h. On ne dérange pas quelqu’un qui soude."]],
	odette = []}
const CAFE := [2, 5, 6] # Odette passe prendre le cafe : mercredi, samedi, dimanche
const ELLE := ["lila", "odette"]
# etat de chacun, dans la sauvegarde : ou = "" (chez soi), "passe", "vient", "porte", "ici", "part" ; fin, motif ("invite", "imprevu", "histoire", "cafe"), revoir
var salon: Node3D; var V: Dictionary; var carte: PanelContainer; var mot: Label; var sorties := {}; var sortie_n := -1; var essai := false; var compte := []
var partie: Partie:
	get: return salon.partie
func t() -> float: return partie.P.t
func e(id: String) -> Dictionary: return V.qui.get_or_add(id, {ou = "", fin = 0., motif = "", revoir = 0.})
func nom(id: String) -> String: return Voisin.QUI[id].nom
func chez(id: String) -> bool: return e(id).ou == "ici"
func parmi(l: Array) -> Array: return salon.voisins.keys().filter(func(k: String) -> bool: return e(k).ou in l)
func noter(id: String, quoi: String) -> void: compte.append([id, quoi, t()])
func demarrer() -> void: # au chargement : chacun reprend sa place
	V = partie.P.vis; var neuf: bool = not V.has("qui"); V.merge({qui = {}, imprevu = t() + randf_range(2160., 3600.), histoire = -1., passant = t() + randf_range(150., 240.), jour = -1})
	essai = Array(OS.get_cmdline_user_args()).any(func(a: String) -> bool: return a in ["--pcoince", "--pvoisins", "--pparole", "--psons", "--pplans", "--pportes", "--phistoire"] or a.begins_with("--photo="))
	var h := partie.heure(); var debut: bool = partie.P.m == 0 and t() < 700. # le premier matin, ils sont deja au salon
	if neuf and h >= 7. and h < 22.5: # une partie d'avant : ils finissent leur visite et rentrent chez eux
		var k := 0; for id: String in salon.voisins: e(id).merge({ou = "ici", motif = "debut", fin = t() + (90. if debut else 12.) + k * (25. if debut else 8.)}, true); k += 1
	if partie.en_ville(): partie.ville.peupler()
	else: for id: String in salon.voisins:
		var w: Voisin = salon.voisins[id]; var q := e(id); if essai: q.ou = "ici"; q.fin = 1e12
		if q.ou in ["passe", "part"]: q.ou = ""
		if q.ou == "porte": q.ou = "vient"
		if q.ou == "": rentrer(w)
		elif q.ou == "vient": w.position = Vector3(BOUTS[1], 0, RUE)
	var b := VBoxContainer.new(); b.add_theme_constant_override("separation", 8); mot = Label.new(); mot.add_theme_font_size_override("font_size", 17); mot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.add_child(mot); var hb := HBoxContainer.new(); hb.alignment = BoxContainer.ALIGNMENT_CENTER; hb.add_theme_constant_override("separation", 10); b.add_child(hb)
	hb.add_child(partie.touche("Faire entrer", repondre.bind(true))); hb.add_child(partie.touche("Pas maintenant", repondre.bind(false)))
	var r := Control.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.theme = Style.theme(); add_child(r); carte = partie.panneau(b, Vector2(.5, 1), Vector2(0, -215), r); carte.visible = false
func arrivee(id: String) -> void: # nouveau venu dans l'histoire (Odette) : deja la, pour un premier cafe
	e(id).merge({ou = "ici", motif = "cafe", fin = t() + 150., revoir = 0.}, true)
func maintenant(id: String) -> void: # sur place tout de suite (controles)
	var w: Voisin = salon.voisins[id]; e(id).merge({ou = "ici", motif = "invite", fin = t() + 600.}, true); w.absent = false; w.visible = true; if w.ici().distance_to(Vector2(2.4, 0.)) > 9.: var c: Vector2 = dedans().pick_random()[0]; w.position = Vector3(c.x, 0, c.y)
func rentrer(w: Voisin) -> void: # de retour chez soi
	if w.assise or w.place > 0.: w.lever_si()
	w.arreter(); w.absent = true; w.visible = false; w.parle = false; w.position = Vector3(60, 0, 60 + 3 * Voisin.QUI.keys().find(w.id)); e(w.id).ou = ""
func partir(id: String) -> void: if not partie.en_ville() and e(id).ou in ["ici", "vient", "porte"]: e(id).ou = "part"; e(id).fin = t(); salon.voisins[id].arreter()
# ---------- quand peuvent-ils venir ? ----------
func loin(id: String) -> bool: return id == "odette" and not partie.sur_ile() and partie.P.m >= Partie.CH2 and not partie.P.f.has("feu_ile") # partie sur son ile
func insulaire(id: String) -> bool: return id == ("basile" if partie.P.f.has("bal") else "odette") # qui garde le phare de l'ile, et passe donc a pied
func present(id: String) -> bool: return e(id).ou in ["ici", "porte", "vient"]
func pris(id: String) -> String:
	for q: Array in EMPLOI[id]: if partie.jourN() % 7 in q[0] and partie.heure() >= q[1] and partie.heure() < q[2]: return q[3]
	return ""
func indisponible() -> bool: # on n'entre pas chez quelqu'un qui dort ou qui est sorti
	return partie.occupe() and partie.act.a.pose in ["couche", "absent"]
func besoin() -> String: # le voisin que l'histoire attend
	if partie.mission() == "taxe" and not partie.P.f.has("taxe"): return "regis"
	var c := partie.but_(); return c if salon.voisins.has(c) else ""
func refus(id: String) -> String: # ce qu'on sait avant meme d'appeler
	if loin(id): return "sur son île, sans téléphone"
	if e(id).ou in ["ici", "vient", "porte"]: return "déjà là" if e(id).ou == "ici" else "en route"
	var h := partie.heure(); if h < 8. or h >= 21.5: return "trop tard, ou trop tôt : 8 h à 21 h 30"
	if besoin() == id: return ""
	return "rappelle un peu plus tard" if e(id).revoir > t() else ""
func appels() -> Array: # ce que propose le telephone
	var l := []; for id: String in salon.voisins: l.append(partie.A("Inviter " + nom(id), 4, {social = 6}, {pose = "parler", si = refus(id), fin = inviter.bind(id)}))
	return l
func accord(id: String) -> bool:
	if besoin() == id or id == "odette": return true
	if partie.relations.froid(id): return false
	if partie.relations.couple(id): return true
	var a: int = partie.amis_(id); return a > -20 and randf() < clampf(.65 + a / 80., .2, 1.)
func inviter(id: String) -> void:
	if refus(id) != "": return
	if besoin() != id and pris(id) != "": partie.toast(pris(id)); noter(id, "occupe"); return
	if not accord(id): e(id).revoir = t() + 120.; partie.toast("%s %s." % [nom(id), "te fait la tête : des excuses, d’abord" if partie.relations.froid(id) else "ne peut pas venir pour l’instant"]); noter(id, "decline"); return
	var d := randf_range(TRAJET[0], TRAJET[1]); e(id).merge({ou = "vient", motif = "invite", fin = t() + d}, true); if salon.voisins[id].absent: attendre_dehors(id)
	noter(id, "invite"); partie.toast(("%s saute dans le bateau : une petite demi-heure." if partie.sur_ile() and not insulaire(id) else "%s arrive dans une demi-heure environ.") % nom(id), true)
func attendre_dehors(id: String) -> void: salon.voisins[id].position = Vector3(60, 0, 60 + 3 * Voisin.QUI.keys().find(id))
func boutons(id: String) -> Array: # ajoutes a la conversation
	if partie.en_ville(): return partie.ville.boutons(id)
	if partie.foyer.ici() and partie.foyer.habite(id): return []
	var il := "la" if id in ELLE else "le"
	if e(id).ou == "ici": return [[il.capitalize() + " raccompagner", func() -> void: salon.causerie.partir(); noter(id, "raccompagne"); partir(id), false]] if not essai else []
	if e(id).ou in ["passe", "porte", "part"]: return [[il.capitalize() + " faire entrer", func() -> void: salon.causerie.fermer(); entrer(id), indisponible()]]
	return []
func entrer(id: String) -> void:
	var w: Voisin = salon.voisins[id]; w.arreter(); w.attente = 0.; var q := e(id); if q.ou in ["passe", "part"]: q.motif = "invite"
	q.ou = "ici"; q.fin = t() + randf_range(DUREE[0], DUREE[1]); noter(id, "entre"); if w.ici().y < 6.3: var c: Array = dedans().pick_random(); w.chemin = salon.trouver(w.ici(), c[0], w); w.face = c[1]; w.attente = randf_range(6, 12)
func repondre(oui: bool) -> void:
	for id: String in parmi(["porte"]):
		if oui: entrer(id)
		else: noter(id, "refuse"); e(id).revoir = 0.; partie.toast("Une autre fois, alors. %s ne t’en veut pas." % nom(id)); V.imprevu = maxf(V.imprevu, t() + 4320.); partir(id)
		break
func indice() -> String: # sous la mission en cours, quand la personne attendue n'est pas la
	if V.is_empty(): return ""
	var id := besoin(); if id == "" or essai or e(id).ou in ["ici", "porte", "passe"]: return ""
	var la := "" if loin(id) else partie.ville.indice(id)
	if partie.en_ville(): return "" if not salon.voisins[id].absent else "\n%s : %s." % [nom(id), la if la != "" else "à croiser plus tard"]
	if e(id).ou == "vient": return "\n%s est en chemin." % nom(id)
	return "\n%s n’est pas là : invite-%s%s%s." % [nom(id), "la" if id in ELLE else "le", " au téléphone" if salon.maison.objets.has("telephone") else " quand tu %s verras passer" % ("la" if id in ELLE else "le"), "" if la == "" or partie.sur_ile() else ", ou prends un taxi : " + la]
# ---------- les lieux ----------
func dedans() -> Array: # places debout a l'interieur
	var l: Array = salon.coins_.filter(func(q: Array) -> bool: return salon.plan.ou(salon.plan.T, q[0], "sol") > 0); return l if not l.is_empty() else salon.coins_
func seuil() -> Array: # [ou attendre, vers ou regarder] : devant la porte d'entree la plus proche du portail
	if sortie_n == salon.grille_n: return sorties.ici
	sortie_n = salon.grille_n; var bon: Array = [Maison.PORTAIL + Vector2(-.7, -.4), Maison.PORTAIL + Vector2(-3., -3.)]; var m := 1000000; var pl: Plan = salon.plan; var d: Vector2i = salon.pres(Maison.PORTAIL)
	for w: Dictionary in pl.D.murs: for o: Dictionary in w.o: if o.t == "p":
		var c: Vector2 = Plan.A(w) + Plan.dir(w) * float(o.p); var n := Plan.normale(w)
		for s: float in [1., -1.]:
			var p: Vector2 = c + n * s * 1.2; if pl.ou(pl.T, p, "sol") > 0 or pl.ou(pl.T, c - n * s * .5, "sol") <= 0 or not salon.relie(p): continue
			var l: int = salon.grilleN.get_id_path(d, salon.pres(p)).size(); if l > 0 and l < m: m = l; bon = [p, c]
	sorties = {ici = bon}; return bon
# ---------- le temps ----------
func suivre() -> void: # a chaque image : qui part, qui vient
	if partie.en_ville(): carte.visible = false; partie.ville.suivre(); return
	if essai or partie.recit_ouvert: carte.visible = false; return
	var h := partie.heure(); var T := t(); var nuit := h >= 22.5 or h < 7.; var la := parmi(["ici"])
	la = la.filter(func(k: String) -> bool: return not partie.foyer.ici() or not partie.foyer.habite(k)) # celui qui habite la va et vient a sa guise : foyer.gd
	for id: String in la:
		var q := e(id); var w: Voisin = salon.voisins[id]; if w.occupe: continue
		if indisponible() or nuit or T >= q.fin: conge(id)
	for id: String in parmi(["vient"]): var w: Voisin = salon.voisins[id]; if w.absent and T >= e(id).fin: w.absent = false; w.visible = true; w.position = Vector3(BOUTS[1] if id != "lila" else BOUTS[0], 0, RUE); w.chemin.clear()
	for id: String in parmi(["porte"]):
		if T >= e(id).fin and not salon.voisins[id].occupe:
			partie.toast("%s a sonné, puis a continué sa route." % nom(id)); noter(id, "sans reponse"); partir(id)
			if e(id).motif == "histoire": V.histoire = T + 1440.
	if T >= V.passant:
		V.passant = T + randf_range(90., 200.); var l: Array = parmi([""]).filter(func(k: String) -> bool: return pris(k) == "" and not loin(k) and not partie.foyer.habite(k) and (insulaire(k) or not partie.sur_ile())); var b := besoin() # sur l'ile, seul son gardien passe a pied
		if h >= 8. and h < 21. and l.size() > 0 and parmi(["passe"]).is_empty(): var id: String = b if b in l and randf() < .6 else l.pick_random(); e(id).ou = "passe"; noter(id, "passe"); var w: Voisin = salon.voisins[id]; var s := randi() % 2; e(id).bout = BOUTS[1 - s]; w.absent = false; w.visible = true; w.position = Vector3(BOUTS[s], 0, RUE); w.rotation.y = PI / 2 if s == 0 else -PI / 2; w.chemin.clear()
	var accueille: bool = not indisponible() and salon.causerie.v == null and parmi(["ici", "vient", "porte"]).all(partie.foyer.habite) and partie.feu.is_empty(); var b := besoin()
	if b == "": V.histoire = -1.
	elif V.histoire < 0.: V.histoire = T + randf_range(90., 240.) # la personne attendue finit toujours par passer
	elif T >= V.histoire and accueille and h >= 9. and h < 20.: V.histoire = T + 2880.; V.imprevu = maxf(V.imprevu, T + 2880.); envoyer(b, "histoire"); return
	if partie.jourN() != int(V.jour) and h >= 8.25 and h < 10. and salon.voisins.has("odette") and not loin("odette") and accueille: V.jour = partie.jourN(); if partie.jourN() % 7 in CAFE: envoyer("odette", "cafe"); return
	if T >= V.imprevu and accueille:
		if h < 10. or h >= 19.: V.imprevu = T + 30.; return
		var l: Array = parmi([""]).filter(func(k: String) -> bool: return k != "odette" and pris(k) == "" and partie.amis_(k) > -10 and not partie.relations.froid(k)); if l.is_empty(): V.imprevu = T + 60.; return
		var poids := l.map(func(k: String) -> float: return 12. + partie.amis_(k) + partie.relations.coeur(k)); var x: float = randf() * poids.reduce(func(a: float, c: float) -> float: return a + c); var id: String = l[-1]
		for i in l.size(): x -= poids[i]; if x <= 0.: id = l[i]; break
		if randf() < .05 + maxf(0., partie.amis_(id)) / 200.: V.imprevu = T + randf_range(2880., 4320.); envoyer(id, "imprevu")
		else: V.imprevu = T + 60.
	var p := parmi(["porte"]); carte.visible = p.size() > 0 and salon.causerie.v == null and not partie.amenager.visible and not partie.systeme.visible and not indisponible()
	if carte.visible: var s := "%s sonne à la porte." % nom(p[0]); if mot.text != s: mot.text = s; carte.reset_size()
func envoyer(id: String, motif: String) -> void: e(id).merge({ou = "vient", motif = motif, fin = t()}, true); noter(id, motif)
func conge(id: String) -> void: # la visite se termine
	var w: Voisin = salon.voisins[id]; var premier: bool = e(id).motif == "debut"; partir(id); noter(id, "conge"); e(id).revoir = t() + 180.
	if salon.causerie.v == null and not indisponible() and salon.sons and not salon.sons.parle(): var m: String = Dialogues.ADIEU[id].pick_random(); salon.causerie.bulle(w, m, maxf(2.6, salon.duree_voix(id, m))); salon.sons.parler(id, m, w.position + Vector3(0, 1.5, 0), -9.)
	if premier and parmi(["ici"]).is_empty(): partie.toast("Te voilà au calme. Pour avoir de la visite : le téléphone.", true)
	else: partie.toast("%s rentre." % nom(id))
func sonner(id: String) -> void:
	var q := e(id); if q.motif == "invite" and not indisponible(): salon.bruit("sonnette", Vector3.INF, -12.); partie.toast("%s arrive." % nom(id), true); entrer(id); return
	if q.motif == "foyer": entrer(id); return
	if q.motif == "cafe" and not indisponible(): partie.toast("Odette passe prendre le café."); entrer(id); return # elle a la cle
	q.ou = "porte"; q.fin = t() + ATTENTE; salon.bruit("sonnette", Vector3.INF, -8.); if partie.vitesse > 1 and not indisponible(): partie.vit(1)
func conduire(w: Voisin, dt: float) -> bool: # vrai si le voisin est en route : il ne flane pas
	if partie.en_ville(): return partie.ville.conduire(w, dt)
	if partie.foyer.au_lit == w: partie.foyer.aller_au_lit(dt); return true
	var q := e(w.id); if q.ou == "ici":
		if w.dehors(): # on vient de l'inviter depuis le chemin
			if w.occupe: return false
			if w.chemin.is_empty(): w.chemin = route(w, dedans().pick_random()[0])
			w.marcher(dt); return true
		return false
	if w.absent: return true
	if w.occupe or w.place > 0.: return false
	if w.ami: w.quitter_ami()
	if w.assise: w.attente = 0.; return false
	if w.chemin.size() > 0: w.marcher(dt); return true
	var p := w.ici()
	match q.ou:
		"passe":
			if absf(p.x - q.get("bout", BOUTS[1])) < .3: rentrer(w)
			else: w.chemin = PackedVector2Array([Vector2(q.get("bout", BOUTS[1]), RUE)])
		"vient":
			if nuit_() : partir(w.id); return true
			var s: Vector2 = seuil()[0]; if p.distance_to(s) < .45: w.vers_point(seuil()[1]); sonner(w.id)
			else: w.chemin = route(w, s); if w.chemin.is_empty(): sonner(w.id)
		"porte":
			if p.distance_to(seuil()[0]) > .8: w.chemin = salon.trouver(p, seuil()[0], w)
			else: w.vers_point(seuil()[1]); w.tourner(dt); if w.clip != "idle": w.jouer("idle", .3)
		"part":
			if p.x > 30.: rentrer(w)
			elif w.dehors():
				if absf(p.x - BOUTS[1]) < .3: rentrer(w)
				else: w.chemin = PackedVector2Array([Vector2(BOUTS[1], RUE)])
			elif p.distance_to(Maison.PORTAIL) < .4: w.chemin = PackedVector2Array([Vector2(Maison.PORTAIL.x, RUE), Vector2(BOUTS[1], RUE)])
			elif t() > q.fin + 90.: rentrer(w) # personne ne reste enferme
			else: w.chemin = salon.trouver(p, Maison.PORTAIL, w)
		"": rentrer(w)
	return true
func nuit_() -> bool: return partie.heure() >= 22.5 or partie.heure() < 7.
func route(w: Voisin, a: Vector2) -> PackedVector2Array: # par le portail si l'on vient du chemin
	if not w.dehors(): return salon.trouver(w.ici(), a, w)
	var o := PackedVector2Array([Vector2(Maison.PORTAIL.x, RUE), Maison.PORTAIL]); o.append_array(salon.trouver(Maison.PORTAIL, a, w)); return o
