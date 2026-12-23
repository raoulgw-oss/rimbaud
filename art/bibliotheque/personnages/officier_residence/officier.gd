extends Node3D
## Officier de la Résidence d'Aden. Debout, il respire, reporte son poids d'une jambe
## sur l'autre et se tourne vers qui lui parle. Le port garde sa place et son repère.
const TAILLE:=1.055
static var matiere:ShaderMaterial
var os:Skeleton3D
var morceaux:Array[MeshInstance3D]=[]
var pose:Array[Transform3D]=[]
var ids:Dictionary[String,int]={}
var temps:=0.
var regard:Variant
var cap_repos:=0.
var cap_connu:=false
var tete_cap:=0.
var tete_pente:=0.
var pivot:=0.
var parole:=0.
var en_parole:=false

## Une seule matière pour l'officier, Tolosa et l'interprète.
static func etoffe() -> ShaderMaterial:
 if matiere==null:
  matiere=ShaderMaterial.new()
  matiere.shader=preload("res://art/bibliotheque/personnages/officier_residence/officier.gdshader")
  matiere.set_shader_parameter("fibre",load("res://art/ports/aden/t1.png"))
  matiere.set_shader_parameter("visages",load("res://art/bibliotheque/personnages/quai_residence/visages.png"))
 return matiere

func _ready():
 etoffe()
 $Humain.scale=Vector3.ONE*TAILLE
 os=$Humain.find_children("*","Skeleton3D",true,false)[0]
 for m:MeshInstance3D in $Humain.find_children("*","MeshInstance3D",true,false):
  m.material_override=matiere
  m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  morceaux.append(m)
 for nom in ["pelvis","spine_01","spine_02","spine_03","neck_01","head","clavicle_l","clavicle_r"]:ids[nom]=os.find_bone(nom)
 poser_repos()
 for m in morceaux:preload("res://art/bibliotheque/personnages/souple.gd").poser(m,os)
 poser_ombre()
 _process(0.)

## Ombre douce au sol, dans l'axe du soleil peint du port. Elle ne tourne pas avec lui.
var ombre:MeshInstance3D
static var voile:ShaderMaterial
func poser_ombre():
 ombre=nappe_ombre()
 add_child(ombre)

static func nappe_ombre() -> MeshInstance3D:
 if voile==null:
  voile=ShaderMaterial.new()
  voile.shader=preload("res://art/bibliotheque/personnages/officier_residence/ombre.gdshader")
  voile.set_shader_parameter("silhouette",load("res://art/bibliotheque/personnages/officier_residence/ombre.png"))
 var plan:=PlaneMesh.new()
 plan.size=Vector2(1.27,4.5)
 plan.center_offset=Vector3(0.,0.,2.25)
 var o:=MeshInstance3D.new()
 o.mesh=plan
 o.material_override=voile
 o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return o

## Pose de repos du modèle commun, puis port militaire : épaules ouvertes,
## bras le long du corps, main gauche près du sabre.
func poser_repos():
 var lecteur:=$Humain.find_child("*AnimationPlayer*",true,false) as AnimationPlayer
 lecteur.play(&"repos")
 lecteur.advance(0.)
 lecteur.pause()
 incliner("spine_03",Vector3.RIGHT,-2.5)
 incliner("neck_01",Vector3.RIGHT,2.)
 for cote in [-1,1]:
  var s:="_l" if cote==1 else "_r"
  incliner("upperarm"+s,Vector3.FORWARD,cote*(-10. if cote==1 else -8.))
  incliner("thigh"+s,Vector3.FORWARD,cote*3.4)
  incliner("foot"+s,Vector3.FORWARD,-cote*3.4)
  incliner("lowerarm"+s,Vector3.RIGHT,36. if cote==1 else 33.)
  incliner("hand"+s,Vector3.UP,-24.*cote)
  incliner("thumb_01"+s,Vector3.RIGHT,30.)
  incliner("thumb_01"+s,Vector3.FORWARD,-13.*cote)
  for d in [["index",8.],["middle",12.],["ring",15.],["pinky",18.]]:
   incliner(d[0]+"_01"+s,Vector3.FORWARD,cote*d[1]*.6)
   incliner(d[0]+"_02"+s,Vector3.FORWARD,cote*d[1]*1.2)
   incliner(d[0]+"_03"+s,Vector3.FORWARD,cote*d[1]*.6)
 for i in os.get_bone_count():pose.append(os.get_bone_pose(i))
 lecteur.queue_free()

