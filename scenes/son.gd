extends Node
## Sons courts et musique douce. Les fichiers sont fabriqués par outils/sons.js.

var _sons := {}
var _voies: Array[AudioStreamPlayer] = []
var _musique: AudioStreamPlayer
var _n := 0


func _ready() -> void:
	for n in ["clic", "ouvre", "ferme", "pose", "piece", "perdu", "bien", "nuit", "matin", "message", "pas"]:
		var c := "res://assets/sons/%s.wav" % n
		if ResourceLoader.exists(c):
			_sons[n] = load(c)
	for i in 5:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_voies.append(p)
	_musique = AudioStreamPlayer.new()
	_musique.volume_db = -10
	add_child(_musique)
	if ResourceLoader.exists("res://assets/sons/musique.wav"):
		_musique.stream = load("res://assets/sons/musique.wav")
		_musique.finished.connect(func(): if Reglages.musique: _musique.play())
	Reglages.change.connect(_regler)


func _regler() -> void:
	if not Reglages.musique:
		_musique.stop()
	elif not _musique.playing and _musique.stream and _n > 0:
		_musique.play()


func joue(nom: String, hauteur := 1.0) -> void:
	_n += 1
	if _n == 1:
		_regler()   # les navigateurs n'autorisent le son qu'après un premier appui
	if not Reglages.son or not _sons.has(nom):
		return
	var p := _voies[_n % _voies.size()]
	p.stream = _sons[nom]
	p.pitch_scale = hauteur
	p.volume_db = -12.0 if nom == "pas" else -4.0
	p.play()


func vibrer(ms := 15) -> void:
	if Reglages.vibre:
		Input.vibrate_handheld(ms)
