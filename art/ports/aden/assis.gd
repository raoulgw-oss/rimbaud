extends Node3D
# Les deux personnages suivent le même paramètre que la silhouette lointaine.
const SAID = preload("res://art/ports/aden/said_assis.glb")
const BARDEY = preload("res://art/ports/aden/bardey_assis.glb")
const LUMIERE = preload("res://art/ports/aden/assis.gdshader")
var tete: Node3D
var bras: Node3D
var geste: ShaderMaterial
var silhouette: MeshInstance3D
var phase: float
var couches: int
var visage: ShaderMaterial
var ombre: ShaderMaterial
var flexibles: Array[ShaderMaterial] = []
var derniere_pose := Vector2.ZERO
var attention := 0.0
var premier_regard := true

func installer(siege: MeshInstance3D, said: bool, commande: ShaderMaterial):
	silhouette = siege
	couches = siege.layers
	geste = commande
	phase = 2.4 if said else 0.0
	var modele = (SAID if said else BARDEY).instantiate()
	add_child(modele)
	tete = modele.find_child("Tete", true, false)
	bras = modele.find_child("Bras", true, false)
	for partie in modele.find_children("*", "MeshInstance3D", true, false):
		if partie.name in ["Costume", "Manche"]:
			partie.lod_bias = 2.4
		partie.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if partie.name == "Fibres":
			partie.visibility_range_end = 1.85
			partie.visibility_range_end_margin = 0.1
		var tissus = {}
		for i in partie.mesh.get_surface_count():
			var source = partie.mesh.surface_get_material(i)
			if not tissus.has(source):
				var mat = ShaderMaterial.new()
				mat.shader = LUMIERE
				mat.set_shader_parameter("fibre", commande.get_shader_parameter("fibre"))
				mat.set_shader_parameter("teinte", source.albedo_color)
				if partie.name == "Fibres":
					# Sur les mèches subpixel, éviter les éclats de lumière ponctuels.
					var moyen := Color("675145") if said else Color("794425")
					mat.set_shader_parameter("teinte", source.albedo_color.lerp(moyen, .49))
					mat.set_shader_parameter("meches", true)
				if partie.name == "ChevelureV5":
					mat.set_shader_parameter("cheveux", true)
				if partie.name == "Visage":
					visage = mat
					mat.set_shader_parameter("yeux", .29295 if said else .319725)
				if partie.name == "Habit":
					mat.set_shader_parameter("habit", true)
				if partie.name in ["Costume", "Manche"]:
					mat.set_shader_parameter("fibre", commande.get_shader_parameter("fibre"))
					mat.set_shader_parameter("trame", true)
					mat.set_shader_parameter("marchand",said)
					flexibles.append(mat)
					mat.set_shader_parameter("poignet", .118 if partie.name == "Manche" else 0.)
				if source.albedo_texture:
					mat.set_shader_parameter("motif", source.albedo_texture)
					mat.set_shader_parameter("peint", true)
				tissus[source] = mat
			partie.set_surface_override_material(i, tissus[source])
	installer_ombre()
	siege.add_child(self)

func _process(_delta):
	if not silhouette.is_visible_in_tree():
		return
	var camera = get_viewport().get_camera_3d()
	if camera == null:
		return
	var distance2 = camera.global_position.distance_squared_to(global_position)
	var proche = distance2 < (144.0 if visible else 121.0)
	if proche != visible or (proche and silhouette.layers != 0):
		visible = proche
		silhouette.layers = 0 if proche else couches
	if not proche:
		premier_regard = true
		return
	var r: Vector4 = geste.get_shader_parameter("replique")
	var t = Time.get_ticks_msec() * 0.001 + phase
	# Le marchand suit le client du regard, sans se retourner derrière lui.
	var cible := to_local(camera.global_position)
	var direction := clampf(atan2(cible.x, maxf(.2,cible.z)), -.42, .42)
	direction *= smoothstep(.1, .95, cible.z) * (1.0 - smoothstep(4., 7., sqrt(distance2)))
	attention = direction if premier_regard else lerpf(attention, direction, 1.0-exp(-4.2*_delta))
	premier_regard = false
	# Chaque réplique agit sur la mâchoire, les commissures et les sourcils.
	var intention := clampf(r.z * 1.65 + absf(r.x)*1.8, 0., 1.)
	var refus := smoothstep(.0,.032,-r.x)
	var sourire := (0.32 if phase > 0. else .055) + .58*intention - refus*1.22
	var syllabe := intention*(.44 + .34*sin(t*16.2) + .19*sin(t*25.1))
	var cycle := fposmod(t, 4.81 if phase > 0. else 5.29)
	var paupiere := 1. - smoothstep(.016,.117,absf(cycle-2.45))
	var levee := clampf(r.z + 2.4*absf(r.y),0.,1.) - .85*refus
	visage.set_shader_parameter("expression",Vector4(sourire,syllabe,levee,paupiere))
	var ecoute := .038 if phase > 0. else -.031
	tete.rotation = Vector3(r.x + 0.042, attention - .74*r.y + .012*sin(t*1.38), ecoute+.012*sin(t*.71)-.085*r.x)
	bras.rotation = Vector3(-r.z, -r.w, 0.0)
	var angles := Vector2(r.z,r.w)
	if angles != derniere_pose:
		derniere_pose = angles
		ombre.set_shader_parameter("geste",angles)
		for mat in flexibles:
			mat.set_shader_parameter("geste",angles)

# Le plateau des deux comptoirs est à 1,084 m. L'ombre reste sur le bois.
func installer_ombre():
	var plaque := MeshInstance3D.new()
	var surface := PlaneMesh.new()
	surface.size = Vector2(.76,.284)
	plaque.mesh = surface
	plaque.position = Vector3(0,1.087,.462)
	plaque.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ombre = ShaderMaterial.new()
	ombre.shader = preload("res://art/ports/aden/appui.gdshader")
	plaque.material_override = ombre
	add_child(plaque)
