class_name Relations extends RefCounted
# Ce qui se passe entre les gens : froid, sentiments, jalousie, farces, et l'entente des voisins entre eux. Textes : tons.gd
# P.liens : entre (ecart a l'entente du premier jour), froid (fache jusqu'a tel moment), coeur (0 a 100), couple, jour (delais), dits (causettes deja entendues)
var partie: Partie
var L: Dictionary:
	get: return partie.P.liens
var c: Causerie:
	get: return partie.salon.causerie
func _init(p: Partie) -> void: partie = p
func nom(id: String) -> String: return Voisin.QUI[id].nom
func t() -> float: return partie.P.t
# ---------- etat ----------
func affinite(a: String, b: String) -> int: # -100 a 100, entre deux voisins
	var n: int = Tons.AFFINITES.get(Tons.paire(a, b), 0) + int(L.entre.get(Tons.paire(a, b), 0)); if "regis" in [a, b] and str(partie.P.f.get("fin", "")) == "ami": n += 25
	return clampi(n, -100, 100)
func rapprocher(a: String, b: String, n: int) -> void: var k := Tons.paire(a, b); L.entre[k] = clampi(int(L.entre.get(k, 0)) + n, -100, 100)
func froid(id: String) -> bool: return float(L.froid.get(id, 0.)) > t()
func facher(id: String, heures: float) -> void: L.froid[id] = maxf(float(L.froid.get(id, 0.)), t() + heures * 60.)
func coeur(id: String) -> int: return int(L.coeur.get(id, 0))
func aimer(id: String, n: int) -> void: L.coeur[id] = clampi(coeur(id) + n, 0, 100)
func couple(id: String) -> bool: return L.couple == id
func libre(cle: String) -> bool: return float(L.jour.get(cle, 0.)) <= t()
func attendre(cle: String, heures: float) -> void: L.jour[cle] = t() + heures * 60.
func amitie(id: String, n: int) -> void: # hors conversation
	partie.rel()[id] = clampi(partie.amis_(id) + n, -100, 100)
func etat(id: String) -> String: # une ligne pour la fiche
	var l := ["amitié %d" % partie.amis_(id)]; if couple(id): l.append(("vous êtes mariés" if partie.P.foyer.marie else "vit avec toi") if partie.foyer.habite(id) else "en couple avec toi")
	elif coeur(id) >= 25: l.append("a un faible pour toi")
	if froid(id): l.append("te fait la tête")
	var pire := ""; for q: String in partie.rel(): if q != id and partie.salon.voisins.has(q) and affinite(id, q) <= -25 and (pire == "" or affinite(id, q) < affinite(id, pire)): pire = q
	if pire != "": l.append("ne supporte pas " + nom(pire).get_slice(" ", 0))
	return ", ".join(l)
# ---------- chances ----------
func humour(id: String) -> float: # rira-t-il ?
	var g: float = Voisin.QUI[id].gouts.get("blague", 1.); var p := .4 + (g - 1.) * .28 + partie.amis_(id) / 160. + (.2 if partie.caractere.a("farceur") else 0.); return clampf(p * (.35 if froid(id) else 1.), .05, .95)
func charme(id: String) -> float:
	return clampf((.28 + partie.niv("charisme") * .08 + partie.amis_(id) / 220. + coeur(id) / 260. + (partie.humeur() - 50.) / 260. + (.18 if partie.caractere.a("charmeur") else 0.)) * (.2 if froid(id) else 1.), .05, .95)
