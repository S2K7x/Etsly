class_name Vie extends RefCounted
## Toutes les règles d'une vie. Aucun affichage ici : le robot de test joue avec ce seul fichier.
## L'état tient dans `d`, enregistrable tel quel. Même graine + mêmes choix = même vie.

const VERSION := 1
const CRENEAUX := 4
const JOURS_MOIS := 7
const MOIS_FIN := 24
const JOURS_DEMANDES := 4      # jours de travail attendus par mois
const JOURS_MAX := 5           # au-delà, repos obligatoire
const PLANCHER := -400         # en dessous, une aide d'urgence prend le relais : on peut toujours remonter
const ESSENTIELS := ["matelas", "frigo_vieux", "cuisine", "ordi_carton"]
const LITS := {"matelas": 0, "lit": 7, "lit_double": 10}
const GRADES := [1.0, 1.18, 1.38]
const GRADE_JOURS := [0, 14, 40]
const GRADE_NIVEAU := [0, 3, 6]

var d := {}
var alea := RandomNumberGenerator.new()


static func nouvelle(nom: String, look: Dictionary, depart: String, reve: String, graine := 0) -> Vie:
	Fiches.charger(Fiches.langue if Fiches.langue else "fr")
	var v := Vie.new()
	if graine == 0:
		v.alea.randomize()
		graine = v.alea.randi()
	v.alea.seed = graine
	var dep: Dictionary = Fiches.departs[depart]
	v.d = {
		"version": VERSION, "graine": graine, "alea": v.alea.state, "nom": nom, "look": look, "depart": depart,
		"reve": reve, "etape": 0, "jour": 1, "creneau": 0, "argent": dep.argent, "energie": 85, "moral": dep.moral, "proches": dep.proches,
		"comp": {}, "liens": {}, "metier": {}, "contrats": [], "dette": 0, "mensualite": 0, "drapeaux": {}, "vus": {}, "suites": [],
		"meubles": [
			{"id": "matelas", "x": 0, "y": 0, "r": 0, "t": 0}, {"id": "cuisine", "x": 5, "y": 0, "r": 0, "t": 0}, {"id": "frigo_vieux", "x": 8, "y": 0, "r": 0, "t": 0},
			{"id": "ordi_carton", "x": 0, "y": 7, "r": 3, "t": 0}, {"id": "cartons", "x": 10, "y": 8, "r": 0, "t": 0}],
		"reserve": [], "sol": "parquet", "murg": "creme", "murd": "creme", "carnet": [], "mange": false, "restes": 0, "cafe": false,
		"refus": 0, "moment": 1, "ev_fait": false, "file": [], "journal": [], "tot": {"gagne": 0, "depense": 0, "travail": 0, "sorties": 0, "appris": 0},
		"decouvert": 0, "fini": false, "tuto": 0, "epargne": 0,
	}
	for c in Fiches.COMPETENCES:
		v.d.comp[c] = 0
	for p in Fiches.personnes:
		v.d.liens[p] = 20
	v.d.liens["rosa"] = 45
	v.d.liens["noam"] = 40
	v._noter("arrivee", [])
	v._matin()
	return v


static func depuis(etat: Dictionary) -> Vie:
	if int(etat.get("version", 0)) != VERSION:
		return null
	var v := Vie.new()
	v.d = etat
	if not etat.has("epargne"): etat["epargne"] = 0   # parties commencées avant la 0.1.1
	v.alea.seed = etat.graine
	v.alea.state = etat.alea
	return v


# ---------------------------------------------------------------- lecture
func mois() -> int: return (d.jour - 1) / JOURS_MOIS + 1
func jour_du_mois() -> int: return (d.jour - 1) % JOURS_MOIS + 1
func age() -> int: return 18 + (mois() - 1) / 12
func reste() -> int: return CRENEAUX - d.creneau
func niveau(c: String) -> int: return mini(10, int(d.comp.get(c, 0)) / 10)
func a_contrat(id: String) -> bool: return d.contrats.any(func(c): return c.id == id)
func a_objet(id: String) -> bool: return d.meubles.any(func(m): return m.id == id)
func grade() -> int: return d.metier.get("grade", 0)

func moment() -> String: return ["matin", "jour", "soir", "nuit"][mini(d.creneau, 3)] if d.creneau < 4 else "nuit"

func paie_jour() -> int:
	if d.metier.is_empty(): return 0
	return roundi(Fiches.metiers[d.metier.id].paie * GRADES[grade()] * Fiches.departs[d.depart].paie / 100.0)

