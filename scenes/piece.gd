class_name Piece extends Node2D
## Dessine la pièce isométrique et fait marcher le personnage.

signal objet_touche(m: Dictionary)
signal porte_touchee
signal choisi(m: Dictionary)      # en mode décoration
signal deplace

const C := 8.0            # une case = 8 unités
const VITESSE := 5.5      # cases par seconde
const TEINTE := {"matin": Color(1.0, .98, .93), "jour": Color.WHITE, "soir": Color(1.0, .88, .80), "nuit": Color(.62, .62, .88)}

var d := {}               # l'état de la vie
var look := {}
var moment := "jour"
var deco := false
var choix = null          # meuble choisi en décoration
var lieu := ""            # si rempli, on montre un lieu de travail
var pos := Vector2(9, 5)  # en cases
var dir := Vector2i(0, 1)
var chemin: Array[Vector2i] = []
var bulle := ""           # petite icône au-dessus de la tête
var _apres := Callable()
var _t := 0.0
var _tire := false
var _prise := Vector2.ZERO
var _avant := {}
var _marque := Vector2i(-1, -1)
var _marque_t := 0.0
var tex := {}
var img_meubles: Image
var G: Dictionary


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	G = Logement.donnees()
	for n in ["meubles", "piece", "lieux", "icones"]:
		tex[n] = load("res://assets/%s.png" % n)
	img_meubles = tex.meubles.get_image()


static func iso(x: float, y: float, z := 0.0) -> Vector2:
	return Vector2(94 + x - y, 56 + (x + y) / 2.0 - z)

static func sol(p: Vector2) -> Vector2:
	var cx := p.x - 94
	var cy := p.y - 56
	return Vector2(cy + cx / 2, cy - cx / 2) / C


func rafraichir() -> void:
	queue_redraw()


func _process(dt: float) -> void:
	_t += dt
	if _marque_t > 0: _marque_t -= dt
	if chemin.is_empty():
		if _marque_t > 0 or bulle or deco: queue_redraw()
		return
	var reste := VITESSE * dt
	while reste > 0 and not chemin.is_empty():
		var but := Vector2(chemin[0])
		var ecart := but - pos
		if ecart.length() > .01: dir = Vector2i(signi(roundi(ecart.x * 10)), 0) if absf(ecart.x) > absf(ecart.y) else Vector2i(0, signi(roundi(ecart.y * 10)))
		if ecart.length() <= reste:
			reste -= ecart.length()
			pos = but
			chemin.pop_front()
			Son.joue("pas", randf_range(.9, 1.1))
		else:
			pos += ecart.normalized() * reste
			reste = 0
	if chemin.is_empty() and _apres.is_valid():
		var a := _apres
		_apres = Callable()
		a.call()
	queue_redraw()


func case_libre() -> void:
	# si un meuble a été posé sur le personnage, il se décale vers la case libre la plus proche
	var libre := Logement.accessibles(Logement.occupees(d.meubles))
	var c := Vector2i(pos.round())
	if libre.has(c): return
	var mieux := Vector2i(10, 0)
	for l in libre:
		if (l - c).length_squared() < (mieux - c).length_squared(): mieux = l
	pos = Vector2(mieux)


func aller(but: Vector2i, apres := Callable()) -> bool:
	var de := Vector2i(pos.round())
	if de == but:
		chemin = []
		if apres.is_valid(): apres.call()
		return true
	var p := Logement.chemin(d.meubles, de, but)
	if p.is_empty(): return false
	chemin = p
	_apres = apres
	return true


## Va près du meuble, se tourne vers lui, puis appelle `apres`.
func aller_vers(m: Dictionary, apres: Callable) -> void:
	var libre := Logement.accessibles(Logement.occupees(d.meubles))
	var l := Logement.abords(m, libre)
	if Logement.genre(m.id) != "meuble": l = libre.keys()
	var z := Logement.zone(m)
	var mieux := []
	for c in l:
		var p := Logement.chemin(d.meubles, Vector2i(pos.round()), c)
		if Vector2i(pos.round()) == c: p = []
		elif p.is_empty(): continue
		if mieux.is_empty() or p.size() < mieux[1]: mieux = [c, p.size()]
	var fin := func():
		var v := Vector2(z.get_center()) - pos
		dir = Vector2i(signi(int(v.x * 4)), 0) if absf(v.x) / maxf(1, z.size.x) > absf(v.y) / maxf(1, z.size.y) else Vector2i(0, signi(int(v.y * 4)))
		if dir == Vector2i.ZERO: dir = Vector2i(0, 1)
		queue_redraw()
		apres.call()
	if mieux.is_empty() or not aller(mieux[0], fin): fin.call()


