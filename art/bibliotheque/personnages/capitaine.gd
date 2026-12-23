extends Node3D
## Le capitaine du joueur, le même dans tous les ports.
## Le port place cette racine, dont l'avant est -Z comme la caméra, puis appelle marcher().
const HUMAIN = "res://art/ports/aden/humain_v2.glb"
const TENUE = "res://art/bibliotheque/personnages/capitaine.res"
const DOS = "res://art/bibliotheque/personnages/capitaine_dos.res"
const REPOS="res://art/bibliotheque/personnages/repos_v3.res"
const ALLURES="res://art/bibliotheque/personnages/allures.res"
# Vitesse au-dessus de laquelle il change d'allure, en m/s pour un corps à l'échelle 1.
const TROT=2.35
const COURSE=3.02
const SOUFFLE=3.8

# Gardées par le personnage, pas par le script : elles partent avec lui.
var tenue:Mesh=load(TENUE)
var dos:Mesh=load(DOS)
var squelette:Skeleton3D
var corps:MeshInstance3D
var cycle:AnimationPlayer
static var pigment:ShaderMaterial

var phase:=0.          # en cycles de deux pas, 0 quand le pied gauche passe devant le droit
var poids:=0.          # 0 au repos, 1 en marche
var vitesse:=0.
var allure:=&"marche"
var precedente:=&"marche"
var fondu:=1.
var souffle:=0.
var cuisses:Array[int]=[]

func _ready():
 var humain=load(HUMAIN).instantiate()
 humain.rotation.y=PI
 add_child(humain)
 squelette=humain.find_children("*","Skeleton3D",true,false)[0]
 corps=squelette.get_node("Corps")
 corps.mesh=tenue
 if pigment==null:
  pigment=ShaderMaterial.new()
  pigment.shader=preload("res://art/bibliotheque/personnages/capitaine.gdshader")
 corps.material_override=pigment
 corps.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 corps.extra_cull_margin=.4
 for os in ["thigh_l","calf_l","thigh_r","calf_r"]:cuisses.append(squelette.find_bone(os))
 cycle=humain.get_node("AnimationPlayer")
 cycle.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
 cycle.add_animation_library("allures",load(ALLURES))
 var attente=AnimationLibrary.new()
 attente.add_animation("attente",load(REPOS))
 cycle.add_animation_library("commun",attente)
 poser()

func montrer_dos(camera:Camera3D) -> bool:
 if not camera:return false
 var v=camera.global_position-global_position
 var derriere=Vector2(v.x,v.z).normalized().dot(Vector2(global_basis.z.x,global_basis.z.z).normalized())
 return derriere>(.68 if corps.mesh==dos else .80) and camera.fov>34.

## À chaque image. `metres` : chemin parcouru depuis l'image précédente.
func marcher(dt:float,metres:float,arriere:bool,camera:Camera3D):
 var cible=dos if montrer_dos(camera) else tenue
 if corps.mesh!=cible:corps.mesh=cible
 var taille=global_basis.get_scale().x
 var avance=metres>.0005
 if avance:vitesse=lerpf(vitesse,metres/maxf(dt,.001)/taille,1.-exp(-10.*dt)) if poids>.05 else metres/maxf(dt,.001)/taille
 if avance and poids==0.:
  # Partir pieds joints : c'est la pose de passage de toutes les allures.
  phase=0.
  changer(allure_pour(vitesse,arriere),true)
 poids=move_toward(poids,1. if avance else 0.,dt*(6. if avance else 4.5))
 if avance:changer(allure_pour(vitesse,arriere))
 fondu=minf(1.,fondu+dt*4.)
 phase=fposmod(phase+metres*(-1. if arriere else 1.)/(foulee(allure)*taille),1.)
 souffle=fposmod(souffle+dt/SOUFFLE,1.)
 poser()

## Pose précise pour les bancs d'essai : phase en radians, poids de 0 à 1.
func avancer(angle:float,part:float,camera:Camera3D):
 var cible=dos if montrer_dos(camera) else tenue
 if corps.mesh!=cible:corps.mesh=cible
 phase=fposmod(angle/TAU,1.)
 poids=part
 poser()

func allure_pour(v:float,arriere:bool)->StringName:
 if arriere:return &"marche"
 # Une marge évite d'hésiter entre deux allures.
 if v>COURSE-(.15 if allure==&"course" else 0.):return &"course"
 if v>TROT-(.15 if allure==&"trot" or allure==&"course" else 0.):return &"trot"
 return &"marche"

func changer(nom:StringName,tout_de_suite:=false):
 if nom==allure:return
 precedente=allure
 allure=nom
 fondu=1. if tout_de_suite else 0.

func foulee(nom:StringName)->float:
 return cycle.get_animation("allures/"+nom).get_meta("foulee")

func prendre(clip:String,t:float):
 cycle.play(clip)
 cycle.seek(t,true)

func fondre(clip:String,t:float,part:float):
 var avant:Array[Transform3D]=[]
 for i in squelette.get_bone_count():avant.append(squelette.get_bone_pose(i))
 prendre(clip,t)
 for i in avant.size():squelette.set_bone_pose(i,avant[i].interpolate_with(squelette.get_bone_pose(i),part))

func poser():
 var p=smoothstep(0.,1.,poids)
 if p<1.:prendre("commun/attente",souffle)
 if p>0.:
  if p<1.:fondre("allures/"+allure,phase,p)
  elif fondu<1.:
   prendre("allures/"+precedente,phase)
   fondre("allures/"+allure,phase,smoothstep(0.,1.,fondu))
  else:prendre("allures/"+allure,phase)
 var t=phase*TAU
 corps.set_instance_shader_parameter("geste",Vector4(sin(t-.7),sin(2.*t-.4),cos(t),sin(t))*p)
 pousser_futa()

## Donne à la matière la place des cuisses : la futa s'écarte au lieu d'être traversée.
func pousser_futa():
 var p=cuisses.map(func(i):return squelette.get_bone_global_pose(i).origin)
 corps.material_override.set_shader_parameter("hanches",PackedVector3Array([p[0],p[2]]))
 corps.material_override.set_shader_parameter("genoux",PackedVector3Array([p[1],p[3]]))

## Part de pénombre autour de lui : 0 dehors, 1 dans une pièce. Le port la donne à chaque image.
var _penombre:=0.
func ombrer(part:float, dt:float):
 var voulu:=lerpf(_penombre,part,1.-exp(-3.*dt))
 if absf(voulu-_penombre)<.002:return
 _penombre=voulu
 pigment.set_shader_parameter("penombre",voulu)
