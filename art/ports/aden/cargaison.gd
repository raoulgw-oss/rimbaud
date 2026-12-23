extends Node3D
const Programmes=preload("res://art/ports/aden/programmes.gd")
const Troupeau=preload("res://art/ports/aden/troupeau.gd")
const Objet=preload("res://art/bibliotheque/objets/objet.gd")
const Personnage=preload("res://art/bibliotheque/personnages/personnage.gd")
## Les quantités viennent du jeu. Aucun achat, minuteur de quête ou état
## de sauvegarde n'est calculé ici. Coordonnées locales du sambouk mobile.
# L’ordre correspond aux maillages du pont dans le fichier source.
const PREMIER_LOT=80
const CAPACITES={"ballots":5,"moutons":10}
const LOTS=["ballots","dattes","cafe","sel","peaux","moutons"]
var objets={}
var passagers={}
var nombres={}
var animaux:ShaderMaterial
var contacts:MultiMeshInstance3D

var mouvement=preload("res://art/ports/aden/marche.gd").new()
var assise=1.
var proche_joueur=false
var malle=Node3D.new()
var pont:ShaderMaterial

func installer_coffre():
 var homme=passagers["rimbaud"]
 mouvement.installer(homme.get_node("Proche").get_child(0))
 for morceau in homme.get_node("Proche").find_children("*","MeshInstance3D",true,false):morceau.visibility_range_end=38.
 add_child(malle)
 malle.transform=homme.transform
 piece(Vector3(0,.201,-.49),Vector3(.63,.39,.45),"693819")
 for j in 5:piece(Vector3(0,.419,-.67+j*.091),Vector3(.67,.05,.089),"a96433" if j%2 else "97522c")
 for i in [-1,1]:
  piece(Vector3(i*.22,.226,-.49),Vector3(.047,.45,.47),"462b20")
  for y in [.08,.32]:piece(Vector3(i*.22,y,-.248),Vector3(.018,.018,.012),"e2ac59")
 for y in [.038,.358]:piece(Vector3(0,y,-.49),Vector3(.655,.032,.462),"382729")
 piece(Vector3(0,.369,-.248),Vector3(.078,.106,.019),"c38c46")
 malle.hide()

var composants=Objet.new()

func piece(p:Vector3,taille:Vector3,c:String):
 Objet.poser(malle,composants.bloc(taille,Color(c),.81),p,0.)

func posture(joueur:Vector2,dt:float,t:float):
 var homme=passagers["rimbaud"]
 if not homme.visible:return
 var distance=joueur.distance_to(Vector2(homme.global_position.x,homme.global_position.z))
 proche_joueur=distance<(1.76 if proche_joueur else 1.5)
 assise=move_toward(assise,0. if proche_joueur else 1.,dt/(.89 if proche_joueur else 1.12))
 # Le regard précède le lever et revient progressivement vers le large.
 var vers=Vector3(joueur.x-homme.global_position.x,0,joueur.y-homme.global_position.z).rotated(Vector3.UP,-homme.global_rotation.y)
 var attention=1.-smoothstep(1.5,3.8,distance)
 var visee=Vector2(clampf(atan2(vers.x,maxf(.16,vers.z)),-.64,.64),-.11-.31*assise)*attention
 var arthur=mouvement.acteur
 arthur.attention=arthur.attention.lerp(visee,1.-exp(-dt*5.4))
 mouvement.pose(0.,0.,smoothstep(0.,1.,assise),t)

