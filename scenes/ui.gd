class_name UI extends RefCounted
## Petits outils pour construire l'interface : cadres, textes, boutons, jauges.

const ENCRE := Color("#33284a")
const DOUX := Color("#6c5f80")
const BLOQUE := Color("#54486a")   # titre d'un choix bloqué, lisible sur le cadre gris
const RAISON := Color("#8a1f27")   # pourquoi un choix est bloqué, sur le cadre gris
const DOIGT := 81                  # 44 points sur un iPhone : plus petit bouton permis
const CLAIR := Color("#fff6e3")
const ROUGE := Color("#b3323a")
const VERT := Color("#22713a")

static var _cadres := {}
static var _icones := {}


static var manquants := {}   # textes sans traduction, relevés par les tests

static func T(s: String) -> String:
	var r := String(TranslationServer.translate(s))
	if r == s and Reglages.langue != "fr": manquants[s] = true
	return r

static func taille(n: int) -> int:
	return roundi(n * (1.18 if Reglages.gros_texte else 1.0))

## « +10 » reste « +10 » même dans une phrase en hébreu.
static func signe(n: int) -> String:
	return "\u200e%+d" % n if n else "0"

static func cadre(nom: String, marge := 18) -> StyleBoxTexture:
	var cle := nom + str(marge)
	if _cadres.has(cle): return _cadres[cle]
	var r: Array = Logement.donnees().img_cadres[nom]
	var img: Image = load("res://assets/cadres.png").get_image().get_region(Rect2i(r[0], r[1], r[2], r[3]))
	img.resize(int(r[2]) * 4, int(r[3]) * 4, Image.INTERPOLATE_NEAREST)
	var s := StyleBoxTexture.new()
	s.texture = ImageTexture.create_from_image(img)
	s.set_texture_margin_all(16)
	s.set_content_margin_all(marge)
	_cadres[cle] = s
	return s

static func image_icone(nom: String) -> AtlasTexture:
	if not _icones.has(nom):
		var r: Array = Logement.donnees().img_icones[nom]
		var t := AtlasTexture.new()
		t.atlas = load("res://assets/icones.png")
		t.region = Rect2(r[0], r[1], r[2], r[3])
		_icones[nom] = t
	return _icones[nom]

static func image(t: Texture2D, cote := 48, haut := 0) -> TextureRect:
	var i := TextureRect.new()
	i.texture = t
	i.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	i.custom_minimum_size = Vector2(cote, haut if haut else cote)
	i.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i

static func icone(nom: String, cote := 48) -> TextureRect:
	return image(image_icone(nom), cote)

static func image_meuble(id: String, t := 0) -> AtlasTexture:
	var r: Array = Logement.donnees().img_meubles["%s:0:%d" % [id, t]]
	var a := AtlasTexture.new()
	a.atlas = load("res://assets/meubles.png")
	a.region = Rect2(r[0], r[1], r[2], r[3])
	return a

static func texte(s: String, n := 27, c := ENCRE, centre := false) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size", taille(n))
	l.add_theme_color_override("font_color", c)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if centre: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

static func court(s: String, n := 25, c := ENCRE) -> Label:
	var l := texte(s, n, c)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return l

static func colonne(ecart := 12) -> VBoxContainer:
	var b := VBoxContainer.new()
	b.add_theme_constant_override("separation", ecart)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b

static func rang(ecart := 12) -> HBoxContainer:
	var b := HBoxContainer.new()
	b.add_theme_constant_override("separation", ecart)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b

static func panneau(nom := "panneau", marge := 22) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", cadre(nom, marge))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return p

## Un bouton qui contient ce qu'on veut. `f` est appelé à l'appui.
static func touche(contenu: Control, f: Callable, style := "calme", haut := 84, actif := true, bord := 18) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.custom_minimum_size = Vector2(DOIGT, maxi(haut, DOIGT))
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	var b := Button.new()
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.focus_mode = Control.FOCUS_NONE
	for e in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(e, cadre("gris" if e == "disabled" else (style + "_on" if e == "pressed" and style in ["bouton", "calme"] else style)))
	b.disabled = not actif
	b.pressed.connect(func():
		Son.joue("clic")
		f.call())
	p.add_child(b)
	var m := MarginContainer.new()
	for c in ["left", "right"]: m.add_theme_constant_override("margin_" + c, bord)
	m.add_theme_constant_override("margin_top", 10)
	m.add_theme_constant_override("margin_bottom", 14)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(contenu)
	p.add_child(m)
	p.set_meta("bouton", b)
	return p

static func bouton(s: String, f: Callable, ic := "", style := "bouton", haut := 84, actif := true) -> PanelContainer:
	var r := rang(14)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	if ic: r.add_child(icone(ic, 44))
	var l := texte(s, 27, CLAIR if style == "nuit" else ENCRE, ic == "")
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r.add_child(l)
	return touche(r, f, style, haut, actif)

## Bouton carré avec une icône et un mot dessous.
static func onglet(s: String, ic: String, f: Callable, style := "calme") -> PanelContainer:
	var c := colonne(2)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	var i := icone(ic, 42)
	i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	c.add_child(i)
	var l := texte(s, 21, CLAIR if style == "nuit" else ENCRE, true)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.clip_text = true
	# Un mot trop long rétrécit un peu au lieu d'être coupé.
	l.resized.connect(func():
		var n := taille(21)
		while n > 21 and l.get_theme_font("font").get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, n).x > l.size.x: n -= 1
		if n != l.get_theme_font_size("font_size"): l.add_theme_font_size_override("font_size", n))
	c.add_child(l)
	return touche(c, f, style, 96, true, 5)

## Ligne de menu : icône, titre, détail, et à droite un prix ou une raison.
static func ligne(s: String, sous: String, f: Callable, ic: Variant = "", droite := "", actif := true, style := "calme") -> PanelContainer:
	var r := rang(16)
	if ic is Texture2D: r.add_child(image(ic, 76, 70))
	elif ic: r.add_child(icone(ic, 48))
	var c := colonne(0)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	c.add_child(texte(s, 27, ENCRE if actif else BLOQUE))
	if sous: c.add_child(texte(sous, 22, DOUX if actif else RAISON))
	r.add_child(c)
	if droite: r.add_child(court(droite, 26))
	return touche(r, f, style, 88, actif)

static func jauge(valeur: float, c: Color, haut := 16) -> Control:
	var j := Control.new()
	j.custom_minimum_size = Vector2(40, haut)
	j.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	j.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	j.mouse_filter = Control.MOUSE_FILTER_IGNORE
	j.set_meta("v", valeur)
	j.draw.connect(func():
		var l := j.size.x
		var v: float = clampf(j.get_meta("v") / 100.0, 0, 1)
		j.draw_rect(Rect2(0, 0, l, haut), Color("#2a2140"))
		var w := (l - 6) * v
		j.draw_rect(Rect2(3 if not j.is_layout_rtl() else l - 3 - w, 3, w, haut - 6), c)
		j.draw_rect(Rect2(3 if not j.is_layout_rtl() else l - 3 - w, 3, w, 4), c.lightened(.35)))
	return j

static func vide(n: Node) -> void:
	for e in n.get_children():
		n.remove_child(e)
		e.queue_free()
