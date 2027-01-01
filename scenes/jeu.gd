class_name Jeu extends Control
## L'écran principal : la pièce en haut, les actions en bas.

signal quitter
signal fini

var v: Vie
var piece: Piece
var occupe := false
var marge_haut := 0.0
var marge_bas := 0.0
var _haut: VBoxContainer
var _bas: PanelContainer
var _contenu: VBoxContainer
var _zone: Control
var _voile: ColorRect
var _feuille: Control
var _fermable := false
var _toast: Control
var _rayon := "lit"
var _vue_deco := "reserve"
var _chrono := 0.0
var _vente = null
signal _ferme


func _init(vie: Vie) -> void:
	v = vie


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_zone = Control.new()
	_zone.gui_input.connect(_toucher_piece)
	add_child(_zone)
	piece = Piece.new()
	piece.d = v.d
	piece.look = v.d.look
	_zone.add_child(piece)
	piece.objet_touche.connect(_objet)
	piece.porte_touchee.connect(_menu_sortir)
	piece.choisi.connect(func(_m): _maj_deco())
	piece.deplace.connect(func(): Reglages.sauver(v))
	Reglages.echec_sauvegarde.connect(_echec_sauvegarde)
	_haut = UI.colonne(8)
	add_child(_haut)
	_bas = UI.panneau("panneau", 20)
	add_child(_bas)
	_contenu = UI.colonne(10)
	_bas.add_child(_contenu)
	_voile = ColorRect.new()
	_voile.color = Color("#17102b")
	_voile.modulate.a = 0
	_voile.mouse_filter = MOUSE_FILTER_IGNORE
	_voile.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_voile)
	resized.connect(_placer)
	_bas.minimum_size_changed.connect(_placer, CONNECT_DEFERRED)
	_haut.minimum_size_changed.connect(_placer, CONNECT_DEFERRED)
	maj()
	_placer.call_deferred()
	piece.case_libre()
	_suite()


func _echec_sauvegarde() -> void:
	dire.call_deferred(UI.T("Sauvegarde impossible. Libère un peu de place sur ton appareil."))


func _process(dt: float) -> void:
	_chrono += dt


func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		if _chrono > 10: Reglages.noter("hésitation", _chrono)
		_chrono = 0


func _placer() -> void:
	var l := size.x
	var bord := 14.0
	_haut.position = Vector2(bord, bord + marge_haut)
	_haut.size = Vector2(l - bord * 2, 0)
	var h_haut := _haut.get_combined_minimum_size().y
	var h_bas := _bas.get_combined_minimum_size().y
	_bas.size = Vector2(l - bord * 2, h_bas)
	_bas.position = Vector2(bord, size.y - _bas.size.y - bord - marge_bas)
	var y0 := _haut.position.y + h_haut + 6
	var dispo := _bas.position.y - y0 - 6
	_zone.position = Vector2(0, y0)
	_zone.size = Vector2(l, maxf(dispo, 50))
	var s := minf(l / 206.0, dispo / 160.0)
	piece.scale = Vector2(s, s)
	piece.position = Vector2((l - 204 * s) / 2, (dispo - 158 * s) / 2)


# ---------------------------------------------------------------- mise à jour
func maj() -> void:
	piece.moment = v.moment()
	piece.rafraichir()
	UI.vide(_haut)
	_haut.add_child(_barre())
	if piece.deco: _maj_deco()
	else: _maj_actions()
	_placer.call_deferred()


func _barre() -> Control:
	var p := UI.panneau("nuit", 14)
	var c := UI.colonne(8)
	p.add_child(c)
	var r := UI.rang(12)
	r.add_child(UI.image(Personnage.portrait(v.d.look), 60, 60))
	var t := UI.colonne(2)
	t.add_child(UI.texte("%s · %s" % [v.d.nom, UI.T("%d ans") % v.age()], 25, UI.CLAIR))
	t.add_child(UI.texte(UI.T("Mois %d · Jour %d sur 7") % [v.mois(), v.jour_du_mois()], 21, Color("#c9bfe6")))
	r.add_child(t)
	r.add_child(UI.icone("argent", 42))
	r.add_child(UI.court("\u200e%d" % v.d.argent, 32, Color("#ffd86b") if v.d.argent >= 0 else Color("#ff8f8f")))
	c.add_child(r)
	var j := UI.rang(10)
	for e in [["energie", "#ffd23f"], ["moral", "#ff9a4d"], ["proches", "#ff6f7f"]]:
		j.add_child(UI.icone(e[0], 30))
		j.add_child(UI.jauge(v.d[e[0]], Color(e[1])))
	c.add_child(j)
	# les moments de la journée
	var m := UI.rang(6)
	m.add_child(UI.court(UI.T(Mots.MOMENTS[v.moment()]), 21, Color("#c9bfe6")))
	for i in Vie.CRENEAUX:
		m.add_child(UI.jauge(0 if i < v.d.creneau else 100, Color("#8fd8ff"), 12))
	c.add_child(m)
	return p


