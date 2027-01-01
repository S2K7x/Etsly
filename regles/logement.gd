class_name Logement extends RefCounted
## Règles de placement des meubles. Aucun affichage.

const LX := 13
const LY := 11
const SORTIE := [Vector2i(10, 0), Vector2i(11, 0)]   # cases devant la porte, toujours libres
const PORTE_X := [10, 11]                             # cases du mur de droite prises par la porte
const FENETRE_Y := [5, 6, 7, 8, 9]                    # cases du mur de gauche prises par la fenêtre
const VOISINS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

static var dessins := {}


static func donnees() -> Dictionary:
	if dessins.is_empty():
		dessins = JSON.parse_string(FileAccess.get_file_as_string("res://assets/dessins.json"))
	return dessins

static func genre(id: String) -> String: return donnees().meubles[id].type

static func teintes(id: String) -> int: return int(donnees().meubles[id].teintes)

## Taille au sol en cases, après r quarts de tour.
static func taille(id: String, r: int) -> Vector2i:
	var c: Array = donnees().meubles[id].cases
	return Vector2i(int(c[1]), int(c[0])) if r % 2 else Vector2i(int(c[0]), int(c[1]))

static func zone(m: Dictionary) -> Rect2i:
	var t := taille(m.id, m.r)
	return Rect2i(m.x, m.y, maxi(t.x, 1), maxi(t.y, 1)) if genre(m.id) != "mur" else Rect2i(m.x, m.y, t.x, t.y)

static func occupees(meubles: Array, sauf: Variant = null) -> Dictionary:
	var o := {}
	for m in meubles:
		if is_same(m, sauf) or genre(m.id) != "meuble": continue
		var z := zone(m)
		for x in range(z.position.x, z.end.x):
			for y in range(z.position.y, z.end.y): o[Vector2i(x, y)] = m
	return o

## "" si le meuble peut aller là, sinon la raison.
static func refus(meubles: Array, m: Dictionary) -> String:
	var z := zone(m)
	var g := genre(m.id)
	if g == "mur":
		var long := z.size.x if m.r == 0 else z.size.y
		var debut: int = m.x if m.r == 0 else m.y
		if debut < 0 or debut + long > (LX if m.r == 0 else LY): return "dehors"
		for i in range(debut, debut + long):
			if i in (PORTE_X if m.r == 0 else FENETRE_Y): return "porte" if m.r == 0 else "fenetre"
		for a in meubles:
			if is_same(a, m) or genre(a.id) != "mur" or a.r != m.r: continue
			var za := zone(a)
			var da: int = a.x if a.r == 0 else a.y
			var la := za.size.x if a.r == 0 else za.size.y
			if debut < da + la and da < debut + long: return "pris"
		return ""
	if z.position.x < 0 or z.position.y < 0 or z.end.x > LX or z.end.y > LY: return "dehors"
	if g == "sol":
		for a in meubles:
			if not is_same(a, m) and genre(a.id) == "sol" and zone(a).intersects(z): return "pris"
		return ""
	var o := occupees(meubles, m)
	for x in range(z.position.x, z.end.x):
		for y in range(z.position.y, z.end.y):
			if Vector2i(x, y) in SORTIE: return "porte"
			if o.has(Vector2i(x, y)): return "pris"
			o[Vector2i(x, y)] = m
	# Chaque meuble avec une action doit rester accessible depuis la porte.
	var libre := accessibles(o)
	var tous := meubles.duplicate()
	if not meubles.any(func(a): return is_same(a, m)): tous.append(m)
	for a in tous:
		if genre(a.id) == "meuble" and Fiches.objets[a.id].action != "-" and abords(a, libre).is_empty(): return "bloque"
	return ""

## Toutes les cases où l'on peut marcher depuis la porte.
static func accessibles(o: Dictionary) -> Dictionary:
	var vu := {}
	var file := []
	for c in SORTIE:
		if not o.has(c):
			vu[c] = true
			file.append(c)
	while not file.is_empty():
		var c: Vector2i = file.pop_back()
		for v in VOISINS:
			var n: Vector2i = c + v
			if n.x < 0 or n.y < 0 or n.x >= LX or n.y >= LY or o.has(n) or vu.has(n): continue
			vu[n] = true
			file.append(n)
	return vu

## Cases libres qui touchent le meuble.
static func abords(m: Dictionary, libre: Dictionary) -> Array:
	var z := zone(m)
	var l := []
	for x in range(z.position.x, z.end.x):
		for y in [z.position.y - 1, z.end.y]:
			if libre.has(Vector2i(x, y)): l.append(Vector2i(x, y))
	for y in range(z.position.y, z.end.y):
		for x in [z.position.x - 1, z.end.x]:
			if libre.has(Vector2i(x, y)): l.append(Vector2i(x, y))
	return l

## Chemin case par case, sans la case de départ. Vide si impossible.
static func chemin(meubles: Array, de: Vector2i, vers: Vector2i) -> Array[Vector2i]:
	var g := AStarGrid2D.new()
	g.region = Rect2i(0, 0, LX, LY)
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	g.update()
	for c in occupees(meubles): g.set_point_solid(c)
	if g.is_point_solid(vers): return []
	g.set_point_solid(de, false)
	var p := g.get_id_path(de, vers)
	p.remove_at(0) if not p.is_empty() else null
	return p

## Première place libre pour un meuble, ou {} si la pièce est pleine.
static func trouver_place(meubles: Array, id: String, t := 0) -> Dictionary:
	var mur := genre(id) == "mur"
	for r in ([0, 3] if mur else [0, 3, 1, 2]):
		for y in (range(LY) if not mur or r == 3 else [0]):
			for x in (range(LX) if not mur or r == 0 else [0]):
				var m := {"id": id, "x": x, "y": y, "r": r, "t": t}
				if refus(meubles, m) == "": return m
	return {}

## Un objet essentiel ne part que si un autre fait le même travail.
static func peut_ranger(meubles: Array, m: Dictionary) -> bool:
	var a: String = Fiches.objets[m.id].action
	if a not in ["dormir", "frigo", "cuisine", "ordi"]: return true
	return meubles.any(func(x): return not is_same(x, m) and Fiches.objets[x.id].action == a)
