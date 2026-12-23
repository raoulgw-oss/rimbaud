extends Node
## Préparer le port 3D où l'on se rend, pendant la traversée (Gwendal, 0.14.9 : écran noir de 8 à
## 11 s en arrivant à Aden sur le Latitude). Le temps passe surtout dans la carte graphique, qui
## prépare chaque matière et chaque image à leur premier affichage. En mer, on monte la scène du
## port hors écran et on montre ses objets par petits paquets, un paquet par image, devant une
## caméra cachée : la carte graphique fait ce travail en route, sans saccader la carte.
## Rien n'est visible ni audible ; la scène est jetée à la fin, ses matières restent prêtes.
##
## UN SEUL PORT 3D EN MÉMOIRE (Gwendal, 0.14.12 : son PC s'est bloqué, carte de 512 Mo pleine).
## Avant, on préparait tous les ports à chaque départ, même ceux où l'on n'allait pas. Maintenant :
## seulement celui qu'on a choisi, après avoir lâché le port précédent (Port3D.lacher).

const Port3D := preload("res://scripts/port3d.gd")
const CAP_TENU := 3.0     # secondes de barre vers un port avant de le préparer
const ANGLE_VISE := 25.0  # degrés

var jeu: Node
var _voulu := ""        # port qu'on prépare ou qu'on attend
var _demande := ""      # chemin demandé au disque, pas encore repris
var _vise := ""
var _vise_depuis := 0.0
var _id := ""
var _vue: SubViewport
var _scene: Node
var _cam: Camera3D
var _objets: Array = []
var _rang := 0
var _paquet: Array = []
var _debut := 0
var _lot := 1


func arreter(arrivee := "") -> void:
	## On arrive : on laisse tomber ce qui n'est pas fini (ce sera fait au premier affichage)
	if _id != "":
		Journal.noter("Préparation de %s interrompue à l'arrivée (%d / %d objets)." % [_id.capitalize(), _rang, _objets.size()])
	elif arrivee != "" and Port3D.existe(arrivee):
		Journal.noter("Vue 3D de %s : %s à l'arrivée." % [arrivee.capitalize(), "déjà en mémoire" if Port3D.en_memoire(arrivee) else "pas préparée"])
	_jeter()
	_voulu = ""
	_vise = ""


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


func _destination(delta: float) -> String:
	## Le port 3D où l'on va : celui qu'on a cliqué, ou celui vers lequel on tient la barre
	var carte: Node = jeu.carte
	if carte.autopilote_dest != "":
		return carte.autopilote_dest if Port3D.existe(carte.autopilote_dest) else ""
	if carte.en_attente:
		return ""
	var vise := ""
	var ecart_min := ANGLE_VISE
	for id in Geo.PORTS:
		if id == carte.port_quitte and not carte.a_quitte_port:
			continue
		var vers: Vector2 = Geo.PORTS[id].mouillage - carte.pos
		var ecart := absf(wrapf(rad_to_deg(Vector2.UP.angle_to(vers)) - carte.cap, -180.0, 180.0))
		if ecart < ecart_min:
			ecart_min = ecart
			vise = id
	if vise != _vise:
		_vise = vise
		_vise_depuis = 0.0
	_vise_depuis += delta
	return vise if vise != "" and _vise_depuis >= CAP_TENU and Port3D.existe(vise) else ""


func _process(delta: float) -> void:
	# Un chargement qu'on ne veut plus : on le reprend dès qu'il est fini, pour qu'il soit libéré
	if _demande != "" and _demande != (Port3D.chemin_scene(_voulu) if _voulu != "" else ""):
		if ResourceLoader.load_threaded_get_status(_demande) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return
		if ResourceLoader.load_threaded_get_status(_demande) == ResourceLoader.THREAD_LOAD_LOADED:
			ResourceLoader.load_threaded_get(_demande)
		_demande = ""
	if jeu == null or jeu.ecran != jeu.carte or jeu.essai_sans_3d:
		return
	var dest := _destination(delta)
	if dest != "" and dest != _voulu:
		_jeter()
		_voulu = dest
		if Port3D.en_memoire(dest):
			return   # on en vient ou on y retourne : tout est déjà prêt
		Port3D.lacher()   # l'ancien port rend sa mémoire avant qu'on charge le nouveau
		return
	if _voulu == "" or (_id == "" and Port3D.en_memoire(_voulu)):
		return
	if _id == "":
		var chemin: String = Port3D.chemin_scene(_voulu)
		if _demande == "":
			if ResourceLoader.load_threaded_get_status(chemin) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				ResourceLoader.load_threaded_request(chemin, "PackedScene", true)
			_demande = chemin
			return
		var etat := ResourceLoader.load_threaded_get_status(chemin)
		if etat == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return   # le disque n'a pas fini : on attend
		_demande = ""
		var paquet: PackedScene = ResourceLoader.load_threaded_get(chemin) if etat == ResourceLoader.THREAD_LOAD_LOADED else null
		if paquet == null:
			_voulu = ""
			return
		Port3D.garder(chemin, paquet)
		_monter(_voulu, paquet)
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