func _maj_actions() -> void:
	UI.vide(_contenu)
	var conseil := _tutoriel()
	if conseil:
		var r := UI.rang(10)
		r.add_child(UI.icone("reve", 36))
		r.add_child(UI.texte(conseil, 25))
		var passer := UI.bouton(UI.T("Passer"), func():
			v.d.tuto = 9
			maj(), "", "calme", 64)
		passer.size_flags_horizontal = SIZE_SHRINK_END
		passer.custom_minimum_size.x = 156
		r.add_child(passer)
		_contenu.add_child(r)
	elif v.reste() == 0:
		_contenu.add_child(UI.texte(UI.T("La journée est finie. Ton lit t'attend."), 25, UI.DOUX, true))
	else:
		_contenu.add_child(UI.texte(UI.T("Il te reste %d moments aujourd'hui.") % v.reste() if v.reste() > 1 else UI.T("Il te reste un moment aujourd'hui."), 25, UI.DOUX, true))
	var g := GridContainer.new()
	g.columns = 2
	for s in ["h_separation", "v_separation"]: g.add_theme_constant_override(s, 10)
	g.size_flags_horizontal = SIZE_EXPAND_FILL
	var job: bool = not v.d.metier.is_empty()
	for e in [
		["Manger", "manger", func(): _vers("frigo", _menu_manger), v.d.mange],
		["Travailler" if job else "Trouver un travail", "travail", _travail_ou_emploi, false],
		["Apprendre", "apprendre", func(): _vers("ordi", _menu_apprendre), false],
		["Sortir", "sortir", func(): _a_la_porte(_menu_sortir), false],
		["Téléphone", "telephone", _menu_telephone, false],
		["Dormir", "dormir", func(): _vers("dormir", _menu_lit), false]]:
		var style := "bouton" if (e[1] == "dormir" and v.reste() == 0) else "calme"
		g.add_child(UI.bouton(UI.T(e[0]), e[2], "ok" if e[3] else e[1], style, 82))
	_contenu.add_child(g)
	var n := UI.rang(8)
	for e in [["Décorer", "decorer", entrer_deco], ["Comptes", "banque", _menu_comptes], ["Rêve", "reve", _menu_reve], ["Carnet", "carnet", _menu_carnet], ["Réglages", "reglages", func(): quitter.emit()]]:
		n.add_child(UI.onglet(UI.T(e[0]), e[1], func(): if not occupe: e[2].call(), "nuit"))
	_contenu.add_child(n)


func _travail_ou_emploi() -> void:
	if v.d.metier.is_empty(): _vers("ordi", _menu_emploi)
	else: faire("travailler")


func _tutoriel() -> String:
	while v.d.tuto < 5 and [piece.pos != Vector2(9, 5) or v.d.creneau > 0, v.d.mange or v.d.jour > 1, not v.d.metier.is_empty() or v.d.refus > 0 or v.d.jour > 3, v.d.drapeaux.has("deco") or v.d.jour > 3, v.d.jour > 1][v.d.tuto]:
		v.d.tuto += 1
	if v.d.tuto >= 5: return ""
	return UI.T(["Touche le sol pour marcher.", "Tu as faim ? Touche le frigo.", "Cherche un premier travail sur l'ordi.", "Décore : pousse les cartons, change les murs.", "Quand tu veux finir la journée, touche ton lit."][v.d.tuto])


# ---------------------------------------------------------------- pièce
func _toucher_piece(e: InputEvent) -> void:
	var p: Vector2 = (e.position - piece.position) / piece.scale.x if e is InputEventMouse else Vector2.ZERO
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			if not occupe:
				piece.appui(p)
				if v.d.tuto == 0: get_tree().create_timer(.6).timeout.connect(func(): if not piece.deco and not occupe: maj())
		elif piece.deco:
			var r := piece.lache()
			if r: dire(UI.T(Mots.REFUS[r]))
			_maj_deco()
	elif e is InputEventMouseMotion and piece.deco:
		piece.glisse(p)


func _vers(action: String, f: Callable) -> void:
	if occupe: return
	for m in v.d.meubles:
		if Fiches.objets[m.id].action == action:
			piece.aller_vers(m, f)
			return
	f.call()


func _a_la_porte(f: Callable) -> void:
	if occupe: return
	if not piece.aller(Vector2i(10, 0), f): f.call()


func _objet(m: Dictionary) -> void:
	if occupe or piece.deco: return
	var a: String = Fiches.objets[m.id].action
	match a:
		"dormir": _menu_lit()
		"frigo", "cuisine": _menu_manger()
		"ordi": _menu_ordi()
		_: menu(Fiches.objets[m.id].nom, "", [_option(a, {"tele": "Regarder un film", "musique": "Jouer de la musique", "peindre": "Peindre", "lire": "Lire", "yoga": "S'étirer", "cafe": "Boire un café", "bricoler": "Bricoler", "jouer_chat": "Jouer avec le chat"}[a], {"tele": "moral", "cafe": "energie", "yoga": "energie", "jouer_chat": "proches"}.get(a, "apprendre"))])