func indulgence(id: String) -> float: return clampf(.45 + partie.niv("charisme") * .1 + partie.amis_(id) / 300. + (.2 if couple(id) else 0.), .15, .95)
# ---------- le menu ----------
func ouvrir() -> void: # d'autres facons de se parler
	c.vider(); var id := c.v.id; var plus := " · plus tard"
	if froid(id): c.bouton("Présenter tes excuses" + ("" if libre("excuses_" + id) else plus), excuser, not libre("excuses_" + id))
	c.bouton("Taquiner" + ("" if libre("taquin_" + id) else plus), taquiner, not libre("taquin_" + id)); c.bouton("Faire une farce" + ("" if libre("farce_" + id) else " · demain"), farcer, not libre("farce_" + id))
	if Tons.FLIRT.has(id):
		if couple(id): c.bouton("Un moment à deux" + ("" if libre("tendre_" + id) else " · demain"), tendre, not libre("tendre_" + id) or froid(id))
		var tot: bool = partie.amis_(id) < 20; c.bouton("Flirter" + (" · amitié 20" if tot else ("" if libre("flirt_" + id) else plus)), flirter, tot or not libre("flirt_" + id))
		if L.couple == "" and coeur(id) >= 40: var pret: bool = coeur(id) >= 60 and partie.amis_(id) >= 50 and not froid(id); c.bouton("Lui avouer tes sentiments" + ("" if pret else (" · amitié 50" if partie.amis_(id) < 50 else " · c’est un peu tôt")), avouer, not pret)
		partie.foyer.boutons(c)
		if couple(id): c.bouton("Rompre", rompre)
	c.bouton("Lui dire ses quatre vérités", disputer); c.bouton("Retour", func() -> void: c.menu(c.texte.text))
func echange(e: Array, suite: Callable) -> void: # toi, puis lui : suite decide laquelle des deux reponses, et ce qu'elle change
	var id := c.v.id; c.moi(e[0]); if not await c.patienter("moi", e[0], clampf(e[0].length() * .028, .9, 1.7)): return
	partie.vivre(6.); if c.v == null or c.v.id != id: return
	var ok: bool = suite.call(); if c.v == null: return
	var r: String = e[1] if ok or e.size() < 3 else e[2]; c.lui(r); c.menu(r)
func taquiner() -> void:
	var id := c.v.id; attendre("taquin_" + id, 3.)
	echange(Tons.TAQUINER[id].pick_random(), func() -> bool:
		var ok := randf() < humour(id); partie.ajouter("social", 8 if ok else 0); partie.ajouter("fun", 12 if ok else 0); c.lien(6 if ok else -4); return ok)
func farcer() -> void:
	var id := c.v.id; attendre("farce_" + id, 24.); c.vider(); c.dit.text = Tons.FARCES.pick_random(); c.dit.visible = true; c.texte.text = ""; if not await c.attendre(2.) or c.v == null: return
	partie.vivre(6.); if c.v == null: return
	var ok := randf() < humour(id) - .05; if ok: partie.ajouter("fun", 26); partie.ajouter("social", 10)
	else: facher(id, 10.)
	c.lien(9 if ok else -12); var r: String = Tons.FARCE[id][0 if ok else 1]; c.lui(r); c.menu(r)
func excuser() -> void:
	var id := c.v.id; attendre("excuses_" + id, 3.); var tu: bool = id in Tons.TUTOYER
	echange([Tons.EXCUSES.tu if tu else Tons.EXCUSES.vous] + Tons.PARDON[id], func() -> bool:
		var ok := randf() < indulgence(id); if ok: L.froid.erase(id); c.lien(8)
		return ok)
func disputer() -> void:
	var id := c.v.id; var w := c.v; var e: Array = Tons.VERITES[id]
	c.dire([["moi", e[0]], [id, e[1]]], func() -> void:
		c.lien(-18); facher(id, 24.); aimer(id, -25); partie.ajouter("social", -10); if couple(id) and coeur(id) < 20: separer(id)
		for q: Voisin in temoins(id):
			var a := affinite(q.id, id); if a <= -20: amitie(q.id, 4); q.ressentir({sourire = 1.}); partie.toast("%s a trouvé cela très réussi." % nom(q.id))
			elif a >= 40: amitie(q.id, -4); q.ressentir({fache = .8}); partie.toast("%s prend mal que tu t’en prennes à %s." % [nom(q.id), nom(id)])
		c.fermer(); partir_fache(w))
func partir_fache(w: Voisin) -> void: # il s'en va, sauf si l'histoire a besoin de lui
	if not partie.en_ville() and partie.salon.visites.besoin() != w.id: partie.salon.visites.partir(w.id)
	partie.sauver()
