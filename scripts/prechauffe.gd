extends Node
## Charger le port 3D où l'on se rend, pendant la traversée (Gwendal, 0.14.9 : écran noir de 8 à
## 11 s en arrivant à Aden sur le Latitude). Le disque travaille en arrière-plan, la carte reste libre.
##
## Jusqu'au 23 déc., on montait aussi tout le port hors écran en pleine mer pour préparer ses matières.
## Une traversée dure deux à quatre secondes : ce travail n'était presque jamais fini à l'arrivée, il
## figeait le boutre près de deux secondes, et il était refait derrière le voile (preparation.gd).
## Tout se fait donc derrière le voile, une seule fois ; au retour dans un port déjà vu, il n'y a
## presque plus rien à préparer.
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


func arreter(arrivee := "") -> void:
	## On arrive : le port finit de se charger derrière le voile s'il n'est pas prêt
	if arrivee != "" and Port3D.existe(arrivee):
		Journal.noter("Vue 3D de %s : %s à l'arrivée." % [arrivee.capitalize(), "déjà en mémoire" if Port3D.en_memoire(arrivee) else "encore en chargement"])
	# Encore en chargement : on le laisse au port, qui l'attend derrière le voile. Le reprendre ici le
	# jetterait, et le port le relirait en entier.
	_voulu = arrivee if arrivee != "" and _demande == Port3D.chemin_scene(arrivee) else ""
	_vise = ""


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
		_voulu = dest
		if Port3D.en_memoire(dest):
			return   # on en vient ou on y retourne : tout est déjà prêt
		Port3D.lacher()   # l'ancien port rend sa mémoire avant qu'on charge le nouveau
		return
	if _voulu == "" or Port3D.en_memoire(_voulu):
		return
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