# ---------------------------------------------------------------- feuilles
## Une feuille qui monte du bas. `contenu` est une colonne déjà remplie.
func feuille(titre: String, contenu: Control, ic: Variant = "", fermable := true) -> void:
	fermer(false)
	var fond := ColorRect.new()
	fond.color = Color(.09, .05, .17, .45)
	fond.set_anchors_preset(PRESET_FULL_RECT)
	_feuille = fond
	_fermable = fermable
	add_child(fond)
	if fermable: fond.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: fermer())
	var p := UI.panneau("panneau", 24)
	p.mouse_filter = MOUSE_FILTER_STOP
	fond.add_child(p)
	var c := UI.colonne(14)
	p.add_child(c)
	var r := UI.rang(14)
	if ic is Texture2D: r.add_child(UI.image(ic, 92, 92))
	elif ic: r.add_child(UI.icone(ic, 54))
	var t := UI.texte(titre, 33)
	t.size_flags_vertical = SIZE_SHRINK_CENTER
	r.add_child(t)
	if fermable:
		var x := UI.touche(UI.icone("fermer", 34), fermer, "calme", 70)
		x.size_flags_horizontal = SIZE_SHRINK_END
		r.add_child(x)
	c.add_child(r)
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.scroll_deadzone = 12
	s.add_child(contenu)
	c.add_child(s)
	var poser := func():
		if not is_instance_valid(p) or not is_instance_valid(s): return
		p.size.x = size.x - 28
		s.custom_minimum_size.y = 0
		var h := contenu.get_combined_minimum_size().y
		var autre := p.get_combined_minimum_size().y
		s.custom_minimum_size.y = minf(h, size.y * .80 - marge_bas - autre)
		p.size = Vector2(size.x - 28, 0)
		p.position = Vector2(14, size.y - p.get_combined_minimum_size().y - 14 - marge_bas)
	poser.call()
	poser.call_deferred()
	contenu.minimum_size_changed.connect(poser, CONNECT_DEFERRED)
	if Reglages.mouvement:
		fond.modulate.a = 0
		create_tween().tween_property(fond, "modulate:a", 1.0, .14)
	Son.joue("ouvre")


func fermer(son := true) -> void:
	if _feuille and is_instance_valid(_feuille):
		_feuille.queue_free()
		_feuille = null
		if son: Son.joue("ferme")
		_ferme.emit()


## Bouton retour d'Android. Renvoie vrai si l'écran de jeu s'en est occupé.
func retour() -> bool:
	if _feuille and is_instance_valid(_feuille):
		if _fermable: fermer()   # sinon il faut répondre : on ne saute pas un événement
		return true
	if occupe: return true
	if piece.deco:
		sortir_deco()
		return true
	return false


## Options : [{t, sous, ic, droite, raison, f}]
func menu(titre: String, texte: String, options: Array, ic: Variant = "") -> void:
	if occupe: return
	var c := UI.colonne(10)
	if texte: c.add_child(UI.texte(texte, 25, UI.DOUX))
	for o in options:
		var r: String = o.get("raison", "")
		c.add_child(UI.ligne(o.t, r if r else o.get("sous", ""), func():
			if not o.get("reste", false): fermer(false)
			o.f.call(), o.get("ic", ""), o.get("droite", ""), r == ""))
	feuille(titre, c, ic)


func _option(a: String, nom: String, ic: String, arg := "", sous := "") -> Dictionary:
	var r := v.empeche(a, arg)
	var n: int = Vie.ACTIONS[a][0]
	var prix: int = Vie.ACTIONS[a][2]
	var s := sous
	if s == "": s = UI.T("%d moments") % n if n > 1 else (UI.T("1 moment") if n == 1 else UI.T("Tout de suite"))
	return {"t": UI.T(nom), "sous": s, "ic": ic, "droite": "\u200e-%d" % prix if prix else "", "raison": Mots.raison(r) if r else "", "f": func(): faire(a, arg)}


func dire(s: String, puces: Array = []) -> void:
	if _toast and is_instance_valid(_toast): _toast.queue_free()
	var p := UI.panneau("panneau", 18)
	p.mouse_filter = MOUSE_FILTER_IGNORE
	var c := UI.colonne(8)
	p.add_child(c)
	if s: c.add_child(UI.texte(s, 26, UI.ENCRE, true))
	if not puces.is_empty(): c.add_child(_puces(puces))
	_toast = p
	add_child(p)
	p.size = Vector2(size.x - 80, 0)
	p.minimum_size_changed.connect(func(): p.size = Vector2(size.x - 80, 0), CONNECT_DEFERRED)
	p.position = Vector2(40, _haut.position.y + _haut.size.y + 14)
	var t := create_tween()
	t.tween_interval(2.0 + s.length() * .035)
	t.tween_property(p, "modulate:a", 0.0, .3)
	t.tween_callback(p.queue_free)


func _puces(effets: Array) -> Control:
	var f := HFlowContainer.new()
	f.alignment = FlowContainer.ALIGNMENT_CENTER
	f.add_theme_constant_override("h_separation", 20)
	f.add_theme_constant_override("v_separation", 6)
	f.mouse_filter = MOUSE_FILTER_IGNORE
	var somme := []   # deux changements du même type n'en font qu'un
	for e in effets:
		var deja := somme.filter(func(a): return a[0] == e[0] and e[1] is int and not e[0].begins_with("niveau"))
		if deja: deja[0][1] += e[1]
		else: somme.append(e.duplicate())
	for e in somme:
		var x = Mots.effet(e)
		if x == null: continue
		var r := UI.rang(6)
		r.size_flags_horizontal = SIZE_SHRINK_BEGIN
		r.add_child(UI.icone(x[0], 32))
		r.add_child(UI.court(x[1], 25, UI.VERT if x[2] else UI.ROUGE))
		f.add_child(r)
	return f