func incliner(nom:String,axe:Vector3,degres:float):
 var id:=os.find_bone(nom)
 var tr:=os.get_bone_global_pose(id)
 tr.basis=Basis(axe,deg_to_rad(degres))*tr.basis
 os.set_bone_global_pose(id,tr)

## Point du monde à regarder, ou null pour revenir à sa garde.
func regarder(point:Variant):
 regard=point

func parler(oui:bool):
 en_parole=oui

func _process(dt:float):
 if not is_visible_in_tree():return
 temps+=dt
 if not cap_connu:
  cap_repos=rotation.y
  cap_connu=true
 var voulu:=0.
 var pente:=0.
 if regard is Vector3:
  var v:Vector3=get_parent_node_3d().global_transform.affine_inverse()*(regard as Vector3)-position
  if Vector2(v.x,v.z).length()>.2:
   voulu=angle_difference(cap_repos,atan2(v.x,v.z))
   pente=clampf(-atan2(v.y-1.66,Vector2(v.x,v.z).length()),-.22,.22)
 # Le corps ne suit qu'au-delà de 30 degrés, la tête fait le reste.
 var corps:=signf(voulu)*maxf(0.,absf(voulu)-.52)
 var reste:=corps-pivot
 var vitesse:=clampf(reste*2.4,-1.5,1.5)
 pivot+=clampf(vitesse*dt,-absf(reste),absf(reste))
 rotation.y=cap_repos+pivot
 ombre.global_transform=place_ombre(global_position)
 var ronde:=.16*sin(temps*.21)*smoothstep(.3,.9,sin(temps*.13+1.)) if regard==null else 0.
 tete_cap=lerpf(tete_cap,clampf(voulu-pivot,-.85,.85)+ronde,1.-exp(-4.5*dt))
 tete_pente=lerpf(tete_pente,pente,1.-exp(-4.5*dt))
 parole=move_toward(parole,1. if en_parole else 0.,dt*3.)
 var souffle:=sin(temps*1.55)
 var appui:=sin(temps*.37)*.6+sin(temps*.23+1.3)*.4
 for nom in ids:os.set_bone_pose(ids[nom],pose[ids[nom]])
 var b:=ids["spine_03"]
 os.set_bone_pose_position(b,pose[b].origin+Vector3(0,.0026*souffle,.0016*souffle))
 for c in ["clavicle_l","clavicle_r"]:os.set_bone_pose_position(ids[c],pose[ids[c]].origin+Vector3(0,.0014*souffle,0))
 incliner("spine_01",Vector3.FORWARD,.55*appui)
 incliner("spine_03",Vector3.UP,rad_to_deg(tete_cap)*.16)
 incliner("neck_01",Vector3.UP,rad_to_deg(tete_cap)*.34)
 incliner("head",Vector3.UP,rad_to_deg(tete_cap)*.5)
 incliner("head",Vector3.RIGHT,rad_to_deg(tete_pente)+.5*souffle*.4+parole*(1.7*sin(temps*5.1)+1.1*sin(temps*8.3)))
 detail()

static func place_ombre(pied:Vector3) -> Transform3D:
 return Transform3D(Basis(Vector3.UP,atan2(-.93,-.61)),pied+Vector3.UP*.021)

## Plein détail de près. Au loin, les niveaux allégés du modèle prennent le relais.
func detail():
 var camera:=get_viewport().get_camera_3d()
 if camera==null:return
 var loin:=smoothstep(3.,8.,camera.global_position.distance_to(global_position)*tan(deg_to_rad(camera.fov*.5))/.52)
 for m in morceaux:m.lod_bias=lerpf(1.3,.45,loin)
