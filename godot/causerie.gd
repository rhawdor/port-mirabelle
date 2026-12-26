class_name Causerie extends CanvasLayer
# Conversations avec les voisins : sujets, gouts, amitie, et debut de leur histoire
const SUJETS := [["bavarder", "Bavarder", 4], ["blague", "Raconter une blague", 9], ["bricolage", "Parler bricolage", 5], ["musique", "Parler musique", 5], ["ragots", "Ragoter", 5], ["compliment", "Complimenter", 6]]
const ENTREE := {
	basile = [["basile", "Basile Quetsch. Ancien gardien, réparateur de radios. Je vous reçois cinq sur cinq. C’est vous, la voix de l’autre bout ?"], ["basile", "Pardonnez-moi, je parle peu. J’ai surtout l’habitude d’écouter. À vous."]],
	odette = [["odette", "Alors, cette maison ! Tu as déplacé des choses. Je ne dis pas que c’est mal. Je le remarque."], ["odette", "Fais comme si je n’étais pas là. Enfin, pas trop : j’ai été absente trois semaines, j’ai du bavardage en retard."]],
	gus = [["gus", "Alors c’est toi, la famille d’Odette. Gus, la maison d’à côté. Je bricole."], ["gus", "Si quelque chose casse, tu m’appelles. Si rien ne casse, tu m’appelles aussi, mais tu ne le dis pas."]],
	lila = [["lila", "Psst ! C’est toi, la famille d’Odette ? Moi c’est Lila, Radio Noyau, 98.7. Deux auditeurs, dont ma mère."], ["lila", "Quand on se connaîtra mieux, je te raconterai un truc. Un truc bizarre, la nuit."]],
	regis = [["regis", "Quel intérieur… authentique. Régis Vautour, du groupe Vautour. Je bâtis l’avenir. Ici même, d’ailleurs."], ["regis", "Odette me doit une « taxe de vue sur mer ». Nous en reparlerons.", [["Cette taxe n’existe pas.", -5, "Elle existe depuis ce matin. J’ai déjeuné avec le maire."], ["Joli costume. On peut discuter ?", 8, "Du goût ! On pourrait presque s’entendre."]]]]}
const CONFIE := {regis = "Cette conversation n’a pas eu lieu.", basile = "Fin du message. Il a mis du temps à partir."} # apres le secret
const SECRET := {
	basile = ["Lui demander pourquoi il est parti", [["basile", "Une nuit de brouillard, j’ai cru que plus personne ne regardait ma lumière. Alors j’ai cherché un endroit où je n’en aurais plus besoin."], ["moi", "Et vous l’avez trouvé ?"], ["basile", "J’ai trouvé un établi près d’une fenêtre. Elle donnait au sud. En cinquante ans, je n’ai jamais tiré le rideau."]]],
	odette = ["Lui demander où elle ira", [["odette", "Moi ? Nulle part. Enfin, pas avant le printemps. Il y a une île, au large, dont le phare est éteint aussi."], ["moi", "Odette…"], ["odette", "Je regarde les cartes, c’est tout ! On a bien le droit de regarder des cartes."]]],
	gus = ["Lui parler d’Odette", [["gus", "Odette ? Têtue comme une porte rouillée. La meilleure voisine que j’ai eue."], ["gus", "La veille de son départ, elle bricolait sa vieille radio en rigolant toute seule.", [["Elle avait l’air inquiète ?", 4, "Inquiète, non. Pressée. Comme quelqu’un qui a trouvé quelque chose."], ["Vous l’avez laissée filer ?", -5, "Hé, doucement ! On ne « laisse » pas Odette. On s’écarte."]]]]],
	lila = ["Lui demander son secret", [["lila", "Chaque nuit après 22 h, une fréquence fantôme. Une voix qui répète des chiffres. Et cette voix…"], ["moi", "C’est Odette ?"], ["lila", "Mon antenne est trop faible pour en être sûre. Mais sa vieille radio, elle, pourrait la capter. Si quelqu’un réparait les ondes courtes."]]],
	regis = ["Lui demander ce qu’il cherche", [["regis", "Ce que je cherche ? Du terrain. Rien d’autre. Pourquoi, on vous a parlé de l’arbre ?"], ["moi", "Quel arbre ?"], ["regis", "Aucun arbre. Belle journée, n’est-ce pas ?"]]]}
