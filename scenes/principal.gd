extends Control
## Point d'entrée : titre, création du personnage, jeu, réglages, fin du chapitre.

var _ecran: Control
var _look := {}
var _nom := ""
var _reve := ""
var _precedent := Callable()   # où mène le bouton retour d'Android
var _question: Control
var _dernier_retour := -1000


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#463e60"))
	get_tree().set_auto_accept_quit(true)
	_appliquer_langue()
	titre()


func _notification(n: int) -> void:
	if n != NOTIFICATION_WM_GO_BACK_REQUEST: return
	# Android envoie ce signal deux fois par appui.
	var t := Time.get_ticks_msec()
	if t - _dernier_retour > 250: retour()
	_dernier_retour = t


## Ferme ce qui est ouvert, sinon revient à l'écran d'avant. On ne quitte que depuis le titre.
func retour() -> void:
	if is_instance_valid(_question) and not _question.is_queued_for_deletion(): _question.queue_free()
	elif _ecran is Jeu and _ecran.retour(): pass
	elif _precedent.is_valid(): _precedent.call()
	else: get_tree().quit()


func _appliquer_langue() -> void:
	layout_direction = Control.LAYOUT_DIRECTION_RTL if Reglages.langue == "he" else Control.LAYOUT_DIRECTION_LTR


## Place prise par l'encoche (en haut) et la barre du système (en bas), en unités du jeu.
func _marges() -> Vector2:
	if OS.has_environment("MARGES"): return Vector2(90, 50)   # pour les captures
	if not OS.has_feature("mobile"): return Vector2.ZERO
	var s := DisplayServer.get_display_safe_area()
	var h := float(maxi(1, DisplayServer.window_get_size().y))
	return Vector2(maxf(0, s.position.y), maxf(0, h - s.end.y)) * size.y / h


func _changer(e: Control) -> void:
	if _ecran: _ecran.queue_free()
	_ecran = e
	_precedent = titre
	e.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(e)


## Une page qui défile, avec une colonne au centre.
func _page(ecart := 16) -> VBoxContainer:
	var m := MarginContainer.new()
	for c in ["left", "right", "bottom"]: m.add_theme_constant_override("margin_" + c, 24)
	m.add_theme_constant_override("margin_top", int(24 + _marges().x))
	m.add_theme_constant_override("margin_bottom", int(24 + _marges().y))
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.scroll_deadzone = 12
	m.add_child(s)
	var c := UI.colonne(ecart)
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.add_child(c)
	_changer(m)
	return c


func _vitrine(haut: int, d: Dictionary, moment := "jour", look := {}) -> Control:
	var z := Control.new()
	z.custom_minimum_size.y = haut
	z.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var p := Piece.new()
	p.d = d
	p.moment = moment
	p.look = look
	z.add_child(p)
	z.resized.connect(func():
		var s := minf(z.size.x / 206.0, haut / 160.0)
		p.scale = Vector2(s, s)
		p.position = Vector2((z.size.x - 204 * s) / 2, 0))
	return z


const MODELE := {"sol": "clair", "murg": "canard", "murd": "canard", "meubles": [
	{"id": "lit", "x": 0, "y": 0, "r": 0, "t": 0}, {"id": "biblio", "x": 3, "y": 0, "r": 0, "t": 0}, {"id": "bureau", "x": 6, "y": 0, "r": 0, "t": 0}, {"id": "tapis", "x": 5, "y": 4, "r": 0, "t": 0},
	{"id": "canape", "x": 0, "y": 6, "r": 3, "t": 1}, {"id": "table_basse", "x": 4, "y": 7, "r": 3, "t": 0}, {"id": "grande_plante", "x": 11, "y": 9, "r": 0, "t": 0}, {"id": "lampadaire", "x": 0, "y": 5, "r": 0, "t": 0},
	{"id": "tableau", "x": 3, "y": 0, "r": 0, "t": 0}, {"id": "affiche", "x": 0, "y": 1, "r": 3, "t": 0}, {"id": "chat", "x": 9, "y": 7, "r": 0, "t": 0}]}


