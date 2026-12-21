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

func installer(siege: MeshInstance3D, said: bool, commande: ShaderMaterial):
	silhouette = siege
	couches = siege.layers
	geste = commande
	phase = 2.4 if said else 0.0
	var modele = (SAID if said else BARDEY).instantiate()
	add_child(modele)
	tete = modele.find_child("Tete", true, false)
	bras = modele.find_child("Bras", true, false)
	var tissus = {}
	for partie in modele.find_children("*", "MeshInstance3D", true, false):
		partie.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if partie.name == "Fibres":
			partie.visibility_range_end = 1.85
			partie.visibility_range_end_margin = 0.1
		for i in partie.mesh.get_surface_count():
			var source = partie.mesh.surface_get_material(i)
			if not tissus.has(source):
				var mat = ShaderMaterial.new()
				mat.shader = LUMIERE
				mat.set_shader_parameter("teinte", source.albedo_color)
				if partie.name in ["Costume", "Manche"]:
					mat.set_shader_parameter("fibre", commande.get_shader_parameter("fibre"))
					mat.set_shader_parameter("trame", true)
				if source.albedo_texture:
					mat.set_shader_parameter("motif", source.albedo_texture)
					mat.set_shader_parameter("peint", true)
				tissus[source] = mat
			partie.set_surface_override_material(i, tissus[source])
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
		return
	var r: Vector4 = geste.get_shader_parameter("replique")
	var t = Time.get_ticks_msec() * 0.001 + phase
	tete.rotation = Vector3(r.x + 0.042, -r.y + 0.035 * sin(t * 1.38) + 0.023 * sin(t * 0.75), 0.0)
	bras.rotation = Vector3(-r.z, -r.w, 0.0)