func loyer() -> int: return Fiches.departs[d.depart].loyer

func electricite() -> int:
	var t := 5
	for m in d.meubles:
		t += int(Fiches.objets[m.id].conso) + (1 if m.get("occasion", false) and int(Fiches.objets[m.id].conso) > 0 else 0)
	return t

func confort() -> int:
	var t := 0
	var vus := {}
	for m in d.meubles:
		var c: int = Fiches.objets[m.id].confort
		t += c if not vus.has(m.id) else c / 3   # dix plantes identiques ne valent pas dix fois plus
		vus[m.id] = true
	return mini(t, 50)

func factures() -> Array:
	var f := [["loyer", loyer()], ["electricite", electricite()]]
	for c in d.contrats:
		if c.get("offert", 0) > 0: continue   # mois d'essai
		f.append(["contrat:" + c.id, c.prix])
	if d.dette > 0:
		f.append(["dette", mini(d.mensualite, d.dette)])
	return f

func vrai(cond: String) -> bool:
	if cond.begins_with("!"):
		return not vrai(cond.substr(1))
	for op in [">=", "<", ">"]:
		var i := cond.find(op)
		if i > 0:
			var g := _valeur(cond.left(i))
			var n := int(cond.substr(i + op.length()))
			return g >= n if op == ">=" else (g < n if op == "<" else g > n)
	var m := cond.split(":")
	match m[0]:
		"job": return not d.metier.is_empty() and (m.size() == 1 or d.metier.id == m[1])
		"contrat": return a_contrat(m[1])
		"drapeau": return d.drapeaux.has(m[1])
		"objet": return a_objet(m[1])
		"reve": return d.reve == m[1]
		"depart": return d.depart == m[1]
		"lit": return not a_objet("matelas") or a_objet("lit") or a_objet("lit_double")
	push_error("condition inconnue : " + cond)
	return false

func _valeur(n: String) -> int:
	match n:
		"mois": return mois()
		"jour": return d.jour
		"argent", "energie", "moral", "proches", "dette", "etape", "epargne": return d[n]
		"confort": return confort()
		"anciennete": return d.metier.get("jours", 0)
		"grade": return grade()
	if n.begins_with("comp:"): return niveau(n.substr(5))
	if n.begins_with("lien:"): return d.liens.get(n.substr(5), 0)
	push_error("valeur inconnue : " + n)
	return 0

func manque(conds: Array) -> String:
	for c in conds:
		if not vrai(c): return c
	return ""


# ---------------------------------------------------------------- effets
## Applique une liste d'effets et renvoie les changements visibles [[nom, valeur], …].
func appliquer(effets: Array) -> Array:
	var vu := []
	for e: String in effets:
		if e == "-": continue
		var i := maxi(e.rfind("+"), e.rfind("-"))
		if i > 0 and e.substr(i + 1).is_valid_int() and not e.begins_with("h:") and not e.begins_with("s:"):
			_changer(e.left(i), int(e.substr(i)), vu)
			continue
		var m := e.split(":")
		match m[0]:
			"n":
				if m[1] not in d.carnet:
					d.carnet.append(m[1])
					vu.append(["notion", m[1]])
			"d": d.drapeaux[m[1]] = d.jour
			"xd": d.drapeaux.erase(m[1])
			"k":
				if not a_contrat(m[1]):
					var c: Dictionary = Fiches.contrats[m[1]]
					d.contrats.append({"id": m[1], "prix": c.prix, "reste": c.duree, "offert": int(m[2]) if m.size() > 2 else 0})
					vu.append(["contrat", m[1]])
			"xk": d.contrats = d.contrats.filter(func(c): return c.id != m[1])
			"o":
				d.reserve.append({"id": m[1], "t": 0})
				vu.append(["objet", m[1]])
			"s":
				var q := m[1].split("@")
				var ids := q[0].split("/")   # « a/a/b » : deux chances sur trois pour a
				d.suites.append({"id": ids[alea.randi_range(0, ids.size() - 1)], "jour": d.jour + int(q[1])})
			"h": d.file.append(m[2] if alea.randi_range(1, 100) <= int(m[1]) else m[3])
			"renvoi":
				_noter("renvoi", [d.metier.get("id", "")])
				_changer("a", int(d.metier.get("du", 0)), vu)   # les jours déjà faits sont toujours payés
				d.metier = {}
				vu.append(["renvoi", ""])
			"nuit": d.creneau = CRENEAUX
			_: push_error("effet inconnu : " + e)
	return vu

