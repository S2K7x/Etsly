extends Node
## Réglages et sauvegarde. Tout reste sur l'appareil : aucun envoi, aucun compte.

signal change
signal echec_sauvegarde   # plus de place, par exemple : l'écran prévient

const VIE := "user://vie.sauvegarde"
const FICHIER := "user://reglages.cfg"

var langue := "fr"
var son := true
var musique := true
var vibre := true
var gros_texte := false
var mouvement := true        # false = animations réduites
var carnet_test := false     # carnet local pour Shai : hésitations et journées jouées
var notes: Array = []
var chemin_vie := VIE        # les tests écrivent ailleurs


func _ready() -> void:
	var c := ConfigFile.new()
	if c.load(FICHIER) == OK:
		for k in ["langue", "son", "musique", "vibre", "gros_texte", "mouvement", "carnet_test", "notes"]:
			set(k, c.get_value("r", k, get(k)))
	else:
		var l := OS.get_locale_language()
		langue = {"fr": "fr", "he": "he", "iw": "he"}.get(l, "en")
	appliquer()


func appliquer() -> void:
	TranslationServer.set_locale(langue)
	Fiches.charger(langue)
	change.emit()


func enregistrer() -> void:
	_ecrire()
	appliquer()


func _ecrire() -> void:
	var c := ConfigFile.new()
	for k in ["langue", "son", "musique", "vibre", "gros_texte", "mouvement", "carnet_test", "notes"]:
		c.set_value("r", k, get(k))
	c.save(FICHIER)


func noter(quoi: String, valeur := 0.0) -> void:
	if not carnet_test:
		return
	notes.append([Time.get_date_string_from_system(), quoi, snappedf(valeur, 0.1)])
	if notes.size() > 500:
		notes = notes.slice(-500)
	_ecrire()


## Écrit d'abord à côté, relit, puis remplace. En cas de problème, l'ancienne partie reste intacte.
func sauver(v: Vie) -> bool:
	v.d.alea = v.alea.state
	var tmp := chemin_vie + ".tmp"
	var ok := false
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f:
		f.store_var(v.d)
		ok = f.get_error() == OK
		f.close()
	if ok and _lire(tmp) != null:
		if _lire(chemin_vie) != null: DirAccess.copy_absolute(chemin_vie, chemin_vie + ".bak")
		if DirAccess.rename_absolute(tmp, chemin_vie) == OK: return true
	if FileAccess.file_exists(tmp): DirAccess.remove_absolute(tmp)
	echec_sauvegarde.emit()
	return false


## Remplace l'ancienne vie. Elle n'est effacée que si la nouvelle est bien écrite.
func commencer(v: Vie) -> void:
	if sauver(v) and FileAccess.file_exists(chemin_vie + ".bak"): DirAccess.remove_absolute(chemin_vie + ".bak")


## La vie enregistrée, ou sa copie de secours si le fichier est abîmé, ou null.
func reprendre() -> Vie:
	var v := _lire(chemin_vie)
	return v if v else _lire(chemin_vie + ".bak")


func _lire(c: String) -> Vie:
	if not FileAccess.file_exists(c): return null
	var f := FileAccess.open(c, FileAccess.READ)
	if f == null or f.get_length() < 64: return null
	var taille := f.get_32()
	if taille + 4 != f.get_length(): return null   # fichier coupé : on n'essaie même pas de le lire
	f.seek(0)
	var d = f.get_var()
	return Vie.depuis(d) if d is Dictionary and d.has("journal") and d.has("fini") else null


func effacer_vie() -> void:
	for c: String in [chemin_vie, chemin_vie + ".bak"]:
		if FileAccess.file_exists(c):
			DirAccess.remove_absolute(c)
