class_name Fiches extends RefCounted
## Lit les fiches de contenu (fiches/*.txt). Le français est la source ;
## fiches/<langue>/ ne remplace que les textes. Format décrit dans docs/FICHES.md.

const DOSSIER := "res://fiches/"
const COMPETENCES := ["cuisine", "technique", "soin", "relation", "gestion", "creation"]

static var evenements := {}
static var objets := {}
static var contrats := {}
static var metiers := {}
static var reves := {}
static var departs := {}
static var personnes := {}
static var notions := {}
static var langue := ""
static var erreurs: Array[String] = []


static func charger(l := "fr") -> void:
	if l == langue:
		return
	langue = l
	erreurs = []
	evenements = _evenements(_lire("evenements.txt") + "\n" + _lire("metiers_situations.txt"))
	objets = _table("objets.txt", ["nom", "rayon", "prix", "conso", "confort", "action"])
	contrats = _table("contrats.txt", ["nom", "prix", "duree", "detail"])
	metiers = _table("metiers.txt", ["nom", "lieu", "paie", "comp", "demande", "detail"])
	reves = _table("reves.txt", ["nom", "detail", "etapes"])
	departs = _table("departs.txt", ["nom", "detail", "argent", "loyer", "paie", "proches", "moral"])
	personnes = _table("personnes.txt", ["nom", "lien", "look"])
	notions = _table("notions.txt", ["nom", "detail"])
	for id in reves:
		var etapes := []
		for bloc in String(reves[id].etapes).split(" ; "):
			var m := bloc.split(" > ")
			etapes.append({"nom": m[0].strip_edges(), "conds": Array(m[1].split(" ", false)), "prix": int(m[2]), "texte": m[3].strip_edges()})
		reves[id].etapes = etapes
	if l != "fr":
		_traduire(l)


static func _lire(nom: String, l := "") -> String:
	var chemin := DOSSIER + (l + "/" if l else "") + nom
	if not FileAccess.file_exists(chemin):
		erreurs.append("fichier absent : " + chemin)
		return ""
	return FileAccess.get_file_as_string(chemin)


static func _table(nom: String, champs: Array) -> Dictionary:
	var r := {}
	for ligne in _lire(nom).split("\n"):
		if ligne.strip_edges() == "" or ligne.begins_with("//"):
			continue
		var m := ligne.split("|")
		if m.size() != champs.size() + 1:
			erreurs.append("%s : %d colonnes au lieu de %d : %s" % [nom, m.size(), champs.size() + 1, ligne.left(40)])
			continue
		var e := {"id": m[0].strip_edges()}
		for i in champs.size():
			var v := m[i + 1].strip_edges()
			e[champs[i]] = int(v) if v.is_valid_int() else v
		if r.has(e.id):
			erreurs.append("%s : doublon %s" % [nom, e.id])
		r[e.id] = e
	return r


static func _evenements(texte: String) -> Dictionary:
	var r := {}
	var e := {}
	for brut in texte.split("\n"):
		var ligne := brut.strip_edges()
		if ligne == "" or ligne.begins_with("//"):
			continue
		if ligne.begins_with("# "):
			var m := ligne.substr(2).split("|")
			if m.size() != 3:
				erreurs.append("en-tête : " + ligne)
				continue
			e = {"id": m[0].strip_edges(), "personne": m[1].strip_edges(), "poids": 10, "attente": 45, "une": false, "suivi": false, "metier": "", "conds": [], "titre": "", "texte": "", "choix": []}
			for a in m[2].split(" ", false):
				if a == "une": e.une = true
				elif a == "suivi": e.suivi = true
				elif a.begins_with("poids:"): e.poids = int(a.substr(6))
				elif a.begins_with("attente:"): e.attente = int(a.substr(8))
				elif a.begins_with("metier:"): e.metier = a.substr(7)
				else: e.conds.append(a)
			if r.has(e.id):
				erreurs.append("événement en double : " + e.id)
			r[e.id] = e
		elif ligne.begins_with("T "): e.titre = ligne.substr(2)
		elif ligne.begins_with("? "): e.texte = ligne.substr(2)
		elif ligne.begins_with("- "):
			var c := ligne.substr(2).split("|")
			if c.size() != 3:
				erreurs.append("%s : choix mal écrit : %s" % [e.id, ligne.left(50)])
				continue
			var t := c[0].strip_edges()
			var conds: Array = []
			if t.begins_with("{"):
				conds = Array(t.substr(1, t.find("}") - 1).split(" ", false))
				t = t.substr(t.find("}") + 1).strip_edges()
			e.choix.append({"texte": t, "conds": conds, "effets": Array(c[1].split(" ", false)), "resultat": c[2].strip_edges()})
		else:
			erreurs.append("ligne inconnue : " + ligne.left(50))
	return r


