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
 var phase=instant/lecteur.get_animation(clip).length
 if clip==&"marche":
  # La prise commence par une pose de préparation. Raccorder les deux
  # poses de passage, sans faire traverser le ventre par les bras.
  var u=fposmod(phase+.75,1.)
  var duree=lecteur.get_animation(clip).length
  if u<.095 or u>.965:
   lecteur.seek(.965*duree,true)
   var avant=[]
   for i in squelette.get_bone_count():avant.append(squelette.get_bone_pose(i))
   lecteur.seek(.095*duree,true)
   var poids=fposmod(u-.965,1.)/.13
   for i in squelette.get_bone_count():
    squelette.set_bone_pose(i,avant[i].interpolate_with(squelette.get_bone_pose(i),poids))
  else:lecteur.seek(u*duree,true)
  lisser_bras(u)
 else:lecteur.seek(instant,true)
 # Reprendre à chaque fois la pose du clip, sans accumuler la correction.
 if clip==&"repos":
  incliner("spine_03",Vector3.FORWARD,-2.1)
  incliner("spine_03",Vector3.UP,-4.)
  incliner("head",Vector3.UP,7.)
  incliner("head",Vector3.FORWARD,5.6)
  incliner("head",Vector3.RIGHT,2.)
 if clip==&"marche":
  # Contre-rotation du buste et compensation partielle du regard.
  var torsion=2.7*cos(TAU*(phase-.055))-4.5*cos(TAU*(phase-.10))
  incliner("spine_03",Vector3.RIGHT,2.1+.5*sin(2.*TAU*phase))
  incliner("head",Vector3.RIGHT,-1.7)
  incliner("spine_03",Vector3.UP,torsion)
  incliner("spine_03",Vector3.FORWARD,1.35*sin(TAU*(phase-.075)))
  incliner("head",Vector3.UP,-.75*torsion)
  incliner("head",Vector3.RIGHT,.85*sin(2.*TAU*(phase-.09)))
 for cote in [-1,1]:
  var suffixe="_l" if cote==1 else "_r"
  for detail in [["upperarm",lerpf(-7.,-15.5,largeur)-1.2*cote],["thigh",4.4],["foot",-4.4]]:
   var id=squelette.find_bone(detail[0]+suffixe)
   var tr=squelette.get_bone_global_pose(id)
   tr.basis=Basis(Vector3.FORWARD,deg_to_rad(cote*detail[1]))*tr.basis
   squelette.set_bone_global_pose(id,tr)
  if clip==&"marche":
   # Le clip brut accompagne le pied du même côté. Recaler sur le pas de foulee.
   var opposition=-31.*cos(TAU*(phase-.066))
   incliner("upperarm"+suffixe,Vector3.RIGHT,14.5+cote*(7.5*cos(TAU*(phase-.035))+opposition)+.95*cos(2.*TAU*(phase-.02)))
  var coude=squelette.find_bone("lowerarm"+suffixe)
  var bras=squelette.get_bone_global_pose(coude)
  bras.basis=Basis(Vector3.RIGHT,deg_to_rad((18.+8.*cote) if clip==&"repos" else 15.-cote*3.2*cos(TAU*(phase-.14))))*bras.basis
  squelette.set_bone_global_pose(coude,bras)

  incliner("hand"+suffixe,Vector3.RIGHT,2.-2.*cote+(2.6*cote*sin(TAU*(phase-.12)) if clip==&"marche" else 0.))
  incliner("hand"+suffixe,Vector3.UP,-25.*cote+1.)
  incliner("thumb_01"+suffixe,Vector3.RIGHT,32.+2.*cote)
  incliner("thumb_01"+suffixe,Vector3.FORWARD,-13.*cote)
  incliner("thumb_02"+suffixe,Vector3.FORWARD,-14.5*cote)
  for doigt in [["index",7.,-.6],["middle",11.,0.],["ring",15.,.35],["pinky",18.,1.4]]:
   incliner(doigt[0]+"_01"+suffixe,Vector3.RIGHT,doigt[2])
   incliner(doigt[0]+"_01"+suffixe,Vector3.FORWARD,cote*doigt[1]*.45)
   incliner(doigt[0]+"_02"+suffixe,Vector3.FORWARD,cote*doigt[1])
   incliner(doigt[0]+"_03"+suffixe,Vector3.FORWARD,cote*doigt[1]*.45)

 if clip==&"marche":appuis(phase)

