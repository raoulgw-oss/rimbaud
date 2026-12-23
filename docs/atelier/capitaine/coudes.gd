extends SceneTree
## Ferme les manches du capitaine : une boule de tissu au centre exact de chaque coude.
## Une boule centrée sur l'articulation reste au même endroit quel que soit le pli du bras :
## le bas de la manche et le haut du revers restent bouchés à la marche, au trot et à la course.
## Le bas de la chemise, caché par la ceinture, est rentré : il traversait le gilet quand le buste tourne.
## Lancer une fois : godot --headless -s docs/atelier/capitaine/coudes.gd
const MODELES={"res://art/bibliotheque/personnages/capitaine.res":[16,10],"res://art/bibliotheque/personnages/capitaine_dos.res":[12,8]}
const RAYON=.0685
const TISSU=Color(.93,.835,.675,1.)

func _initialize():
 var humain=load("res://art/ports/aden/humain_v2.glb").instantiate()
 var squelette:Skeleton3D=humain.find_children("*","Skeleton3D",true,false)[0]
 var peau:Skin=squelette.get_node("Corps").skin
 for chemin in MODELES:
  var ancien:ArrayMesh=load(chemin)
  if ancien.has_meta("coudes"):
   print(chemin," : coudes déjà fermés")
   continue
  var a=ancien.surface_get_arrays(0)
  rentrer_chemise(a)
  var niveaux={}
  for n in RenderingServer.mesh_get_surface(ancien.get_rid(),0).get("lods",[]):
   var ind=PackedInt32Array()
   for k in n.index_data.size()/2:ind.append(n.index_data.decode_u16(k*2))
   niveaux[n.edge_length]=ind
  for cote in ["l","r"]:
   var lien=-1
   for i in peau.get_bind_count():
    var os=peau.get_bind_bone(i)
    var nom=peau.get_bind_name(i) if os<0 else squelette.get_bone_name(os)
    if nom=="lowerarm_"+cote:lien=i
   var haut=-1
   for i in peau.get_bind_count():
    var os=peau.get_bind_bone(i)
    var nom=peau.get_bind_name(i) if os<0 else squelette.get_bone_name(os)
    if nom=="upperarm_"+cote:haut=i
   assert(lien>=0 and haut>=0)
   ajouter(a,niveaux,peau.get_bind_pose(lien).affine_inverse().origin,haut,MODELES[chemin][0],MODELES[chemin][1])
  var neuf=ArrayMesh.new()
  neuf.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],niveaux)
  neuf.set_meta("coudes",true)
  if ancien.surface_get_material(0):neuf.surface_set_material(0,ancien.surface_get_material(0))
  neuf.custom_aabb=ancien.custom_aabb
  print(chemin," ",a[Mesh.ARRAY_VERTEX].size()," points, ",a[Mesh.ARRAY_INDEX].size()/3," triangles, enregistré : ",ResourceSaver.save(neuf,chemin,ResourceSaver.FLAG_COMPRESS)==OK)
 humain.free()
 quit()

func rentrer_chemise(a:Array):
 var p:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
 var c:PackedColorArray=a[Mesh.ARRAY_COLOR]
 for i in p.size():
  if p[i].y>.88 and p[i].y<1. and absf(p[i].x)<.26 and c[i].r>.66 and c[i].b>.43 and c[i].a>.9:
   p[i]=Vector3(p[i].x*.82,p[i].y-.01,p[i].z*.82)
 a[Mesh.ARRAY_VERTEX]=p

func ajouter(a:Array,niveaux:Dictionary,centre:Vector3,os:int,tour:int,rangs:int):
 var debut:int=a[Mesh.ARRAY_VERTEX].size()
 for r in rangs+1:
  for t in tour+1:
   var f=PI*r/rangs;var g=TAU*t/tour
   var n=Vector3(sin(f)*cos(g),cos(f),sin(f)*sin(g))
   a[Mesh.ARRAY_VERTEX].append(centre+n*RAYON)
   a[Mesh.ARRAY_NORMAL].append(n)
   if a[Mesh.ARRAY_TANGENT]!=null:
    for v in [-sin(g),0.,cos(g),1.]:a[Mesh.ARRAY_TANGENT].append(v)
   a[Mesh.ARRAY_COLOR].append(TISSU)
   for v in [os,0,0,0]:a[Mesh.ARRAY_BONES].append(v)
   for v in [1.,0.,0.,0.]:a[Mesh.ARRAY_WEIGHTS].append(v)
 var faces=PackedInt32Array()
 for r in rangs:
  for t in tour:
   var i=debut+r*(tour+1)+t;var j=i+tour+1
   if r>0:faces.append_array([i,i+1,j])
   if r<rangs-1:faces.append_array([i+1,j+1,j])
 a[Mesh.ARRAY_INDEX].append_array(faces)
 for k in niveaux:
  var l:PackedInt32Array=niveaux[k]
  l.append_array(faces)
  niveaux[k]=l
