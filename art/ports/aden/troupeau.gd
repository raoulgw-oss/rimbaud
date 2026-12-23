extends Node3D
## Le dernier mouton est au fond du parc : on peut fermer.
signal tous_rentres
## Le battant a claqué contre son poteau.
signal barriere_fermee
const Objet=preload("res://art/bibliotheque/objets/objet.gd")
const Amarrage=preload("res://art/ports/aden/amarrage.gd")
const Programmes=preload("res://art/ports/aden/programmes.gd")
const APPUI=Vector3(.76,1.,1.27)
const VITESSE=1.12
const EMPRISE=Rect2(-7.61,4.75,4.47,3.0)
## Places sur le pont du sambouk, repère du bateau : x, z et cap. Un mouton mesure 1,28 m sur
## 0,42 m : personne ne se traverse. La passerelle et le capitaine gardent leur passage.
const PONT=[Vector3(.58,1.17,-1.72),Vector3(1.40,.52,.06),Vector3(1.37,1.90,-.05),Vector3(-1.17,2.86,.05),
 Vector3(1.2,3.40,.07),Vector3(.12,4.33,-1.48),Vector3(.02,5.0,-1.66),Vector3(.33,7.72,-1.36),Vector3(1.28,8.33,3.05),Vector3(1.0,9.76,3.42)]
const BABORD=[Vector2(-.93,3.3),Vector2(-.95,2.2),Vector2(-.72,1.4)]
const AVANT=[Vector2(-.71,6.8),Vector2(-.71,6.1),Vector2(-.86,4.9)]
const SORTIES=[[Vector2(-.3,1.1)],[Vector2(.8,.95),Vector2(.2,1.12)],[Vector2(.85,1.5),Vector2(.2,1.14)],[Vector2(-1.,2.1),Vector2(-.72,1.4)],
 [Vector2(1.1,2.5),Vector2(.85,1.75),Vector2(.2,1.15)],[Vector2(-.85,4.2)]+BABORD,[Vector2(-.80,5.02),Vector2(-.90,4.2)]+BABORD,AVANT+BABORD,
 [Vector2(.75,7.75),Vector2(-.1,7.42)]+AVANT+BABORD,[Vector2(.6,8.7),Vector2(.05,7.5)]+AVANT+BABORD]
## Places dans l'enclos, remplies du fond vers la barrière.
const PARC=[Vector2(-6.62,5.31),Vector2(-6.60,7.19),Vector2(-6.66,5.93),Vector2(-6.61,6.56),Vector2(-5.29,5.33),
 Vector2(-5.27,7.17),Vector2(-5.32,5.95),Vector2(-5.28,6.57),Vector2(-3.99,5.36),Vector2(-3.97,7.14)]
## -1 : l'enclos est dressé et attend, les moutons sont encore à bord.
var nombre=-1
var betes=MultiMesh.new()
var peau:ShaderMaterial
var ombres_betes:MultiMesh
var pistes:Array[Curve3D]=[]
var departs:Array[Transform3D]=[]
var horaires=PackedFloat32Array()
var duree=0.
# Temps passé depuis que les passants s'écartent de l'enclos.
var degagement=0.
var debut=0.
var surplus=PackedFloat32Array([0.,0.,0.,0.,0.,0.])
var dernier_pas=PackedFloat32Array([0.,0.,0.,0.,0.,0.])
var arrive=false
# Le battant tourne sur le poteau côté mer. Il reste ouvert vers la promenade,
# hors du passage des moutons, jusqu'à l'ordre fermer().
const GOND=Vector3(-3.35,0.,5.64)
const LARGEUR=1.17
const OUVERTURE=1.92
const FERMETURE=1.9
var porte:Node3D
var poignee:Marker3D
var fermeture=-1.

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

## Enclos prêt avant l'arrivée du sambouk : rien ne surgit sous les yeux du joueur.
func dresser():
 preparer_passages()
 cloture()
 barriere.show()
 degagement=DEGAGEMENT

func installer(lot:MultiMeshInstance3D,n:int,immediat:bool,source:MultiMeshInstance3D):
 nombre=n
 if barriere==null:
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
 coucher_ombres(groupe,n)
 contacts=contacts_lot(groupe,source.multimesh.mesh,source.material_override)
 for i in n:
  betes.set_instance_color(i,Color.WHITE.darkened(.07*absf(sin(i))))
  var chemin=Curve3D.new()
  chemin.bake_interval=.04
  var pose=Transform3D.IDENTITY
  if not immediat:
   pose=global_transform.affine_inverse()*lot.global_transform*lot.multimesh.get_instance_transform(i)
   chemin.add_point(pose.origin)
   # Chacun rejoint la passerelle par le côté dégagé du pont.
   for q in SORTIES[i]:chemin.add_point(Vector3(4.95+q.x,.014,20.3+q.y))
   var z=Amarrage.AXE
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
   # Le plus proche de la passerelle sort en premier.
   # Espacer les passages au seuil, indépendamment de la longueur d’approche.
   horaires[i]=maxf(0.,3.55+i*1.22+.081*sin(i*3.1)-(chemin.get_baked_length()-17.65)/VITESSE)
  chemin.add_point(Vector3(-3.35,.014,6.25))
  chemin.add_point(Vector3(PARC[i].x,.014,PARC[i].y))
  departs.append(pose)
  pistes.append(chemin)
 if immediat:
  degagement=DEGAGEMENT
  terminer()
 else:avancer(0.,0.)