func titre() -> void:
	var c := _page(18)
	_precedent = Callable()
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	c.add_child(UI.texte("Etsly", 78, UI.CLAIR, true))
	c.add_child(UI.texte(UI.T("Ta première vie à toi."), 30, Color("#c9bfe6"), true))
	c.add_child(_vitrine(510, MODELE, "soir", {"peau": 2, "coiffure": 1, "cheveux": 1, "haut": 2, "bas": 0, "chaussures": 0}))
	var v := Reglages.reprendre()
	if v:
		if v.d.fini: c.add_child(UI.bouton(UI.T("Revoir mon histoire"), func(): fin(v), "carnet", "bouton", 100))
		else: c.add_child(UI.bouton(UI.T("Continuer : %s, jour %d") % [v.d.nom, v.d.jour], func(): jouer(v), "maison", "bouton", 100))
		c.add_child(UI.bouton(UI.T("Nouvelle vie"), func(): _confirmer(UI.T("Commencer une nouvelle vie ?"), UI.T("Cette vie sera effacée : %s.") % v.d.nom, creation), "reve", "calme"))
	else: c.add_child(UI.bouton(UI.T("Commencer"), creation, "maison", "bouton", 100))
	c.add_child(UI.bouton(UI.T("Réglages"), func(): reglages(titre), "reglages", "nuit"))


func _confirmer(t: String, s: String, f: Callable) -> void:
	var fond := ColorRect.new()
	fond.color = Color(.09, .05, .17, .6)
	_question = fond
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	fond.add_child(centre)
	var p := UI.panneau("panneau", 28)
	p.custom_minimum_size.x = 620
	centre.add_child(p)
	var c := UI.colonne(16)
	p.add_child(c)
	c.add_child(UI.texte(t, 32, UI.ENCRE, true))
	c.add_child(UI.texte(s, 27, UI.DOUX, true))
	c.add_child(UI.bouton(UI.T("Oui"), func():
		fond.queue_free()
		f.call()))
	c.add_child(UI.bouton(UI.T("Non"), fond.queue_free, "", "calme"))


# ---------------------------------------------------------------- création
func creation() -> void:
	if _look.is_empty(): _look = Personnage.au_hasard()
	var c := _page(10)
	c.add_child(UI.texte(UI.T("Qui es-tu ?"), 44, UI.CLAIR, true))
	var img := UI.image(null, 300, 290)
	img.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var peindre := func():
		var t := AtlasTexture.new()
		t.atlas = Personnage.planche(_look)
		t.region = Rect2(0, 0, Personnage.L, Personnage.H)
		img.texture = t
	peindre.call()
	c.add_child(img)
	var n := LineEdit.new()
	n.placeholder_text = UI.T("Ton surnom")
	n.text = _nom
	n.max_length = 12
	n.alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.custom_minimum_size.y = 84
	n.add_theme_font_size_override("font_size", UI.taille(32))
	n.add_theme_color_override("font_color", UI.ENCRE)
	n.add_theme_color_override("font_placeholder_color", UI.DOUX)
	n.add_theme_color_override("caret_color", UI.ENCRE)
	for e in ["normal", "focus"]: n.add_theme_stylebox_override(e, UI.cadre("panneau"))
	n.text_changed.connect(func(t): _nom = t.strip_edges())
	c.add_child(n)
	for e in [["peau", "Peau"], ["coiffure", "Coiffure"], ["cheveux", "Couleur des cheveux"], ["haut", "Haut"], ["bas", "Bas"], ["chaussures", "Chaussures"]]:
		var r := UI.rang(10)
		for pas in [-1, 1]:
			var b := UI.bouton("‹" if (pas < 0) != (Reglages.langue == "he") else "›", func():
				_look[e[0]] = posmod(_look[e[0]] + pas, Personnage.NOMBRES[e[0]])
				peindre.call(), "", "calme", 74)
			b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			b.custom_minimum_size.x = 100
			r.add_child(b)
			if pas < 0:
				var t := UI.texte(UI.T(e[1]), 27, UI.CLAIR, true)
				t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				r.add_child(t)
		c.add_child(r)
	var f := UI.rang(12)
	f.add_child(UI.bouton(UI.T("Au hasard"), func():
		_look = Personnage.au_hasard()
		peindre.call(), "tourner", "calme"))
	f.add_child(UI.bouton(UI.T("Suite"), choix_reve, "ok"))
	c.add_child(f)
	c.add_child(UI.bouton(UI.T("Retour"), titre, "", "nuit"))


func choix_reve() -> void:
	var c := _page()
	_precedent = creation
	c.add_child(UI.texte(UI.T("Ton rêve, c'est quoi ?"), 44, UI.CLAIR, true))
	c.add_child(UI.texte(UI.T("Il te guidera. Mais ta vie, tu la mènes comme tu veux."), 26, Color("#c9bfe6"), true))
	for id in Fiches.reves:
		c.add_child(UI.ligne(Fiches.reves[id].nom, Fiches.reves[id].detail, func():
			_reve = id
			choix_depart(), {"resto": "manger", "veto": "proches", "voyage": "sortir", "musique": "moral"}[id]))
	c.add_child(UI.bouton(UI.T("Retour"), creation, "", "nuit"))


