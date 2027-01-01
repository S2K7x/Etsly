extends GutTest
## Le bouton retour d'Android ferme ou recule, sans jamais quitter au milieu d'une partie.

var app: Control
var avant := ""

func before_each() -> void:
	avant = Reglages.chemin_vie
	Reglages.chemin_vie = "user://test_retour.sauvegarde"
	Reglages.effacer_vie()
	app = load("res://scenes/principal.tscn").instantiate()
	add_child_autofree(app)

func after_each() -> void:
	Reglages.effacer_vie()
	Reglages.chemin_vie = avant

func test_le_systeme_ne_quitte_pas_tout_seul() -> void:
	assert_false(ProjectSettings.get_setting("application/config/quit_on_go_back"))

func test_pages() -> void:
	assert_false(app._precedent.is_valid(), "au titre, retour quitte")
	app.creation()
	app.choix_reve()
	app.choix_depart()
	app.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	app.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	# deux signaux pour un seul appui : on ne recule que d'un écran
	assert_eq(app._precedent, app.creation, "retour au choix du rêve")
	app.retour()
	assert_eq(app._precedent, app.titre, "retour à la création")
	app.retour()
	assert_false(app._precedent.is_valid(), "retour au titre")

func test_question() -> void:
	app._confirmer("?", "", func(): pass)
	app.retour()
	assert_true(app._question.is_queued_for_deletion())

func test_jeu() -> void:
	app.jouer(Vie.nouvelle("Zoé", Personnage.au_hasard(), "village", "veto", 3))
	var j: Jeu = app._ecran
	await wait_process_frames(3)
	j._menu_manger()
	assert_not_null(j._feuille)
	app.retour()
	assert_null(j._feuille, "ferme la fenêtre")
	j.entrer_deco()
	app.retour()
	assert_false(j.piece.deco, "sort de la décoration")
	j.feuille("?", UI.colonne(), "", false)
	app.retour()
	assert_not_null(j._feuille, "un événement attend une réponse")
	assert_eq(app._ecran, j)
	j.fermer(false)
	app.retour()
	assert_ne(app._ecran, j, "revient au titre")

## Avec l'économie de batterie, Godot 4.7.2 présente des images jamais dessinées sur iPhone : écran rose.
func test_iphone_dessine_toutes_les_images() -> void:
	assert_false(ProjectSettings.get_setting("application/run/low_processor_mode.ios", true))
