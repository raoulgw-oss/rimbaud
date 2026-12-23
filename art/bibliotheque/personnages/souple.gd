extends Node
## Un corps animé déformé pendant le dessin, par sa propre matière (souple.gdshaderinc).
##
## Godot recalcule sinon TOUS les points du corps à chaque image où un os bouge, même de loin, et les
## réécrit dans la mémoire de la carte graphique : 53 000 points et 1,4 Mo pour Cowasjee. Sur le
## Latitude, navigateur ouvert, c'est là que le jeu s'arrêtait 2 à 5 s. Ici on n'envoie que les os
## (3 Ko), les versions lointaines allègent aussi ce calcul, et le tampon disparaît.
##
## Réservé aux corps lourds sans expressions en « blend shapes ». L'image est la même.
const OS_MAX := 60
const MARGE := .24        # m autour des os : la chair, la coiffe, les pans du vêtement

var squelette: Skeleton3D
var peau: Skin
var matieres: Array[ShaderMaterial] = []
var liens := PackedInt32Array()
var poses := PackedFloat32Array()


## « seule » : ce corps prend sa propre copie de la matière, si elle est partagée avec d'autres.
static func poser(corps: MeshInstance3D, squelette: Skeleton3D, seule := true) -> Node:
	if RenderingServer.get_current_rendering_method() != "gl_compatibility" or corps.skin == null \
			or corps.skin.get_bind_count() > OS_MAX or corps.mesh.get_blend_shape_count() > 0:
		return null
	var s: Node = (load("res://art/bibliotheque/personnages/souple.gd") as GDScript).new()
	s.name = "Souple"
	s._installer(corps, squelette, seule)
	return s


func _installer(corps: MeshInstance3D, os: Skeleton3D, seule: bool) -> void:
	squelette = os
	peau = corps.skin
	var copies := {}
	if corps.material_override:
		if seule:
			corps.material_override = corps.material_override.duplicate()
		copies[corps.material_override] = corps.material_override
	else:
		for i in corps.mesh.get_surface_count():
			var m := corps.get_active_material(i)
			if not copies.has(m):
				copies[m] = m.duplicate() if seule else m
			corps.set_surface_override_material(i, copies[m])
	for m in copies.values():
		matieres.append(m)
	for i in peau.get_bind_count():
		var nom := peau.get_bind_name(i)
		liens.append(squelette.find_bone(nom) if nom != &"" else peau.get_bind_bone(i))
	poses.resize(liens.size() * 12)
	corps.skeleton = NodePath()
	var boite := AABB(squelette.get_bone_global_pose(liens[0]).origin, Vector3.ZERO)
	for os_lie in liens:
		boite = boite.expand(squelette.get_bone_global_pose(os_lie).origin)
	corps.custom_aabb = boite.grow(MARGE)
	for m in matieres:
		m.set_shader_parameter("souple", true)
	squelette.add_child(self)
	squelette.skeleton_updated.connect(suivre)
	suivre()


func suivre() -> void:
	var k := 0
	for i in liens.size():
		var t := squelette.get_bone_global_pose(liens[i]) * peau.get_bind_pose(i)
		var b := t.basis
		poses[k] = b.x.x; poses[k + 1] = b.y.x; poses[k + 2] = b.z.x; poses[k + 3] = t.origin.x
		poses[k + 4] = b.x.y; poses[k + 5] = b.y.y; poses[k + 6] = b.z.y; poses[k + 7] = t.origin.y
		poses[k + 8] = b.x.z; poses[k + 9] = b.y.z; poses[k + 10] = b.z.z; poses[k + 11] = t.origin.z
		k += 12
	for m in matieres:
		m.set_shader_parameter("poses", poses)
