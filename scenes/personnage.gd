class_name Personnage extends RefCounted
## Dessine un personnage pixel par pixel à partir de son apparence.
## Vue de trois quarts (face et dos) ; l'autre côté est le miroir.

const L := 18
const H := 28
const PEAUX := ["#f7d3b5", "#e9b18a", "#cf8f63", "#9c6240", "#6b4029"]
const CHEVEUX := ["#2a2230", "#5a3420", "#a8622c", "#e8b64c", "#c2452d", "#9aa0ad", "#e9e4ee", "#3f7fd0", "#e46aa0", "#4aa37a"]
const HAUTS := ["#e4574f", "#3f8fd9", "#ffc247", "#57b894", "#6b5eff", "#f4ead8", "#3a3350", "#ff8f5a"]
const BAS := ["#3b4a78", "#4a4362", "#7a5a42", "#57826b", "#b0506a", "#c9c2b0"]
const CHAUSSURES := ["#f4f0e6", "#3a3350", "#e4574f", "#ffc247"]
const COIFFURES := 8
const NOMBRES := {"peau": 5, "coiffure": COIFFURES, "cheveux": 10, "haut": 8, "bas": 6, "chaussures": 4}

# Chaque calque : « ligne:début-fin,début-fin ; … »
const TETE := "3:6-11;4:5-12;5:4-13;6:4-13;7:4-13;8:4-13;9:4-13;10:5-12;11:6-11"
const CORPS := "12:6-11;13:5-12;14:4-13;15:4-13;16:4-13;17:4-13;18:6-11"
const CHEV_FACE := [
	"2:6-11;3:5-12;4:4-13;5:4-13;6:4-7,12-13;7:4-5;8:4-4",                                            # court
	"1:6-7,9-10;2:4-12;3:3-13;4:3-14;5:3-14;6:3-7,10-11,13-14;7:3-5,14-14;8:3-4;9:3-4",              # bouclé
	"2:6-11;3:5-12;4:4-13;5:4-13;6:4-8,13-13;7:3-6;8:3-5;9:3-5;10:3-5;11:4-5",                       # carré
	"2:6-11;3:5-12;4:4-13;5:4-13;6:4-8,13-13;7:3-6;8:3-5;9:3-5;10:3-5;11:3-5;12:3-5;13:3-5;14:3-4;15:3-4", # long
	"0:6-9;1:5-10;2:6-11;3:5-12;4:4-13;5:4-13;6:4-6,13-13;7:4-4",                                    # chignon
	"0:6-11;1:4-13;2:3-14;3:2-15;4:2-15;5:2-15;6:2-6,13-15;7:2-4,14-15;8:2-4,14-15;9:3-4,14-14",     # afro
	"0:8-10;1:7-11;2:7-11;3:7-11;4:7-11;5:8-10",                                                     # crête
	"2:6-11;3:5-12;4:4-13;5:4-13;6:4-6,13-13;7:4-5;8:4-5;9:4-5;10:4-6;11:5-7,11-11;12:5-12;13:5-10"]  # foulard
const CHEV_DOS := [
	"2:6-11;3:5-12;4:4-13;5:4-13;6:4-13;7:4-13;8:4-13;9:5-12",
	"1:6-7,9-10;2:4-12;3:3-13;4:3-14;5:3-14;6:3-14;7:3-14;8:3-14;9:3-14;10:4-13",
	"2:6-11;3:5-12;4:4-13;5:4-13;6:4-13;7:3-14;8:3-14;9:3-14;10:3-14;11:4-13",
	"2:6-11;3:5-12;4:4-13;5:4-13;6:4-13;7:3-14;8:3-14;9:3-14;10:3-14;11:3-14;12:4-13;13:4-13;14:5-12;15:5-12",
	"0:6-9;1:5-10;2:6-11;3:5-12;4:4-13;5:4-13;6:4-13;7:4-13;8:4-13;9:5-12",
	"0:6-11;1:4-13;2:3-14;3:2-15;4:2-15;5:2-15;6:2-15;7:2-15;8:2-15;9:3-14;10:4-13",
	"0:8-10;1:7-11;2:7-11;3:7-11;4:7-11;5:7-11;6:7-11;7:7-11;8:7-10",
	"2:6-11;3:5-12;4:4-13;5:4-13;6:4-13;7:4-13;8:4-13;9:4-13;10:4-13;11:5-12;12:5-12;13:6-11;14:7-10"]
# Jambes : [pantalon, chaussures] pour les 4 images de marche
const JAMBES := [
	["19:6-11;20:6-8,10-12;21:6-8,10-12;22:6-8,10-12", "23:6-8,10-13;24:6-9,10-13"],
	["19:6-11;20:5-8,10-12;21:4-7,11-13;22:4-6,11-13", "22:3-4;23:3-6,11-14;24:4-5,11-14"],
	["19:6-11;20:6-8,10-12;21:6-8,10-12;22:6-8,10-12", "23:6-8,10-13;24:6-9,10-13"],
	["19:6-11;20:6-11;21:7-11;22:6-8,10-12", "23:6-9,10-12;24:6-9"]]

