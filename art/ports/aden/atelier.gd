extends Node3D
const ECLAIRAGE = preload("res://art/ports/aden/rendu.gdshader")
var tete:Node3D
var plume:Node3D
var visage:ShaderMaterial
var pesee:bool
var attention=Vector2.ZERO
var humain
var details:Array[MeshInstance3D]=[]
var dernier_biais=1.0

func installer(parent:Node3D, source:PackedScene, role:String):
	var modele=source.instantiate()
	var arthur=role in ["quai","pesee"]
	pesee=role=="pesee"
	add_child(modele)
	if arthur:
		tete=modele.find_child("Tete",true,false)
		plume=modele.find_child("Plume",true,false)
		modele.find_child("Quai",true,false).visible=not pesee
		modele.find_child("Ecriture",true,false).visible=pesee
		plume.visible=pesee
	var materiaux={}
	for obj in modele.find_children("*","MeshInstance3D",true,false):
		obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		obj.visibility_range_end=20.0
		if arthur and RenderingServer.get_current_rendering_method()=="gl_compatibility":
			details.append(obj)
		for i in obj.mesh.get_surface_count():
			var base=obj.mesh.surface_get_material(i)
			var cle=str(base.get_instance_id())+str(obj.get_parent()==tete)
			if not materiaux.has(cle):
				var mat=ShaderMaterial.new()
				mat.shader=preload("res://art/ports/aden/arthur.gdshader") if arthur else ECLAIRAGE
				if not arthur:mat.set_shader_parameter("projection",preload("res://art/ports/aden/lumiere.res"))
				if arthur:
					mat.set_shader_parameter("chevelure",obj.get_parent()==tete)
					mat.set_shader_parameter("peau_main",base.resource_name=="c78a64")
				mat.set_shader_parameter("fibre",preload("res://art/ports/aden/t1.png"))
				mat.set_shader_parameter("couleur",base.albedo_color)
				mat.set_shader_parameter("meuble",not arthur)
				if role=="echoppe" and base.resource_name in ["@Said","f8ca77","cd9145","91461e"]:
					mat.set_shader_parameter("poudres",true)
				if base.albedo_texture:
					mat.set_shader_parameter("peint",true)
					mat.set_shader_parameter("toile",base.albedo_texture)
					if obj.get_parent()==tete:
						visage=mat
						mat.set_shader_parameter("tete",true)
				materiaux[cle]=mat
			obj.set_surface_override_material(i,materiaux[cle])
	if arthur:
		humain=preload("res://art/ports/aden/base_humaine.gd").new()
		humain.installer(self,pesee)
	parent.add_child(self)
	set_process(arthur)

func _process(_delta):
	if not is_visible_in_tree():return
	if not details.is_empty():actualiser_detail()
	var t=Time.get_ticks_msec()*.001
	var releve=smoothstep(.68,.98,sin(t*.84)) if pesee else 0.
	tete.rotation=Vector3((.40-.30*releve if pesee else .025)+.012*sin(t*1.71),.054*sin(t*.73)-.095*releve,-.024)
	tete.rotation+=Vector3(attention.y,attention.x,0.)
	if visage:visage.set_shader_parameter("regard",1.-smoothstep(.014,.122,abs(fposmod(t,4.87)-2.36)))
	if pesee:
		plume.position.x=-.181+(.013*sin(t*2.7)+.004*sin(t*20.))*(1.-releve)
		plume.rotation.x=-.052*releve+.007*sin(t*16.)

# Le seuil dépend de la taille à l'écran. Conserver les détails en gros
# plan et au zoom, même au bord du champ. Les mains V2 restent intactes.
func actualiser_detail():
	var camera=get_viewport().get_camera_3d()
	if camera==null:return
	var biais=1.0
	if camera.projection==Camera3D.PROJECTION_PERSPECTIVE:
		var vue=camera.get_camera_transform()
		var profondeur=vue.basis.z.dot(vue.origin-tete.global_position)
		var hauteur=get_viewport().get_visible_rect().size.y
		var focale=camera.get_camera_projection()[1].y
		# Équivalent 720p, champ vertical de 45°. Aucun changement avant 3 m.
		var distance=profondeur*720.0/(maxf(1.,hauteur*focale)*tan(PI/8.))
		biais=lerpf(1.,.43,smoothstep(3.,5.,distance))
	if biais==dernier_biais:return
	if biais!=1. and absf(biais-dernier_biais)<.005:return
	for element in details:element.lod_bias=biais
	dernier_biais=biais
