extends Node3D
const Objet=preload("res://art/bibliotheque/objets/objet.gd")
const Amarrage=preload("res://art/ports/aden/amarrage.gd")
const APPUI=Vector3(.76,1.,1.27)
const VITESSE=1.12
const EMPRISE=Rect2(-7.61,4.75,4.47,3.0)
var nombre:int
var betes=MultiMesh.new()
var peau:ShaderMaterial
var pistes:Array[Curve3D]=[]
var departs:Array[Transform3D]=[]
var horaires=PackedFloat32Array()
var duree=0.
var debut=0.
var surplus=PackedFloat32Array([0.,0.,0.,0.,0.,0.])
var dernier_pas=PackedFloat32Array([0.,0.,0.,0.,0.,0.])
var arrive=false
var porte:Node3D

# Trois voies côté boutiques. Même durée de traversée dans les deux sens.
const DEGAGEMENT=5.
var barriere:Node3D
var passages:Array[Curve2D]=[]

func preparer_passages():
 for voie in 3:
  var chemin=Curve2D.new()
  chemin.bake_interval=.08
  var z=4.1+voie*1.3
  var interieur=2.25+voie*.84
  chemin.add_point(Vector2(-40.,z))
  chemin.add_point(Vector2(-14.,z),Vector2.ZERO,Vector2(2.3,0))
  chemin.add_point(Vector2(-8.,interieur),Vector2(-2.3,0))
  chemin.add_point(Vector2(-2.7,interieur),Vector2.ZERO,Vector2(2.7,0))
  chemin.add_point(Vector2(5.,z),Vector2(-2.7,0))
  chemin.add_point(Vector2(40.,z))
  passages.append(chemin)

var contacts:MultiMeshInstance3D

static func contacts_lot(lot:MultiMeshInstance3D,support:Mesh,matiere:Material)->MultiMeshInstance3D:
 var ombres=MultiMesh.new()
 ombres.transform_format=MultiMesh.TRANSFORM_3D
 ombres.mesh=support
 ombres.instance_count=lot.multimesh.instance_count
 ombres.visible_instance_count=lot.multimesh.visible_instance_count
 var serie=Objet.serie(ombres,matiere)
 lot.add_child(serie)
 return serie

func installer(lot:MultiMeshInstance3D,n:int,immediat:bool,source:MultiMeshInstance3D):
 nombre=n
 preparer_passages()
 cloture()
 betes.transform_format=MultiMesh.TRANSFORM_3D
 betes.use_custom_data=true
 betes.use_colors=true
 betes.mesh=lot.multimesh.mesh
 betes.instance_count=n
 peau=lot.material_override.duplicate()
 peau.set_shader_parameter("debarquement",true)
 var groupe=Objet.serie(betes,peau)
 add_child(groupe)
 contacts=contacts_lot(groupe,source.multimesh.mesh,source.material_override)
 for i in n:
  betes.set_instance_color(i,Color.WHITE.darkened(.07*absf(sin(i))))
  var chemin=Curve3D.new()
  chemin.bake_interval=.04
  var pose=Transform3D.IDENTITY
  if not immediat:
   pose=global_transform.affine_inverse()*lot.global_transform*lot.multimesh.get_instance_transform(i)
   chemin.add_point(pose.origin)
   var axe=4.95
   var z=Amarrage.AXE
   var x=axe+signf(pose.origin.x-axe)*.49
   if i>=8:chemin.add_point(Vector3(x,.014,25.))
   chemin.add_point(Vector3(x,.014,maxf(z,pose.origin.z-.55) if i<8 else 23.))
   chemin.add_point(Vector3(4.,.014,z))
   chemin.add_point(Vector3(.87,.014,z),Vector3.ZERO,Vector3(-.55,0,0))
   chemin.add_point(Vector3(0,.014,z-.86),Vector3(0,0,.55))
   chemin.add_point(Vector3(.12*sin(i*2.),.014,18.))
   chemin.add_point(Vector3(.09*sin(i),.014,9.))
   chemin.add_point(Vector3(-.21,.014,7.55))
   chemin.add_point(Vector3(-.86,.014,6.66))
   chemin.add_point(Vector3(-1.8,.014,6.25))
  horaires.append(0.)
  if not immediat:
   # Le mouton situé côté passerelle sort en premier de chaque paire.
   # Espacer les passages au seuil, indépendamment de la longueur d’approche.
   var rang=(i^1) if i<8 and (i^1)<n else i
   horaires[i]=maxf(0.,3.55+rang*1.22+.081*sin(i*3.1)-(chemin.get_baked_length()-17.65)/VITESSE)
  chemin.add_point(Vector3(-3.35,.014,6.25))
  var col=floori(i/3.)
  var z=[5.53,6.97,6.25][i%3]+.087*sin(i*3.71)
  if i==9:z=6.25
  var fin=Vector3(-6.81+.975*col+.06*sin(2.*i),.014,z)
  chemin.add_point(fin)
  departs.append(pose)
  pistes.append(chemin)
 if immediat:terminer()
 else:avancer(0.,0.)

