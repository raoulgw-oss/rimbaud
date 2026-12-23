extends Node
## La caméra d'une conversation (revue de la 0.14.12, défauts 12 et 13 : la caravane part et la
## caméra est dans un pilier ; la lettre de Rimbaud, caméra collée à sa joue, capitaine invisible).
## Si la vue du joueur montre bien la personne, on n'y touche pas. Sinon, une caméra se place toute
## seule : derrière l'épaule du capitaine ou de profil, là où aucun mur ne la gêne, les deux
## visibles. Elle rend la main dès qu'on marche ou que la conversation se ferme.

const HAUTEUR := 1.62
const CHAMP := 46.0

## Ceux qui parlent à plusieurs : on les montre tous, de face, le capitaine à côté d'eux
const GROUPES := {"officier_residence": ["interprete", "tolosa"]}

var vue: Node            # port3d.gd
var _cam: Camera3D
var _qui := ""
var _depuis := 0.0
var _place := Vector2.ZERO
var _quitte: Camera3D
var actif := false       # la caméra de conversation est à l'écran


func _ready() -> void:
	process_priority = 100   # après la scène, qui place sa propre caméra


func _process(delta: float) -> void:
	var scene: Node = vue.scene
	if scene == null or not is_instance_valid(scene) or not ("position_sol" in scene):
		return
	var qui: String = vue._avec if vue._avec != "" and vue._bandeau_ouvert() else ""
	if qui != _qui:
		_qui = qui
		_depuis = 0.0
		if qui == "":
			_rendre()
	if qui == "":
		return
	_depuis += delta
	var ici: Vector2 = scene.position_sol
	if actif:
		if ici.distance_to(_place) > 0.5:
			_rendre()
			_depuis = -99.0      # il est reparti : on ne reprend plus la caméra pour cette conversation
			return
		_montrer_capitaine()
		return
	var groupe := _groupe(qui)
	if not groupe.is_empty():
		_prendre_groupe(groupe)
		if actif:
			return
	# On laisse d'abord la vue du joueur se poser ; puis on regarde si elle est bonne
	if _depuis < 0.5:
		return
	_depuis = 0.1
	var lui := _personne(qui)
	if lui.distance_to(Vector3(ici.x, lui.y, ici.y)) > 6.0:
		return                   # il parle de loin (à bord, en ville) : rien à cadrer
	if lui == Vector3.INF or _vue_bonne(lui):
		return
	_prendre(lui)


func _personne(nom: String) -> Vector3:
	var acteur: Node3D = vue.scene.get_meta("acteurs_du_jeu", {}).get(nom)
	if is_instance_valid(acteur):
		return acteur.global_position
	for prefixe in ["pnj_", "marchand_"]:
		var r: Node = vue.scene.get_node_or_null("Reperes/" + prefixe + nom)
		if r is Node3D:
			return r.global_position
	return Vector3.INF


func _groupe(qui: String) -> Array:
	## Les places de tous ceux du groupe, s'ils sont tous là
	if not GROUPES.has(qui):
		return []
	var l: Array = []
	for nom in [qui] + GROUPES[qui]:
		var a = vue.scene.get_meta("acteurs_du_jeu", {}).get(nom)
		if not is_instance_valid(a) or not a.visible:
			return []
		l.append(a.global_position)
	return l


func _prendre_groupe(places: Array) -> void:
	var ici2: Vector2 = vue.scene.position_sol
	var ici := Vector3(ici2.x, _sol(ici2, places[0]), ici2.y)
	var boite := AABB(ici, Vector3.ZERO)
	for p: Vector3 in places:
		boite = boite.expand(p)
	var centre := boite.get_center()
	var face: Vector3 = vue.scene.get_node("Reperes/pnj_" + _qui).global_basis.z
	var large := maxf(boite.size.x, boite.size.z)
	var recul := maxf(large * 0.5 + 0.55, 1.4) / tan(deg_to_rad(CHAMP * 0.5)) / 1.78 + 0.9
	for cote: float in [0.0, 0.35, -0.35, 0.7, -0.7]:
		var oeil := centre + face.rotated(Vector3.UP, cote) * recul + Vector3(0, HAUTEUR, 0)
		if not vue._mur_entre(oeil, centre + Vector3(0, 1.3, 0)):
			# Un peu à gauche et vers le haut : le tableau de bord et le texte ne cachent aucun visage
			var gauche := (centre - oeil).cross(Vector3.DOWN).normalized() * large * 0.27
			gauche.y = 0.0
			_poser_camera(oeil + gauche, centre + gauche + Vector3(0, 1.06, 0), ici2, places[0] - ici)
			return