func incliner(nom:String,axe:Vector3,degres:float):
 var id=squelette.find_bone(nom)
 assert(id>=0)
 var tr=squelette.get_bone_global_pose(id)
 tr.basis=Basis(axe,deg_to_rad(degres))*tr.basis
 squelette.set_bone_global_pose(id,tr)

func _process(dt):
 var camera=get_viewport().get_camera_3d()
 if camera:regler_detail(camera)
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
   m.set_instance_shader_parameter("portrait_b", (2. if m.name=="Cheveux" else (3. if m.name=="Portrait" else 1.)) if actif else 0.)
   nombre+=1
 assert(nombre==5)

# Couleur sRGB de référence du patron, sans éclairage.
const PEAU_BASE=Color("bc876d")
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
# Un cycle = deux pas. Le pilote déplace la racine vers +Z.
const FOULEE=1.08
func appuis(p:float):
 var bassin=squelette.find_bone("pelvis")
 var tr=squelette.get_bone_global_pose(bassin)
 tr.origin.y=.851-.016*cos(2.*TAU*(p-.05))
 tr.origin.x=.026*sin(TAU*(p-.04))+.002*sin(3.*TAU*p)
 tr.basis=Basis(Vector3.FORWARD,deg_to_rad(1.6*sin(TAU*(p-.065))))*tr.basis
 squelette.set_bone_global_pose(bassin,tr)
 for s in [1,-1]:
  var u=fposmod(p+(.5 if s<0 else 0.),1.)
  var suffixe="_l" if s==1 else "_r"
  var hanche=squelette.find_bone("thigh"+suffixe)
  var genou=squelette.find_bone("calf"+suffixe)
  var pied=squelette.find_bone("foot"+suffixe)
  var repos=squelette.get_bone_global_rest(pied)
  var angle=deg_to_rad(-12.*(1.-smoothstep(0.,.115,u))+30.*smoothstep(.405,.64,u)-42.*smoothstep(.64,.965,u))
  var rot=Basis(Vector3.RIGHT,angle)
  var point_sol=Vector3(repos.origin.x,.003,-.03888 if angle<0 else .19408)
  var cible=Vector3(s*(.082+.017*largeur),repos.origin.y-.003,.282-FOULEE*u+FOULEE*smoothstep(.6,1.,u))
  cible+=point_sol-rot*(point_sol-repos.origin)-repos.origin
  var vol=clampf((u-.60)/.4,0.,1.)
  cible.y+=.053*pow(sin(PI*vol),2.)*(1.+.32*cos(PI*vol))
  cible.x+=s*.009*pow(sin(PI*vol),2.)
  placer_pied(s,cible,rot)

func placer_pied(s:int,cible:Vector3,rot:Basis,guidage:float=0.):
  var suffixe="_l" if s==1 else "_r"
  var hanche=squelette.find_bone("thigh"+suffixe)
  var genou=squelette.find_bone("calf"+suffixe)
  var pied=squelette.find_bone("foot"+suffixe)
  var repos=squelette.get_bone_global_rest(pied)
  var a=squelette.get_bone_global_pose(hanche).origin
  var l1=squelette.get_bone_rest(genou).origin.length()
  var l2=squelette.get_bone_rest(pied).origin.length()
  var d=clampf(a.distance_to(cible),.1,l1+l2-.001)
  var dir=(cible-a).normalized()
  var avance=(l1*l1-l2*l2+d*d)/(2.*d)
  var cap=atan2(rot.z.x,rot.z.z) if get_script().resource_path=="res://pas.gd" else 0.
  var pli=(Basis(Vector3.UP,cap)*Vector3(s*.10,0,1)).slide(dir).normalized()
  var b=a+dir*avance+pli*sqrt(maxf(0,l1*l1-avance*avance))
  # Sur le cercle des solutions du genou, limiter le déport latéral
  # dans le repère du pied, sans changer ni la cible ni sa rotation.
  if guidage>0.:
   var travers=rot.x.dot(b-cible)*s
   var rayon=sqrt(maxf(0,l1*l1-avance*avance))
   var correction=guidage*(.078+.105*tanh((travers-.011)/.011))
   pli=(Basis(Vector3.UP,cap)*Vector3(s*(.10-correction),0,1)).slide(dir).normalized()
   b=a+dir*avance+pli*rayon
  orienter(hanche,genou,b-a)
  orienter(genou,pied,cible-b)
  # Répartir le changement de cap autour de l’axe du tibia sans déplacer le pied.
  if absf(cap)>1.e-7:
   var jambe=squelette.get_bone_global_pose(genou)
   jambe.basis=Basis((b-cible).normalized(),cap)*jambe.basis
   squelette.set_bone_global_pose(genou,jambe)
  var f=squelette.get_bone_global_pose(pied)
  f.basis=rot*repos.basis
  squelette.set_bone_global_pose(pied,f)

