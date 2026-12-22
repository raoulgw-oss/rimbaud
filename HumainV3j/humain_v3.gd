extends Node3D
## Atelier autonome. La même géométrie et les mêmes clips sont partagés.
const MODELE=preload("res://atelier.glb")
static var pigment:ShaderMaterial
var squelette:Skeleton3D
var lecteur:AnimationPlayer
var largeur:float
var morceaux:Array[MeshInstance3D]=[]
var pose:StringName=&"repos"
var instant=0.
var lecture=true

func _ready():
 var instance=MODELE.instantiate()
 add_child(instance)
 squelette=instance.find_children("*","Skeleton3D",true,false)[0]
 lecteur=instance.get_node("AnimationPlayer")
 lecteur.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
 if not pigment:
  pigment=ShaderMaterial.new()
  pigment.shader=preload("res://pigment.gdshader")
 for m in instance.find_children("*","MeshInstance3D",true,false):
  m.material_override=pigment
  morceaux.append(m)
 configurer_pilosite(true,false)
 choisir_peau(couleur_peau)
 ajuster(largeur)
 echantillon(&"repos",0.)

func ajuster(volume:float):
 largeur=clampf(volume,0.,1.)
 for m in morceaux:
  var id=m.find_blend_shape_by_name("Fort")
  assert(id>=0)
  m.set_blend_shape_value(id,largeur)

func echantillon(clip:StringName,t:float):
 pose=clip
 instant=fposmod(t,lecteur.get_animation(clip).length)
 if lecteur.current_animation!=pose:lecteur.play(pose)
 squelette.reset_bone_poses()
 lecteur.seek(instant,true)
 # Reprendre à chaque fois la pose du clip, sans accumuler la correction.
 if clip==&"repos":
  incliner("spine_03",Vector3.FORWARD,-2.1)
  incliner("spine_03",Vector3.UP,-4.)
  incliner("head",Vector3.UP,7.)
  incliner("head",Vector3.FORWARD,5.6)
  incliner("head",Vector3.RIGHT,2.)
 for cote in [-1,1]:
  var suffixe="_l" if cote==1 else "_r"
  for detail in [["upperarm",lerpf(-7.,-15.5,largeur)-1.2*cote],["thigh",4.4],["foot",-4.4]]:
   var id=squelette.find_bone(detail[0]+suffixe)
   var tr=squelette.get_bone_global_pose(id)
   tr.basis=Basis(Vector3.FORWARD,deg_to_rad(cote*detail[1]))*tr.basis
   squelette.set_bone_global_pose(id,tr)
  var coude=squelette.find_bone("lowerarm"+suffixe)
  var bras=squelette.get_bone_global_pose(coude)
  bras.basis=Basis(Vector3.RIGHT,deg_to_rad((18.+8.*cote) if clip==&"repos" else 16.))*bras.basis
  squelette.set_bone_global_pose(coude,bras)

  incliner("hand"+suffixe,Vector3.RIGHT,2.-2.*cote)
  incliner("hand"+suffixe,Vector3.UP,-25.*cote+1.)
  incliner("thumb_01"+suffixe,Vector3.RIGHT,32.+2.*cote)
  incliner("thumb_01"+suffixe,Vector3.FORWARD,-13.*cote)
  incliner("thumb_02"+suffixe,Vector3.FORWARD,-14.5*cote)
  for doigt in [["index",7.,-.6],["middle",11.,0.],["ring",15.,.35],["pinky",18.,1.4]]:
   incliner(doigt[0]+"_01"+suffixe,Vector3.RIGHT,doigt[2])
   incliner(doigt[0]+"_01"+suffixe,Vector3.FORWARD,cote*doigt[1]*.45)
   incliner(doigt[0]+"_02"+suffixe,Vector3.FORWARD,cote*doigt[1])
   incliner(doigt[0]+"_03"+suffixe,Vector3.FORWARD,cote*doigt[1]*.45)

func incliner(nom:String,axe:Vector3,degres:float):
 var id=squelette.find_bone(nom)
 assert(id>=0)
 var tr=squelette.get_bone_global_pose(id)
 tr.basis=Basis(axe,deg_to_rad(degres))*tr.basis
 squelette.set_bone_global_pose(id,tr)

func _process(dt):
 if lecture:echantillon(pose,instant+dt)

func configurer_pilosite(coiffure:bool, moustache:bool):
 var trouves=0
 for m in morceaux:
  if m.name=="Cheveux":
   m.visible=coiffure
   trouves+=1
  if m.name=="Moustache":
   m.visible=moustache
   trouves+=1
 assert(trouves==2)

func visage_b(actif:bool):
 var nombre=0
 for m in morceaux:
  var id=m.find_blend_shape_by_name("VisageB")
  if id>=0:
   m.set_blend_shape_value(id,1. if actif else 0.)
   nombre+=1
 assert(nombre==4)

# Couleur sRGB de référence du patron, sans éclairage.
const PEAU_BASE=Color("ac8278")
var couleur_peau:Color=PEAU_BASE
static var peaux:Dictionary={}

func choisir_peau(teinte:Color):
 couleur_peau=Color(teinte.r,teinte.g,teinte.b).clamp()
 if not is_node_ready() and morceaux.is_empty():return
 var cle=couleur_peau.to_html(false)
 if not peaux.has(cle):
  var mat=pigment
  if cle!=PEAU_BASE.to_html(false):
   mat=pigment.duplicate()
   var ratio=Color(cle)/PEAU_BASE
   mat.set_shader_parameter("teinte",Vector3(ratio.r,ratio.g,ratio.b))
  peaux[cle]=mat
 var trouve=false
 for m in morceaux:
  if m.name.begins_with("Humain"):
   m.material_override=peaux[cle]
   trouve=true
 assert(trouve)