func temoins(id: String) -> Array: return partie.salon.voisins.values().filter(func(w: Voisin) -> bool: return w.id != id and not w.absent and not w.dehors() and (partie.en_ville() or partie.salon.visites.chez(w.id)))
# ---------- sentiments ----------
func flirter() -> void:
	var id := c.v.id; attendre("flirt_" + id, 2.)
	echange(Tons.FLIRT[id][c.choisir(id + "_flirt", Tons.FLIRT[id])], func() -> bool:
		var ok := randf() < charme(id); aimer(id, 12 if ok else -4); partie.ajouter("fun", 10 if ok else 0); partie.ajouter("social", 12 if ok else 3); c.lien(4 if ok else -3); jalousie(id); return ok)
func jalousie(id: String) -> void: # flirter ailleurs quand on est en couple
	var q: String = L.couple; if q == "" or q == id: return
	var la := temoins(id).filter(func(w: Voisin) -> bool: return w.id == q); if la.is_empty() and randf() > .3: return
	amitie(q, -20); aimer(q, -35); facher(q, 24.)
	if not la.is_empty(): var w: Voisin = la[0]; w.ressentir({fache = 1.}, 9.); c.bulle(w, Tons.AMOUR[q].jaloux, maxf(3., partie.salon.duree_voix(q, Tons.AMOUR[q].jaloux)))
	partie.toast("%s a tout vu." % nom(q) if not la.is_empty() else "On a tout raconté à %s. Dans un village de trois rues, c’est rapide." % nom(q))
	if coeur(q) < 20: separer(q)
func separer(id: String) -> void:
	if partie.foyer.habite(id): partie.foyer.partir()
	L.couple = ""; L.coeur[id] = 0; partie.ajouter("fun", -15); partie.toast("%s et toi, c’est fini." % nom(id))
func avouer() -> void:
	var id := c.v.id; var e: Array = Tons.AMOUR[id].demande
	c.dire([["moi", e[0]], [id, e[1]]], func() -> void: L.couple = id; aimer(id, 15); attendre("oubli", 48.); partie.ajouter("social", 40); partie.ajouter("fun", 40); c.lien(10); partie.toast("%s et toi : c’est officiel. Le village était au courant avant vous." % nom(id), true); partie.sauver(); c.menu(e[1]))
func tendre() -> void:
	var id := c.v.id; attendre("tendre_" + id, 20.); attendre("oubli", 72.); var l: Array = Tons.AMOUR[id].tendre; var e: Array = l[c.choisir(id + "_tendre", l)]
	c.dire([["moi", e[0]], [id, e[1]]], func() -> void:
		partie.vivre(25.); if c.v == null: return
		aimer(id, 10); partie.foyer.cajoler(60.); partie.ajouter("social", 45); partie.ajouter("fun", 35); partie.ajouter("confort", 25); c.lien(5); c.menu(e[1]))
func rompre() -> void:
	var id := c.v.id; var w := c.v; var e: Array = Tons.AMOUR[id].rompre
	c.dire([["moi", e[0]], [id, e[1]]], func() -> void: c.lien(-25); facher(id, 48.); separer(id); c.fermer(); partir_fache(w))
func quotidien() -> void: # l'amour s'use quand on ne s'en sert pas
	var q: String = L.couple; if q == "" or not libre("oubli"): return
	attendre("oubli", 24.); aimer(q, -12); if coeur(q) < 20: separer(q)
	else: partie.toast("%s trouve que tu te fais rare." % nom(q))
# ---------- les voisins entre eux ----------
func causette(a: String, b: String) -> Array: # [repliques, dispute ?] ; sans replique neuve, ils papotent tout bas
	var k := Tons.paire(a, b); if not Tons.ENTRE.has(k): return [[], false]
	var q: Dictionary = Tons.ENTRE[k]; var n := affinite(a, b)
	if partie.P.m >= 3 and not partie.en_ville() and libre("dispute") and libre("dispute_" + k) and randf() < clampf(.10 - n / 110., .02, .6): attendre("dispute", 8.); attendre("dispute_" + k, 40.); return [q.mal.duplicate(), true]
	var l := range(q.bien.size()).filter(func(i: int) -> bool: return libre("%s_%d" % [k, i])); if l.is_empty(): return [[], false]
	var i: int = l.pick_random(); attendre("%s_%d" % [k, i], 60.); return [q.bien[i].duplicate(), false]
func apres(a: String, b: String, mal: bool) -> void: # fin de leur conversation
	if not mal: rapprocher(a, b, 1); return
	rapprocher(a, b, -5); partie.imprevus.dispute(a, b)