func _changer(n: String, v: int, vu: Array) -> void:
	match n:
		"a":
			d.argent += v
			d.tot["gagne" if v > 0 else "depense"] += absi(v)
			vu.append(["argent", v])
		"e", "m", "p":
			var c: String = {"e": "energie", "m": "moral", "p": "proches"}[n]
			d[c] = clampi(d[c] + v, 0, 100)
			vu.append([c, v])
		"t":
			d.creneau = clampi(d.creneau - v, 0, CRENEAUX)
		"ep":
			d.epargne = maxi(0, d.epargne + v)
			vu.append(["epargne", v])
		"perf":
			if not d.metier.is_empty(): d.metier.perf = clampi(d.metier.perf + v, -5, 10)
			vu.append(["perf", v])
		"dette":
			d.dette = maxi(0, d.dette + v)
			if v > 0: d.mensualite = maxi(d.mensualite, ceili(d.dette / 8.0))
			vu.append(["dette", v])
		_:
			if n.begins_with("c:"):
				var c := n.substr(2)
				var avant := niveau(c)
				d.comp[c] = clampi(d.comp[c] + v, 0, 100)
				vu.append(["comp:" + c, v])
				if niveau(c) > avant: vu.append(["niveau:" + c, niveau(c)])
			elif n.begins_with("lien:"):
				var q := n.substr(5)
				d.liens[q] = clampi(d.liens[q] + v, 0, 100)
				vu.append(["lien:" + q, v])
			else:
				push_error("effet inconnu : " + n)

func _noter(quoi: String, args: Array) -> void:
	d.journal.append([d.jour, quoi, args])


# ---------------------------------------------------------------- actions
## Liste des actions : [créneaux, énergie nécessaire, prix]. Le reste est dans agir().
const ACTIONS := {
	"cuisiner": [1, 0, 12], "restes": [0, 0, 0], "commander": [0, 0, 20], "chercher": [1, 10, 0], "apprendre": [1, 12, 0], "sieste": [1, 0, 0],
	"travailler": [2, 20, 0], "ami": [1, 8, 10], "marcher": [1, 5, 0], "depanner": [1, 14, 0], "aider": [1, 10, 0], "appeler": [1, 0, 0],
	"etape": [2, 15, 0], "tele": [1, 0, 0], "musique": [1, 6, 0], "peindre": [1, 6, 0], "lire": [1, 4, 0], "yoga": [1, 0, 0], "cafe": [0, 0, 1],
	"bricoler": [1, 10, 0], "jouer_chat": [0, 0, 0], "cv": [1, 8, 0], "placard": [1, 0, 0],
}

## "" si l'action est possible, sinon la raison (clé traduite par l'interface).
func empeche(a: String, arg := "") -> String:
	var r: Array = ACTIONS[a]
	if d.fini: return "fini"
	if reste() < r[0]: return "temps"
	if d.energie < r[1]: return "energie"
	if r[2] > 0 and d.argent < r[2]: return "argent"
	match a:
		"cuisiner", "commander": if d.mange: return "deja_mange"
		"placard":   # toujours possible de manger, même sans une pièce
			if d.mange: return "deja_mange"
			if d.argent >= ACTIONS.cuisiner[2]: return "placard"
		"restes":
			if d.mange: return "deja_mange"
			if d.restes <= 0: return "pas_restes"
		"travailler": 
			if d.metier.is_empty(): return "pas_metier"
			if d.metier.mois >= JOURS_MAX: return "repos"
		"cafe": if d.cafe: return "deja_cafe"
		"cv": if d.drapeaux.has("cv"): return "deja_cv"
		"jouer_chat": if d.drapeaux.get("chat_jour", 0) == d.jour: return "deja_chat"
		"chercher":
			var m := manque(Array(String(Fiches.metiers[arg].demande).split(" ", false)).filter(func(c): return c != "-")) if arg else ""
			if m: return m
			if arg and not d.metier.is_empty() and d.metier.id == arg: return "deja_metier"
		"etape":
			var e := etape()
			if e.is_empty(): return "reve_fini"
			var m := manque(e.conds)
			if m: return m
			if d.argent < e.prix: return "argent"
	return ""

func etape() -> Dictionary:
	var l: Array = Fiches.reves[d.reve].etapes
	return l[d.etape] if d.etape < l.size() else {}