func orienter(id:int,enfant:int,axe:Vector3):
 var t=squelette.get_bone_global_pose(id)
 var initial=squelette.get_bone_global_rest(id).basis
 var v=initial*squelette.get_bone_rest(enfant).origin
 t.basis=Basis(Quaternion(v.normalized(),axe.normalized()))*initial
 squelette.set_bone_global_pose(id,t)

# Biais du LOD natif par instance. Conserver la pleine définition au zoom.
var distance_detail := 0.
func regler_detail(camera:Camera3D):
 var loin=0.
 var correction=1.
 if camera and camera.projection==Camera3D.PROJECTION_PERSPECTIVE:
  var vue=camera.get_camera_transform()
  var profondeur=vue.basis.z.dot(vue.origin-global_position-Vector3.UP*.87)
  var focale=camera.get_camera_projection()[1].y
  var hauteur=camera.get_viewport().get_visible_rect().size.y
  var distance=profondeur*720./maxf(1.,hauteur*focale*tan(PI/8.))
  # Hystérésis dans la zone de transition. Compenser aussi la distance
  # utilisée par le moteur pendant une petite oscillation de la caméra.
  if distance<=2.5 or absf(distance-distance_detail)>.35:
   distance_detail=distance
  else:
   var marge=minf(.18,.02*distance)
   distance_detail=clampf(distance_detail,distance-marge,distance+marge)
   correction=distance/distance_detail
  loin=smoothstep(2.5,5.25,distance_detail)
 else:
  distance_detail=0.
 for m in morceaux:
  var cible=.38 if m.name in ["Cheveux","Tunique","Bas"] else .65
  if m.name=="Portrait":cible=1.
  m.lod_bias=correction*exp(lerpf(log(2.),log(cible),loin))

# Les pistes de bras du clip sont linéaires, avec une cassure au raccord.
# Construire une seule fois quatre courbes cycliques, sans toucher au clip partagé.
const NOEUDS_BRAS := 60
static var courbes_bras:Dictionary = {}

func rotation_bras(clip:Animation,piste:int,phase:float) -> Quaternion:
 var u := fposmod(phase,1.)
 if u>=.095 and u<=.965:
  return clip.rotation_track_interpolate(piste,u*clip.length)
 var debut := clip.rotation_track_interpolate(piste,.965*clip.length)
 var fin := clip.rotation_track_interpolate(piste,.095*clip.length)
 return debut.slerp(fin,fposmod(u-.965,1.)/.13)

func lisser_bras(phase:float):
 if courbes_bras.is_empty():
  var clip=lecteur.get_animation("marche")
  for piste in clip.get_track_count():
   if clip.track_get_type(piste)!=Animation.TYPE_ROTATION_3D:continue
   var nom=clip.track_get_path(piste).get_concatenated_subnames()
   if nom not in [&"upperarm_l",&"upperarm_r",&"lowerarm_l",&"lowerarm_r"]:continue
   var points:Array[Quaternion]=[]
   for i in NOEUDS_BRAS:
    var u=i/float(NOEUDS_BRAS)
    var r=rotation_bras(clip,piste,u)
    var avant=rotation_bras(clip,piste,u-1./NOEUDS_BRAS)
    var apres=rotation_bras(clip,piste,u+1./NOEUDS_BRAS)
    points.append(r.slerp(avant.slerp(apres,.5),.5).normalized())
   courbes_bras[nom]=points
  assert(courbes_bras.size()==4)
 var t=fposmod(phase,1.)*NOEUDS_BRAS
 var i=floori(t)
 for nom in courbes_bras:
  var q=courbes_bras[nom]
  var rot=q[i].spherical_cubic_interpolate(q[(i+1)%NOEUDS_BRAS],q[posmod(i-1,NOEUDS_BRAS)],q[(i+2)%NOEUDS_BRAS],t-i)
  squelette.set_bone_pose_rotation(squelette.find_bone(nom),rot.normalized())