func terminer():
 if not arrive:avancer(60.,0.)
 fermer(true)

func fermer(immediat:bool=false):
 if not arrive or porte.rotation.y==0.:return
 if immediat:
  fermeture=-1.
  porte.rotation.y=0.
  barriere_fermee.emit()
 elif fermeture<0.:fermeture=0.

## Le battant est lourd : il part lentement, prend son élan, bute puis se cale.
func pivoter(dt:float):
 if fermeture<0.:return
 fermeture+=dt
 var u=fermeture/FERMETURE
 if u<1.:
  porte.rotation.y=OUVERTURE*(1.-u*u*(1.65-.65*u))
  return
 var rebond=fermeture-FERMETURE
 porte.rotation.y=.055*absf(sin(rebond*8.5))*exp(-rebond*5.5)
 if rebond>.74:fermer(true)

func avancer(dt:float,temps:float):
 degagement+=dt
 if nombre<0:return
 peau.set_shader_parameter("instant",temps)
 pivoter(dt)
 if arrive:return
 duree+=dt
 if not barriere.visible and degagement>=DEGAGEMENT:barriere.show()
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
  cap=lerp_angle(cap,-PI*.5+.17*sin(i*2.31+.5),repos)
  if distance<longueur:arrive=false
  var pas=smoothstep(0.,.18,distance)*(1.-repos)
  betes.set_instance_custom_data(i,Color(fposmod(distance/.62+i*.27,1.),pas,0.,1.))
  p.y+=Amarrage.hauteur(p.x,p.z)
  var pose=Transform3D(Basis(Vector3.UP,cap),p)
  betes.set_instance_transform(i,pose)
  contacts.multimesh.set_instance_transform(i,pose.scaled_local(APPUI))
  # Chaque ombre un peu plus bas que la précédente : la première dessinée masque les autres.
  ombres_betes.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(p.x,.0155-.0009*i,p.z)))
  ombres_betes.set_instance_custom_data(i,Color(fposmod(cap,TAU)/TAU,1.-smoothstep(.03,.16,p.y),0.,1.))
 if arrive:
  pistes.clear()
  departs.clear()
  tous_rentres.emit()

## Ombre au soleil d'une bête : une image par cap (docs/atelier/troupeau/silhouettes.py), posée
## au sol. Deux triangles par mouton. Sans pochoir : la profondeur évite de foncer deux fois.
const CASE=Rect2(-2.66,-2.02,3.44,2.8)
const OMBRE="""shader_type spatial;
 render_mode unshaded,cull_disabled,depth_draw_always,fog_disabled;
 uniform sampler2D silhouettes:repeat_disable,filter_linear_mipmap;
 uniform sampler2D jour_sol:repeat_disable,filter_linear_mipmap;
 varying vec2 avant;
 varying vec2 apres;
 varying vec2 reste;
 varying vec2 sol;
 vec2 image(float cap,vec2 uv){return (vec2(mod(cap,8.),floor(cap/8.))+uv)/vec2(8.,4.);}
 void vertex(){
  float cap=INSTANCE_CUSTOM.x*32.;
  avant=image(mod(floor(cap),32.),UV);
  apres=image(mod(floor(cap)+1.,32.),UV);
  reste=vec2(fract(cap),INSTANCE_CUSTOM.y);
  sol=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
 }
 void fragment(){
  float forme=smoothstep(.34,.66,mix(texture(silhouettes,avant).r,texture(silhouettes,apres).r,reste.x));
  // Rien au-dessus de l'eau, de chaque côté du ponton.
  if(forme*reste.y<.02 || (sol.y>10.05 && abs(sol.x)>1.5))discard;
  float jour=clamp(texture(jour_sol,((sol+vec2(64.,40.))*32.+.5)/vec2(4096.,2048.)).r*4.-1.5,0.,1.);
  ALBEDO=vec3(.16,.09,.05);
  ALPHA=.52*forme*reste.y*mix(.26,1.,jour);
 }"""

func coucher_ombres(groupe:Node3D,n:int):
 var plan=PlaneMesh.new()
 plan.size=CASE.size
 plan.center_offset=Vector3(CASE.get_center().x,0.,CASE.get_center().y)
 ombres_betes=MultiMesh.new()
 ombres_betes.transform_format=MultiMesh.TRANSFORM_3D
 ombres_betes.use_custom_data=true
 ombres_betes.mesh=plan
 ombres_betes.instance_count=n
 var matiere=ShaderMaterial.new()
 matiere.shader=Programmes.obtenir(OMBRE)
 matiere.set_shader_parameter("silhouettes",load("res://art/ports/aden/ombre_mouton.png"))
 matiere.set_shader_parameter("jour_sol",load("res://art/ports/aden/jour_sol.res"))
 var ombre=Objet.serie(ombres_betes,matiere)
 ombre.name="Ombre"
 groupe.add_child(ombre)

