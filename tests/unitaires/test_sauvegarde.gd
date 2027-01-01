extends GutTest
## Quitter et reprendre sans rien perdre.

const F := "user://test_unitaire.sauvegarde"
var avant := ""

func before_each() -> void:
	avant = Reglages.chemin_vie
	Reglages.chemin_vie = F
	Reglages.effacer_vie()

func after_each() -> void:
	Reglages.effacer_vie()
	Reglages.chemin_vie = avant

func test_aller_retour() -> void:
	var v := Vie.nouvelle("Zoé", {"peau": 2}, "village", "veto", 3)
	v.agir("cuisiner")
	v.dormir()
	Reglages.sauver(v)
	var w := Reglages.reprendre()
	assert_eq(str(w.d), str(v.d))
	# la suite est la même aussi : le hasard est sauvegardé
	v.dormir()
	w.dormir()
	assert_eq(str(w.d), str(v.d))

func test_sans_sauvegarde() -> void:
	assert_null(Reglages.reprendre())

func test_fichier_abime_reprend_la_copie() -> void:
	var v := Vie.nouvelle("Zoé", {}, "village", "veto", 3)
	Reglages.sauver(v)
	v.dormir()
	Reglages.sauver(v)
	var f := FileAccess.open(F, FileAccess.WRITE)
	f.store_string("cassé")
	f.close()
	var w := Reglages.reprendre()
	assert_not_null(w, "la copie de secours doit prendre le relais")
	if w: assert_eq(w.d.nom, "Zoé")

func test_ecriture_impossible_garde_l_ancienne_partie() -> void:
	var v := Vie.nouvelle("Zoé", {}, "village", "veto", 3)
	assert_true(Reglages.sauver(v))
	DirAccess.make_dir_absolute(F + ".tmp")   # un dossier à la place du fichier : l'écriture échoue
	watch_signals(Reglages)
	var autre := Vie.nouvelle("Max", {}, "village", "veto", 4)
	Reglages.commencer(autre)
	DirAccess.remove_absolute(F + ".tmp")
	assert_signal_emitted(Reglages, "echec_sauvegarde")
	assert_eq(Reglages.reprendre().d.nom, "Zoé")

func test_copie_abimee_n_ecrase_pas_la_bonne() -> void:
	var v := Vie.nouvelle("Zoé", {}, "village", "veto", 3)
	Reglages.sauver(v)
	Reglages.sauver(v)
	var f := FileAccess.open(F, FileAccess.WRITE)
	f.store_string("cassé")
	f.close()
	Reglages.sauver(v)
	assert_not_null(Reglages._lire(F + ".bak"), "le fichier abîmé ne doit pas remplacer la copie")
	assert_not_null(Reglages._lire(F))
