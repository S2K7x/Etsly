extends GutTest
## Chaque son demandé existe, et la musique démarre puis s'arrête avec le réglage.

func test_sons_demandes() -> void:
	var re := RegEx.create_from_string('Son\\.joue\\("([a-z_]+)"')
	var vus := 0
	for f in DirAccess.get_files_at("res://scenes"):
		if f.get_extension() != "gd": continue
		for m in re.search_all(FileAccess.get_file_as_string("res://scenes/" + f)):
			vus += 1
			assert_true(Son._sons.has(m.get_string(1)), "son absent : " + m.get_string(1))
	assert_gt(vus, 10)

func test_musique_suit_le_reglage() -> void:
	var avant: bool = Reglages.musique
	Reglages.musique = true
	Son.joue("clic")
	Son._regler()
	assert_true(Son._musique.playing)
	Reglages.musique = false
	Son._regler()
	assert_false(Son._musique.playing)
	Reglages.musique = avant