# ---------------------------------------------------------------- toucher
func meuble_sous(p: Vector2) -> Dictionary:
	var l := ordre(false)
	l.reverse()
	for m in l + plats():
		var r: Array = G.img_meubles["%s:%d:%d" % [m.id, m.r, m.t]]
		var q := (p - iso(m.x * C, m.y * C) - Vector2(r[4], r[5])).floor()
		if q.x < 0 or q.y < 0 or q.x >= r[2] or q.y >= r[3]: continue
		if img_meubles.get_pixel(int(r[0] + q.x), int(r[1] + q.y)).a > 0: return m
	return {}


func appui(p: Vector2) -> void:
	if lieu: return
	var m := meuble_sous(p)
	if deco:
		if m.is_empty():
			choix = null
		else:
			choix = m
			_tire = true
			_prise = sol(p) - Vector2(m.x, m.y)
			_avant = {"x": m.x, "y": m.y, "r": m.r}
			Son.joue("clic")
		choisi.emit(m)
		queue_redraw()
		return
	if m and Fiches.objets[m.id].action != "-" and Logement.genre(m.id) != "sol":
		Son.joue("clic")
		_marquer(Vector2i(-1, -1))
		aller_vers(m, func(): objet_touche.emit(m))
		return
	var px := p - iso(10 * C, 0, 36)
	if px.x > -2 and px.x < 18 and px.y > -2 and px.y < 46 and m.is_empty():
		aller(Vector2i(10, 0), func():
			dir = Vector2i(0, -1)
			porte_touchee.emit())
		return
	var c := Vector2i(sol(p).floor())
	if c.x < 0 or c.y < 0 or c.x >= Logement.LX or c.y >= Logement.LY: return
	if m and Logement.genre(m.id) == "sol" and Fiches.objets[m.id].action != "-":
		aller(c, func(): objet_touche.emit(m))
	elif aller(c): _marquer(c)
	elif m:
		aller_vers(m, func(): pass)


func _marquer(c: Vector2i) -> void:
	_marque = c
	_marque_t = .5


func glisse(p: Vector2) -> void:
	if not _tire or choix == null: return
	var q := (sol(p) - _prise).round()
	var m: Dictionary = choix
	if Logement.genre(m.id) == "mur":
		# sur un mur, on suit le doigt le long du mur le plus proche
		m.r = 0 if p.x > 94 else 3
		m.x = clampi(int((p.x - 94) / C - .5), 0, Logement.LX - 1) if m.r == 0 else 0
		m.y = clampi(int((94 - p.x) / C - .5), 0, Logement.LY - 1) if m.r == 3 else 0
	else:
		var t := Logement.taille(m.id, m.r)
		m.x = clampi(int(q.x), 0, Logement.LX - t.x)
		m.y = clampi(int(q.y), 0, Logement.LY - t.y)
	queue_redraw()


## Renvoie "" si le meuble est bien posé, sinon la raison (il revient alors à sa place).
func lache() -> String:
	if not _tire or choix == null: return ""
	_tire = false
	var m: Dictionary = choix
	var r := Logement.refus(d.meubles, m)
	if r: m.merge(_avant, true)
	elif m.x != _avant.x or m.y != _avant.y:
		Son.joue("pose")
		case_libre()
		deplace.emit()
	queue_redraw()
	return r


# ---------------------------------------------------------------- dessin
func plats() -> Array:
	return d.meubles.filter(func(m): return Logement.genre(m.id) != "meuble")

## Du plus loin au plus proche. Le personnage est un « meuble » d'une case.
func ordre(avec_perso := true) -> Array:
	var l := []
	for m in d.meubles:
		if Logement.genre(m.id) == "meuble":
			var z := Logement.zone(m)
			l.append([m, float(z.position.x), float(z.position.y), float(z.end.x), float(z.end.y)])
	if avec_perso: l.append([null, pos.x + .15, pos.y + .15, pos.x + .85, pos.y + .85])
	l.sort_custom(func(a, b): return a[1] + a[2] + a[3] + a[4] < b[1] + b[2] + b[3] + b[4])
	var r := []
	while not l.is_empty():
		var k := 0
		for i in l.size():
			var a: Array = l[i]
			var premier := true
			for b: Array in l:
				if b == a: continue
				# b est derrière a s'il finit avant que a commence sur un axe, sans que l'inverse soit vrai
				if (b[3] <= a[1] or b[4] <= a[2]) and not (a[3] <= b[1] or a[4] <= b[2]):
					premier = false
					break
			if premier:
				k = i
				break
		r.append(l[k][0])
		l.remove_at(k)
	return r


func _img(n: String, cle: String, ou: Vector2, c := Color.WHITE) -> void:
	var r: Array = G["img_" + n][cle]
	draw_texture_rect_region(tex[n], Rect2(ou + Vector2(r[4], r[5]), Vector2(r[2], r[3])), Rect2(r[0], r[1], r[2], r[3]), c)


func _meuble(m: Dictionary, c: Color) -> void:
	_img("meubles", "%s:%d:%d" % [m.id, m.r, m.t], iso(m.x * C, m.y * C), c)