func _carte_notion(id: String) -> Control:
	var p := UI.panneau("vert", 18)
	var c := UI.colonne(4)
	var r := UI.rang(10)
	r.add_child(UI.icone("carnet", 36))
	r.add_child(UI.texte(Fiches.notions[id].nom, 26))
	c.add_child(r)
	c.add_child(UI.texte(Fiches.notions[id].detail, 24))
	p.add_child(c)
	return p


## Montre un résultat et attend « Continuer ».
func _resultat(titre: String, texte: String, effets: Array, ic: Variant = "") -> void:
	var c := UI.colonne(16)
	if texte: c.add_child(UI.texte(texte, 28))
	if effets.any(func(e): return Mots.effet(e) != null): c.add_child(_puces(effets))
	for e in effets:
		if e[0] == "notion": c.add_child(_carte_notion(e[1]))
	c.add_child(UI.bouton(UI.T("Continuer"), fermer))
	feuille(titre, c, ic, false)
	await _ferme


# ---------------------------------------------------------------- déroulé
func faire(a: String, arg := "") -> void:
	if occupe: return
	var r := v.empeche(a, arg)
	if r:
		dire(Mots.raison(r))
		return
	occupe = true
	fermer(false)
	var etape := v.etape()
	var res := v.agir(a, arg)
	Reglages.sauver(v)
	if a == "travailler":
		await _fondu(1.0)
		piece.lieu = v.d.metier.id
		piece.bulle = "travail"
		maj()
		await _fondu(0.0)
		await _pause(1.0)
	else:
		piece.bulle = {"cuisiner": "manger", "restes": "manger", "commander": "manger", "apprendre": "apprendre", "lire": "apprendre", "cv": "apprendre", "ami": "proches", "aider": "proches", "appeler": "telephone", "marcher": "sortir", "sieste": "dormir", "chercher": "travail", "depanner": "travail", "etape": "reve", "cafe": "energie"}.get(a, "moral")
		await _pause(.7)
	piece.bulle = ""
	var ef: Array = res.effets
	if ef.any(func(e): return e[0] == "argent" and e[1] > 0): Son.joue("piece")
	else: Son.joue("bien")
	maj()
	if a == "etape":
		await _resultat(etape.nom, etape.texte, ef, "reve")
		if v.etape().is_empty(): await _resultat(UI.T("Ton rêve est réalisé !"), UI.T("Tu as commencé avec des cartons et un matelas. Regarde où tu en es."), [], "reve")
	elif res.texte in ["promotion", "embauche", "refus"] or ef.any(func(e): return e[0] == "notion"):
		await _resultat({"promotion": UI.T("Une promotion !"), "embauche": UI.T("Un nouveau travail !"), "refus": UI.T("Réponse de l'entreprise")}.get(res.texte, UI.T("Bien joué")), Mots.action(res.texte), ef, "travail" if res.texte in ["promotion", "embauche", "refus"] else "carnet")
	else:
		dire(Mots.action(res.texte), ef)
	await _suite()


## Montre les événements en attente, puis rend la main.
func _suite() -> void:
	occupe = true
	while true:
		var e := v.evenement()
		if e.is_empty(): break
		await _evenement(e)
	if piece.lieu:
		await _fondu(1.0)
		piece.lieu = ""
		maj()
		await _fondu(0.0)
	occupe = false
	maj()


func _evenement(e: Dictionary) -> void:
	Son.joue("message")
	var ic: Variant = "courrier"
	if Fiches.personnes.has(e.personne): ic = Personnage.portrait(Personnage.depuis_texte(Fiches.personnes[e.personne].look))
	elif e.metier: ic = "travail"
	elif e.personne == "inconnu": ic = "telephone"
	var c := UI.colonne(12)
	c.add_child(UI.texte(e.texte, 28))
	var choisi := [-1]
	for i in e.choix.size():
		var x: Dictionary = e.choix[i]
		var m := v.manque(x.conds)
		if m and not m.begins_with("comp:"): continue   # choix inconnu du joueur : on ne le montre pas
		var b := v.bloque(x)
		c.add_child(UI.ligne(x.texte, Mots.raison(b) if b else "", func():
			choisi[0] = i
			fermer(false), "verrou" if b else "", "", b == "", "bouton"))
	feuille(e.titre, c, ic, false)
	await _ferme
	if choisi[0] < 0: return
	var r := v.choisir(e.id, choisi[0])
	Reglages.sauver(v)
	maj()
	await _resultat(e.titre, r.texte, r.effets, ic)


