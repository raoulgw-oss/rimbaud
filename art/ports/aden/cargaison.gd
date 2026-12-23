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
 // Mouton de Somalie à tête noire. UV.x : poids du cou et de la tête, UV.y : poids des pattes.
 // COLOR : jour dans les plis, oeil, corne des sabots.
 render_mode unshaded;
 uniform float instant;
 uniform bool debarquement=false;
 uniform sampler2D poil:repeat_enable,filter_linear_mipmap;
 varying vec3 marque;
 varying vec3 lieu;
 varying vec3 cote;
 varying float bete;
 void vertex(){
  lieu=VERTEX;
  marque=COLOR.rgb;
  bete=fract(sin(float(INSTANCE_ID)*12.7+1.3)*43.7);
  float allure=fract(bete*7.31);
  float t=instant*(1.2+.5*allure)+float(INSTANCE_ID)*2.41;
  vec3 normale=NORMAL;
  float marche=debarquement?INSTANCE_CUSTOM.y:0.;
  float phase=debarquement?INSTANCE_CUSTOM.x:0.;
  // La tête se tourne, se baisse et mâche. Le cou plie de l'épaule à la nuque.
  float bas=-UV.x*((.02+.52*smoothstep(.45,.95,allure))*(1.-.6*marche)+.13*sin(.37*t+allure*6.)+.08*sin(.61*t)+.05*marche*sin(12.566*phase));
  float tour=UV.x*(.42*sin(.29*t+bete*9.)+.12*sin(.83*t))*(1.-.75*marche);
  vec3 q=VERTEX-vec3(0.,.52,.25);
  q.yz=mat2(vec2(cos(bas),sin(bas)*-1.),vec2(sin(bas),cos(bas)))*q.yz*1.;
  q.xz=mat2(vec2(cos(tour),-sin(tour)),vec2(sin(tour),cos(tour)))*q.xz;
  VERTEX=mix(VERTEX,q+vec3(0.,.52,.25),step(.0001,UV.x));
  normale.yz=mat2(vec2(cos(bas),-sin(bas)),vec2(sin(bas),cos(bas)))*normale.yz;
  normale.xz=mat2(vec2(cos(tour),-sin(tour)),vec2(sin(tour),cos(tour)))*normale.xz;
  if(marche>0.){
   // Pas à quatre temps. Le sabot reste en appui pendant le recul, puis le genou plie.
   float cycle=fract(phase+step(0.,lieu.x)*.5+step(0.,lieu.z)*.21);
   float retour=max(0.,(cycle-.56)/.44);
   float patte=UV.y*(1.-smoothstep(.06,.44,lieu.y))*marche;
   float pli=sin(3.141593*retour);
   VERTEX.z+=patte*(.174-.62*cycle+.62*smoothstep(0.,1.,retour));
   VERTEX.y+=patte*.075*pli;
   VERTEX.z+=UV.y*marche*pli*(lieu.z>0.?.045:-.035)*smoothstep(.05,.20,lieu.y)*(1.-smoothstep(.22,.40,lieu.y));
   VERTEX.y+=.008*marche*sin(12.566*phase)*(1.-UV.y);
   // La graisse de la croupe balance un temps après le pas.
   VERTEX.x+=.012*marche*sin(6.283*phase-.7)*smoothstep(-.40,-.55,lieu.z);
  }
  // Le ventre respire. Aucune bête n'a la même carrure.
  float ventre=(1.-UV.y)*(1.-smoothstep(.10,.30,abs(lieu.z+.05)));
  VERTEX.x*=(1.+.018*ventre*sin(2.1*t))*(.95+.12*allure);
  VERTEX*=.93+.12*bete;
  cote=mat3(MODEL_MATRIX)*normale;
  NORMAL=normale;
 }
 void fragment(){
  vec3 n=normalize(cote);
  vec2 uv=vec2(lieu.z*1.3+lieu.y*.5,(lieu.y+abs(lieu.x)*.7)*2.7);
  float meche=texture(poil,uv+bete).r;
  float tache=texture(poil,lieu.zy*.55+bete*3.1).r;
  float pres=1.-smoothstep(7.,16.,length(VERTEX));
  // Noir de la tête et du cou, bord net et un peu dentelé par le poil.
  float limite=(lieu.y-.545)*.60+(lieu.z-.335)*.80+.03*(bete-.5)+.035*(tache-.85)+.02*(meche-.85);
  float noir=smoothstep(-.004,.005,limite);
  vec3 blanc=mix(vec3(.97,.91,.82),vec3(.90,.80,.66),bete*.6)*(1.+pres*1.05*(meche-.85));
  // Poil court en épis sur les flancs et l'échine.
  float epi=texture(poil,vec2(lieu.z*3.1+lieu.x*2.,lieu.y*.9+bete)).r;
  blanc*=1.+pres*.75*(epi-.85);
  // Poussière des pattes et du ventre, genoux usés, ocre de la croupe.
  float terre=(1.-smoothstep(.10,.44,lieu.y))*.75+2.6*max(0.,.87-tache)+.25*smoothstep(-.44,-.56,lieu.z);
  blanc=mix(blanc,blanc*vec3(.80,.66,.49),clamp(terre,0.,.8));
  vec3 brun=mix(vec3(.150,.122,.112),vec3(.24,.155,.105),smoothstep(.17,.0,limite)*.6*fract(bete*5.3))*(1.+pres*1.7*(meche-.85));
  vec3 c=mix(blanc,brun,noir);
  c=mix(c,vec3(.13,.105,.09),marque.b);
  // Mufle plus gris et mouillé.
  float mufle=smoothstep(.643,.68,lieu.z);
  c=mix(c,vec3(.15,.13,.13),mufle*.7);
  float soleil=max(0.,dot(n,normalize(vec3(.83,.64,.42))));
  float plis=mix(.52,1.,marque.r);
  vec3 lumiere=(mix(vec3(.46,.43,.46),vec3(.66,.60,.55),.5+.5*n.y)+vec3(.56,.45,.30)*soleil*mix(.8,1.,marque.r))*plis;
  float rasant=pow(1.-clamp(dot(normalize(NORMAL),normalize(VIEW)),0.,1.),3.);
  c=c*lumiere+vec3(.15,.11,.07)*rasant*(.25+soleil)+noir*rasant*vec3(.10,.10,.12);
  if(marque.g>.05){
   // Iris ambré, pupille couchée, petit éclat.
   vec2 o=(lieu.zy-vec2(.517,.7498))/.0116;
   c=mix(vec3(.05,.035,.03),vec3(.50,.32,.12)*(.6+.5*soleil),1.-smoothstep(.62,.80,length(o)));
   c=mix(c,vec3(.02),step(abs(o.y),.24)*step(abs(o.x),.55));
   c+=.65*(1.-smoothstep(.10,.22,length(o-vec2(.22,.38))));
  }
  ALBEDO=c;
 }""")
 animaux.set_shader_parameter("poil",load("res://art/ports/aden/t3.png"))
 for i in LOTS.size():
  var nom=LOTS[i]
  var source=meshes[PREMIER_LOT+i]
  var surface=animaux if nom=="moutons" else matiere
  var forme=source.mesh
  # Mouton de Somalie à tête noire, commun à tout le jeu (docs/atelier/mouton/).
  if nom=="moutons":forme=load("res://art/bibliotheque/animaux/mouton.res")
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
    var place=Troupeau.PONT[k]
    p=Vector3(place.x,.014,place.y)
    cap=place.z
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

## Où le capitaine se tient en route, repère du bateau (x, z) : à l'arrière, à la barre ; sinon au
## milieu du pont si des sacs l'occupent ; sinon à `defaut`. Avec les moutons, contre le bord gauche :
## à `defaut`, la voile le cachait sur la rade.
func poste_en_route(defaut:Vector2)->Vector2:
 if int(nombres.get("moutons",0))>0:return Vector2(-1.1,4.45)
 for place in [Vector2(1.15,1.5),Vector2(-.7,5.6)]:
  var libre=true
  for nom in passagers:
   var lui=passagers[nom]
   if lui.visible and place.distance_to(Vector2(lui.position.x,lui.position.z))<1.1:libre=false
  for nom in LOTS:
   if int(nombres.get(nom,0))>0 and place.x>.9:libre=false
  if libre:return place
 return defaut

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
