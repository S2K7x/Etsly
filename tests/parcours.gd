extends Node
## Joue la vraie application avec de vrais appuis sur l'écran, et photographie si PHOTOS est défini.
## Échoue (code 1) si un bouton attendu manque ou si la partie se bloque.

var app: Control
var photos := OS.get_environment("PHOTOS")
var langue := OS.get_environment("LANGUE")
var jours := int(OS.get_environment("JOURS")) if OS.get_environment("JOURS") else 9
var rates: Array[String] = []
var n_photo := 0


func _ready() -> void:
	seed(4)
	Reglages.chemin_vie = "user://test_parcours.sauvegarde"
	Reglages.effacer_vie()
	Reglages.langue = langue if langue else "fr"
	Reglages.son = false
	Reglages.musique = false
	Reglages.gros_texte = OS.get_environment("GROS") != ""
	Reglages.appliquer()
	get_window().size = Vector2i(393, 852)   # la forme d'un iPhone, même sans écran
	app = load("res://scenes/principal.tscn").instantiate()
	add_child(app)
	await attendre(.4)
	await jouer()
	Reglages.effacer_vie()
	# tout texte affiché doit exister dans la table (un mot identique comme « Menu » est permis)
	var connus := {}
	for ligne in FileAccess.get_file_as_string("res://trad/ui.src").split("\n"): connus[ligne.split("|")[0]] = true
	for s in UI.manquants:
		if not connus.has(s): rates.append("texte non traduit : " + s)
	for r in rates: printerr("PARCOURS : ", r)
	print("Parcours %s : %s" % [Reglages.langue, "ok" if rates.is_empty() else "%d problème(s)" % rates.size()])
	get_tree().quit(0 if rates.is_empty() else 1)


func attendre(s: float) -> void:
	await get_tree().create_timer(s).timeout

func photo(nom: String) -> void:
	await get_tree().process_frame
	lisible(nom)
	if photos == "" or DisplayServer.get_name() == "headless": return
	await attendre(.25)
	n_photo += 1
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s_%02d_%s.png" % [photos, Reglages.langue, n_photo, nom])

## Lisible sur un téléphone : 720 unités du jeu = environ 390 points d'iPhone.
## Texte d'au moins 11 points, contraste d'au moins 4,5, bouton d'au moins 44 points, aucun mot coupé.
func lisible(ecran: String) -> void:
	for l: Label in app.find_children("*", "Label", true, false):
		if not l.is_visible_in_tree() or l.text.strip_edges() == "": continue
		var n := l.get_theme_font_size("font_size")
		if n < 21: defaut("texte trop petit (%d)" % n, ecran, l.text)
		if l.clip_text and l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, n).x > l.size.x + 1: defaut("texte coupé", ecran, l.text)
		var f := fond(l)
		if f.a > .99:
			var c := contraste(l.get_theme_color("font_color"), f)
			if c < 4.5: defaut("contraste %.1f" % c, ecran, l.text)
	for b in boutons():
		var q: Vector2 = b[1].size
		if minf(q.x, q.y) < 80: defaut("bouton trop petit (%d x %d)" % [q.x, q.y], ecran, b[0])

func defaut(quoi: String, ecran: String, texte: String) -> void:
	var s := "%s, écran %s : %s" % [quoi, ecran, texte.left(40)]
	if not rates.has(s): rates.append(s)

## Couleur du cadre derrière un texte (transparent si on ne sait pas).
func fond(l: Control) -> Color:
	var p: Node = l.get_parent()
	while p and p != app:
		var s: StyleBox = null
		if p.has_meta("bouton"):
			var b: Button = p.get_meta("bouton")
			s = b.get_theme_stylebox("disabled" if b.disabled else "normal")
		elif p is PanelContainer: s = p.get_theme_stylebox("panel")
		if s is StyleBoxTexture:
			var i: Image = s.texture.get_image()
			return i.get_pixel(i.get_width() / 2, i.get_height() / 2)
		p = p.get_parent()
	return Color.TRANSPARENT

func contraste(a: Color, b: Color) -> float:
	var x := a.srgb_to_linear().get_luminance()
	var y := b.srgb_to_linear().get_luminance()
	return (maxf(x, y) + .05) / (minf(x, y) + .05)

func clic(p: Vector2) -> void:
	for bas in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = bas
		e.position = p
		e.global_position = p
		get_viewport().push_input(e, true)
		await get_tree().process_frame

## Tous les boutons visibles : [texte, bouton]
func boutons(racine: Node = app) -> Array:
	var l := []
	for b: Button in racine.find_children("*", "Button", true, false):
		if not b.is_visible_in_tree() or b.disabled or b.is_queued_for_deletion(): continue
		var t := ""
		for x: Label in b.get_parent().find_children("*", "Label", true, false): t += x.text + " "
		l.append([t, b])
	return l

func appuyer(texte: String, oblige := true) -> bool:
	var t := String(TranslationServer.translate(texte))
	for b in boutons():
		if b[0].begins_with(t):
			var s: Node = b[1]
			while s and not s is ScrollContainer: s = s.get_parent()
			if s: s.ensure_control_visible(b[1])
			await get_tree().process_frame
			await clic(b[1].get_global_rect().get_center())
			await attendre(.12)
			return true
	if oblige: rates.append("bouton introuvable : %s (vu : %s)" % [texte, ", ".join(boutons().map(func(x): return x[0].left(18)))])
	return false

func jeu() -> Jeu:
	return app._ecran as Jeu