func dormir() -> void:
	if occupe: return
	occupe = true
	while true:
		var e := v.evenement(true)
		if e.is_empty(): break
		await _evenement(e)
	var r := v.dormir()
	Reglages.sauver(v)
	Son.joue("nuit")
	await _fondu(1.0)
	maj()
	await _pause(.35)
	await _fondu(0.0)
	Reglages.noter("journée", v.d.jour - 1)
	if r.has("mois"): await _bilan(r.mois)
	if v.d.fini:
		occupe = false
		fini.emit()
		return
	if r.has("mois") and r.mois.mois == 12: await _resultat(UI.T("Un an déjà"), UI.T("Tu as 19 ans. Il te reste un an dans ce chapitre. Ouvre ton carnet : tu as déjà appris %d choses.") % v.d.carnet.size(), [], "reve")
	var notion: bool = r.effets.any(func(e): return e[0] == "notion")
	var t := UI.T("Jour %d. Une nouvelle journée.") % v.d.jour
	if not r.mange: t = UI.T("Dormir le ventre vide, ça se sent au réveil.")
	if notion: await _resultat(UI.T("Bonne nuit de sommeil"), t, r.effets, "dormir")
	else: dire(t, r.effets)
	Son.joue("matin")
	await _suite()


func _bilan(b: Dictionary) -> void:
	var c := UI.colonne(10)
	var lig := func(nom: String, n: int, gros := false):
		var r := UI.rang(10)
		r.add_child(UI.texte(nom, 29 if gros else 26))
		r.add_child(UI.court(("\u200e%d" % n) if gros else UI.signe(n), 29 if gros else 26, UI.VERT if n >= 0 else UI.ROUGE))
		c.add_child(r)
	lig.call(UI.T("Avant"), b.avant, true)
	if b.entrees.is_empty(): c.add_child(UI.texte(UI.T("Aucun salaire ce mois-ci."), 24, UI.DOUX))
	for e in b.entrees: lig.call(Mots.facture(e[0]), e[1])
	for s in b.sorties:
		if s[0].begins_with("fin:"): c.add_child(UI.texte(Mots.facture(s[0]), 24, UI.VERT))
		else: lig.call(Mots.facture(s[0]), -s[1])
	lig.call(UI.T("Après"), b.apres, true)
	if b.alerte == "absences": c.add_child(UI.texte(UI.T("Ton équipe t'a peu vu ce mois-ci. On attend %d jours de travail par mois.") % Vie.JOURS_DEMANDES, 25, UI.ROUGE))
	elif b.alerte == "renvoi": c.add_child(UI.texte(UI.T("Deux mois d'absences : tu perds ton travail. Tu peux en chercher un autre."), 25, UI.ROUGE))
	c.add_child(UI.bouton(UI.T("Continuer"), fermer))
	feuille(UI.T("Fin du mois %d") % b.mois, c, "banque", false)
	await _ferme


func _fondu(a: float) -> void:
	if not Reglages.mouvement:
		_voile.modulate.a = 0
		return
	move_child(_voile, -1)
	var t := create_tween()
	t.tween_property(_voile, "modulate:a", a, .28)
	await t.finished


func _pause(s: float) -> void:
	await get_tree().create_timer(s).timeout


# ---------------------------------------------------------------- menus
func _menu_manger() -> void:
	menu(UI.T("Manger"), UI.T("Dans ce jeu, un vrai repas par jour suffit."), [
		_option("cuisiner", "Cuisiner", "manger", "", UI.T("1 moment, et une portion pour demain")),
		_option("restes", "Manger les restes", "manger"),
		_option("commander", "Commander", "telephone"),
		_option("placard", "Fond de placard", "manger")], "manger")


func _menu_lit() -> void:
	menu(UI.T("Ton lit"), "", [
		{"t": UI.T("Finir la journée"), "sous": UI.T("Te coucher tôt donne plus d'énergie.") if v.reste() else "", "ic": "dormir", "f": dormir},
		_option("sieste", "Faire une sieste", "energie")], "dormir")


func _menu_ordi() -> void:
	menu(UI.T("Ordinateur"), "", [
		{"t": UI.T("Chercher un travail"), "ic": "travail", "f": _menu_emploi},
		{"t": UI.T("Apprendre"), "ic": "apprendre", "f": _menu_apprendre},
		_option("cv", "Écrire un bon CV", "carnet"),
		_option("depanner", "Petit service payé", "argent"),
		{"t": UI.T("Comptes"), "ic": "banque", "f": _menu_comptes}], "apprendre")


func _menu_emploi() -> void:
	var l := []
	for id in Fiches.metiers:
		var m: Dictionary = Fiches.metiers[id]
		var o := _option("chercher", "", "travail", id, m.detail)
		o.t = m.nom
		o.droite = UI.T("%d par jour") % roundi(m.paie * Fiches.departs[v.d.depart].paie / 100.0)
		l.append(o)
	menu(UI.T("Offres d'emploi"), UI.T("Répondre prend 1 moment. Un refus n'est pas rare, et il prépare la suite."), l, "travail")


func _menu_apprendre() -> void:
	var l := []
	for c in Fiches.COMPETENCES:
		l.append(_option("apprendre", Mots.COMP[c], "apprendre", c, UI.T("Niveau %d · encore %d points") % [v.niveau(c), 10 - v.d.comp[c] % 10] if v.niveau(c) < 10 else UI.T("Niveau %d") % 10))
	menu(UI.T("Apprendre"), UI.T("1 moment. Chaque compétence ouvre des métiers et des choix."), l, "apprendre")


