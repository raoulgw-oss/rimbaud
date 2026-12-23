extends RefCounted
## Dessiner une fois TOUT un port 3D avant de le montrer (Gwendal, 0.14.13 : « très saccadé dès que
## j'approche de Cowasjee », des arrêts jusqu'à 7 s).
## Cause prouvée le 23/12 : le pilote de la carte du Latitude (nouveau, nv50) recompile chaque
## matière à chaque lancement, au moment où elle est dessinée pour la première fois. En approchant
## de Cowasjee, les intérieurs de Bardey et de Saïd passaient sous les 20 m : 42 programmes d'un
## coup dans une seule image. Charger ne suffit pas, il faut dessiner.
##
## Ici, chaque objet du port passe une fois devant sa caméra, à sa vraie place, avec ses vraies
## lampes, par petits paquets, derrière le voile (ou hors écran pendant la traversée). Les nœuds ne
## changent pas : seul l'affichage est forcé, puis remis comme avant.

const IMAGE_LONGUE := 140.0    # ms : au-delà, on ne prend plus qu'une matière nouvelle par image
const IMAGE_COURTE := 60.0
const PAQUET_MAX := 90

## Ce qui a déjà été dessiné depuis le lancement, et de quoi garder les programmes de la carte
## graphique quand un port est lâché : une copie sans image de chaque sorte de matière. Revenir à
## Aden après Berbera ne recompile donc rien.
static var _deja := {}
static var _temoins := {}

var fait := 0
var total := 0
var neuves := 0                # sortes de matières jamais dessinées avant
var plus_longue := 0.0         # ms, la plus longue image de la préparation

var _scene: Node
var _cam: Camera3D
var _objets: Array = []        # [GeometryInstance3D, boîte dans le monde, matières]
var _file: Array = []          # [rang de l'objet, sorte de lumière] à dessiner
var _montres: Array = []
var _vues := {}                # sortes de matières rencontrées
var _lampes: Array = []
var _soleils: Array = []       # [lumière, distance d'ombre]
var _lampe_test: OmniLight3D
var _lumiere := -1
var _avant := {}
var _matieres_par_image := 1
var _derniere_us := 0
var _lieu := ""


func commencer(scene: Node, cam: Camera3D, lieu := "") -> void:
	_scene = scene
	_lieu = lieu
	_cam = cam
	_avant = {"process": scene.process_mode, "cam": cam.global_transform, "fov": cam.fov, "far": cam.far, "h": cam.h_offset, "v": cam.v_offset, "top": cam.top_level}
	scene.process_mode = Node.PROCESS_MODE_DISABLED
	cam.h_offset = 0.0
	cam.v_offset = 0.0
	for l in scene.find_children("*", "Light3D", true, false):
		if l is DirectionalLight3D:
			_soleils.append([l, l.directional_shadow_max_distance])
		else:
			_lampes.append(l)
	# Le capitaine entre dans les échoppes : ses matières doivent être prêtes aussi sous une lampe
	var marcheurs: Array = []
	for nom in ["capitaine", "nakhoda"] if not _lampes.is_empty() else []:
		var n = scene.get(nom)
		if n is Node3D and is_instance_valid(n):
			marcheurs.append(n)
	for o in scene.find_children("*", "GeometryInstance3D", true, false):
		var rid: RID = o.get_instance()
		if o is MeshInstance3D and o.mesh == null or o is MultiMeshInstance3D and o.multimesh == null:
			continue
		var boite: AABB = o.global_transform * o.get_aabb()
		if boite.size.length() < 0.0001:
			continue
		RenderingServer.instance_set_visible(rid, false)
		RenderingServer.instance_geometry_set_visibility_range(rid, 0, 0, 0, 0, RenderingServer.VISIBILITY_RANGE_FADE_DISABLED)
		_objets.append([o, boite, _matieres(o)])
	var sous_lampe: Array = []
	for i in _objets.size():
		_file.append([i, 0])        # avec les lampes du port
		var o: Node = _objets[i][0]
		if _eclaire(_objets[i][1]):
			sous_lampe.append([i, 1])   # et quand elles sont éteintes (intérieur vu de loin)
		for m in marcheurs:
			if m == o or m.is_ancestor_of(o):
				sous_lampe.append([i, 2])
				break
	_file.append_array(sous_lampe)
	total = _file.size()
	_derniere_us = Time.get_ticks_usec()


func _eclaire(boite: AABB) -> bool:
	for l in _lampes:
		var portee: float = l.omni_range if l is OmniLight3D else l.spot_range
		if boite.grow(0.1).intersects(AABB(l.global_position - Vector3.ONE * portee, Vector3.ONE * portee * 2.0)):
			return true
	return false


static func _matieres(o: GeometryInstance3D) -> Array:
	var l: Array = []
	if o.material_overlay:
		l.append(_cle(o.material_overlay, o))
	if o.material_override:
		l.append(_cle(o.material_override, o))
		return l
	var maille: Mesh = null
	if o is MeshInstance3D:
		maille = o.mesh
	elif o is MultiMeshInstance3D:
		maille = o.multimesh.mesh
	if maille == null:
		return l + ["autre:" + o.get_class()]
	for i in maille.get_surface_count():
		var m: Material = o.get_surface_override_material(i) if o is MeshInstance3D else null
		if m == null:
			m = maille.surface_get_material(i)
		l.append(_cle(m, o))
	return l