static var _cache := {}


static func au_hasard() -> Dictionary:
	var l := {}
	for k in NOMBRES: l[k] = randi() % int(NOMBRES[k])
	l.cheveux = randi() % 6
	return l

static func depuis_texte(t: String) -> Dictionary:
	var v := t.split(",")
	var l := {}
	var i := 0
	for k in NOMBRES:
		l[k] = int(v[i])
		i += 1
	return l


static func _peindre(img: Image, calque: String, c: Color, ombre: Color, dy := 0) -> void:
	for bloc in calque.split(";"):
		var m := bloc.split(":")
		for plage in m[1].split(","):
			var ab := plage.split("-")
			for x in range(int(ab[0]), int(ab[1]) + 1):
				var y := int(m[0]) + dy
				if y >= 0: img.set_pixel(x, y, ombre if x <= 5 or (int(ab[1]) - int(ab[0]) > 4 and x == int(ab[0])) else c)


## Planche de 8 images : 4 pas de face, 4 pas de dos.
static func planche(look: Dictionary) -> ImageTexture:
	var cle := str(look)
	if _cache.has(cle): return _cache[cle]
	var tout := Image.create_empty(L * 8, H, false, Image.FORMAT_RGBA8)
	for i in 8:
		tout.blit_rect(image(look, i % 4, i >= 4), Rect2i(0, 0, L, H), Vector2i(i * L, 0))
	if _cache.size() > 24: _cache.clear()
	_cache[cle] = ImageTexture.create_from_image(tout)
	return _cache[cle]


static func image(look: Dictionary, pas: int, dos: bool) -> Image:
	var img := Image.create_empty(L, H, false, Image.FORMAT_RGBA8)
	var nuit := Color("#3a2a5c")
	var peau := Color(PEAUX[look.get("peau", 1)])
	var chev := Color(CHEVEUX[look.get("cheveux", 0)])
	var haut := Color(HAUTS[look.get("haut", 0)])
	var bas := Color(BAS[look.get("bas", 0)])
	var ch := Color(CHAUSSURES[look.get("chaussures", 0)])
	var coif: int = look.get("coiffure", 0)
	var o := func(c: Color, f := .24) -> Color: return c.lerp(nuit, f)
	var dy := -1 if pas % 2 else 0     # le corps monte d'un pixel à chaque pas
	_peindre(img, JAMBES[pas][0], bas, o.call(bas), 1)
	_peindre(img, JAMBES[pas][1], ch, o.call(ch), 1)
	_peindre(img, CORPS, haut, o.call(haut), 1 + dy)
	# bras et mains
	var bal: int = [0, 1, 0, -1][pas]
	for y in range(15, 19):
		img.set_pixel(5, y + dy, o.call(haut, .42))
		img.set_pixel(12, y + dy, o.call(haut, .3))
	for x in [4, 5]: img.set_pixel(x, 18 + dy + bal, o.call(peau, .15))
	for x in [12, 13]: img.set_pixel(x, 18 + dy - bal, peau)
	_peindre(img, TETE, peau, o.call(peau, .16), 1 + dy)
	if not dos:
		for x in [8, 12]:
			for y in [8, 9]: img.set_pixel(x, y + dy, Color("#2c2140"))
		img.set_pixel(7, 10 + dy, peau.lerp(Color("#ff5a5a"), .38))
		img.set_pixel(13, 10 + dy, peau.lerp(Color("#ff5a5a"), .38))
		img.set_pixel(10, 11 + dy, o.call(peau, .5))
		img.set_pixel(11, 11 + dy, o.call(peau, .5))
	if coif == 7: chev = Color(HAUTS[(int(look.get("haut", 0)) + 3) % 8])
	_peindre(img, CHEV_DOS[coif] if dos else CHEV_FACE[coif], chev, o.call(chev, .2), 1 + dy)
	# reflet dans les cheveux
	for x in [9, 10, 11]: img.set_pixel(x, 4 + dy, chev.lerp(Color.WHITE, .22))
	# contour sombre autour de tout
	var s := img.duplicate() as Image
	for y in H: for x in L:
		if s.get_pixel(x, y).a > 0: continue
		for v in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var p: Vector2i = Vector2i(x, y) + v
			if p.x >= 0 and p.y >= 0 and p.x < L and p.y < H and s.get_pixelv(p).a > 0:
				img.set_pixel(x, y, s.get_pixelv(p).lerp(Color("#2a1f45"), .78))
				break
	return img


## Portrait : la tête et les épaules.
static func portrait(look: Dictionary) -> Texture2D:
	var t := AtlasTexture.new()
	t.atlas = planche(look)
	t.region = Rect2(0, 0, L, 18)
	return t
