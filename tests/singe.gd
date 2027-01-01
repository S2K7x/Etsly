extends Node
## Tape n'importe où, très vite, pendant un temps donné. Échoue si plus rien ne répond ou si la sauvegarde casse.
## SINGE=secondes GRAINE=n godot --headless --path . res://tests/singe.tscn

var app: Control

func _ready() -> void:
	seed(int(OS.get_environment("GRAINE")) if OS.get_environment("GRAINE") else 1)
	Reglages.chemin_vie = "user://test_singe.sauvegarde"
	Reglages.effacer_vie()
	Reglages.son = false
	Reglages.musique = false
	app = load("res://scenes/principal.tscn").instantiate()
	add_child(app)
	await get_tree().process_frame
	app.jouer(Vie.nouvelle("Singe", Personnage.au_hasard(), "quartier", "musique", randi()))
	Engine.time_scale = 12.0
	OS.low_processor_usage_mode = false
	Engine.max_fps = 0
	var dehors := 0
	var fin := Time.get_ticks_msec() + 1000 * int(OS.get_environment("SINGE") if OS.get_environment("SINGE") else "25")
	var dernier := ""
	var fige := Time.get_ticks_msec()
	var jour_max := 0
	var echec := ""
	var n := 0
	while Time.get_ticks_msec() < fin and echec == "":
		n += 1
		var cibles := []
		for b: Button in app.find_children("*", "Button", true, false):
			if b.is_visible_in_tree() and not b.disabled: cibles.append(b.get_global_rect())
		var p := Vector2(randf() * app.size.x, randf() * app.size.y)
		if cibles and randf() < .8: p = cibles[randi() % cibles.size()].get_center()
		if app._ecran is Jeu and not app._ecran.occupe and app._ecran._feuille == null and randf() < .03: app._ecran._menu_lit()
		if app._precedent.is_valid() and randf() < .05: app.retour()
		for bas in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = bas
			e.position = p
			get_viewport().push_input(e, true)
			if randf() < .3:
				var g := InputEventMouseMotion.new()
				g.position = p + Vector2(randf_range(-200, 200), randf_range(-200, 200))
				get_viewport().push_input(g, true)
		await get_tree().process_frame
		if randf() < .2: await get_tree().process_frame
		var j = app._ecran
		var etat := ""
		if j is Jeu:
			jour_max = maxi(jour_max, j.v.d.jour)
			etat = "%d %d %s %s %s" % [j.v.d.jour, j.v.d.creneau, j.occupe, is_instance_valid(j._feuille), j.piece.deco]
			for m in j.v.d.meubles:
				if Logement.refus(j.v.d.meubles, m) != "" and not (j.piece.choix != null and is_same(j.piece.choix, m)): echec = "meuble mal placé : %s %s" % [m, Logement.refus(j.v.d.meubles, m)]
			dehors = 0
		else:
			etat = str(j.get_instance_id())
			dehors += 1
			if dehors > 25:   # assez joué avec les réglages : retour à la partie
				var s := Reglages.reprendre()
				app.jouer(s if s and not s.d.fini else Vie.nouvelle("Singe", Personnage.au_hasard(), "village", "veto", randi()))
		if etat != dernier:
			dernier = etat
			fige = Time.get_ticks_msec()
		elif Time.get_ticks_msec() - fige > 9000: echec = "plus rien ne bouge : " + etat
	var v := Reglages.reprendre()
	if v == null: echec += " sauvegarde illisible"
	Reglages.effacer_vie()
	print("Singe : %d appuis, jour %d, %s" % [n, jour_max, echec if echec else "ok"])
	get_tree().quit(1 if echec else 0)