func installer(meshes:Dictionary,personnes:Dictionary,matiere:Material):
 for nom in ["rimbaud","righas"]:
  var voyageur=personnes[nom].duplicate()
  # duplicate() ne conserve pas les références internes du contrôleur.
  if nom=="rimbaud":
   var proche=voyageur.get_node("Proche")
   for copie in proche.get_children():
    if copie.get_script()==preload("res://art/ports/aden/atelier.gd"):
     copie.free()
   Personnage.rimbaud(proche)
  voyageur.name=nom
  voyageur.position=Vector3(-1.48,0,4.51) if nom=="rimbaud" else Vector3(-.96,0,9.42)
  voyageur.rotation.y=1.83 if nom=="rimbaud" else -2.44
  voyageur.hide()
  passagers[nom]=voyageur
  add_child(voyageur)
 installer_coffre()
 var abri=meshes[86]
 abri.position=Vector3(-1.59,0,6.93)
 abri.rotation.y=PI
 abri.name="tolosa"
 abri.material_override=matiere
 passagers["tolosa"]=abri
 add_child(abri)
 abri.hide()
 animaux=ShaderMaterial.new()
 animaux.shader=Programmes.obtenir("""shader_type spatial;
 render_mode unshaded,cull_disabled;
 uniform float instant;
 uniform bool debarquement=false;
 uniform sampler2D poil:repeat_enable,filter_linear_mipmap;
 varying vec3 ton;
 varying vec3 lieu;
 varying vec3 cote;
 varying vec2 robe;
 void vertex(){
  lieu=VERTEX;
  // Réduire le disque opaque du modèle à son centre, hors sabots.
  if(abs(VERTEX.y-.011)<.001){
   VERTEX.xz=vec2(0.);
  }else if(debarquement && INSTANCE_CUSTOM.y>0.){
   // Pas à quatre temps. La semelle reste en appui pendant le recul.
   float phase=fract(INSTANCE_CUSTOM.x+step(0.,VERTEX.x)*.5+step(0.,VERTEX.z)*.21);
   float retour=max(0.,(phase-.56)/.44);
   float patte=(1.-smoothstep(.075,.265,VERTEX.y))*INSTANCE_CUSTOM.y;
   VERTEX.z+=patte*(.174-.62*phase+.62*smoothstep(0.,1.,retour));
   VERTEX.y+=patte*.078*sin(3.141593*retour);
  }
  float t=instant*1.62+float(INSTANCE_ID)*2.41;
  if(UV.x>5.5){
   float a=.16*sin(t)+.19*sin(.69*t);
   vec2 v=VERTEX.yz-vec2(.55,.22);
   VERTEX.yz=vec2(.55,.22)+mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*v;
  }else if(VERTEX.y>.35){
   VERTEX.x*=1.+.021*sin(2.1*t);
  }
  vec3 normale=NORMAL;
  if(UV.x<5.5 && VERTEX.y>.22 && VERTEX.z<.34){
   // Adoucir les pans de la toison en gardant le relief du maillage.
   vec3 laine=(VERTEX-vec3(0.,.416,-.02))*vec3(1.,.91,.25);
   float poids=.80*smoothstep(.22,.30,VERTEX.y)*(1.-smoothstep(.23,.34,VERTEX.z));
   normale=normalize(mix(NORMAL,normalize(laine),poids));
  }
  vec3 n=mat3(MODEL_MATRIX)*normale;
  cote=n;
  ton=COLOR.rgb;
  float bete=fract(sin(float(INSTANCE_ID)*12.7+1.3)*43.7);
  robe=vec2(bete,UV.x<5.5?1.:0.);
 }
 void fragment(){
  // Mouton à tête noire de Berbera : poil ras et non laine. Mèches fines couchées vers la queue,
  // ventre et pattes salis, collier parfois taché de brun.
  vec3 n=normalize(cote);
  vec2 uv=vec2(lieu.z*1.3+lieu.y*.5,(lieu.y+abs(lieu.x)*.7)*2.7);
  float meche=texture(poil,uv+robe.x).r;
  float tache=texture(poil,lieu.zy*.55+robe.x*3.1).r;
  float pres=1.-smoothstep(7.,16.,length(VERTEX));
  vec3 c=ton*(1.+pres*mix(.45,.95,robe.y)*(meche-.85));
  c=mix(c,c*vec3(.80,.68,.52),robe.y*clamp((1.-smoothstep(.22,.42,lieu.y))*.8+2.2*(.85-tache),0.,.75));
  c=mix(c,vec3(.27,.16,.11)*(.95+.2*meche),.86*robe.y*step(.62,robe.x)*smoothstep(.24,.36,lieu.z+.7*(tache-.85)));
  float soleil=max(0.,dot(n,normalize(vec3(.83,.64,.42))));
  vec3 lumiere=mix(vec3(.50,.47,.50),vec3(.66,.60,.55),.5+.5*n.y)+vec3(.54,.44,.30)*soleil;
  float rasant=pow(1.-clamp(abs(dot(normalize(NORMAL),normalize(VIEW))),0.,1.),3.);
  ALBEDO=c*lumiere+vec3(.16,.11,.06)*rasant*soleil*robe.y;
 }""")
 animaux.set_shader_parameter("poil",preload("res://art/ports/aden/t3.png"))
 for i in LOTS.size():
  var nom=LOTS[i]
  var source=meshes[PREMIER_LOT+i]
  var surface=animaux if nom=="moutons" else matiere
  var forme=source.mesh
  # Mouton adouci (subdivisé, toison bouclée), même repère et mêmes marques.
  if nom=="moutons":forme=preload("res://art/bibliotheque/animaux/mouton.res")
  var lot=Objet.chargement(nom,forme,CAPACITES.get(nom,20),surface)
  source.free()
  objets[nom]=lot
  add_child(lot)
  lot.hide()