func _case(x: float, y: float, c: Color, l := 1.0, p := 1.0) -> void:
	draw_colored_polygon(PackedVector2Array([iso(x * C, y * C), iso((x + l) * C, y * C), iso((x + l) * C, (y + p) * C), iso(x * C, (y + p) * C)]), c)


func _draw() -> void:
	var t: Color = Color.WHITE if deco else TEINTE[moment]
	if lieu:
		_img("lieux", lieu, Vector2.ZERO, TEINTE["jour"])
		_perso(Vector2(7.2, 7.4), Vector2i(0, 1), 0, Color.WHITE)
		return
	if d.is_empty(): return
	var lampe: bool = moment in ["soir", "nuit"] and d.meubles.any(func(m): return m.id in ["lampadaire", "guirlande", "bureau"])
	if lampe and not deco: t = t.lerp(Color(1, .93, .8), .45)
	_img("piece", "murg:" + d.murg, Vector2.ZERO, t)
	_img("piece", "murd:" + d.murd, Vector2.ZERO, t)
	_img("piece", "sol:" + d.sol, Vector2.ZERO, t)
	_img("piece", "fen:" + moment, Vector2.ZERO, t.lerp(Color.WHITE, .6))
	_img("piece", "porte", Vector2.ZERO, t)
	for g in ["sol", "mur"]:
		for m in d.meubles:
			if Logement.genre(m.id) == g: _meuble(m, _teinte(m, t))
	if moment in ["matin", "jour"]: _img("piece", "lumiere", Vector2.ZERO, Color(1, 1, 1, .2 if moment == "jour" else .28))
	if deco:
		for x in Logement.LX + 1: draw_line(iso(x * C, 0), iso(x * C, Logement.LY * C), Color(1, 1, 1, .13))
		for y in Logement.LY + 1: draw_line(iso(0, y * C), iso(Logement.LX * C, y * C), Color(1, 1, 1, .13))
		_case(10, 0, Color(1, .8, .2, .28), 2, 1)
		if choix != null and Logement.genre(choix.id) != "mur":
			var ok := Logement.refus(d.meubles, choix) == ""
			var z := Logement.zone(choix)
			_case(z.position.x, z.position.y, Color(.35, 1, .45, .5) if ok else Color(1, .25, .25, .55), z.size.x, z.size.y)
	elif _marque_t > 0 and _marque.x >= 0:
		_case(_marque.x + .2, _marque.y + .2, Color(1, 1, 1, _marque_t), .6, .6)
	for m in ordre():
		if m == null: _perso(pos, dir, 0 if chemin.is_empty() else int(_t * 8) % 4, t)
		else: _meuble(m, _teinte(m, t))
	if lampe and not deco:
		for m in d.meubles:
			if m.id == "lampadaire":
				for i in 4: draw_circle(iso(m.x * C + 4, m.y * C + 4, 27), 9 + i * 9, Color(1, .82, .45, .075))


func _teinte(m: Dictionary, t: Color) -> Color:
	if not deco or not is_same(m, choix): return t
	var rouge := Logement.refus(d.meubles, m) != ""
	return Color(1, .55, .55) if rouge else Color(1.0, 1.0, 1.0).lerp(Color(1.25, 1.25, 1.1), .5 + .5 * sin(_t * 6))


func _perso(c: Vector2, v: Vector2i, pas: int, t: Color) -> void:
	var p := iso((c.x + .5) * C, (c.y + .5) * C)
	var dos := v.x < 0 or v.y < 0
	var miroir := v.y != 0      # vers +y : bas-gauche ; vers -y : haut-droite
	if dos: miroir = v.y == 0
	_ombre(p)
	var tx := Personnage.planche(look)
	var src := Rect2((pas + (4 if dos else 0)) * Personnage.L, 0, Personnage.L, Personnage.H)
	var dst := Rect2((p - Vector2(9, 25)).round(), Vector2(Personnage.L, Personnage.H))
	if miroir: dst = Rect2(dst.position, Vector2(-Personnage.L, Personnage.H))
	draw_texture_rect_region(tx, dst, src, t)
	if bulle:
		var r: Array = G.img_icones[bulle]
		var h := p - Vector2(8, 44 + roundf(sin(_t * 4)))
		draw_rect(Rect2(h, Vector2(16, 15)), Color("#fff6e3"))
		draw_rect(Rect2(h, Vector2(16, 15)), Color("#3a2f4f"), false, 1)
		draw_texture_rect_region(tex.icones, Rect2(h + Vector2(2, 1.5), Vector2(12, 12)), Rect2(r[0], r[1], 12, 12))


func _ombre(p: Vector2) -> void:
	draw_set_transform(p, 0, Vector2(1, .5))
	draw_circle(Vector2.ZERO, 7, Color(.1, .05, .2, .25))
	draw_set_transform(Vector2.ZERO)