func _capitaine() -> Node3D:
	var h = vue.scene.get("capitaine")
	return h if h is Node3D and is_instance_valid(h) else null


func _sol(p: Vector2, lui: Vector3) -> float:
	var h := _capitaine()
	return h.global_position.y if h and h.visible else lui.y


func _vue_bonne(lui: Vector3) -> bool:
	## La personne est de face ou de côté, entière, ni collée à l'objectif ni derrière quelque chose
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return true
	# En vue par-dessus l'épaule (V), le port cache le capitaine quand un mur le serre : on ne voyait
	# plus que l'autre, de trop près
	var h := _capitaine()
	if vue.scene.get("epaule") and h and not h.visible:
		return false
	var tete := lui + Vector3(0, 1.45, 0)
	if h and h.visible and _cache_par(cam, h.global_position + Vector3(0, 1.45, 0), tete):
		return false
	var d := cam.global_position.distance_to(tete)
	return d > 1.25 and cam.is_position_in_frustum(tete) and cam.is_position_in_frustum(lui + Vector3(0, 1.0, 0)) \
		and _degage(cam.global_position, tete) > 0.9


func _cache_par(cam: Camera3D, devant: Vector3, tete: Vector3) -> bool:
	## Le capitaine, vu de dos, cache le visage de celui à qui il parle (première rencontre avec
	## Cowasjee : on ne voyait que son bonnet dépasser)
	var a := cam.global_position.distance_to(devant)
	var b := cam.global_position.distance_to(tete)
	if a > b or cam.is_position_behind(tete) or cam.is_position_behind(devant):
		return false
	var focale := get_viewport().get_visible_rect().size.y * 0.5 / tan(deg_to_rad(cam.fov * 0.5))
	return absf(cam.unproject_position(devant).x - cam.unproject_position(tete).x) < focale * (0.36 / a + 0.2 / b)


func _degage(oeil: Vector3, but: Vector3) -> float:
	## La part libre du trajet entre l'œil et la personne, au sol et à travers les murs
	if vue._mur_entre(oeil, but):
		return 0.0
	var a := Vector2(oeil.x, oeil.z)
	var b := Vector2(but.x, but.z)
	var n := maxi(int(a.distance_to(b) / 0.2), 2)
	var bons := 0
	var total := 0
	for i in n:
		var p := a.lerp(b, float(i) / n)
		# Près de la personne il y a son siège, son comptoir ou elle-même : ce n'est pas un mur
		if p.distance_to(b) < 1.3 or p.distance_to(vue.scene.position_sol) < 0.5:
			continue
		total += 1
		bons += 1 if _libre(p) else 0
	return float(bons) / total if total > 0 else 1.0


func _libre(p: Vector2) -> bool:
	return vue.scene.libre(p, true) if vue.port.port_id == "aden" else vue.scene.libre(p)


