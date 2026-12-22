extends RefCounted
# Modèle maître commun. La tenue d'expédition découvre les avant-bras.
const MODELE=preload("res://art/ports/aden/humain_v2.glb")
const CYCLE=1.28
static var manches: ArrayMesh
var os:Skeleton3D
var lecteur:AnimationPlayer
var corps:MeshInstance3D
var ancrages={}
var coudes=[]
var direction=[]
var bottes=[]
var haut=[]
var bassin:Vector3
var phase_precedente=-1.

static func decoupe(source:ArrayMesh)->ArrayMesh:
 if manches!=null:return manches
 var a=source.surface_get_arrays(0)
 var sommets:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
 var indices:PackedInt32Array=a[Mesh.ARRAY_INDEX]
 var visibles=PackedInt32Array()
 # Coupe perpendiculaire à l'humérus, cachée sous les manches retroussées.
 for i in range(0,indices.size(),3):
  var p=sommets[indices[i]]
  if p.y>.69 and absf(p.x)>.19 and absf(p.x)-p.y>-.965:
   visibles.append(indices[i])
   visibles.append(indices[i+1])
   visibles.append(indices[i+2])
 a[Mesh.ARRAY_INDEX]=visibles
 manches=ArrayMesh.new()
 manches.blend_shape_mode=source.blend_shape_mode
 for i in source.get_blend_shape_count():manches.add_blend_shape(source.get_blend_shape_name(i))
 manches.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,source.surface_get_blend_shape_arrays(0))
 return manches

func installer(parent:Node3D, comptoir:bool):
 var humain=MODELE.instantiate()
 humain.name="BaseV2"
 parent.add_child(humain)
 os=humain.find_children("*","Skeleton3D",true,false)[0]
 lecteur=humain.get_node("AnimationPlayer")
 corps=os.get_node("Corps")
 corps.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 corps.visibility_range_end=20.
 corps.extra_cull_margin=.75
 for n in os.get_bone_count():ancrages[os.get_bone_name(n)]=n
 lecteur.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
 lecteur.play("marche")
 lecteur.pause()
 corps.visible=not comptoir
 if comptoir:
  # Conserver la pose de travail avec sa plume et ses appuis spécifiques.
  lecteur.stop()
  os.reset_bone_poses()
  # Le costume et les accessoires conservent leurs pivots de création.
  fixer(parent.tete,"head")
  fixer(parent.plume,"hand_r")
  fixer(parent.get_child(0).find_child("Ecriture",true,false),"spine_03")
  return
 corps.mesh=decoupe(corps.mesh)
 var tenue=parent.get_child(0).find_child("MeshQuai",true,false)
 for k in tenue.mesh.get_surface_count():
  if tenue.mesh.surface_get_material(k).resource_name=="c78a64":
   corps.material_override=tenue.get_surface_override_material(k).duplicate()
   corps.material_override.set_shader_parameter("partie",5)
   var masque=corps.material_override.duplicate()
   masque.set_shader_parameter("partie",2)
   tenue.set_surface_override_material(k,masque)
 parent.ready.connect(repos,CONNECT_ONE_SHOT)

func fixer(piece:Node3D,nom:String):
 var attache=BoneAttachment3D.new()
 os.add_child(attache)
 attache.bone_name=nom
 var correction=Node3D.new()
 correction.transform=os.get_bone_global_rest(ancrages[nom]).affine_inverse()
 attache.add_child(correction)
 piece.owner=null
 for enfant in piece.find_children("*","",true,false):enfant.owner=null
 piece.reparent(correction,false)

func repos():
 phase_precedente=-1.
 echantillon(0.)
 ajuster(0.,0.,0.,0.,0.,0.)

func point(n:String)->Vector3:
 return os.get_bone_global_pose(ancrages[n]).origin

func echantillon(phase:float):
 if phase_precedente==phase:return
 phase_precedente=phase
 # La piste ne réécrit pas les translations constantes des coudes.
 for cle in ["lowerarm_l","lowerarm_r"]:os.reset_bone_pose(ancrages[cle])
 lecteur.seek(phase*lecteur.current_animation_length,true)
 lecteur.advance(0.)
 os.force_update_all_bone_transforms()
 bassin=point("pelvis")
 coudes.clear()
 direction.clear()
 bottes.clear()
 haut.clear()
 for suffixe in ["_r","_l"]:
  var coude=point("lowerarm"+suffixe)
  coudes.append(os.get_bone_global_pose(ancrages["lowerarm"+suffixe]))
  direction.append((point("hand"+suffixe)-coude).normalized())
  var cheville=point("foot"+suffixe)
  var axe=point("ball"+suffixe)-cheville
  bottes.append(Vector3(cheville.z,cheville.y-.0692,atan2(axe.y,axe.z)+.471))
  var b=coude-point("upperarm"+suffixe)
  haut.append(atan2(-b.z,-b.y))

func ajuster(bras:float,penche:float,torsion:float,poids:float,assis:float,flex:float):
 for i in 2:
  var sens=2.*i-1.
  var epaule=sens*bras-.16*assis+.074+.16*flex
  var axe=Vector3(sens*(.223 if i==0 else .255),1.382,.003)
  var ancre=axe+Vector3(0,-.249,.006).rotated(Vector3.RIGHT,epaule)
  ancre=ancre.rotated(Vector3.UP,-torsion)
  ancre=Vector3(0,.91,0)+(ancre-Vector3(0,.91,0)).rotated(Vector3.RIGHT,penche*(1.-.75*assis))
  var detente=Vector3(sens*.063,-1.,.27+.74*assis+.12*flex).normalized()
  var cible=direction[i] as Vector3
  cible=Vector3(sens*.098,cible.y,cible.z).normalized()
  var vers=detente.slerp(cible,poids*.82)
  var pose:Transform3D=coudes[i]
  var rotation=Quaternion(direction[i],vers)
  var id=ancrages["lowerarm_r" if i==0 else "lowerarm_l"]
  os.set_bone_global_pose(id,Transform3D(Basis(rotation)*pose.basis,ancre))
