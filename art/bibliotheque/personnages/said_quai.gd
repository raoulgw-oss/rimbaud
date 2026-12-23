extends RefCounted
const Objet=preload("res://art/bibliotheque/objets/objet.gd")
const Detail=preload("res://art/bibliotheque/personnages/detail.gd")
var tete:Node3D
var bras:Skeleton3D
var elements:Array[MeshInstance3D]=[]
var precedent:=-1.
var epaule:int
var coude:int

func _init(proche_said:Node3D,modele_said:Node3D):
 # Réemploi des étoffes et des couleurs de la version assise.
 var gilet=modele_said.find_child("Habit",true,false).duplicate()
 proche_said.add_child(gilet)
 var soie=gilet.get_surface_override_material(0).duplicate()
 soie.set_shader_parameter("quai",true)
 gilet.set_surface_override_material(0,soie)
 var bras_quai=Objet.scene(preload("res://art/ports/aden/said_quai.glb"))
 proche_said.add_child(bras_quai)
 var tissus={}
 for nom in ["Costume","Manche"]:
  var source=modele_said.find_child(nom,true,false)
  for i in source.mesh.get_surface_count():
   var cle=source.mesh.surface_get_material(i).resource_name
   if not tissus.has(cle):tissus[cle]=source.get_surface_override_material(i)
 for partie in bras_quai.find_children("*","MeshInstance3D",true,false):
  partie.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  for i in partie.mesh.get_surface_count():
   var habit=tissus[partie.mesh.surface_get_material(i).resource_name].duplicate()
   habit.set_shader_parameter("articule",true)
   habit.set_shader_parameter("poignet",0.)
   habit.set_shader_parameter("geste",Vector2.ZERO)
   partie.set_surface_override_material(i,habit)
 var tete_said=modele_said.tete.duplicate()
 tete_said.name="TeteQuai"
 tete_said.position=Vector3(0.,1.495,.056)
 tete_said.rotation=Vector3(.045,0.,0.)
 proche_said.add_child(tete_said)
 for morceau in tete_said.get_children():
  if morceau.name=="Visage":
   var peau=morceau.get_surface_override_material(0).duplicate()
   peau.set_shader_parameter("expression",Vector4(.27,0.,0.,0.))
   morceau.set_surface_override_material(0,peau)
  elif morceau.name=="Fibres":
   # La barbe du quai ne doit pas recevoir les répliques du comptoir.
   for i in morceau.mesh.get_surface_count():
    var barbe=morceau.get_surface_override_material(i).duplicate()
    barbe.set_shader_parameter("expression",Vector4(.27,0.,0.,0.))
    morceau.set_surface_override_material(i,barbe)
 tete=tete_said
 bras=bras_quai.find_children("*","Skeleton3D",true,false)[0]
 epaule=bras.find_bone("upperarm_r")
 coude=bras.find_bone("lowerarm_r")
 for partie in proche_said.find_children("*","MeshInstance3D",true,false):
  elements.append(partie)

func actualiser(camera:Camera3D,temps:float):
 var direction=tete.get_parent().to_local(camera.global_position)
 tete.rotation.y=.035*sin(temps*.79)+.48*clampf(atan2(direction.x,maxf(.2,direction.z)),-.6,.6)
 # L'épaule respire sans détacher la paume de la poitrine.
 var souffle=Vector3.UP*(.0015*sin(temps*1.41))
 bras.set_bone_pose_position(epaule,bras.get_bone_rest(epaule).origin+souffle)
 bras.set_bone_pose_position(coude,bras.get_bone_rest(coude).origin-souffle)
 var biais=Detail.biais(camera,tete.global_position,.19,1.8,4.)
 if absf(biais-precedent)>.005 or (biais==1. and precedent!=1.):
  for element in elements:
   element.lod_bias=biais*(.68 if element.name=="ManchesQuai" else 1.)
  precedent=biais
