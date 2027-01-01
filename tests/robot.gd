extends SceneTree
## Joue des centaines de vies sans écran et mesure l'équilibre.
## godot --headless --path . -s tests/robot.gd -- 1000

const STYLES := ["reflechi", "hasard", "depensier", "bosseur", "rattrapage"]
var usage := {}
var pannes := {}


func _init() -> void:
	Fiches.charger("fr")
	var n := 1000
	for a in OS.get_cmdline_user_args():
		if a.is_valid_int(): n = int(a)
	var res := {}
	var vus := {}
	var vies_diff := {}
	for s in STYLES: res[s] = []
	for i in n:
		var style: String = STYLES[i % 5]
		var v := jouer(style, i + 1)
		res[style].append(mesure(v))
		vies_diff[str(v.d.journal)] = true
		for id in v.d.vus: vus[id] = vus.get(id, 0) + 1
	var t := "# Robot : %d vies\n\nVies différentes : %d sur %d\n\n" % [n, vies_diff.size(), n]
	t += "| Joueur | Argent final (médiane) | 10 % les plus pauvres | Jours à découvert | Rêve réalisé | Étapes | Métier à la fin | Grade max | Moral moyen | Énergie moyenne | Notions |\n|---|---|---|---|---|---|---|---|---|---|---|\n"
	for s in STYLES:
		var l: Array = res[s]
		t += "| %s | %d | %d | %.1f %% | %d %% | %.1f | %d %% | %d %% | %d | %d | %d |\n" % [s, med(l, "argent", .5), med(l, "argent", .1), moy(l, "rouge"), moy(l, "reve") * 100, moy(l, "etapes"), moy(l, "metier") * 100, moy(l, "grade") * 100, moy(l, "moral"), moy(l, "energie"), moy(l, "notions")]
	t += "\nMois du rêve, joueur réfléchi : 10 %% avant %d, médiane %d, 90 %% avant %d\n" % [med(res.reflechi, "mois_reve", .1), med(res.reflechi, "mois_reve", .5), med(res.reflechi, "mois_reve", .9)]
	for k in Fiches.reves:
		t += "%s : médiane %d\n" % [k, med(res.reflechi.filter(func(e): return e.r == k), "mois_reve", .5)]
	var jamais := []
	for id in Fiches.evenements:
		if not vus.has(id): jamais.append(id)
	t += "\nÉvénements jamais vus : %s\n" % (", ".join(jamais) if jamais else "aucun")
	var ordre := vus.keys()
	ordre.sort_custom(func(a, b): return vus[a] < vus[b])
	t += "\nLes plus rares : " + ", ".join(ordre.slice(0, 8).map(func(k): return "%s (%d)" % [k, vus[k]])) + "\n"
	t += "\nActions par vie : " + ", ".join(usage.keys().map(func(k): return "%s %.1f" % [k, usage[k] / float(n)])) + "\n"
	if n >= 1000:   # un petit essai ne remplace pas le vrai rapport
		DirAccess.make_dir_recursive_absolute("res://rapports")
		var f := FileAccess.open("res://rapports/robot.md", FileAccess.WRITE)
		f.store_string(t)
		f.close()
	print(t)
	# Garde-fous : le jeu doit rester jouable pour quelqu'un qui réfléchit, et pas impossible au hasard.
	var pb := []
	if moy(res.reflechi, "rouge") > 10: pb.append("trop de découvert pour un joueur réfléchi")
	# Le robot réfléchi joue presque parfaitement : ce qui compte est le mois où il réussit, pas s'il réussit.
	if moy(res.reflechi, "reve") < .4 or med(res.reflechi, "mois_reve", .5) > 22: pb.append("rêve trop dur")
	if med(res.reflechi, "mois_reve", .5) < 12: pb.append("rêve trop facile")
	if moy(res.rattrapage, "reve") < .25: pb.append("un mauvais début ferme la porte au rêve")
	if moy(res.hasard, "reve") > .5: pb.append("le hasard suffit pour réussir")
	if moy(res.hasard, "rouge") > 80: pb.append("le hasard est puni trop fort")
	if moy(res.reflechi, "moral") < 45 or moy(res.reflechi, "moral") > 92: pb.append("moral mal réglé")
	if med(res.rattrapage, "argent", .1) < 0: pb.append("impossible de se rattraper après un mauvais début")
	if jamais: pb.append("événements jamais vus")
	if vies_diff.size() < n: pb.append("deux vies identiques")
	if pannes: pb.append("aucun choix possible dans : " + ", ".join(pannes.keys()))
	for p in pb: print("ÉQUILIBRE : ", p)
	quit(1 if pb else 0)


