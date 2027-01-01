extends GutTest
## La pièce : placer, bloquer, marcher.

var v: Vie

func before_each() -> void:
	Fiches.charger("fr")
	v = Vie.nouvelle("Test", {}, "quartier", "resto", 7)

func test_meubles_de_depart_valides() -> void:
	for m in v.d.meubles: assert_eq(Logement.refus(v.d.meubles, m), "", m.id)

func test_porte_libre() -> void:
	assert_eq(Logement.refus(v.d.meubles, {"id": "cactus", "x": 10, "y": 0, "r": 0, "t": 0}), "porte")

func test_hors_de_la_piece() -> void:
	assert_eq(Logement.refus(v.d.meubles, {"id": "canape", "x": 12, "y": 10, "r": 0, "t": 0}), "dehors")

func test_pas_de_chevauchement() -> void:
	var m: Dictionary = v.d.meubles[0]
	assert_eq(Logement.refus(v.d.meubles, {"id": "cactus", "x": m.x, "y": m.y, "r": 0, "t": 0}), "pris")

func test_impossible_de_bloquer_le_lit_ou_la_porte() -> void:
	# remplir la pièce autant que possible : tout objet utile reste atteignable
	var l: Array = v.d.meubles
	for i in 200:
		var m := Logement.trouver_place(l, ["commode", "cactus", "armoire", "canape"][i % 4], 0)
		if m.is_empty(): continue
		l.append(m)
	assert_gt(l.size(), 15)
	var libres := Logement.accessibles(Logement.occupees(l))
	for m in l:
		if Fiches.objets[m.id].action not in ["", "-"]:
			assert_false(Logement.abords(m, libres).is_empty(), "inaccessible : " + m.id)