## Fait l'action. Renvoie {"texte": clé, "effets": […]}. Toujours vérifier empeche() avant.
func agir(a: String, arg := "") -> Dictionary:
	if empeche(a, arg): return {"texte": "impossible", "effets": []}
	var r: Array = ACTIONS[a]
	d.creneau += r[0]
	var fx := []
	var texte := a
	if r[2] > 0: fx.append("a-%d" % r[2])
	var fatigue: bool = d.moral < 25   # moral bas : on apprend moins bien
	match a:
		"cuisiner":
			d.mange = true
			d.restes = 1
			fx += ["e+10", "m+2", "c:cuisine+2", "n:cuisiner"]
		"restes":
			d.mange = true
			d.restes = 0
			fx += ["e+7"]
		"placard":
			d.mange = true
			fx += ["e+5", "m-1"]
		"commander":
			d.mange = true
			fx += ["e+9", "m+3"]
		"apprendre":
			fx += ["e-11", "c:%s+%d" % [arg, 3 if fatigue else 5]]
			d.tot.appris += 1
		"sieste": fx += ["e+20"]
		"ami":
			fx += ["e-7", "m+10", "p+6", "lien:noam+5"]
			d.tot.sorties += 1
		"marcher": fx += ["e-4", "m+6", "n:bouger"] if d.jour > 3 else ["e-4", "m+6"]
		"depanner": fx += ["a+15", "e-14", "c:technique+1"]
		"aider": fx += ["e-9", "m+6", "p+5", "c:%s+3" % ["soin", "relation"][d.jour % 2]]
		"appeler": fx += ["lien:%s+10" % arg, "p+6", "m+5"]
		"tele": fx += ["m+8", "e+2"]
		"musique": fx += ["m+5", "e-4", "c:creation+4"]
		"peindre": fx += ["m+5", "e-4", "c:creation+4"]
		"lire": fx += ["m+3", "e-2", "c:gestion+3"]
		"yoga": fx += ["m+6", "e+8"]
		"bricoler": fx += ["e-8", "m+2", "c:technique+4"]
		"cafe":
			d.cafe = true
			fx += ["e+8"]
		"jouer_chat":
			d.drapeaux["chat_jour"] = d.jour
			fx += ["m+4"]
		"cv":
			d.drapeaux["cv"] = d.jour
			fx += ["e-6", "n:cv"]
		"chercher": return _candidater(arg)
		"travailler": return _travailler()
		"etape":
			var e := etape()
			if e.prix > 0: fx.append("a-%d" % e.prix)
			fx += ["e-14", "m+18"]
			d.etape += 1
			_noter("etape", [d.reve, d.etape - 1])
			if etape().is_empty(): _noter("reve", [d.reve])
	return {"texte": texte, "effets": appliquer(fx)}

func _candidater(id: String) -> Dictionary:
	var chance: int = 50 + niveau("relation") * 6 + (25 if d.drapeaux.has("cv") else 0) + d.refus * 25
	if alea.randi_range(1, 100) > chance:
		d.refus += 1
		return {"texte": "refus", "effets": appliquer(["e-8", "m-4", "c:relation+2"])}
	d.refus = 0
	# changer de travail ne fait perdre ni la paie déjà gagnée, ni le repos obligatoire
	d.metier = {"id": id, "jours": 0, "mois": d.metier.get("mois", 0), "grade": 0, "perf": 0, "du": d.metier.get("du", 0), "alerte": false, "debut": d.jour}
	_noter("embauche", [id])
	return {"texte": "embauche", "effets": appliquer(["e-8", "m+12"])}

func _travailler() -> Dictionary:
	var m: Dictionary = d.metier
	var fiche: Dictionary = Fiches.metiers[m.id]
	m.jours += 1
	m.mois += 1
	m.du += paie_jour()
	d.tot.travail += 1
	var vu := appliquer(["e-%d" % (24 - mini(6, niveau(fiche.comp))), "c:%s+2" % fiche.comp, "m-2"])
	vu.push_front(["du", paie_jour()])
	var texte := "travailler"
	var g: int = m.grade + 1
	if g < GRADES.size() and m.jours >= GRADE_JOURS[g] and niveau(fiche.comp) >= GRADE_NIVEAU[g] and m.perf >= 0:
		m.grade = g
		_noter("promotion", [m.id, g])
		vu += appliquer(["m+10"])
		texte = "promotion"
	if alea.randi_range(1, 100) <= 55:
		var l := _eligibles(m.id)
		if l: d.file.append(_tirer(l))
	return {"texte": texte, "effets": vu}


