extends Node3D
## Les quantités viennent du jeu. Aucun achat, minuteur de quête ou état
## de sauvegarde n'est calculé ici. Coordonnées locales du sambouk mobile.
const LOTS=["ballots","dattes","cafe","sel","peaux","moutons"]
var objets={}
var passagers={}
var nombres={}
var animaux:ShaderMaterial

func installer(meshes:Dictionary,personnes:Dictionary,matiere:Material):
 for nom in ["rimbaud","righas"]:
  var voyageur=personnes[nom].duplicate()
  # duplicate() ne conserve pas les références internes du contrôleur.
  if nom=="rimbaud":
   var proche=voyageur.get_node("Proche")
   for copie in proche.get_children():
    if copie.get_script()==preload("res://art/ports/aden/atelier.gd"):
     copie.free()
   preload("res://art/ports/aden/atelier.gd").new().installer(proche,preload("res://art/ports/aden/arthur_aden.glb"),"quai")
  voyageur.name=nom
  voyageur.position=Vector3(-.91,0,7.68) if nom=="rimbaud" else Vector3(-.96,0,9.42)
  voyageur.rotation.y=-2.78 if nom=="rimbaud" else -2.44
  voyageur.hide()
  passagers[nom]=voyageur
  add_child(voyageur)
 var abri=meshes[86]
 abri.position=Vector3(-1.59,0,6.93)
 abri.rotation.y=PI
 abri.name="tolosa"
 abri.material_override=matiere
 passagers["tolosa"]=abri
 add_child(abri)
 abri.hide()
 animaux=ShaderMaterial.new()
 animaux.shader=Shader.new()
 animaux.shader.code="""shader_type spatial;
 render_mode unshaded,cull_disabled;
 uniform float instant;
 varying vec3 ton;
 void vertex(){
  float t=instant*1.62+float(INSTANCE_ID)*2.41;
  if(UV.x>5.5){
   float a=.16*sin(t)+.19*sin(.69*t);
   vec2 v=VERTEX.yz-vec2(.55,.22);
   VERTEX.yz=vec2(.55,.22)+mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*v;
  }else if(VERTEX.y>.35){
   VERTEX.x*=1.+.021*sin(2.1*t);
  }
  vec3 n=mat3(MODEL_MATRIX)*NORMAL;
  ton=COLOR.rgb*(vec3(.66,.56,.49)+.42*max(0.,dot(n,normalize(vec3(.83,.64,.42)))));
 }
 void fragment(){ALBEDO=ton;}"""
 for i in LOTS.size():
  var lot=MultiMeshInstance3D.new()
  lot.name=LOTS[i]
  lot.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var m=MultiMesh.new()
  m.transform_format=MultiMesh.TRANSFORM_3D
  m.mesh=meshes[80+i].mesh
  meshes[80+i].free()
  m.instance_count=10 if i==5 else (5 if i==0 else 20)
  m.visible_instance_count=0
  lot.multimesh=m
  lot.material_override=animaux if i==5 else matiere
  objets[LOTS[i]]=lot
  add_child(lot)
  lot.hide()

func montrer(quoi:String,n):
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
   lot.multimesh.set_instance_transform(k,Transform3D(Basis(Vector3.UP,cap),p))

func actualiser(oeil:Vector3,temps:float):
 if objets["moutons"].visible:animaux.set_shader_parameter("instant",temps)
 for nom in ["rimbaud","righas"]:
  var corps=passagers[nom]
  if not corps.visible:continue
  var fin=corps.get_node("Proche")
  var pres=oeil.y>7. or corps.global_position.distance_squared_to(oeil)<(81. if fin.visible else 64.)
  fin.visible=pres
  corps.get_node("Lointain").visible=not pres
