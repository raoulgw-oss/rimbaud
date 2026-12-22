extends Node
## Préparer un port 3D pendant la traversée (Gwendal, 0.14.9 : écran noir de 8 à 11 s en arrivant
## à Aden sur le Latitude). Le temps passe surtout dans la carte graphique, qui prépare chaque
## matière et chaque image à leur premier affichage. Pendant qu'on est en mer, on monte la scène du
## port hors écran et on montre ses objets par petits paquets, un paquet par image, devant une
## caméra cachée : la carte graphique fait ce travail en route, sans saccader la carte.
## Rien n'est visible ni audible ; la scène est jetée à la fin, ses matières restent prêtes.

const Port3D := preload("res://scripts/port3d.gd")

var jeu: Node
var file: Array[String] = []     # ports à préparer
var prets: Array[String] = []    # ports déjà préparés pendant cette séance
var _id := ""
var _vue: SubViewport
var _scene: Node
var _cam: Camera3D
var _objets: Array = []
var _rang := 0
var _paquet: Array = []
var _debut := 0
var _lot := 1


func lancer(ids: Array) -> void:
	for id in ids:
		if not id in prets and not id in file and id != _id:
			file.append(id)


func arreter(arrivee := "") -> void:
	## On arrive : on laisse tomber ce qui n'est pas fini (ce sera fait au premier affichage)
	if _id != "":
		Journal.noter("Préparation de %s interrompue à l'arrivée (%d / %d objets)." % [_id.capitalize(), _rang, _objets.size()])
	elif arrivee != "" and Port3D.existe(arrivee):
		Journal.noter("Vue 3D de %s : %s à l'arrivée." % [arrivee.capitalize(), "préparée" if arrivee in prets else "pas préparée"])
	_jeter()
	file.clear()


func _jeter() -> void:
	if is_instance_valid(_vue):
		_vue.queue_free()
	_vue = null
	_scene = null
	_cam = null
	_objets.clear()
	_paquet.clear()
	_rang = 0
	_id = ""


func _process(delta: float) -> void:
	# En mer, ou à l'escale d'un port peint (Tadjourah, Berbera) : les traversées sont parfois très courtes
	if jeu == null or not (jeu.ecran == jeu.carte or (jeu.ecran == jeu.port and not jeu.port.a_terre())):
		return
	if _id == "":
		if file.is_empty():
			return
		var id: String = file[0]
		var chemin: String = Port3D.chemin_scene(id)
		var etat := ResourceLoader.load_threaded_get_status(chemin)
		if etat == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return   # le disque n'a pas fini : on attend
		file.pop_front()
		var paquet: PackedScene = ResourceLoader.load_threaded_get(chemin) if etat == ResourceLoader.THREAD_LOAD_LOADED else Port3D._gardes.get(chemin)
		if paquet == null:
			return
		Port3D._gardes.erase(chemin)
		Port3D._gardes[chemin] = paquet   # gardé en mémoire : le port 3D le reprendra sans relire le disque
		while Port3D._gardes.size() > 2:
			Port3D._gardes.erase(Port3D._gardes.keys()[0])
		_monter(id, paquet)
		return
	# Un paquet par image ; le paquet grossit si la carte reste fluide, rétrécit sinon
	_lot = clampi(_lot + (1 if delta < 0.035 else -3), 1, 8)
	for o in _paquet:
		if is_instance_valid(o):
			o.visible = false
	_paquet.clear()
	var n := 0
	while _rang < _objets.size() and n < _lot:
		var o = _objets[_rang]
		_rang += 1
		if not is_instance_valid(o):
			continue
		_devant(o)
		_paquet.append(o)
		n += 1
	if _rang >= _objets.size() and _paquet.is_empty():
		prets.append(_id)
		var s := (Time.get_ticks_msec() - _debut) / 1000.0
		print("Préparation de %s : %d objets en %.1f s" % [_id, _objets.size(), s])
		Journal.noter("Préparation de %s pendant la traversée : %d objets en %.0f s." % [_id.capitalize(), _objets.size(), s])
		_jeter()


func _monter(id: String, paquet: PackedScene) -> void:
	_id = id
	_debut = Time.get_ticks_msec()
	_vue = SubViewport.new()
	_vue.size = Vector2i(320, 180)
	_vue.own_world_3d = true
	_vue.audio_listener_enable_3d = false
	_vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_vue)
	_scene = paquet.instantiate()
	_vue.add_child(_scene)
	# Muet et immobile : ce n'est qu'un banc de préparation
	for a in _scene.find_children("*", "AudioStreamPlayer", true, false):
		a.stop()
		a.autoplay = false
	for a in _scene.find_children("*", "AudioStreamPlayer3D", true, false):
		a.stop()
	_scene.process_mode = Node.PROCESS_MODE_DISABLED
	_cam = Camera3D.new()
	_cam.far = 60.0
	_vue.add_child(_cam)
	_cam.make_current()
	_objets = _scene.find_children("*", "GeometryInstance3D", true, false)
	for o in _objets:
		o.visible = false
	_rang = 0


func _devant(o: GeometryInstance3D) -> void:
	## Ramène l'objet devant la caméra cachée, à une taille qui tient dans l'image
	var parent := o.get_parent()
	while parent and parent != _vue:
		if parent is Node3D and not (parent as Node3D).visible:
			(parent as Node3D).visible = true
		parent = parent.get_parent()
	var boite: AABB = o.get_aabb()
	var taille := maxf(boite.size.length(), 0.01)
	var k := 2.0 / taille
	var centre := boite.get_center() * k
	o.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * k), Vector3(0, 0, -4) - centre)
	o.visible = true
