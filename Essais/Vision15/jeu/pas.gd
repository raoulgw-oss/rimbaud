extends "res://humain_v3.gd"
# Parcours témoin en mètres, avant local +Z. Un pas par demi-cycle.
var trajet=preload("res://foulee.gd").new(1.84,PI)
func sequence(t:float,origine_repos:float=0.):
 var p=trajet.phase(t)
 var intensite=minf(1.,trajet.amplitude/.32)*smoothstep(0.,1.,p)*(1.-smoothstep(trajet.pas,trajet.pas+1.,p)*trajet.raccord_frein(p))
 if intensite<1.:echantillon(&"repos",t+origine_repos)
 if intensite>0.:
  var base=[]
  if intensite<1.:
   for i in squelette.get_bone_count():base.append(squelette.get_bone_pose(i))
  echantillon(&"marche",(.1+p*.5)*lecteur.get_animation("marche").length)
  for i in base.size():squelette.set_bone_pose(i,base[i].interpolate_with(squelette.get_bone_pose(i),intensite))
  # Avancer le thorax au-dessus des hanches, sans entraîner le regard.
  # Le pas module la flexion. Le départ et le freinage utilisent le fondu du clip.
  var flexion=intensite*(3.2-.55*cos(TAU*p))
  incliner("spine_01",Vector3.RIGHT,flexion)
  incliner("neck_01",Vector3.RIGHT,-flexion)
  for cote in ["_l","_r"]:
   incliner("upperarm"+cote,Vector3.RIGHT,-.5*flexion)
   # Retard de flexion du coude. Déporter la manche quand la main longe la ceinture.
   var signe=1. if cote=="_l" else -1.
   var cycle=.1+p*.5
   var ouverture=5.+2.*signe*cos(TAU*(cycle-.415))
   var marge=lerpf(ouverture,8.,smoothstep(trajet.pas,trajet.pas+.4,p)*trajet.raccord_frein(p))
   # Au pas court, la paume passe plus près de l’ourlet pendant le fondu du clip.
   marge+=3.2*(1.-smoothstep(.09,.27,trajet.amplitude))*(1.-largeur)
   incliner("lowerarm"+cote,Vector3.RIGHT,intensite*(1.5-5.*signe*cos(TAU*(cycle-.17))))
   incliner("upperarm"+cote,Vector3.FORWARD,-signe*intensite*lerpf(1.,.65,largeur)*marge)
 trajet.appliquer(self,t,largeur)
 # Au premier transfert, laisser passer le pan soulevé par la cuisse.
 if p>0. and p<.82 and get_script().resource_path=="res://pas.gd":
  var degagement=smoothstep(.15,.43,p)*(1.-smoothstep(.48,.82,p))
  degagement*=smoothstep(.10,.22,trajet.amplitude)
  incliner("upperarm_l",Vector3.FORWARD,-.8*degagement*(1.-largeur))

 if bottines:plisser()

# Calcul local au pied. Le tibia est son parent direct.
var bottines:MeshInstance3D
var reperes=[]
func initialiser_plis(m):
 bottines=m
 for cote in ["_l","_r"]:
  var j=squelette.find_bone("calf"+cote)
  var p=squelette.find_bone("foot"+cote)
  assert(squelette.get_bone_parent(p)==j)
  var axe=squelette.get_bone_global_rest(j).basis.inverse()*Vector3.UP
  reperes.append([p,axe,squelette.get_bone_global_rest(p).basis])

func compression(r)->float:
 var haut:Vector3=r[2]*(squelette.get_bone_pose(r[0]).basis.inverse()*r[1])
 return smoothstep(4.,24.,rad_to_deg(atan2(haut.z,haut.y)))

func plisser():
 var c=Vector2(compression(reperes[0]),compression(reperes[1]))
 bottines.set_instance_shader_parameter("compression",c)

static var cuir:ShaderMaterial
func _ready():
 super()
 if get_script().resource_path!="res://pas.gd":return
 for m in morceaux:
  if m.name=="Bas":
   m.mesh=preload("res://bas38.res")
   if not cuir:
    cuir=ShaderMaterial.new()
    cuir.shader=preload("res://cuir38.gdshader")
   m.material_override=cuir
   initialiser_plis(m)
   m.set_blend_shape_value(m.find_blend_shape_by_name("Fort"),largeur)
  elif m.name=="Tunique":
   m.mesh=preload("res://tunique35.res")
   m.set_blend_shape_value(m.find_blend_shape_by_name("Fort"),largeur)