func moy(l: Array, k: String) -> float:
	var t := 0.0
	for e in l: t += e[k]
	return t / maxi(1, l.size())

func med(l: Array, k: String, q: float) -> int:
	var v := l.map(func(e): return e[k])
	v.sort()
	return v[int(v.size() * q)]

func mesure(v: Vie) -> Dictionary:
	return {"r": v.d.reve, "argent": v.d.argent + v.d.epargne - v.d.dette, "rouge": 100.0 * v.d.get("_rouge", 0) / v.d.jour, "reve": 1.0 if v.etape().is_empty() else 0.0, "etapes": v.d.etape,
		"metier": 0.0 if v.d.metier.is_empty() else 1.0, "grade": 1.0 if v.grade() == 2 else 0.0, "moral": v.d.get("_moral", 0) / v.d.jour, "energie": v.d.get("_energie", 0) / v.d.jour, "notions": v.d.carnet.size(), "mois_reve": _mois_reve(v)}


## Mois où le rêve est réalisé (25 = jamais).
func _mois_reve(v: Vie) -> int:
	for e in v.d.journal:
		if e[1] == "reve": return (int(e[0]) - 1) / Vie.JOURS_MOIS + 1
	return Vie.MOIS_FIN + 1


func jouer(style: String, graine: int) -> Vie:
	var r := RandomNumberGenerator.new()
	r.seed = graine * 7919
	var reves := Fiches.reves.keys()
	var v := Vie.nouvelle("Robot", {}, Fiches.departs.keys()[(graine / 20) % 3], reves[(graine / 5) % 4], graine)
	var garde := 0
	var rattrape := style == "rattrapage"   # 60 jours au hasard, puis on se reprend
	while not v.d.fini and garde < 400:
		garde += 1
		if rattrape: style = "hasard" if v.d.jour <= 60 else "reflechi"
		_repondre(v, style, r)
		var tours := 0
		while v.reste() > 0 and tours < 12:
			tours += 1
			if not _agir(v, style, r): break
			_repondre(v, style, r)
		v.d["_rouge"] = v.d.get("_rouge", 0) + (1 if v.d.argent < 0 else 0)
		v.d["_moral"] = v.d.get("_moral", 0) + v.d.moral
		v.d["_energie"] = v.d.get("_energie", 0) + v.d.energie
		while v.evenement(true): _choisir(v, v.evenement(true), style, r)
		v.dormir()
	return v


func _repondre(v: Vie, style: String, r: RandomNumberGenerator) -> void:
	var k := 0
	while v.evenement() and k < 12:
		_choisir(v, v.evenement(), style, r)
		k += 1
	if k >= 12: pannes["boucle"] = true


func _choisir(v: Vie, e: Dictionary, style: String, r: RandomNumberGenerator) -> void:
	var ok := []
	for i in e.choix.size():
		if not v.bloque(e.choix[i]): ok.append(i)
	if ok.is_empty():
		pannes[e.id] = true
		v.d.file.erase(e.id)
		return
	var i: int = ok[r.randi_range(0, ok.size() - 1)]
	if style == "reflechi" and v.d.argent < 120:
		for j in ok:
			if not e.choix[j].effets.any(func(x): return x.begins_with("a-") or x.begins_with("dette+")): i = j
	v.choisir(e.id, i)