func montrer(quoi:String,n):
 if quoi=="rimbaud":
  malle.visible=bool(n)
  if pont:pont.set_shader_parameter("voyageur",Vector3(passagers[quoi].position.x,passagers[quoi].position.z,float(bool(n))))
  if not n:
   proche_joueur=false
   assise=1.
 if passagers.has(quoi):
  passagers[quoi].visible=bool(n)
  return
 if not objets.has(quoi):return
 var nb=clampi(int(n),0,objets[quoi].multimesh.instance_count)
 if nombres.get(quoi,0)==nb:return
 nombres[quoi]=nb
 ranger()

func ranger():
 # Garder la passe centrale et le pied de mât libres. Les lots mixtes
 # occupent des places successives au lieu de se recouvrir.
 var index=0
 var betes=int(nombres.get("moutons",0))
 for nom in LOTS:
  var lot=objets[nom]
  var n=int(nombres.get(nom,0))
  lot.visible=n>0
  lot.multimesh.visible_instance_count=n
  if nom=="moutons" and contacts:contacts.multimesh.visible_instance_count=n
  for k in n:
   var p=Vector3.ZERO
   var cap=0.
   if nom=="moutons":
    var bord=1. if k%2==0 else -1.
    p=Vector3(1.44*(bord if k<8 else 1.),.014,.61+floorf(k*.5)*.96 if k<8 else 8.21+float(k-8)*1.06)
    cap=sin(k*1.7)*.26+(.0 if k%4<2 else PI)
   else:
    var j=index%16
    var cote=1. if j%2==0 else -1.
    var x=1.187+.466*float(int(j/2)%2)
    var z=.885+.483*floorf(j*.25)
    if betes>0:
     # Le pont avant sert d’enclos durant la foire.
     z=5.28+floorf(j*.25)*.465
     if j>=12 and cote>0.:z=7.28
    p=Vector3(cote*x,.016+.419*floorf(index/16.),z)
    cap=sin(1.6*index)*.053
    index+=1
   var pose=Transform3D(Basis(Vector3.UP,cap),p)
   lot.multimesh.set_instance_transform(k,pose)
   if nom=="moutons" and contacts:contacts.multimesh.set_instance_transform(k,pose.scaled_local(Troupeau.APPUI))

func actualiser(oeil:Vector3,temps:float):
 if objets["moutons"].visible:animaux.set_shader_parameter("instant",temps)
 for nom in ["rimbaud","righas"]:
  var corps=passagers[nom]
  if not corps.visible:continue
  var fin=corps.get_node("Proche")
  var pres=oeil.y>7. or corps.global_position.distance_squared_to(oeil)<(400. if fin.visible else 361.)
  if nom=="rimbaud":pres=true
  fin.visible=pres
  corps.get_node("Lointain").visible=not pres
