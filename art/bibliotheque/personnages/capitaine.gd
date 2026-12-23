extends Node3D
## Le port positionne cette racine, dont l'avant est -Z comme la caméra.
## La phase avance avec la distance parcourue. Aucun traitement autonome au repos.
const HUMAIN = "res://art/ports/aden/humain_v2.glb"
const TENUE = "res://art/bibliotheque/personnages/capitaine.res"
const DOS = "res://art/bibliotheque/personnages/capitaine_dos.res"
# Gardées par le personnage, pas par le script : elles partent avec lui.
var tenue:Mesh=load(TENUE)
var dos:Mesh=load(DOS)
var squelette:Skeleton3D
var corps:MeshInstance3D
var cycle:AnimationPlayer
static var pigment:ShaderMaterial
const MARCHE="res://art/bibliotheque/personnages/marche_v3.res"
const REPOS="res://art/bibliotheque/personnages/repos_v3.res"
var repos:Array[Transform3D]=[]
var dernier_poids:=-1.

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
 cycle=humain.get_node("AnimationPlayer")
 cycle.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
 var clips=AnimationLibrary.new()
 clips.add_animation("pas",load(MARCHE))
 clips.add_animation("attente",load(REPOS))
 cycle.add_animation_library("commun",clips)
 cycle.play("commun/attente")
 cycle.advance(0.)
 for i in squelette.get_bone_count():repos.append(squelette.get_bone_pose(i))
 cycle.play("commun/pas")
 cycle.pause()

func montrer_dos(camera:Camera3D) -> bool:
 if not camera:return false
 var v=camera.global_position-global_position
 var derriere=Vector2(v.x,v.z).normalized().dot(Vector2(global_basis.z.x,global_basis.z.z).normalized())
 return derriere>(.68 if corps.mesh==dos else .80) and camera.fov>34.

func avancer(phase:float,allure:float,camera:Camera3D):
 var cible=dos if montrer_dos(camera) else tenue
 if corps.mesh!=cible:corps.mesh=cible
 var poids=smoothstep(0.,1.,allure)
 if poids==0. and dernier_poids==0.:return
 dernier_poids=poids
 corps.set_instance_shader_parameter("geste",Vector4(sin(phase-.7),sin(2.*phase-.4),cos(.25*phase),sin(.5*phase))*poids)
 if poids>0.:cycle.seek(fposmod(phase/TAU,1.),true)
 if poids<1.:
  for i in squelette.get_bone_count():
   squelette.set_bone_pose(i,repos[i].interpolate_with(squelette.get_bone_pose(i),poids))