func _faire(v: Vie, a: String, arg := "") -> bool:
	if v.empeche(a, arg): return false
	v.agir(a, arg)
	usage[a] = usage.get(a, 0) + 1
	return true


func _agir(v: Vie, style: String, r: RandomNumberGenerator) -> bool:
	if style == "hasard":
		for essai in 8:
			var a: String = Vie.ACTIONS.keys()[r.randi_range(0, Vie.ACTIONS.size() - 1)]
			var arg := ""
			if a == "apprendre": arg = Fiches.COMPETENCES[r.randi_range(0, 5)]
			if a == "chercher":
				if not v.d.metier.is_empty() and r.randf() < .8: continue   # change parfois de travail
				arg = Fiches.metiers.keys()[r.randi_range(0, 4)]
			if a == "appeler": arg = Fiches.personnes.keys()[r.randi_range(0, 3)]
			if _possede(v, a) and _faire(v, a, arg): return true
		return false
	if not v.d.mange:
		if style == "depensier" and _faire(v, "commander"): return true
		if _faire(v, "restes") or _faire(v, "cuisiner") or _faire(v, "commander") or _faire(v, "placard"): return true
	if v.d.metier.is_empty():
		if v.d.refus > 0 and not v.d.drapeaux.has("cv") and _faire(v, "cv"): return true
		if _faire(v, "chercher", ["cuisine", "boutique"][r.randi_range(0, 1)]): return true
	var jours := 7 if style == "bosseur" else (4 if style == "depensier" else 5)
	if not v.d.metier.is_empty() and v.d.metier.mois < jours and v.d.energie > 30 and _faire(v, "travailler"): return true
	if style == "depensier" and v.d.argent > 60 and r.randf() < .4:
		var id: String = Fiches.objets.keys()[r.randi_range(0, 38)]
		if v.acheter(id, ["neuf", "credit"][r.randi_range(0, 1)] if v.d.contrats.size() < 4 else "neuf"):
			v.d.meubles.append({"id": id, "x": 0, "y": 0, "r": 0, "t": 0})
	if style == "reflechi" and v.d.argent > 420:
		for id in ["lit", "frigo", "canape", "plante", "tapis", "bureau", "lampadaire"]:
			if not v.a_objet(id) and v.acheter(id, "occasion" if id == "canape" else "neuf"):
				if id == "lit": v.d.meubles = v.d.meubles.filter(func(m): return m.id != "matelas")
				if id == "frigo": v.d.meubles = v.d.meubles.filter(func(m): return m.id != "frigo_vieux")
				v.d.meubles.append({"id": id, "x": 0, "y": 0, "r": 0, "t": 0})
				break
	if style != "bosseur":
		if v.d.argent > (v.etape().get("prix", 0) + 60) and _faire(v, "etape"): return true
		for c: String in v.etape().get("conds", []):
			if v.vrai(c) or v.d.energie < 30: continue
			if c.begins_with("comp:") and _faire(v, "apprendre", c.substr(5).split(">")[0]): return true
			if c.begins_with("proches") and _faire(v, "ami"): return true
	if v.d.moral < 45 and (_faire(v, "ami") or _faire(v, "marcher")): return true
	if v.d.proches < 40 and _faire(v, "appeler", "rosa"): return true
	if style == "bosseur" and v.d.energie > 40 and _faire(v, "depanner"): return true
	if v.d.energie < 30: return false
	return [func(): return _faire(v, "marcher"), func(): return _faire(v, "ami"), func(): return _faire(v, "apprendre", Fiches.COMPETENCES[r.randi_range(0, 5)]), func(): return _faire(v, "aider"), func(): return false][r.randi_range(0, 4)].call()


func _possede(v: Vie, a: String) -> bool:
	var besoin: String = {"tele": "tele", "musique": "guitare", "peindre": "chevalet", "lire": "biblio", "yoga": "tapis_yoga", "cafe": "cafe", "bricoler": "etabli", "jouer_chat": "chat"}.get(a, "")
	return besoin == "" or v.a_objet(besoin)