func _menu_sortir() -> void:
	var l := []
	if not v.d.metier.is_empty(): l.append(_option("travailler", "Aller au travail", "travail"))
	l += [_option("ami", "Voir Noam", "proches"), _option("marcher", "Aller marcher", "sortir"), _option("aider", "Aider dans le quartier", "proches"), _option("depanner", "Petit service payé", "argent")]
	if not v.etape().is_empty(): l.append({"t": UI.T("Avancer vers ton rêve"), "ic": "reve", "f": _menu_reve})
	menu(UI.T("Sortir"), "", l, "sortir")


func _menu_telephone() -> void:
	if occupe: return
	var l := []
	for p in ["rosa", "noam", "lina"]:
		var f: Dictionary = Fiches.personnes[p]
		var o := _option("appeler", "", "", p, "%s · %s" % [f.lien, UI.T("lien %d sur 100") % v.d.liens[p]])
		o.t = UI.T("Appeler %s") % f.nom
		o.ic = Personnage.portrait(Personnage.depuis_texte(f.look))
		l.append(o)
	l.append({"t": UI.T("Mes contrats"), "ic": "courrier", "f": _menu_contrats})
	menu(UI.T("Téléphone"), "", l, "telephone")


func _menu_contrats() -> void:
	var l := []
	for c in v.d.contrats:
		var p := v.cout_rupture(c)
		var s := UI.T("%d par mois") % c.prix
		if c.reste > 0: s += " · " + UI.T("encore %d mois") % c.reste
		l.append({"t": Fiches.contrats[c.id].nom, "sous": s, "ic": "courrier", "droite": UI.T("Arrêter") if p == 0 else (UI.T("Sortie : %d") % p if p > 0 else ""), "f": func():
			if p < 0: dire(UI.T("Ton chat compte sur toi."))
			elif v.rompre(c):
				dire(UI.T("Contrat terminé."))
				Reglages.sauver(v)
				maj()
			else: dire(Mots.raison("argent"))})
	menu(UI.T("Mes contrats"), UI.T("Touche un contrat pour l'arrêter.") if l else UI.T("Tu n'as aucun contrat pour l'instant."), l, "courrier")


func _menu_comptes() -> void:
	var c := UI.colonne(8)
	var lig := func(nom: String, n: int, gros := false):
		var r := UI.rang(10)
		r.add_child(UI.texte(nom, 28 if gros else 25))
		r.add_child(UI.court(("\u200e%d" % n) if gros else UI.signe(n), 28 if gros else 25, UI.VERT if n >= 0 else UI.ROUGE))
		c.add_child(r)
	lig.call(UI.T("Sur ton compte"), v.d.argent, true)
	c.add_child(UI.texte(UI.T("Prévu à la fin du mois :"), 24, UI.DOUX))
	var total: int = v.d.argent
	if not v.d.metier.is_empty():
		lig.call(UI.T("Salaire (%d jours faits)") % v.d.metier.mois, v.d.metier.du)
		total += v.d.metier.du
	for f in v.factures():
		lig.call(Mots.facture(f[0]), -f[1])
		total -= f[1]
	lig.call(UI.T("Il resterait"), total, true)
	var ep := UI.rang(8)
	ep.add_child(UI.texte(UI.T("Ton coussin : %d") % v.d.epargne, 25))
	for n in [20, -20]:
		var b := UI.bouton("\u200e%+d" % n, func():
			if v.epargner(n):
				Son.joue("piece")
				Reglages.sauver(v)
				fermer(false)
				maj()
				_menu_comptes(), "", "calme", 72, v.d.argent >= 20 if n > 0 else v.d.epargne >= 20)
		b.size_flags_horizontal = SIZE_SHRINK_END
		b.custom_minimum_size.x = 110
		ep.add_child(b)
	c.add_child(ep)
	if v.d.dette > 0:
		c.add_child(UI.texte(UI.T("Tu dois encore %d au total.") % v.d.dette, 24, UI.ROUGE))
		c.add_child(UI.bouton(UI.T("Tout rembourser (%d)") % v.d.dette, func():
			if v.rembourser():
				Reglages.sauver(v)
				fermer(false)
				maj()
				dire(UI.T("Dette remboursée. Ça fait du bien.")), "banque", "bouton", 80, v.d.argent >= v.d.dette))
	else:
		c.add_child(UI.ligne(UI.T("Emprunter 150"), UI.T("Tu rends 180, en 8 mois."), func():
			v.emprunter(150)
			Reglages.sauver(v)
			fermer(false)
			maj()
			dire(UI.T("150 pièces arrivent. 180 devront repartir.")), "banque"))
	feuille(UI.T("Comptes"), c, "banque")


func _menu_reve() -> void:
	var c := UI.colonne(10)
	var r: Dictionary = Fiches.reves[v.d.reve]
	c.add_child(UI.texte(r.detail, 26, UI.DOUX))
	for i in r.etapes.size():
		var e: Dictionary = r.etapes[i]
		if i < v.d.etape: c.add_child(UI.ligne(e.nom, e.texte, func(): pass, "ok", "", true, "vert"))
		elif i == v.d.etape:
			var b := v.empeche("etape")
			var besoin: Array = e.conds.filter(func(x): return not v.vrai(x)).map(func(x): return Mots.raison(x))
			if b and besoin.is_empty(): besoin = [Mots.raison(b)]
			c.add_child(UI.ligne(e.nom, "\n".join(besoin) if b else UI.T("2 moments"), func():
				fermer(false)
				faire("etape"), "reve", "\u200e-%d" % e.prix if e.prix else "", b == "", "bouton"))
		else: c.add_child(UI.ligne(e.nom, "", func(): pass, "verrou", "\u200e-%d" % e.prix if e.prix else "", false))
	feuille(r.nom, c, "reve")


