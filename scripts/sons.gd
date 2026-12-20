extends RefCounted
## Les bruits du jeu. Les fichiers viennent de Codex (art/sons/*.ogg) :
## s'ils n'existent pas encore, le jeu reste silencieux, sans erreur.

static var _cache := {}


static func charger(nom: String) -> AudioStream:
	if _cache.has(nom):
		return _cache[nom]
	var chemin := "res://art/sons/%s.ogg" % nom
	var flux: AudioStream = load(chemin) if ResourceLoader.exists(chemin) else null
	_cache[nom] = flux
	return flux


static func jouer(parent: Node, nom: String, volume_db := 0.0, hauteur := 1.0) -> void:
	## Un son court : un lecteur jetable qui disparaît à la fin
	var flux := charger(nom)
	if flux == null or not parent.is_inside_tree():
		return
	var lecteur := AudioStreamPlayer.new()
	lecteur.stream = flux
	lecteur.volume_db = volume_db
	lecteur.pitch_scale = hauteur
	parent.add_child(lecteur)
	lecteur.finished.connect(lecteur.queue_free)
	lecteur.play()


static func ambiance(parent: Node, nom: String, volume_db := -4.0) -> AudioStreamPlayer:
	## Une ambiance en boucle, qui monte doucement
	var flux := charger(nom)
	if flux == null:
		return null
	if flux is AudioStreamOggVorbis:
		(flux as AudioStreamOggVorbis).loop = true
	var lecteur := AudioStreamPlayer.new()
	lecteur.stream = flux
	lecteur.volume_db = -40.0
	lecteur.autoplay = true    # démarre dès que l'écran est affiché
	parent.add_child(lecteur)
	lecteur.create_tween().tween_property(lecteur, "volume_db", volume_db, 2.5)
	return lecteur