# ---------------------------------------------------------------- achats et contrats
func prix(id: String, mode: String) -> int:
	var p: int = Fiches.objets[id].prix
	match mode:
		"occasion": return maxi(1, roundi(p * 0.45))
		"credit": return ceili(p * 1.24 / 6.0)   # une mensualité sur six
	return p

func acheter(id: String, mode := "neuf", teinte := 0) -> bool:
	var p := prix(id, mode)
	if mode == "credit":
		if d.contrats.filter(func(c): return c.id == "credit").size() >= 2: return false
		d.contrats.append({"id": "credit", "prix": p, "reste": 6, "objet": id})
		appliquer(["n:credit"])
	else:
		if d.argent < p: return false
		appliquer(["a-%d" % p])
	d.reserve.append({"id": id, "t": teinte, "occasion": mode == "occasion"})
	if mode == "occasion": appliquer(["n:occasion"])
	return true

func revendre(m: Dictionary) -> int:
	var p := maxi(1, int(Fiches.objets[m.id].prix * (0.2 if m.get("occasion", false) else 0.35)))
	if m.id == "chat": return 0   # un chat ne se vend pas
	d.reserve.erase(m)
	appliquer(["a+%d" % p])
	return p

func repeindre(quoi: String, style: String) -> bool:
	if d[quoi] == style: return true
	if d.argent < 15: return false
	d[quoi] = style
	appliquer(["a-15", "m+2"])
	return true

func cout_rupture(c: Dictionary) -> int:
	if c.id == "croquettes" and (a_objet("chat") or d.reserve.any(func(m): return m.id == "chat")): return -1
	if c.id == "credit": return c.prix * c.reste   # on peut tout rembourser d'un coup
	return ceili(c.prix * c.reste * 0.5)

func rompre(c: Dictionary) -> bool:
	var p := cout_rupture(c)
	if p < 0 or d.argent < p: return false
	if p > 0: appliquer(["a-%d" % p, "n:credit" if c.id == "credit" else "n:engagement"])
	d.contrats.erase(c)
	return true

## Déplace de l'argent entre le compte et le coussin (n > 0 : mettre de côté).
func epargner(n: int) -> bool:
	if (n > 0 and d.argent < n) or (n < 0 and d.epargne < -n): return false
	d.argent -= n
	d.epargne += n
	if n > 0: appliquer(["n:coussin"])
	return true

func emprunter(n: int) -> bool:
	if d.dette > 0: return false
	appliquer(["a+%d" % n, "dette+%d" % roundi(n * 1.2), "n:credit"])
	d.tot.gagne -= n
	return true

func rembourser() -> bool:
	if d.dette <= 0 or d.argent < d.dette: return false
	appliquer(["a-%d" % d.dette])
	d.dette = 0
	d.mensualite = 0
	return true


# ---------------------------------------------------------------- événements
func _eligibles(metier := "") -> Array:
	var l := []
	for id in Fiches.evenements:
		var e: Dictionary = Fiches.evenements[id]
		if e.suivi or e.metier != metier or (e.une and d.vus.has(id)): continue
		if d.vus.has(id) and d.jour - d.vus[id] < (12 if metier else e.attente): continue
		if manque(e.conds): continue
		l.append(e)
	return l

func _tirer(l: Array) -> String:
	var total := 0
	for e in l: total += e.poids
	var n := alea.randi_range(1, maxi(1, total))
	for e in l:
		n -= e.poids
		if n <= 0: return e.id
	return l[-1].id

## Le prochain événement à montrer, ou {} s'il n'y en a pas maintenant.
func evenement(avant_nuit := false) -> Dictionary:
	if d.file.is_empty() and not d.ev_fait and (d.creneau >= d.moment or avant_nuit):
		d.ev_fait = true
		if d.jour > 1 and alea.randi_range(1, 100) <= 78:
			var l := _eligibles()
			if l: d.file.append(_tirer(l))
	while not d.file.is_empty():
		var e: Dictionary = Fiches.evenements.get(d.file[0], {})
		if e and not manque(e.conds): return e
		d.file.pop_front()
	return {}

func choisir(id: String, i: int) -> Dictionary:
	var e: Dictionary = Fiches.evenements[id]
	var c: Dictionary = e.choix[i]
	if bloque(c): return {}
	d.file.erase(id)
	d.vus[id] = d.jour
	_noter("ev", [id, i])
	return {"texte": c.resultat, "effets": appliquer(c.effets)}