var essai := "".join(Array(OS.get_cmdline_user_args()).filter(func(a: String) -> bool: return a.begins_with("--moitie=")).map(func(a: String) -> String: return a.trim_prefix("--moitie="))); var salon: Node3D; var S := {rel = {gus = 0, lila = 0, regis = 0, odette = 0, basile = 0}, su = {}, vu = {}, dits = {}}; var usure := {}; var v: Voisin; var jeton := 0; var avantDist := 0.
var panneau := PanelContainer.new(); var nom := Label.new(); var role := Label.new(); var jauge := ProgressBar.new(); var texte := Label.new(); var dit := Label.new(); var choix := HFlowContainer.new(); var amis := Label.new(); var survol := Label.new(); var bulles := []; var rac := Control.new(); var image_: Style.Portrait
func fichier() -> String: return Createur.chemin().replace("personnage", "partie").replace("essai", "partie_essai" + ("" if essai == "" else "_" + essai))
func charger_partie() -> void:
	var o: Variant = JSON.parse_string(FileAccess.get_file_as_string(fichier())) if FileAccess.file_exists(fichier()) else null; if not o is Dictionary: return
	if o.get("rel") is Dictionary: for k: String in S.rel: S.rel[k] = clampi(int(o.rel.get(k, 0)), -100, 100)
	salon.partie.lire(o.get("p"))
	for c in ["su", "vu", "dits"]: if o.get(c) is Dictionary: S[c] = o[c]
func sauver_partie() -> void: FileAccess.open(fichier(), FileAccess.WRITE).store_string(JSON.stringify(S))
func boite(c: Color, m := 14, bord := 2) -> StyleBoxFlat: return Style.cadre(c, Style.LAITON, m, 10, bord, 5)
func _ready() -> void:
	rac.set_anchors_preset(Control.PRESET_FULL_RECT); rac.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(rac); rac.add_child(panneau); rac.theme = Style.theme(); panneau.add_theme_stylebox_override("panel", Style.papier(16))
	panneau.anchor_left = .5; panneau.anchor_right = .5; panneau.anchor_top = 1; panneau.anchor_bottom = 1; panneau.offset_left = -470; panneau.offset_right = 470; panneau.offset_bottom = -20; panneau.offset_top = -196; panneau.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var hp := HBoxContainer.new(); hp.add_theme_constant_override("separation", 18); panneau.add_child(hp); image_ = Style.Portrait.new(124); image_.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; hp.add_child(image_); var b := VBoxContainer.new(); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.add_theme_constant_override("separation", 8); hp.add_child(b); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); b.add_child(h); nom.theme_type_variation = "Titre"; nom.add_theme_font_size_override("font_size", 23); h.add_child(nom); role.theme_type_variation = "Pale"; role.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(role)
	montre.theme_type_variation = "Gras"; h.add_child(montre); amis.text = "Amitié"; amis.theme_type_variation = "Gras"; h.add_child(Style.dessin("coeur", Style.ROUGE, 20)); h.add_child(amis); jauge.custom_minimum_size = Vector2(150, 12); jauge.size_flags_vertical = Control.SIZE_SHRINK_CENTER; jauge.show_percentage = false; h.add_child(jauge); pause_ = salon.partie.outil_("Pause", "pause", func() -> void: salon.partie.vit(1 if salon.partie.vitesse == 0 else 0), "Tout arrêter, même la voix (Espace)"); h.add_child(pause_)
	dit.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; dit.add_theme_font_size_override("font_size", 15); dit.theme_type_variation = "Pale"; b.add_child(dit); texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; texte.custom_minimum_size.y = 50; texte.add_theme_font_size_override("font_size", 19); b.add_child(texte); choix.add_theme_constant_override("h_separation", 8); choix.add_theme_constant_override("v_separation", 8); b.add_child(choix); panneau.visible = false
	survol.add_theme_stylebox_override("normal", boite(Color(Style.PAPIER, .97), 7, 1)); survol.visible = false; survol.mouse_filter = Control.MOUSE_FILTER_IGNORE; rac.add_child(survol)
var pause_: Button; var montre := Label.new()
const REPLIQUE := 3.; var du := 0. # minutes : une replique coute toujours pareil, lire et choisir ne coutent rien
func ecouler(dt: float) -> float: var n := minf(du, dt * 3.); du -= n; return n # l'horloge rattrape le temps parle en une seconde, sans saut
func figer(on: bool) -> void: # quelqu'un de reel t'appelle : l'horloge, la voix et les reponses attendent
	if pause_ == null: return
	pause_.text = "Reprendre" if on else "Pause"; pause_.theme_type_variation = "Actif" if on else ""; Style.poser_icone(pause_, "v1" if on else "pause"); choix.visible = not on
	if salon.sons: salon.sons.figer(on and v != null)