static func _traduire(l: String) -> void:
	# tables : id | nom | detail… dans tables.txt ; événements : même ordre de choix
	var cibles := {"objets": objets, "contrats": contrats, "metiers": metiers, "reves": reves, "departs": departs, "personnes": personnes, "notions": notions}
	var table := {}
	var nom_table := ""
	var faits := {}
	for ligne in _lire("tables.txt", l).split("\n"):
		ligne = ligne.strip_edges()
		if ligne == "" or ligne.begins_with("//"):
			continue
		if ligne.begins_with("["):
			nom_table = ligne.trim_prefix("[").trim_suffix("]")
			table = cibles.get(nom_table, {})
			continue
		var m := ligne.split("|")
		var id := m[0].strip_edges()
		if not table.has(id):
			erreurs.append("%s : id inconnu %s" % [l, id])
			continue
		var e: Dictionary = table[id]
		faits[nom_table + "/" + id] = true
		e.nom = m[1].strip_edges()
		if m.size() > 2:
			e["lien" if e.has("lien") else "detail"] = m[2].strip_edges()
		if e.has("etapes"):
			for i in e.etapes.size():
				if m.size() > 4 + i * 2:
					e.etapes[i].nom = m[3 + i * 2].strip_edges()
					e.etapes[i].texte = m[4 + i * 2].strip_edges()
				else:
					erreurs.append("%s : rêve %s incomplet" % [l, id])
	for nom in cibles:
		for id in cibles[nom]:
			if not faits.has(nom + "/" + id):
				erreurs.append("%s : %s/%s non traduit" % [l, nom, id])
	var e := {}
	var n := 0
	var vus := {}
	for brut in _lire("evenements.txt", l).split("\n"):
		var ligne := brut.strip_edges()
		if ligne == "" or ligne.begins_with("//"):
			continue
		if ligne.begins_with("# "):
			if e and n != e.choix.size():
				erreurs.append("%s : %s a %d choix traduits sur %d" % [l, e.id, n, e.choix.size()])
			var id := ligne.substr(2).strip_edges()
			e = evenements.get(id, {})
			n = 0
			vus[id] = true
			if e.is_empty():
				erreurs.append("%s : événement inconnu %s" % [l, id])
		elif e.is_empty(): continue
		elif ligne.begins_with("T "): e.titre = ligne.substr(2)
		elif ligne.begins_with("? "): e.texte = ligne.substr(2)
		elif ligne.begins_with("- "):
			var c := ligne.substr(2).split("|")
			if n < e.choix.size() and c.size() == 2:
				e.choix[n].texte = c[0].strip_edges()
				e.choix[n].resultat = c[1].strip_edges()
			else:
				erreurs.append("%s : %s choix %d mal écrit" % [l, e.id, n + 1])
			n += 1
	if e and n != e.choix.size():
		erreurs.append("%s : %s a %d choix traduits sur %d" % [l, e.id, n, e.choix.size()])
	for id in evenements:
		if not vus.has(id):
			erreurs.append("%s : événement %s non traduit" % [l, id])