func _prendre(lui: Vector3) -> void:
	var ici2: Vector2 = vue.scene.position_sol
	var ici := Vector3(ici2.x, _sol(ici2, lui), ici2.y)
	var vers := lui - ici
	vers.y = 0.0
	var ecart := maxf(vers.length(), 0.6)
	vers = vers.normalized() if vers.length() > 0.05 else Vector3.FORWARD
	var cote := vers.cross(Vector3.UP).normalized()
	var milieu := ici.lerp(lui, 0.5)
	var essais: Array = []      # [note de départ, position, point visé]
	for s in [-1.0, 1.0]:
		# Côté gauche d'abord : le capitaine est alors à droite de l'image, le tableau de bord ne le cache pas
		var c := 1.0 if s < 0.0 else 0.93
		for r in [1.0, 0.75]:
			# De trois quarts dans le dos du capitaine, puis de profil : les deux personnes face à face
			essais.append([c * lerpf(0.7, 1.0, r), milieu + (cote * s * 0.8 - vers * 0.6).normalized() * (ecart * 0.75 + 1.9) * r, milieu.lerp(lui, 0.2)])
			essais.append([0.94 * c * lerpf(0.7, 1.0, r), milieu + cote * s * (ecart * 0.75 + 1.9) * r, milieu])
			# Par-dessus l'épaule, quand la place manque sur les côtés
			essais.append([0.88 * c * lerpf(0.7, 1.0, r), ici - vers * 1.6 * r + cote * s * 0.95, lui.lerp(ici, 0.25)])
	var mieux := 0.0
	var ou := Vector3.INF
	var but := Vector3.ZERO
	for e in essais:
		var oeil: Vector3 = e[1] + Vector3(0, HAUTEUR, 0)
		if not _libre(Vector2(oeil.x, oeil.z)):
			continue
		var note: float = e[0] * _degage(oeil, lui + Vector3(0, 1.45, 0)) * lerpf(0.6, 1.0, _degage(oeil, ici + Vector3(0, 1.45, 0)))
		if note > mieux:
			mieux = note
			ou = oeil
			but = e[2] + Vector3(0, 1.32, 0)   # têtes sous le tableau de bord
	if mieux < 0.45:
		# Aucune place dans une pièce étroite : par les yeux du capitaine, tournés vers la personne
		# (dans l'échoppe d'Abdi, on parlait à Houmed en regardant le mur)
		_par_ses_yeux = true
		var recul := 0.0
		while ecart + recul < 1.6 and _libre(ici2 - Vector2(vers.x, vers.z) * (recul + 0.1)):
			recul += 0.1
		_poser_camera(ici - vers * recul + Vector3(0, HAUTEUR, 0), lui + Vector3(0, 1.22, 0), ici2, vers)
		return
	_poser_camera(ou, but, ici2, vers)


func _poser_camera(ou: Vector3, but: Vector3, ici2: Vector2, vers: Vector3) -> void:
	_quitte = get_viewport().get_camera_3d()
	_cam = Camera3D.new()
	_cam.near = 0.05
	_cam.far = _quitte.far
	_cam.fov = CHAMP
	_cam.cull_mask = _quitte.cull_mask
	_cam.environment = _quitte.environment
	_cam.attributes = _quitte.attributes
	vue.scene.add_child(_cam)
	_cam.global_position = ou
	_cam.look_at(but)
	_cam.make_current()
	_voir_utile()
	_place = ici2
	actif = true
	_cap = -Vector2.UP.angle_to(Vector2(vers.x, vers.z))
	_montrer_capitaine()


var _cap := 0.0
var _par_ses_yeux := false


func _voir_utile() -> void:
	## Le port ne dessine que ce que la caméra voit : on lui dit qu'elle a changé
	if vue.scene.has_method("voir_utile"):
		vue.scene.voir_utile()


func _montrer_capitaine() -> void:
	## Vu du dehors, le capitaine doit être là, tourné vers celui à qui il parle
	var h := _capitaine()
	if h == null:
		return
	if _par_ses_yeux:
		h.visible = false
	elif not h.visible:
		h.visible = true
		h.global_position = Vector3(_place.x, h.global_position.y, _place.y)
	if "angle" in vue.scene:
		vue.scene.angle = lerp_angle(vue.scene.angle, _cap, 0.2)


func _rendre() -> void:
	if not actif:
		return
	actif = false
	_par_ses_yeux = false
	if is_instance_valid(_quitte):
		_quitte.make_current()
		_voir_utile()
	if is_instance_valid(_cam):
		_cam.queue_free()
	_cam = null