func bouton(t: String, f: Callable, non := false) -> void:
	var x := Button.new(); x.text = t; x.disabled = non; x.focus_mode = Control.FOCUS_NONE; if t == "Continuer": x.theme_type_variation = "Actif"
	for q: Array in [["Bavarder", "social"], ["Raconter une blague", "rire"], ["Parler bricolage", "cle"], ["Parler musique", "fun"], ["Ragoter", "social"], ["Complimenter", "coeur"], ["Au revoir", "croix"], ["Changer de ton", "coeur"], ["Taquiner", "rire"], ["Faire une farce", "rire"], ["Flirter", "coeur"], ["Un moment", "coeur"], ["Lui avouer", "coeur"], ["Rompre", "croix"], ["Lui dire ses", "feu"], ["Présenter tes", "social"], ["Retour", "deplier"]]: if t.begins_with(q[0]): Style.poser_icone(x, q[1])
	x.pressed.connect(f); choix.add_child(x)
func vider() -> void: for c in choix.get_children(): choix.remove_child(c); c.queue_free()
func entete() -> void: var r: int = S.rel[v.id]; nom.text = Voisin.QUI[v.id].nom; role.text = Voisin.QUI[v.id].role; amis.text = "Amitié %d" % r; jauge.value = maxi(r, 0); image_.montrer(v.p, Voisin.QUI[v.id].humeur, v.id)
func ouvrir(q: Voisin) -> void:
	v = q; jeton += 1; avantDist = salon.distV; panneau.visible = true; if salon.partie.vitesse != 1: salon.partie.vit(1)
	entete(); dit.visible = false
	if not S.vu.has(v.id): dire(ENTREE[v.id].duplicate(), func() -> void: S.vu[v.id] = 1; sauver_partie(); menu("À toi de jouer : de quoi veux-tu parler ?"))
	else: annoncer(accueil())
	if S.vu.has(v.id) and salon.duree_voix(v.id, texte.text) <= 0. and await attendre(1.6): parole(false, false)
func annoncer(t: String) -> void: menu(t); parole(false); salon.voix(v.id, t); finir_parole(v.id, t)
func finir_parole(q: String, t: String) -> void: # les levres s'arretent avec la phrase
	var d: float = salon.duree_voix(q, t); if d <= 0.: return
	var tour: int = salon.sons.tour_voix; if await attendre(d) and v and tour == salon.sons.tour_voix: parole(q == "moi", false)
var passe := false
func patienter(q: String, t: String, defaut: float) -> bool: # le temps que la phrase soit dite ; on peut la passer
	var d: float = salon.duree_voix(q, t); if d <= 0.: return await attendre(defaut)
	var k := jeton; var fin := Time.get_ticks_msec() + d * 1000. + 150.; passe = false; if d > 1.5: bouton("Passer", func() -> void: passe = true)
	while Time.get_ticks_msec() < fin and not passe and k == jeton:
		var t0 := Time.get_ticks_msec(); await get_tree().process_frame
		if not is_inside_tree(): return false
		if salon.partie.vitesse == 0: fin += Time.get_ticks_msec() - t0
	return k == jeton
func accueil() -> String:
	if salon.partie.relations.froid(v.id): return Tons.FROID[v.id].pick_random()
	var note: String = Dialogues.NOTE.get(v.id, {}).get(salon.partie.mission(), ""); var h: float = salon.partie.heure()
	if note != "" and randf() < .5: return note
	return Dialogues.ACCUEIL[v.id][3 if h > 21.5 or h < 6. else (2 if S.rel[v.id] >= 35 else (1 if S.rel[v.id] >= 10 else 0))].pick_random()
func partir() -> void: # au revoir : une derniere phrase, sans bloquer
	var w := v; var t: String = Dialogues.ADIEU[w.id].pick_random(); fermer(); bulle(w, t, maxf(2.6, salon.duree_voix(w.id, t))); if salon.sons: salon.sons.parler(w.id, t, w.position + Vector3(0, 1.5, 0), -7.)