func terminer():
 if not arrive:avancer(60.,0.)

func avancer(dt:float,temps:float):
 peau.set_shader_parameter("instant",temps)
 if arrive:return
 duree+=dt
 if not barriere.visible and duree>=DEGAGEMENT:barriere.show()
 arrive=true
 for i in nombre:
  var chemin=pistes[i]
  var longueur=chemin.get_baked_length()
  var t=duree-horaires[i]
  var distance=clampf((t-.58)*VITESSE,0.,longueur)
  var p=chemin.sample_baked(distance)
  var axe=chemin.sample_baked(minf(distance+.34,longueur))-chemin.sample_baked(maxf(distance-.34,0.))
  var cap=lerp_angle(departs[i].basis.get_euler().y,atan2(axe.x,axe.z),smoothstep(0.,.62,t))
  var repos=smoothstep(longueur-.33,longueur,distance)
  cap=lerp_angle(cap,-PI*.5+.62*sin(i*2.31+.5),repos)
  if distance<longueur:arrive=false
  var pas=smoothstep(0.,.18,distance)*(1.-repos)
  betes.set_instance_custom_data(i,Color(fposmod(distance/.62+i*.27,1.),pas,0.,1.))
  p.y+=Amarrage.hauteur(p.x,p.z)
  var pose=Transform3D(Basis(Vector3.UP,cap),p)
  betes.set_instance_transform(i,pose)
  contacts.multimesh.set_instance_transform(i,pose.scaled_local(APPUI))
 if arrive:
  porte.show()
  pistes.clear()
  departs.clear()

func cloture():
 var bois=ShaderMaterial.new()
 bois.shader=preload("res://art/ports/aden/programmes.gd").obtenir("""shader_type spatial;
 render_mode unshaded;
 varying vec3 ton;
 varying vec2 bois;
 void vertex(){
  vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
  bool montant=length(MODEL_MATRIX[1].xyz)>.2;
  bois=montant?vec2(p.x+p.z,p.y):vec2(p.y,p.x+p.z);
  vec3 n=normalize(mat3(MODEL_MATRIX)*NORMAL);
  ton=COLOR.rgb*(.65+.5*max(0.,dot(n,normalize(vec3(.83,.64,.42)))))*(.58+.42*smoothstep(.0,.22,p.y));
 }
 void fragment(){
  float fil=bois.x*238.+1.6*sin(bois.y*6.+bois.x*40.);
  ALBEDO=ton*(1.+.11*sin(fil)+.055*sin(fil*2.3)) ;
 }""")
 var cube=BoxMesh.new()
 cube.size=Vector3.ONE
 var coins=[Vector3(-3.35,0,5.64),Vector3(-3.35,0,4.96),Vector3(-4.7,0,4.96),Vector3(-6,0,4.96),Vector3(-7.4,0,4.96),Vector3(-7.4,0,6.25),Vector3(-7.4,0,7.54),Vector3(-6,0,7.54),Vector3(-4.7,0,7.54),Vector3(-3.35,0,7.54),Vector3(-3.35,0,6.86)]
 for battant in [false,true]:
  var lot=MultiMesh.new()
  lot.transform_format=MultiMesh.TRANSFORM_3D
  lot.use_colors=true
  lot.mesh=cube
  lot.instance_count=2 if battant else 3*coins.size()-2
  var k=0
  for i in coins.size():
   var p:Vector3=coins[i]
   if not battant:
    var h=.86+.047*sin(i*2.3)
    lot.set_instance_transform(k,Transform3D(Basis.from_scale(Vector3(.096,h,.096)),p+Vector3.UP*h*.5))
    lot.set_instance_color(k,Color("68412b").lightened(.035*absf(sin(i))))
    k+=1
   if (i==0)!=battant:continue
   var v:Vector3=coins[i-1]-p
   for y in [.31,.64]:
    var base=Basis(Vector3.UP,atan2(v.x,v.z))*Basis.from_scale(Vector3(.052,.095,v.length()))
    lot.set_instance_transform(k,Transform3D(base,p+v*.5+Vector3(0,y,0)))
    lot.set_instance_color(k,Color("996639").darkened(.18*absf(sin(i+y))))
    k+=1
  var serie=Objet.serie(lot,bois)
  add_child(serie)
  if battant:
   porte=serie
   porte.hide()
  else:
   barriere=serie
   barriere.hide()