func choix_depart() -> void:
	var c := _page()
	_precedent = choix_reve
	c.add_child(UI.texte(UI.T("Où commence ta vie ?"), 44, UI.CLAIR, true))
	c.add_child(UI.texte(UI.T("Chaque endroit a un avantage et un prix."), 26, Color("#c9bfe6"), true))
	for id in Fiches.departs:
		var d: Dictionary = Fiches.departs[id]
		c.add_child(UI.ligne(d.nom, "%s\n%s" % [d.detail, UI.T("Loyer %d · Tu as %d") % [d.loyer, d.argent]], func():
			var v := Vie.nouvelle(_nom if _nom else UI.T("Alex"), _look.duplicate(), id, _reve)
			Reglages.commencer(v)
			jouer(v), "maison"))
	c.add_child(UI.bouton(UI.T("Retour"), choix_reve, "", "nuit"))


# ---------------------------------------------------------------- jeu et fin
func jouer(v: Vie) -> void:
	var j := Jeu.new(v)
	j.marge_haut = _marges().x
	j.marge_bas = _marges().y
	j.quitter.connect(func(): reglages(func(): jouer(v), v))
	j.fini.connect(func(): fin(v))
	_changer(j)


func fin(v: Vie) -> void:
	var c := _page(14)
	c.add_child(UI.texte(UI.T("%s : mon histoire") % v.d.nom, 42, UI.CLAIR, true))
	c.add_child(UI.texte(UI.T("De 18 à 20 ans"), 28, Color("#c9bfe6"), true))
	c.add_child(_vitrine(470, v.d, "soir", v.d.look))
	var p := UI.panneau()
	var l := UI.colonne(12)
	p.add_child(l)
	c.add_child(p)
	for s in recit(v): l.add_child(UI.texte(s, 27))
	l.add_child(_courbe(v))
	c.add_child(UI.texte(UI.T("Une autre ville, un autre rêve, d'autres choix : ce sera une autre histoire."), 26, Color("#c9bfe6"), true))
	c.add_child(UI.bouton(UI.T("Nouvelle vie"), func(): _confirmer(UI.T("Commencer une nouvelle vie ?"), UI.T("Cette vie sera effacée : %s.") % v.d.nom, creation), "reve"))
	c.add_child(UI.bouton(UI.T("Menu"), titre, "maison", "nuit"))


## Le récit, construit avec ce qui s'est vraiment passé.
static func recit(v: Vie) -> Array:
	var r := []
	var r0: Dictionary = Fiches.reves[v.d.reve]
	r.append(UI.T("Tu as commencé avec un matelas, des cartons et %d pièces. Ton rêve : « %s ».") % [Fiches.departs[v.d.depart].argent, r0.nom])
	for e in v.d.journal:
		var m: int = (int(e[0]) - 1) / Vie.JOURS_MOIS + 1
		if e[1] == "embauche": r.append(UI.T("Mois %d : on t'engage. %s.") % [m, Fiches.metiers[e[2][0]].nom])
		elif e[1] == "promotion" and e[2][1] == 2: r.append(UI.T("Mois %d : tu deviens une personne sur qui toute l'équipe compte.") % m)
		elif e[1] == "renvoi": r.append(UI.T("Mois %d : tu perds ton travail. Ça arrive, et tu rebondis.") % m)
		elif e[1] == "etape": r.append(UI.T("Mois %d : « %s ». %s") % [m, r0.etapes[e[2][1]].nom, r0.etapes[e[2][1]].texte])
	# trois moments choisis au milieu de la vie
	var ev: Array = v.d.journal.filter(func(e): return e[1] == "ev" and Fiches.evenements.has(e[2][0]) and Fiches.evenements[e[2][0]].metier == "")
	var uniques := {}
	for e in ev: uniques[e[2][0]] = e
	ev = uniques.values()
	for k in [.2, .5, .8]:
		if ev.size() > 4:
			var e: Array = ev[int(ev.size() * k)]
			var f: Dictionary = Fiches.evenements[e[2][0]]
			r.append(UI.T("« %s » : %s") % [f.titre, f.choix[e[2][1]].resultat])
	r.append(UI.T("Ton rêve est devenu vrai.") if v.etape().is_empty() else UI.T("Ton rêve n'est pas fini : %d étapes sur %d. Il t'attend.") % [v.d.etape, r0.etapes.size()])
	r.append(UI.T("Tu as travaillé %d jours et découvert %d choses que l'école n'explique pas toujours.") % [v.d.tot.travail, v.d.carnet.size()])
	return r