func fermer() -> void:
	if v == null: return
	if salon.sons: salon.sons.taire()
	jeton += 1; v.occupe = false; v.parle = false; v.attente = randf_range(4, 9); if not v.assise: v.jouer("idle", .3)
	v = null; salon.joueur.parle = false; if salon.joueur.clip == "parler": salon.joueur.jouer("idle", .3)
	panneau.visible = false; salon.distV = avantDist
func menu(t: String) -> void:
	ecrire(t); vider(); entete(); var su: Dictionary = S.su.get(v.id, {})
	for s: Array in SUJETS:
		var g: float = Voisin.QUI[v.id].gouts.get(s[0], 1.); var note := "" if not su.has(s[0]) else (" · déteste" if g < 0 else (" · adore" if g > 1.2 else (" · bof" if g < .8 else " · aime bien"))); var non: bool = s[0] == "compliment" and S.rel[v.id] < 10
		bouton(s[1] + (" · amitié 10" if non else note), sujet.bind(s), non)
	if not S.vu.has("secret_" + v.id): var ok: bool = S.rel[v.id] >= 35; bouton(SECRET[v.id][0] + ("" if ok else " · amitié 35"), func() -> void: dire(SECRET[v.id][1].duplicate(), func() -> void: S.vu["secret_" + v.id] = 1; sauver_partie(); annoncer(CONFIE.get(v.id, "Voilà. Tu sais tout ce que je sais."))), not ok)
	for x: Array in salon.partie.saisons.boutons(v.id) + salon.partie.extras(v.id) + salon.visites.boutons(v.id): bouton(x[0], x[1], x[2])
	bouton("Changer de ton" + (" · te fait la tête" if salon.partie.relations.froid(v.id) else ""), salon.partie.relations.ouvrir); bouton("Au revoir", partir)
func parole(moi: bool, on := true) -> void: # qui parle, avec gestes et levres
	var j: Humain = salon.joueur; j.parle = on and moi; v.parle = on and not moi; j.jouer("parler" if on and moi else "idle", .35)
	if not v.assise: v.jouer("parler" if on and not moi else "idle", .35)
	if on: (j if moi else v).t = randf() * 20 if moi or not v.assise else v.t
func attendre(s: float) -> bool: var k := jeton; await get_tree().create_timer(s).timeout; return k == jeton
func ecrire(t: String) -> void: # la phrase s'affiche au rythme de la parole
	texte.text = t; texte.visible_ratio = 0.; var tw := create_tween(); tw.tween_property(texte, "visible_ratio", 1., clampf(t.length() * .013, .25, 1.4))
func moi(t: String) -> void: du += REPLIQUE; dit.text = "Toi : " + t; dit.visible = true; texte.text = ""; vider(); parole(true); salon.voix("moi", t)
func lui(t: String) -> void: parole(false); ecrire(t); salon.voix(v.id, t); finir_parole(v.id, t)
func choisir(cle: String, l: Array) -> int: # un echange pas encore entendu, sinon le plus ancien
	var d: Array = S.dits.get_or_add(cle, []); var libres := range(l.size()).filter(func(i: int) -> bool: return not d.any(func(x: Variant) -> bool: return int(x) == i))
	var i: int = libres.pick_random() if libres.size() > 0 else int(d[0]); d.erase(i); d = d.filter(func(x: Variant) -> bool: return int(x) != i); d.append(i); S.dits[cle] = d; return i
func sujet(s: Array) -> void:
	var id := v.id; var g: float = Voisin.QUI[id].gouts.get(s[0], 1.); var cle: String = id + s[0]; var u: Array = usure.get(cle, [0., 0.]); var tps: float = salon.partie.P.t; var n := maxf(0, u[0] - maxf(0., tps - u[1]) / 45.); usure[cle] = [n + 1, tps]
	var su: Dictionary = S.su.get_or_add(id, {}); su[s[0]] = 1; var l: Array = Dialogues.ECHANGES[id][s[0]]; var e: Array = l[choisir(cle, l)]
	moi(e[0]); if not await patienter("moi", e[0], clampf(e[0].length() * .028, .9, 1.7)): return
	salon.partie.apres_sujet(s[0]); if v == null: return # l'heure du travail a sonne
	if n >= 4: lui(Dialogues.FINI[id].pick_random()); menu(texte.text); return
	var gain := -3 if g < 0 else maxi(1, roundi(s[2] * g * (.85 + salon.partie.humeur() / 250.) / (1 + n * .3) * (.4 if salon.partie.relations.froid(id) else .8) * (1.3 if s[0] == "blague" and salon.partie.caractere.a("farceur") else 1.))); lui(e[1]); reponses(e[2], gain, true)