## Répond à tout ce qui attend une réponse, jusqu'à ce que le joueur reprenne la main.
func repondre(nom := "") -> void:
	var garde := 0
	while jeu() and (jeu().occupe or jeu()._feuille) and garde < 400:
		garde += 1
		if jeu()._feuille and is_instance_valid(jeu()._feuille):
			if nom:
				await photo(nom)
				nom = ""
			var l := boutons(jeu()._feuille)
			if l:
				var b: Button = l[0][1]
				var s: Node = b
				while s and not s is ScrollContainer: s = s.get_parent()
				if s: s.ensure_control_visible(b)
				await get_tree().process_frame
				var q := b.get_global_rect()
				if q.position.x < -1 or q.end.x > app.size.x + 1: rates.append("bouton hors de l'écran : " + l[0][0])
				await clic(q.get_center())
		await attendre(.05)
	if garde >= 400: rates.append("partie bloquée au jour %d" % jeu().v.d.jour)


func jouer() -> void:
	await photo("titre")
	await appuyer("Commencer")
	await photo("creation")
	await appuyer("Au hasard")
	await appuyer("Suite")
	await photo("reve")
	await appuyer(Fiches.reves["resto"].nom)
	await photo("depart")
	await appuyer(Fiches.departs["quartier"].nom)
	await attendre(.4)
	if jeu() == null:
		rates.append("le jeu ne s'ouvre pas")
		return
	await photo("premier_jour")
	# marcher en touchant le sol
	var p := jeu().piece
	var avant := p.pos
	await clic(p.get_global_transform() * Piece.iso(60, 60))
	await attendre(1.4)
	if p.pos == avant: rates.append("le personnage ne marche pas")
	# toucher le frigo dans la pièce
	await clic(p.get_global_transform() * Piece.iso(72, 8, 20))
	await attendre(1.5)
	if jeu()._feuille == null: rates.append("toucher le frigo n'ouvre rien")
	await photo("manger")
	await appuyer("Cuisiner")
	await repondre("resultat")
	await photo("apres_repas")
	# décoration
	await appuyer("Décorer")
	await photo("boutique")
	await appuyer("Nature")
	await appuyer(Fiches.objets["cactus"].nom)
	await photo("acheter")
	await appuyer("Neuf")
	await attendre(.3)
	await photo("poser")
	if not jeu().v.a_objet("cactus"): rates.append("le cactus acheté n'est pas dans la pièce")
	await appuyer("Tourner")
	await appuyer("Couleur")
	await glisser_cactus()
	await appuyer("Fini")
	await appuyer("Murs et sol")
	await photo("murs")
	await appuyer("Terminé")
	# les menus
	for m in ["Comptes", "Rêve", "Carnet", "Téléphone"]:
		await appuyer(m)
		await photo(m.to_lower().replace("é", "e").replace("ê", "e"))
		jeu().fermer()
		await attendre(.2)
	# vivre quelques jours
	for j in jours:
		if jeu() == null: break
		if jeu().v.d.metier.is_empty() and jeu().v.empeche("chercher", "cuisine") == "":
			await appuyer("Trouver un travail")
			await attendre(1.3)
			if j == 0: await photo("emploi")
			await appuyer(Fiches.metiers["cuisine"].nom, false)
			await repondre("reponse")
		elif not jeu().v.d.metier.is_empty() and jeu().v.empeche("travailler") == "":
			await appuyer("Travailler")
			await attendre(1.3)
			if jeu().piece.lieu: await photo("travail")
			await repondre("travail_evenement")
		await appuyer("Dormir")
		await attendre(1.6)
		await appuyer("Finir la journée")
		await attendre(.9)
		await repondre("nuit_%d" % j)
		if jeu() and jeu().v.d.jour != j + 2: rates.append("le jour n'avance pas (%d)" % jeu().v.d.jour)
	# quitter et reprendre
	if jeu():
		var jour: int = jeu().v.d.jour
		await appuyer("Réglages")
		await photo("reglages")
		await appuyer("Menu")
		await photo("reprise")
		await appuyer(UI.T("Continuer : %s, jour %d") % [UI.T("Alex"), jour])
		await attendre(.4)
		if jeu() == null or jeu().v.d.jour != jour: rates.append("la partie ne reprend pas au bon jour")
		await repondre()
		# aller au bout du chapitre sans cliquer, puis regarder la fin
		var v := jeu().v
		while not v.d.fini:
			while v.evenement(true):
				var e := v.evenement(true)
				for i in e.choix.size():
					if not v.bloque(e.choix[i]):
						v.choisir(e.id, i)
						break
			if v.empeche("travailler") == "": v.agir("travailler")
			if v.empeche("cuisiner") == "": v.agir("cuisiner")
			if v.empeche("etape") == "": v.agir("etape")
			v.dormir()
		app.fin(v)
		await attendre(.4)
		await photo("fin")
		(app._ecran.get_child(0) as ScrollContainer).scroll_vertical = 2000
		await photo("fin_bas")


func glisser_cactus() -> void:
	var p := jeu().piece
	var m: Dictionary = p.choix
	var de: Vector2 = p.get_global_transform() * Piece.iso(m.x * 8 + 4, m.y * 8 + 4, 6)
	var vers: Vector2 = p.get_global_transform() * Piece.iso(7 * 8 + 4, 8 * 8 + 4, 6)
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = de
	get_viewport().push_input(e, true)
	await get_tree().process_frame
	for i in 6:
		var g := InputEventMouseMotion.new()
		g.position = de.lerp(vers, (i + 1) / 6.0)
		g.button_mask = MOUSE_BUTTON_MASK_LEFT
		get_viewport().push_input(g, true)
		await get_tree().process_frame
	var f := e.duplicate() as InputEventMouseButton
	f.pressed = false
	f.position = vers
	get_viewport().push_input(f, true)
	await get_tree().process_frame
	if m.x != 7 or m.y != 8: rates.append("le meuble ne suit pas le doigt (%d, %d)" % [m.x, m.y])
