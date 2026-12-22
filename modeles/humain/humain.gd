@tool
class_name Humain
extends Node3D
## Humain générique MakeHuman (MPFB2, CC0) : corps nu neutre, squelette de jeu
## de 53 os (noms Unreal/Mixamo : pelvis, spine_01, thigh_l, upperarm_r…),
## 8 formes de corps et deux animations en boucle (« repos », « marche »).
## À poser dans n'importe quelle scène : instancier humain.tscn puis régler.

const FORMES := ["homme", "femme", "corpulent", "mince", "muscle", "age", "grand", "petit"]

## -1 = femme, 0 = neutre, 1 = homme
@export_range(-1.0, 1.0, 0.01) var sexe := 0.0: set = _sexe
## -1 = mince, 0 = moyen, 1 = corpulent
@export_range(-1.0, 1.0, 0.01) var corpulence := 0.0: set = _corpulence
@export_range(0.0, 1.0, 0.01) var muscles := 0.0: set = _muscles
## 0 = 25 ans environ, 1 = 90 ans environ
@export_range(0.0, 1.0, 0.01) var age := 0.0: set = _age
## -1 = petit, 0 = moyen (1,70 m environ), 1 = grand
@export_range(-1.0, 1.0, 0.01) var taille := 0.0: set = _taille
@export var peau := Color("d9a07c"): set = _peau
## "repos", "marche", ou "aucune" pour la pose de base
@export_enum("repos", "marche", "aucune") var animation := "repos": set = _animation
@export_range(0.2, 3.0, 0.05) var vitesse_animation := 1.0: set = _vitesse

var corps: MeshInstance3D
var squelette: Skeleton3D
var lecteur: AnimationPlayer
var _matiere: StandardMaterial3D
var _os_formes := {}        # forme -> {os: décalage du point d'attache}
var _repos_global := []     # poses de repos d'origine (espace du squelette)
var _liaisons := []         # poses de liaison d'origine de la peau
var _rest_bassin := Vector3.ZERO

func _ready() -> void:
	corps = find_children("*", "MeshInstance3D", true, false)[0]
	squelette = find_children("*", "Skeleton3D", true, false)[0]
	lecteur = find_children("*", "AnimationPlayer", true, false)[0]
	# Les animations ne tournent que les os : le bassin garde la position
	# de son os adapté à la forme du corps, et la marche le fait onduler ici.
	var bibli := lecteur.get_animation_library("").duplicate(true)
	lecteur.remove_animation_library("")
	lecteur.add_animation_library("", bibli)
	for nom in lecteur.get_animation_list():
		var anim := lecteur.get_animation(nom)
		anim.loop_mode = Animation.LOOP_LINEAR
		for i in range(anim.get_track_count() - 1, -1, -1):
			if anim.track_get_type(i) == Animation.TYPE_POSITION_3D:
				anim.remove_track(i)
	# Chaque personne a sa propre peau : ses os bougent avec sa silhouette.
	corps.skin = corps.skin.duplicate()
	for i in squelette.get_bone_count():
		_repos_global.append(squelette.get_bone_global_rest(i))
	for b in corps.skin.get_bind_count():
		_liaisons.append(corps.skin.get_bind_pose(b))
	var f := FileAccess.open("res://modeles/humain/os_formes.json", FileAccess.READ)
	if f:
		_os_formes = JSON.parse_string(f.get_as_text())
	_matiere = StandardMaterial3D.new()
	_matiere.roughness = 0.62
	corps.material_override = _matiere
	_tout()

func _process(_dt: float) -> void:
	if corps == null or squelette == null:
		return
	var i := squelette.find_bone("pelvis")
	var bas := 0.0
	if lecteur.is_playing() and lecteur.current_animation == "marche":
		var u := lecteur.current_animation_position / lecteur.current_animation_length
		bas = -0.025 + 0.02 * absf(cos(TAU * u))
	elif lecteur.is_playing() and lecteur.current_animation == "repos":
		var u := lecteur.current_animation_position / lecteur.current_animation_length
		bas = 0.004 * sin(TAU * u)
	squelette.set_bone_pose_position(i, _rest_bassin + Vector3(0, bas, 0))

# Les os suivent la silhouette (épaules plus larges, corps plus grand…) :
# on déplace leurs points d'attache et on corrige la peau pour que le corps
# au repos ne bouge pas, puis les rotations pivotent aux bons endroits.
func _ajuster_os() -> void:
	if _repos_global.is_empty():
		return
	var poids := {}
	for nom in FORMES:
		var k := corps.find_blend_shape_by_name(nom)
		if k >= 0 and corps.get_blend_shape_value(k) > 0.0:
			poids[nom] = corps.get_blend_shape_value(k)
	var nouveaux := []
	for i in squelette.get_bone_count():
		var g: Transform3D = _repos_global[i]
		var nom_os := squelette.get_bone_name(i)
		for forme in poids:
			var d = _os_formes.get(forme, {}).get(nom_os)
			if d != null:
				g.origin += Vector3(d[0], d[1], d[2]) * poids[forme]
		nouveaux.append(g)
	for i in squelette.get_bone_count():
		var parent := squelette.get_bone_parent(i)
		var local: Transform3D = nouveaux[i] if parent < 0 else nouveaux[parent].affine_inverse() * nouveaux[i]
		squelette.set_bone_rest(i, local)
		squelette.set_bone_pose_position(i, local.origin)
		if squelette.get_bone_name(i) == "pelvis":
			_rest_bassin = local.origin
	for b in corps.skin.get_bind_count():
		var i := squelette.find_bone(corps.skin.get_bind_name(b))
		if i >= 0:
			corps.skin.set_bind_pose(b, nouveaux[i].affine_inverse() * _repos_global[i] * _liaisons[b])

## Position d'un os dans le monde (ex. "hand_r" pour y accrocher un objet).
func position_os(nom: String) -> Vector3:
	var i := squelette.find_bone(nom)
	return squelette.global_transform * squelette.get_bone_global_pose(i).origin if i >= 0 else global_position

## Accroche un objet à un os (il suit l'animation).
func accrocher(objet: Node3D, os: String) -> BoneAttachment3D:
	var a := BoneAttachment3D.new()
	a.bone_name = os
	squelette.add_child(a)
	a.add_child(objet)
	return a

func _tout() -> void:
	if corps == null:
		return
	_forme("homme", sexe); _forme("femme", -sexe)
	_forme("corpulent", corpulence); _forme("mince", -corpulence)
	_forme("muscle", muscles); _forme("age", age)
	_forme("grand", taille); _forme("petit", -taille)
	_matiere.albedo_color = peau
	_ajuster_os()
	lecteur.speed_scale = vitesse_animation
	if animation == "aucune" or animation == "":
		lecteur.stop()
		squelette.reset_bone_poses()
	elif lecteur.current_animation != animation:
		lecteur.play(animation, 0.3)

func _forme(nom: String, poids: float) -> void:
	var i := corps.find_blend_shape_by_name(nom)
	if i >= 0:
		corps.set_blend_shape_value(i, maxf(0.0, poids))

func _sexe(v): sexe = v; _tout()
func _corpulence(v): corpulence = v; _tout()
func _muscles(v): muscles = v; _tout()
func _age(v): age = v; _tout()
func _taille(v): taille = v; _tout()
func _peau(v): peau = v; _tout()
func _animation(v): animation = v; _tout()
func _vitesse(v): vitesse_animation = v; _tout()