## Raison qui empêche un choix : condition non remplie ou argent insuffisant.
func bloque(c: Dictionary) -> String:
	var m := manque(c.conds)
	if m: return m
	for e: String in c.effets:
		if e.begins_with("a-") and d.argent < int(e.substr(2)): return "argent"
	return ""


# ---------------------------------------------------------------- nuit
func lit() -> String:
	for l in ["lit_double", "lit"]:
		if a_objet(l): return l
	return "matelas"

## Effet de la nuit sur le moral : il revient doucement vers le milieu, un logement agréable aide.
func humeur() -> int:
	return roundi((48 - d.moral) / 9.0 + confort() / 9.0 - 2.0)

## Termine la journée. Renvoie le bilan de la nuit, avec "mois" si c'est la fin du mois.
func dormir() -> Dictionary:
	var r := {"jour": d.jour, "mange": d.mange, "effets": []}
	var gain: int = 40 + int(LITS[lit()]) + 6 * mini(2, reste()) - (8 if d.cafe else 0) + (4 if d.moral >= 60 else 0)
	var fx := ["e+%d" % gain, "m%+d" % humeur()]
	if not d.mange: fx += ["e-20", "m-6"]
	if reste() >= 1: fx.append("n:sommeil")
	r.effets = appliquer(fx)
	if d.jour % 2 == 0:
		d.proches = maxi(0, d.proches - 2)
		for p in d.liens: d.liens[p] = maxi(0, d.liens[p] - 1)
	if jour_du_mois() == JOURS_MOIS:
		r["mois"] = _fin_du_mois()
	d.jour += 1
	if mois() > MOIS_FIN:
		d.fini = true
	else:
		_matin()
	d.alea = alea.state
	return r

func _matin() -> void:
	d.creneau = 0
	d.mange = false
	d.cafe = false
	d.ev_fait = false
	d.moment = alea.randi_range(0, 2)
	d.file = []
	var garde := []
	for s in d.suites:
		if s.jour <= d.jour and d.file.size() < 2: d.file.append(s.id)
		else: garde.append(s)
	d.suites = garde
	# Filet de sécurité : à découvert ou très mal, quelqu'un propose toujours de l'aide.
	if d.argent < 0 and d.jour - d.vus.get("conseil_budget", -99) > 20 and "conseil_budget" not in d.file: d.file.append("conseil_budget")
	elif d.moral < 20 and d.jour - d.vus.get("coup_blues", -99) > 12 and "coup_blues" not in d.file: d.file.append("coup_blues")

func _fin_du_mois() -> Dictionary:
	var b := {"mois": mois(), "entrees": [], "sorties": factures(), "alerte": "", "avant": d.argent}
	if not d.metier.is_empty():
		var m: Dictionary = d.metier
		if m.du > 0: b.entrees.append(["salaire", m.du])
		if m.mois < JOURS_DEMANDES and d.jour - m.debut >= JOURS_MOIS:
			if m.alerte:
				b.alerte = "renvoi"
				_noter("renvoi", [m.id])
			else:
				m.alerte = true
				b.alerte = "absences"
		else: m.alerte = false
		m.du = 0
		m.mois = 0
	for e in b.entrees: appliquer(["a+%d" % e[1]])
	if b.alerte == "renvoi": d.metier = {}
	for s in b.sorties: appliquer(["a-%d" % s[1]])
	if d.dette > 0:
		d.dette = maxi(0, d.dette - d.mensualite)
		if d.dette == 0: d.mensualite = 0
	var garde := []
	for c in d.contrats:
		if c.get("offert", 0) > 0: c.offert -= 1
		elif c.reste > 0:
			c.reste -= 1
			if c.reste == 0:
				b.sorties.append(["fin:" + c.id, 0])
				if c.id == "credit": continue
		garde.append(c)
	d.contrats = garde
	if d.argent < 0:
		b.sorties.append(["decouvert", 8])
		appliquer(["a-8", "m-8", "n:decouvert"])
		d.decouvert += 1
	else: d.decouvert = 0
	if d.argent < PLANCHER:
		b.sorties.append(["aide", d.argent - PLANCHER])
		d.argent = PLANCHER
		appliquer(["n:budget"])
	b["apres"] = d.argent
	_noter("mois", [b.mois, d.argent + d.epargne])
	return b