static func _cle(m: Material, o: Node) -> String:
	## Deux matières de même réglage partagent le même programme : seules les images changent
	var forme := "foule" if o is MultiMeshInstance3D else "seul"
	if m == null:
		return forme
	var sorte := ""
	if m is ShaderMaterial:
		if m.shader == null:
			return forme
		sorte = "s%d" % m.shader.get_instance_id()
		_temoins[sorte] = m.shader
	else:
		for p in m.get_property_list():
			if p.type == TYPE_BOOL or p.type == TYPE_INT:
				sorte += str(int(m.get(p.name))) + "."
		if not _temoins.has(sorte):
			var t: Material = m.duplicate()
			for p in t.get_property_list():
				if p.type == TYPE_OBJECT and t.get(p.name) is Texture:
					t.set(p.name, null)
			_temoins[sorte] = t
	if m.next_pass:
		sorte += "+" + _cle(m.next_pass, o)
	return forme + ":" + sorte


func _eclairer(sorte: int) -> void:
	if sorte == _lumiere:
		return
	_lumiere = sorte
	for l in _lampes:
		RenderingServer.instance_set_visible(l.get_instance(), sorte == 0)
	if sorte == 2 and _lampe_test == null:
		_lampe_test = OmniLight3D.new()
		_lampe_test.omni_range = 4000.0
		_lampe_test.light_energy = 0.01
		_scene.add_child(_lampe_test)
	if _lampe_test:
		_lampe_test.visible = sorte == 2


func etape(menager := false) -> bool:
	## À appeler une fois par image. Vrai quand tout est prêt. « menager » : en mer, sans saccade.
	if not is_instance_valid(_cam) or not is_instance_valid(_scene):
		return true   # on a quitté le port pendant la préparation
	var us := Time.get_ticks_usec()
	var ms := (us - _derniere_us) / 1000.0
	_derniere_us = us
	if not _montres.is_empty():
		plus_longue = maxf(plus_longue, ms)
	if ms > IMAGE_LONGUE or menager:
		_matieres_par_image = 1
	elif ms < IMAGE_COURTE:
		_matieres_par_image = mini(_matieres_par_image + 1, 6)
	for o in _montres:
		if is_instance_valid(o):
			RenderingServer.instance_set_visible(o.get_instance(), false)
	_montres.clear()
	if fait >= _file.size():
		return true
	var boite := AABB()
	var nouvelles := 0
	_eclairer(_file[fait][1])
	while fait < _file.size() and _montres.size() < PAQUET_MAX and _file[fait][1] == _lumiere:
		var objet: Array = _objets[_file[fait][0]]
		if not is_instance_valid(objet[0]):
			fait += 1
			continue
		var n := 0
		for m in objet[2]:
			if not _deja.has("%s/%d/%s" % [m, _lumiere, _lieu]):
				n += 1
		if n > 0 and nouvelles > 0 and nouvelles + n > _matieres_par_image:
			break
		for m in objet[2]:
			_vues[m] = true
			if not _deja.has("%s/%d/%s" % [m, _lumiere, _lieu]):
				_deja["%s/%d/%s" % [m, _lumiere, _lieu]] = true
				neuves += 1
		nouvelles += n
		boite = objet[1] if _montres.is_empty() else boite.merge(objet[1])
		_montres.append(objet[0])
		RenderingServer.instance_set_visible(objet[0].get_instance(), true)
		fait += 1
	_viser(boite)
	return false


func _viser(boite: AABB) -> void:
	## Tout le paquet tient dans l'image, et ses ombres sont dessinées aussi
	var r := maxf(boite.size.length() * 0.5, 0.2)
	var c := boite.get_center()
	_cam.top_level = true
	_cam.fov = 62.0
	_cam.far = maxf(4000.0, r * 5.0)
	_cam.global_position = c + Vector3(0.12, 0.35, 1.0).normalized() * r * 2.4
	_cam.look_at(c)
	for s in _soleils:
		s[0].directional_shadow_max_distance = maxf(s[1], r * 6.0)


func finir() -> void:
	## Tout redevient comme avant ; ce que le jeu avait caché reste caché
	for objet in _objets:
		var o = objet[0]
		if not is_instance_valid(o):
			continue
		var rid: RID = o.get_instance()
		RenderingServer.instance_set_visible(rid, o.is_visible_in_tree())
		RenderingServer.instance_geometry_set_visibility_range(rid, o.visibility_range_begin, o.visibility_range_end,
			o.visibility_range_begin_margin, o.visibility_range_end_margin, o.visibility_range_fade_mode)
	for l in _lampes:
		if is_instance_valid(l):
			RenderingServer.instance_set_visible(l.get_instance(), l.is_visible_in_tree())
	for s in _soleils:
		if is_instance_valid(s[0]):
			s[0].directional_shadow_max_distance = s[1]
	if is_instance_valid(_lampe_test):
		_lampe_test.queue_free()
	if is_instance_valid(_cam):
		_cam.top_level = _avant.top
		_cam.global_transform = _avant.cam
		_cam.fov = _avant.fov
		_cam.far = _avant.far
		_cam.h_offset = _avant.h
		_cam.v_offset = _avant.v
	if is_instance_valid(_scene):
		_scene.process_mode = _avant.process
	_objets.clear()
	_montres.clear()


func matieres() -> int:
	return _vues.size()