func _courbe(v: Vie) -> Control:
	var c := UI.colonne(4)
	c.add_child(UI.texte(UI.T("Ton argent, mois après mois"), 24, UI.DOUX))
	var pts: Array = v.d.journal.filter(func(e): return e[1] == "mois").map(func(e): return float(e[2][1]))
	var g := Control.new()
	g.custom_minimum_size.y = 170
	g.layout_direction = Control.LAYOUT_DIRECTION_LTR
	g.draw.connect(func():
		if pts.size() < 2: return
		var bas: float = minf(0, pts.min())
		var haut: float = maxf(50, pts.max())
		var y := func(a: float) -> float: return 160 - (a - bas) / (haut - bas) * 150
		g.draw_line(Vector2(0, y.call(0)), Vector2(g.size.x, y.call(0)), Color("#b9a98a"), 2)
		for i in pts.size():
			var l: float = g.size.x / pts.size()
			var h: float = y.call(pts[i])
			var z: float = y.call(0)
			g.draw_rect(Rect2(i * l + 2, minf(h, z), l - 4, maxf(3, absf(h - z))), Color("#57b894") if pts[i] >= 0 else Color("#e4574f")))
	c.add_child(g)
	return c


# ---------------------------------------------------------------- réglages
func reglages(retour: Callable, v: Vie = null) -> void:
	var c := _page(12)
	_precedent = retour
	c.add_child(UI.texte(UI.T("Réglages"), 44, UI.CLAIR, true))
	var r := UI.rang(8)
	for l in [["fr", "Français"], ["en", "English"], ["he", "עברית"]]:
		r.add_child(UI.bouton(l[1], func():
			Reglages.langue = l[0]
			Reglages.enregistrer()
			_appliquer_langue()
			reglages(retour, v), "", "bouton" if Reglages.langue == l[0] else "calme"))
	c.add_child(r)
	for e in [["son", "Sons"], ["musique", "Musique"], ["vibre", "Vibrations"], ["gros_texte", "Grands textes"], ["mouvement", "Animations"], ["carnet_test", "Carnet de test (reste sur cet appareil)"]]:
		c.add_child(UI.bouton(UI.T("%s : %s") % [UI.T(e[1]), UI.T("oui") if Reglages.get(e[0]) else UI.T("non")], func():
			Reglages.set(e[0], not Reglages.get(e[0]))
			Reglages.enregistrer()
			reglages(retour, v), "", "bouton" if Reglages.get(e[0]) else "calme", 76))
	if Reglages.carnet_test and Reglages.notes:
		var h := Reglages.notes.filter(func(n): return n[1] == "hésitation")
		var j := {}
		for n in Reglages.notes:
			if n[1] == "journée": j[n[0]] = j.get(n[0], 0) + 1
		var t := UI.T("Hésitations de plus de 10 secondes : %d") % h.size()
		for k in j: t += "\n\u200e%s : %s" % [k, UI.T("%d journées jouées") % j[k]]
		c.add_child(UI.texte(t, 24, UI.CLAIR))
		c.add_child(UI.bouton(UI.T("Effacer le carnet de test"), func():
			Reglages.notes = []
			Reglages.enregistrer()
			reglages(retour, v), "", "nuit", 70))
	var p := UI.panneau()
	var q := UI.colonne(8)
	p.add_child(q)
	q.add_child(UI.texte(UI.T("Pour les parents"), 28))
	q.add_child(UI.texte(UI.T("Ce jeu fonctionne sans compte, sans publicité, sans achat et sans Internet. La partie reste sur cet appareil. Il parle d'argent, de travail, de santé et d'arnaques, avec des choix sans leçon de morale. Les prix sont inventés ; les règles exactes changent selon le pays. Ce n'est pas un conseil médical, juridique ou financier."), 24, UI.DOUX))
	c.add_child(p)
	c.add_child(UI.bouton(UI.T("Retour"), retour, "ok"))
	if v: c.add_child(UI.bouton(UI.T("Menu"), titre, "maison", "nuit"))
	c.add_child(UI.texte("%s %s" % [UI.T("Version"), ProjectSettings.get_setting("application/config/version")], 21, Color("#a79bc8"), true))