func reponses(l: Array, gain: int, suite: bool) -> void:
	vider(); for c: Array in l: bouton(c[0], repondre.bind(c, gain, suite))
func repondre(c: Array, gain: int, suite: bool) -> void:
	moi(c[0]); if not await patienter("moi", c[0], clampf(c[0].length() * .028, .8, 1.5)): return
	var fin: int = gain + (c[1] if gain >= 0 else maxi(0, c[1])); lien(fin); lui(c[2])
	if suite and gain > 0 and randf() < .4: # il relance la conversation
		vider(); if not await patienter(v.id, c[2], clampf(c[2].length() * .035, 1.6, 3.)): return
		var l: Array = Dialogues.RELANCES[v.id]; var q: Array = l[choisir(v.id + "_relance", l)]; dit.visible = false; lui(q[0]); reponses(q[1], 1, false); return
	var t := texte.text; menu(t); if salon.duree_voix(v.id, t) <= 0. and await attendre(2.4): parole(false, false)
func lien(n: int) -> void:
	if n == 0: return
	if n > 0: salon.partie.foyer.cajoler(n * 1.5 if salon.partie.foyer.habite(v.id) else 0.); if salon.partie.envies.a("sourire"): n = ceili(n * 1.34)
	S.rel[v.id] = clampi(S.rel[v.id] + n, -100, 100); sauver_partie(); entete(); v.ressentir({sourire = 1., surpris = .3} if n > 0 else {fache = 1.}); salon.bruit("bien" if n > 0 else "mal"); bulle(v, "%+d amitié" % n, 1.9, Style.FEUILLE.darkened(.15) if n > 0 else Style.ROUGE, 44)
func dire(l: Array, fin: Callable) -> void:
	vider(); jeton += 1; dit.visible = false; if l.is_empty(): parole(false, false); fin.call(); return
	var e: Array = l.pop_front(); du += REPLIQUE / 3.; parole(e[0] == "moi"); nom.text = "Toi" if e[0] == "moi" else Voisin.QUI[v.id].nom; role.text = "" if e[0] == "moi" else Voisin.QUI[v.id].role; ecrire(e[1]); salon.voix(e[0], e[1]); finir_parole(e[0], e[1])
	if e.size() > 2: for c: Array in e[2]: bouton(c[0], func() -> void: lien(c[1]); dire([[v.id, c[2]]] + l, fin))
	else: bouton("Continuer", dire.bind(l, fin))
func bulle(h: Humain, t: String, s: float, c := Style.PAPIER, haut := 0) -> void:
	for b: Array in bulles: if b[1] == h and b[3] == haut: b[2] = 0.
	var l := Label.new(); l.text = t; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; l.add_theme_stylebox_override("normal", boite(c, 8, 1)); l.add_theme_color_override("font_color", Style.ENCRE if haut == 0 else Color.WHITE); rac.add_child(l); rac.move_child(l, 0); bulles.append([l, h, s, haut]); placer(l, h, haut)
func placer(l: Control, h: Humain, haut: int) -> void:
	var q: Vector3 = h.sq.global_transform * h.sq.get_bone_global_pose(h.rang.tete).origin + Vector3(0, .27, 0); l.visible = not salon.cam.is_position_behind(q); l.position = salon.cam.unproject_position(q) - Vector2(l.size.x / 2, l.size.y + 4 + haut)
func _process(dt: float) -> void:
	if v: montre.text = salon.partie.horloge.text
	for b: Array in bulles.duplicate():
		b[2] -= dt
		if b[2] <= 0.: b[0].queue_free(); bulles.erase(b)
		else: placer(b[0], b[1], b[3])
	var s: Voisin = salon.voisin_sous(rac.get_global_mouse_position()) if v == null and Mobile.survole() and not salon.partie.recit_ouvert and not salon.partie.amenager.visible and get_viewport().gui_get_hovered_control() == null else null; survol.visible = s != null
	if s == null: salon.montrer_nom(survol, rac.get_global_mouse_position(), v == null)
	if s: survol.text = "%s · amitié %d" % [Voisin.QUI[s.id].nom, S.rel[s.id]]; survol.reset_size(); placer(survol, s, 0)
