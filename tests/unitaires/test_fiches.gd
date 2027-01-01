extends GutTest
## Le contenu : complet, sans impasse, traduit dans les trois langues.

func after_all() -> void:
	Fiches.charger("fr")

func test_langues_completes() -> void:
	for l in ["fr", "en", "he"]:
		Fiches.charger(l)
		assert_eq(Fiches.erreurs, [] as Array[String], "fiches " + l)

func test_traductions_differentes_du_francais() -> void:
	Fiches.charger("fr")
	var fr := {}
	for id in Fiches.evenements: fr[id] = Fiches.evenements[id].texte
	for l in ["en", "he"]:
		Fiches.charger(l)
		for id in fr: assert_ne(Fiches.evenements[id].texte, fr[id], "%s/%s" % [l, id])

func test_toujours_un_choix_possible_sans_argent() -> void:
	Fiches.charger("fr")
	for id in Fiches.evenements:
		var e: Dictionary = Fiches.evenements[id]
		assert_between(e.choix.size(), 1, 3 if id != "mur_tache" else 4, id)
		assert_true(e.choix.any(func(c): return c.conds.is_empty() and not c.effets.any(func(x): return x.begins_with("a-"))), id + " : aucun choix sans argent ni condition")

func test_le_choix_prudent_n_est_pas_reserve_aux_riches() -> void:
	Fiches.charger("fr")
	var v := Vie.nouvelle("Test", {}, "quartier", "resto", 7)
	v.d.argent = -300
	for e in [["carte_piratee", 0], ["carte_encore", 0], ["poulet", 1], ["poulet", 2], ["brulure", 0], ["cu_allergie", 0], ["cu_allergie", 1], ["an_dose", 0]]:
		assert_eq(v.bloque(Fiches.evenements[e[0]].choix[e[1]]), "", "%s, choix %d" % e)

## Un choix moins bon qu'un autre sur tous les points n'est pas un choix.
func test_aucun_choix_perdant_partout() -> void:
	Fiches.charger("fr")
	for id in Fiches.evenements:
		var choix: Array = Fiches.evenements[id].choix
		for a in choix:
			for b in choix:
				if is_same(a, b) or b.conds: continue
				var va = _bilan(a.effets)
				var vb = _bilan(b.effets)
				if va == null or vb == null: continue   # suite ou hasard : pas comparable
				var pire := true
				var moins := false
				for k in va.keys() + vb.keys():
					if vb.get(k, 0) < va.get(k, 0): pire = false
					elif vb.get(k, 0) > va.get(k, 0): moins = true
				assert_false(pire and moins, "%s : « %s » est pire que « %s » partout" % [id, a.texte, b.texte])

func _bilan(effets: Array) -> Variant:
	var r := {}
	for e: String in effets:
		if e.begins_with("n:"): r[e] = 1
		elif e.left(2) in ["s:", "h:", "d:", "k:", "o:", "xk", "xd"]: return null
		else:
			var i := maxi(e.rfind("+"), e.rfind("-"))
			if i <= 0: continue
			var k := e.left(i)
			var n := int(e.substr(i))
			if k == "dette": r["a"] = r.get("a", 0) - n
			else: r[k] = r.get(k, 0) + n
	return r

func test_references() -> void:
	Fiches.charger("fr")
	for id in Fiches.evenements:
		for c in Fiches.evenements[id].choix:
			for x: String in c.effets:
				if x.begins_with("n:"): assert_has(Fiches.notions, x.substr(2), id)
				if x.begins_with("o:"): assert_has(Fiches.objets, x.substr(2), id)
				if x.begins_with("k:"): assert_has(Fiches.contrats, x.split(":")[1], id)
				if x.begins_with("s:"):
					for s in x.substr(2).split("@")[0].split("/"): assert_has(Fiches.evenements, s, id)
				if x.begins_with("h:"):
					for s in [x.split(":")[2], x.split(":")[3]]: assert_has(Fiches.evenements, s, id)

func test_toutes_les_notions_sont_atteignables() -> void:
	Fiches.charger("fr")
	var source := FileAccess.get_file_as_string("res://regles/vie.gd")
	for n in Fiches.notions:
		var vu := source.contains('"%s"' % n)
		for id in Fiches.evenements:
			for c in Fiches.evenements[id].choix: vu = vu or c.effets.has("n:" + n)
		assert_true(vu, "notion jamais donnée : " + n)

func test_dessins_presents() -> void:
	Fiches.charger("fr")
	var d := Logement.donnees()
	for id in Fiches.objets:
		for r in 4:
			for t in Logement.teintes(id):
				if Logement.genre(id) == "mur" and r in [1, 2]: continue
				assert_true(d.img_meubles.has("%s:%d:%d" % [id, r, t]), "%s %d %d" % [id, r, t])

func test_textes_interface() -> void:
	# chaque texte français passé à UI.T doit exister dans trad/ui.csv
	var connus := {}
	var f := FileAccess.open("res://trad/ui.src", FileAccess.READ)
	while not f.eof_reached(): connus[f.get_line().split("|")[0]] = true
	var re := RegEx.create_from_string('\\bT\\("((?:[^"\\\\]|\\\\.)*)"\\)')
	for nom in ["ui", "mots", "jeu", "principal"]:
		for m in re.search_all(FileAccess.get_file_as_string("res://scenes/%s.gd" % nom)):
			assert_true(connus.has(m.get_string(1)), "%s.gd : non traduit : %s" % [nom, m.get_string(1)])
	for table in [Mots.COMP, Mots.MOMENTS, Mots.RAYONS, Mots.STYLES, Mots.RAISONS, Mots.REFUS, Mots.FACTURES]:
		for k in table: assert_true(connus.has(table[k]), "mot non traduit : " + table[k])
	for k in Mots.ACTIONS:
		for s in Mots.ACTIONS[k]:
			if s: assert_true(connus.has(s), "phrase non traduite : " + s)

## Le Mac remplace en silence un signe absent de la police ; le web affiche un carré.
func test_tous_les_signes_sont_dans_la_police() -> void:
	var police := ThemeDB.fallback_font
	var textes := {"ui.src": FileAccess.get_file_as_string("res://trad/ui.src")}
	for d in ["res://fiches/", "res://fiches/en/", "res://fiches/he/"]:
		for n in DirAccess.get_files_at(d): textes[d + n] = FileAccess.get_file_as_string(d + n)
	var re := RegEx.create_from_string('"(?:[^"\\\\]|\\\\.)*"')
	for n in ["ui", "mots", "jeu", "principal"]:
		var s := ""
		for m in re.search_all(FileAccess.get_file_as_string("res://scenes/%s.gd" % n)): s += m.get_string()
		textes[n] = s
	for n in textes:
		var manque := {}
		for c in textes[n]:
			if c.unicode_at(0) > 32 and not police.has_char(c.unicode_at(0)): manque[c] = true
		assert_eq(manque.keys(), [], "signes absents de la police : " + n)