const BOIS="""shader_type spatial;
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
 }"""

func cloture():
 var bois=ShaderMaterial.new()
 bois.shader=Programmes.obtenir(BOIS)
 var cube=BoxMesh.new()
 cube.size=Vector3.ONE
 var coins=[Vector3(-3.35,0,5.64),Vector3(-3.35,0,4.96),Vector3(-4.7,0,4.96),Vector3(-6,0,4.96),Vector3(-7.4,0,4.96),Vector3(-7.4,0,6.25),Vector3(-7.4,0,7.54),Vector3(-6,0,7.54),Vector3(-4.7,0,7.54),Vector3(-3.35,0,7.54),Vector3(-3.35,0,6.86)]
 var lot=palissade(3*coins.size()-2,cube)
 var k=0
 for i in coins.size():
  var p:Vector3=coins[i]
  var h=.86+.047*sin(i*2.3)
  lot.set_instance_transform(k,Transform3D(Basis.from_scale(Vector3(.096,h,.096)),p+Vector3.UP*h*.5))
  lot.set_instance_color(k,Color("68412b").lightened(.035*absf(sin(i))))
  k+=1
  if i==0:continue
  for y in [.31,.64]:
   lot.set_instance_transform(k,barre(coins[i-1]+Vector3.UP*y,p+Vector3.UP*y,Vector2(.052,.095)))
   lot.set_instance_color(k,Color("996639").darkened(.18*absf(sin(i+y))))
   k+=1
 barriere=Objet.serie(lot,bois)
 barriere.hide()
 add_child(barriere)
 battant(cube,bois)
 var ombre=Programmes.matiere_ombre_quai(bois,BOIS)
 for m in [barriere,porte.get_child(0)]:ombrer(m,ombre)

## Même lot, même mouvement : l'ombre reprend les poses sans les recalculer.
func ombrer(lot:MultiMeshInstance3D,matiere:Material):
 var ombre=Objet.serie(lot.multimesh,matiere)
 ombre.name="Ombre"
 ombre.extra_cull_margin=3.
 ombre.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 lot.add_child(ombre)

func palissade(n:int,cube:Mesh)->MultiMesh:
 var lot=MultiMesh.new()
 lot.transform_format=MultiMesh.TRANSFORM_3D
 lot.use_colors=true
 lot.mesh=cube
 lot.instance_count=n
 return lot

## Une latte de section donnée entre deux points.
func barre(a:Vector3,b:Vector3,section:Vector2)->Transform3D:
 var v=b-a
 return Transform3D(Basis.looking_at(-v,Vector3.UP if absf(v.normalized().y)<.99 else Vector3.RIGHT)*Basis.from_scale(Vector3(section.x,section.y,v.length())),(a+b)*.5)

## Battant de lattes : deux montants, trois traverses, une écharpe qui porte
## le poids vers le gond, un loquet et deux pentures de fer.
func battant(cube:Mesh,bois:Material):
 porte=Node3D.new()
 porte.position=GOND
 porte.rotation.y=OUVERTURE
 barriere.add_child(porte)
 var fin=LARGEUR-.035
 var pieces=[
  [Vector3(0,.10,.085),Vector3(0,.80,.085),Vector2(.045,.075),"7a5033"],
  [Vector3(0,.09,fin-.02),Vector3(0,.84,fin-.02),Vector2(.045,.07),"6d452c"],
  [Vector3(.004,.19,.06),Vector3(.004,.185,fin),Vector2(.034,.088),"9a6a3f"],
  [Vector3(-.003,.45,.05),Vector3(-.003,.462,fin+.01),Vector2(.032,.082),"875a35"],
  [Vector3(.003,.72,.055),Vector3(.003,.712,fin),Vector2(.036,.092),"a0703f"],
  [Vector3(.032,.17,.10),Vector3(.032,.715,fin-.06),Vector2(.026,.075),"7f5533"],
  [Vector3(.045,.60,fin-.19),Vector3(.045,.602,fin+.075),Vector2(.026,.042),"4d3323"],
  [Vector3(.028,.19,-.015),Vector3(.028,.19,.27),Vector2(.012,.036),"2e2724"],
  [Vector3(.030,.72,-.015),Vector3(.030,.72,.27),Vector2(.012,.036),"2e2724"]]
 var lot=palissade(pieces.size(),cube)
 for i in pieces.size():
  lot.set_instance_transform(i,barre(pieces[i][0],pieces[i][1],pieces[i][2]))
  lot.set_instance_color(i,Color(pieces[i][3]))
 porte.add_child(Objet.serie(lot,bois))
 # Repère pour la main du commis. Il suit le battant.
 poignee=Marker3D.new()
 poignee.name="poignee"
 poignee.position=Vector3(.06,.72,fin-.1)
 porte.add_child(poignee)