func _menu_carnet() -> void:
	var c := UI.colonne(12)
	c.add_child(UI.texte(UI.T("Ce que tu sais faire"), 28))
	for k in Fiches.COMPETENCES:
		var r := UI.rang(10)
		var t := UI.texte(UI.T(Mots.COMP[k]), 24)
		t.size_flags_stretch_ratio = .8
		r.add_child(t)
		r.add_child(UI.jauge(v.d.comp[k], Color("#8a7bff"), 20))
		r.add_child(UI.court(str(v.niveau(k)), 24))
		c.add_child(r)
	c.add_child(UI.texte(UI.T("Ce que tu as découvert (%d sur %d)") % [v.d.carnet.size(), Fiches.notions.size()], 28))
	if v.d.carnet.is_empty(): c.add_child(UI.texte(UI.T("Rien encore. Ça viendra en vivant."), 24, UI.DOUX))
	var l: Array = v.d.carnet.duplicate()
	l.reverse()
	for n in l: c.add_child(_carte_notion(n))
	feuille(UI.T("Carnet"), c, "carnet")


# ---------------------------------------------------------------- décoration
func entrer_deco() -> void:
	if occupe: return
	v.d.drapeaux["deco"] = v.d.jour
	piece.deco = true
	piece.choix = null
	piece.chemin = []
	_vue_deco = "reserve" if v.d.reserve else "boutique"
	maj()


func sortir_deco() -> void:
	piece.deco = false
	piece.choix = null
	piece.case_libre()
	Reglages.sauver(v)
	maj()


func _maj_deco() -> void:
	if not piece.deco: return
	UI.vide(_contenu)
	var m = piece.choix
	if m != null:
		var f: Dictionary = Fiches.objets[m.id]
		_contenu.add_child(UI.texte(f.nom, 29, UI.ENCRE, true))
		_contenu.add_child(UI.texte(UI.T("Fais-le glisser dans la pièce."), 24, UI.DOUX, true))
		var r := UI.rang(8)
		r.add_child(UI.onglet(UI.T("Tourner"), "tourner", _tourner))
		r.add_child(UI.onglet(UI.T("Couleur"), "decorer", func():
			m.t = (int(m.t) + 1) % Logement.teintes(m.id)
			piece.rafraichir()
			Reglages.sauver(v)))
		r.add_child(UI.onglet(UI.T("Ranger"), "maison", _ranger))
		r.add_child(UI.onglet(UI.T("Fini"), "ok", func():
			piece.choix = null
			_maj_deco(), "bouton"))
		_contenu.add_child(r)
		_placer.call_deferred()
		return
	var o := UI.rang(8)
	for e in [["boutique", "Boutique", "magasin"], ["reserve", "Réserve", "maison"], ["murs", "Murs et sol", "decorer"]]:
		o.add_child(UI.onglet(UI.T(e[1]) + (" (%d)" % v.d.reserve.size() if e[0] == "reserve" and v.d.reserve else ""), e[2], func():
			_vue_deco = e[0]
			_maj_deco(), "bouton" if _vue_deco == e[0] else "calme"))
	o.add_child(UI.onglet(UI.T("Terminé"), "ok", sortir_deco, "nuit"))
	_contenu.add_child(o)
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.scroll_deadzone = 12
	s.custom_minimum_size.y = 372
	var c := UI.colonne(8)
	s.add_child(c)
	match _vue_deco:
		"boutique": _boutique(c)
		"reserve": _reserve(c)
		"murs": _murs(c)
	_contenu.add_child(s)
	_placer.call_deferred()


func _boutique(c: Control) -> void:
	var rs := ScrollContainer.new()
	rs.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rs.custom_minimum_size.y = UI.DOIGT + 6
	var r := UI.rang(6)
	rs.add_child(r)
	for k in Mots.RAYONS:
		var b := UI.touche(UI.court(UI.T(Mots.RAYONS[k]), 23), func():
			_rayon = k
			_maj_deco(), "bouton" if _rayon == k else "calme", 62)
		b.size_flags_horizontal = SIZE_SHRINK_BEGIN
		r.add_child(b)
	c.add_child(rs)
	for id in Fiches.objets:
		var o: Dictionary = Fiches.objets[id]
		if o.rayon != _rayon: continue
		var sous := UI.T("Confort %s") % UI.signe(o.confort)
		if o.conso: sous += " · " + UI.T("Électricité %d par mois") % o.conso
		c.add_child(UI.ligne(o.nom, sous, func(): _acheter(id), UI.image_meuble(id), str(o.prix)))


