extends GutTest
## Les règles de la vie.

var v: Vie

func before_each() -> void:
	Fiches.charger("fr")
	v = Vie.nouvelle("Test", {}, "quartier", "resto", 7)

func _vider() -> void:
	for i in 20:
		var e := v.evenement(true)
		if e.is_empty(): return
		for k in e.choix.size():
			if v.bloque(e.choix[k]) == "":
				v.choisir(e.id, k)
				break

func test_meme_graine_meme_vie() -> void:
	var vies := []
	for i in 2:
		v = Vie.nouvelle("Test", {}, "quartier", "resto", 99)
		for j in 30:
			_vider()
			v.dormir()
		vies.append(str(v.d))
	assert_eq(vies[0], vies[1])

func test_graines_differentes_vies_differentes() -> void:
	var vies := {}
	for g in 10:
		v = Vie.nouvelle("Test", {}, "quartier", "resto", g)
		for j in 30:
			_vider()
			v.dormir()
		vies[str(v.d.journal)] = true
	assert_eq(vies.size(), 10)

func test_cuisiner() -> void:
	var avant: int = v.d.argent
	assert_eq(v.empeche("cuisiner"), "")
	v.agir("cuisiner")
	assert_lt(v.d.argent, avant)
	assert_eq(v.empeche("cuisiner"), "deja_mange")
	assert_eq(v.reste(), Vie.CRENEAUX - 1)

func test_pas_plus_de_moments_que_prevu() -> void:
	v.d.energie = 100
	for i in Vie.CRENEAUX:
		v.d.energie = 100
		v.agir("apprendre", "cuisine")
	assert_eq(v.empeche("apprendre", "cuisine"), "temps")

func test_sans_metier_pas_de_travail() -> void:
	assert_eq(v.empeche("travailler"), "pas_metier")

func test_fin_de_mois_loyer() -> void:
	var r := {}
	var avant := 0
	for j in Vie.JOURS_MOIS:
		_vider()
		avant = v.d.argent
		r = v.dormir()
	assert_true(r.has("mois"))
	assert_eq(r.mois.mois, 1)
	var total := 0
	for e in r.mois.entrees: total += e[1]
	for s in r.mois.sorties: total -= s[1]
	assert_eq(r.mois.avant + total, r.mois.apres, "le bilan affiché tombe juste")

func test_credit_plus_cher_que_neuf() -> void:
	v.d.argent = 1000
	assert_gt(v.prix("canape", "credit") * 6, v.prix("canape", "neuf"))
	assert_lt(v.prix("canape", "occasion"), v.prix("canape", "neuf"))

func test_acheter_puis_revendre() -> void:
	v.d.argent = 100
	assert_true(v.acheter("cactus", "neuf"))
	assert_eq(v.d.argent, 91)
	assert_gt(v.revendre(v.d.reserve[-1]), 0)
	assert_lt(v.d.argent, 100)

func test_pas_d_achat_sans_argent() -> void:
	v.d.argent = 5
	assert_false(v.acheter("canape", "neuf"))
	assert_eq(v.d.argent, 5)

func test_emprunt_et_remboursement() -> void:
	v.emprunter(150)
	assert_eq(v.d.dette, 180)
	v.d.argent = 180
	assert_true(v.rembourser())
	assert_eq(v.d.dette, 0)
	assert_eq(v.d.argent, 0)

func test_la_vie_finit_apres_24_mois() -> void:
	var garde := 0
	while not v.d.fini and garde < 400:
		_vider()
		v.dormir()
		garde += 1
	assert_eq(garde, 168)
	assert_true(v.empeche("cuisiner") != "")

func test_jauges_bornees() -> void:
	v.appliquer(["e+500", "m+500", "p+500"])
	assert_eq([v.d.energie, v.d.moral, v.d.proches], [100, 100, 100])
	v.appliquer(["e-900", "m-900", "p-900"])
	assert_eq([v.d.energie, v.d.moral, v.d.proches], [0, 0, 0])

func _embaucher(id: String) -> void:
	for i in 20:
		v.d.creneau = 0
		v.d.energie = 90
		if v.agir("chercher", id).texte == "embauche": return
	fail_test("jamais d'embauche")

func test_changer_de_travail_garde_la_paie() -> void:
	_embaucher("cuisine")
	for i in 3:
		v.d.creneau = 0
		v.d.energie = 90
		v.d.file = []
		v.agir("travailler")
	var du: int = v.d.metier.du
	assert_gt(du, 0)
	_embaucher("boutique")
	assert_eq(v.d.metier.id, "boutique")
	assert_eq(v.d.metier.du, du)
	assert_eq(v.d.metier.mois, 3, "changer de travail ne permet pas d'éviter le repos")

func test_fin_de_mois_complete() -> void:
	# salaire, loyer, abonnement, crédit, dette et découvert : le bilan affiché doit tomber juste
	_embaucher("cuisine")
	v.d.creneau = 0
	v.agir("travailler")
	v.emprunter(150)
	v.acheter("canape", "credit")
	v.appliquer(["k:tel", "k:stream:1"])
	v.d.argent = 20
	v.d.jour = 7
	var noms: Array = v.factures().map(func(f): return f[0])
	assert_does_not_have(noms, "contrat:stream", "le mois offert n'est pas facturé")
	for n in ["loyer", "electricite", "contrat:tel", "contrat:credit", "dette"]: assert_has(noms, n)
	var b: Dictionary = v._fin_du_mois()
	var total := 0
	for e in b.entrees: total += e[1]
	for s in b.sorties: total -= s[1]
	assert_eq(b.avant + total, b.apres)
	assert_lt(b.apres, 0)
	assert_has(b.sorties.map(func(s): return s[0]), "decouvert")
	assert_eq(v.d.metier.du, 0)
	assert_has(v.factures().map(func(f): return f[0]), "contrat:stream", "payant dès le mois suivant")

func test_manger_sans_une_piece() -> void:
	assert_eq(v.empeche("placard"), "placard", "inutile quand on a de l'argent")
	v.d.argent = -350
	assert_eq(v.empeche("placard"), "")
	v.agir("placard")
	assert_true(v.d.mange)
	assert_eq(v.d.argent, -350)

func test_coussin() -> void:
	v.d.argent = 50
	assert_false(v.epargner(60))
	assert_true(v.epargner(40))
	assert_eq([v.d.argent, v.d.epargne], [10, 40])
	assert_false(v.epargner(-60))
	assert_true(v.epargner(-40))
	assert_eq([v.d.argent, v.d.epargne], [50, 0], "rien ne se crée, rien ne se perd")

func test_solder_un_credit() -> void:
	v.acheter("canape", "credit")
	var c: Dictionary = v.d.contrats[-1]
	v.d.argent = c.prix * 6
	assert_true(v.rompre(c))
	assert_eq(v.d.argent, 0)
	assert_eq(v.d.contrats.size(), 0)

func test_le_chat_ne_se_vend_pas() -> void:
	v.appliquer(["o:chat", "k:croquettes"])
	var avant: int = v.d.argent
	assert_eq(v.revendre(v.d.reserve[-1]), 0)
	assert_eq(v.d.argent, avant)
	assert_eq(v.d.reserve.size(), 1)
	assert_false(v.rompre(v.d.contrats[-1]), "un chat mange tous les jours")
