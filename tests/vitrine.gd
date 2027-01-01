extends Node
## Scène de contrôle : photographie la pièce. Usage : voir `make photos`.
func _ready() -> void:
	get_window().size = Vector2i(1260, 1000)
	RenderingServer.set_default_clear_color(Color("#463e60"))
	Fiches.charger("fr")
	var v := Vie.nouvelle("Test", {}, "quartier", "resto", 5)
	var plein := v.d.duplicate(true)
	plein.meubles = []
	for id in ["lit", "bureau", "canape", "tele", "biblio", "grande_plante", "lampadaire", "cuisine", "frigo", "tapis", "affiche", "tableau", "guitare", "chat", "horloge"]:
		var m := Logement.trouver_place(plein.meubles, id)
		if m: plein.meubles.append(m)
	plein.murg = "canard"; plein.murd = "canard"; plein.sol = "clair"
	var i := 0
	for e in [[v.d, "matin"], [plein, "nuit"]]:
		var p := Piece.new()
		p.d = e[0]; p.moment = e[1]; p.look = {"peau": 2, "coiffure": 1, "cheveux": 1, "haut": 2, "bas": 0, "chaussures": 0}
		p.scale = Vector2(3, 3); p.position = Vector2(8 + i * 620, 10); p.bulle = "manger" if i == 0 else ""
		add_child(p); p.case_libre(); i += 1
	for k in 8:
		var l := {"peau": k % 5, "coiffure": k, "cheveux": k, "haut": k, "bas": k % 6, "chaussures": k % 4}
		for j in 8:
			var s := Sprite2D.new()
			s.texture = Personnage.planche(l); s.region_enabled = true; s.region_rect = Rect2(j * 18, 0, 18, 28)
			s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; s.scale = Vector2(4, 4)
			s.position = Vector2(50 + (k % 2) * 620 + j * 74, 570 + (k / 2) * 115)
			add_child(s)
	await get_tree().create_timer(.4).timeout
	get_viewport().get_texture().get_image().save_png(OS.get_environment("PHOTOS") + "/vitrine.png")
	get_tree().quit()
