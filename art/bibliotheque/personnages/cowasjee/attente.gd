extends Node3D
# Le port reste responsable du placement et du repère de dialogue.
static var pigment: ShaderMaterial

func _ready() -> void:
 set_process(false)
 if pigment == null:
  pigment = ShaderMaterial.new()
  pigment.shader = preload("res://art/bibliotheque/personnages/cowasjee/pigment.gdshader")
 for morceau in $Humain.find_children("*", "MeshInstance3D", true, false):
  morceau.material_override = pigment
  morceau.lod_bias = .62   # à 1,7 m, l'écart avec le modèle complet ne se voit pas
 var lecteur := $Humain.find_child("*AnimationPlayer*", true, false) as AnimationPlayer
 if not lecteur or not lecteur.has_animation(&"Attente"):
  push_error("Cowasjee — pose Attente introuvable")
  return
 lecteur.play(&"Attente")
 lecteur.advance(0.0)
 lecteur.pause()
 tete = $Humain.find_children("*","Skeleton3D",true,false)[0]
 os = tete.find_bone("head")
 initiale = tete.get_bone_pose_rotation(os)
 machoire=tete.find_bone("jaw")
 habit=$Humain.find_child("Corps",true,false)
 preload("res://art/bibliotheque/personnages/souple.gd").poser(habit,tete)

var machoire:int
var jeu = preload("res://art/bibliotheque/personnages/expression.gd").new()
var tete: Skeleton3D
var os: int
var initiale: Quaternion


func parler(oui:bool):
 jeu.en_parole=oui
 set_process(true)

var cible_regard: Variant
var cap_repos: Variant
var pivot_dialogue := false

func regarder(point:Variant):
 cible_regard=point
 set_process(true)
 suivre_regard()

func suivre_regard():
 jeu.cible=0.
 if pas!=null and not pivot_dialogue:return
 var but:Vector3
 if cible_regard is Vector3:
  if cap_repos==null:cap_repos=rotation.y
  but=cible_regard
  var v=to_local(but)
  if v.x*v.x+v.z*v.z<.0001:return
  jeu.cible=atan2(v.x,v.z)
  if absf(jeu.cible)<deg_to_rad(28.):return
 elif cap_repos!=null:
  var delta_cap=angle_difference(rotation.y,cap_repos)
  if absf(delta_cap)<.001:
   if pas==null:cap_repos=null
   return
  but=to_global(Basis(Vector3.UP,delta_cap)*Vector3.BACK)
 else:return
 if pas==null:demarrer(but,true)

func _process(dt:float):
 if not is_visible_in_tree():return
 if pas!=null:
  avancer_pas(dt)
 if cible_regard!=null or cap_repos!=null:suivre_regard()
 animer_visage(dt)

func avancer_pas(dt:float):
 # Le capitaine lui barre le chemin : il attend, les deux pieds au sol.
 var u=fposmod(pas.phase,1.)
 if not pivot_dialogue and pas.trajet==pas.marche and (u<.2 or u>.8) and Esquive.barre(global_position,global_basis.z):return
 var fini=pas.avancer(dt)
 var plis=Vector2.ZERO
 if not fini:
  for i in 2:
   var genou=tete.get_bone_global_pose(tete.find_bone("calf_l" if i==0 else "calf_r"))
   plis[i]=clampf(genou.origin.z-.045,0.,.245)
 habit.set_instance_shader_parameter("plis",plis)
 if fini:
  pas.queue_free()
  pas=null
  if suite!=null and not pivot_dialogue:
   var but:Vector3=suite
   suite=null
   demarrer(but,false)
   return
  if not pivot_dialogue:set_meta("cap",rotation.y if cap_repos==null else cap_repos)
  pivot_dialogue=false

func animer_visage(dt:float):
 var mouvement=jeu.avancer(dt)
 var parent=tete.get_bone_global_pose(tete.get_bone_parent(os)).basis.orthonormalized()
 tete.set_bone_pose_rotation(os,(parent.inverse()*mouvement*parent).get_rotation_quaternion()*initiale)
 if pas==null and not jeu.en_parole and jeu.voix==0. and absf(jeu.cible)<.0001 and absf(jeu.cap)<.0001:
  tete.set_bone_pose_rotation(os,initiale)
  set_process(false)
 tete.set_bone_pose_rotation(machoire,Quaternion(Vector3.RIGHT,.088*jeu.ouverture))

var habit:MeshInstance3D
var pas
const Esquive=preload("res://art/bibliotheque/personnages/esquive.gd")
var suite:Variant   # sa vraie destination, quand il contourne d'abord le capitaine

func aller_vers(but:Vector3):
 if pas!=null:return false
 cap_repos=null
 var etape=Esquive.detour(global_position,but)
 suite=but if etape!=but else null
 demarrer(etape,false)
 return true

func demarrer(but:Vector3,sur_place:bool):
 pivot_dialogue=sur_place
 pas=preload("res://art/bibliotheque/personnages/deplacement.gd").new()
 add_child(pas)
 pas.configurer(self,tete,but,true,sur_place)
 set_process(true)

func en_marche()->bool:
 return pas!=null

# Le marqueur de présence suit la marche. Seule la place fixe donne le cap final.
func regagner_place(place:Transform3D)->bool:
 if not aller_vers(place.origin):return false
 var axe=get_parent_node_3d().global_basis.inverse()*place.basis.z
 cap_repos=atan2(axe.x,axe.z)
 return true