func _acheter(id: String) -> void:
	var l := []
	for m in [["neuf", "Neuf"], ["occasion", "D'occasion"], ["credit", "En 6 fois"]]:
		var p := v.prix(id, m[0])
		if m[0] == "credit" and Fiches.objets[id].prix < 60: continue
		var sous := ""
		if m[0] == "occasion" and Fiches.objets[id].conso: sous = UI.T("Consomme un peu plus.")
		if m[0] == "credit": sous = UI.T("%d par mois, soit %d au total") % [p, p * 6]
		l.append({"t": UI.T(m[1]), "sous": sous, "ic": "magasin" if m[0] != "credit" else "banque", "droite": str(p), "raison": Mots.raison("argent") if m[0] != "credit" and v.d.argent < p else "", "f": func():
			if not v.acheter(id, m[0]):
				dire(UI.T("Deux crédits à la fois, c'est le maximum."))
				return
			Son.joue("piece")
			_installer(v.d.reserve[-1])})
	menu(Fiches.objets[id].nom, "", l, UI.image_meuble(id))


func _installer(o: Dictionary) -> void:
	var m := Logement.trouver_place(v.d.meubles, o.id, o.t)
	if m.is_empty():
		dire(UI.T("Plus de place : il attend dans ta réserve."))
	else:
		if o.get("occasion", false): m["occasion"] = true
		v.d.reserve.erase(o)
		v.d.meubles.append(m)
		piece.choix = m
		piece.case_libre()
		Son.joue("pose")
	Reglages.sauver(v)
	maj()


func _tourner() -> void:
	var m: Dictionary = piece.choix
	var avant := m.duplicate()
	var mur := Logement.genre(m.id) == "mur"
	for i in 3:
		m.r = (3 if m.r == 0 else 0) if mur else (int(m.r) + 1) % 4
		if mur:
			var k: int = maxi(m.x, m.y)
			for essai in range(0, 13):
				m.x = (k + essai) % 13 if m.r == 0 else 0
				m.y = (k + essai) % 11 if m.r == 3 else 0
				if Logement.refus(v.d.meubles, m) == "": break
		else:
			var t := Logement.taille(m.id, m.r)
			m.x = clampi(avant.x, 0, Logement.LX - t.x)
			m.y = clampi(avant.y, 0, Logement.LY - t.y)
		if Logement.refus(v.d.meubles, m) == "":
			piece.case_libre()
			piece.rafraichir()
			Son.joue("pose")
			Reglages.sauver(v)
			return
		if mur: break
	m.merge(avant, true)
	piece.rafraichir()
	dire(UI.T("Pas la place de tourner ici."))


func _ranger() -> void:
	var m: Dictionary = piece.choix
	if not Logement.peut_ranger(v.d.meubles, m):
		dire(UI.T("Tu en as besoin tous les jours."))
		return
	for i in v.d.meubles.size():
		if is_same(v.d.meubles[i], m):
			v.d.meubles.remove_at(i)
			break
	var o := {"id": m.id, "t": m.t}
	if m.get("occasion", false): o["occasion"] = true
	v.d.reserve.append(o)
	piece.choix = null
	_vue_deco = "reserve"
	Reglages.sauver(v)
	maj()


func _reserve(c: Control) -> void:
	if v.d.reserve.is_empty(): c.add_child(UI.texte(UI.T("Ta réserve est vide. Touche un meuble dans la pièce pour le bouger ou le ranger."), 25, UI.DOUX, true))
	for o in v.d.reserve:
		var r := UI.rang(8)
		r.add_child(UI.ligne(Fiches.objets[o.id].nom, UI.T("Toucher pour installer"), func(): _installer(o), UI.image_meuble(o.id, o.t)))
		if o.id == "chat":
			c.add_child(r)
			continue
		var b := UI.bouton(UI.T("Sûr ?") if is_same(_vente, o) else UI.T("Vendre"), func():
			if not is_same(_vente, o):   # un premier appui demande, le second vend
				_vente = o
				_maj_deco()
				return
			_vente = null
			var p := v.revendre(o)
			Son.joue("piece")
			Reglages.sauver(v)
			maj()
			dire(UI.T("Vendu pour %d.") % p), "", "calme", 84)
		b.size_flags_horizontal = SIZE_SHRINK_END
		b.custom_minimum_size.x = 150
		r.add_child(b)
		c.add_child(r)


func _murs(c: Control) -> void:
	c.add_child(UI.texte(UI.T("Chaque changement coûte 15."), 24, UI.DOUX, true))
	for e in [["sol", "Sol", Logement.donnees().sols], ["murg", "Mur de gauche", Logement.donnees().murs], ["murd", "Mur de droite", Logement.donnees().murs]]:
		var r := UI.rang(8)
		var n: int = e[2].find(v.d[e[0]])
		var change := func(pas: int):
			if v.repeindre(e[0], e[2][posmod(n + pas, e[2].size())]):
				Son.joue("pose")
				Reglages.sauver(v)
				maj()
			else: dire(Mots.raison("argent"))
		for pas in [-1, 1]:
			var b := UI.bouton("‹" if (pas < 0) != is_layout_rtl() else "›", func(): change.call(pas), "", "calme", 80)
			b.size_flags_horizontal = SIZE_SHRINK_BEGIN
			b.custom_minimum_size.x = 84
			r.add_child(b)
			if pas < 0:
				var t := UI.texte(UI.T("%s : %s") % [UI.T(e[1]), UI.T(Mots.STYLES[v.d[e[0]]])], 25, UI.ENCRE, true)
				t.size_flags_vertical = SIZE_SHRINK_CENTER
				r.add_child(t)
		c.add_child(r)
