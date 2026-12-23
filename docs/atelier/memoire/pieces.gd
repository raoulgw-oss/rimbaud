extends SceneTree
## Prépare une fois pour toutes les pièces du décor d'Aden. Le jeu les dépliait à chaque ouverture
## du port (0,17 s ici, bien plus sur le Latitude) et gardait des points que plus rien ne dessinait.
## godot --headless -s docs/atelier/memoire/pieces.gd
const SOURCE="res://docs/atelier/memoire/sources/port.bin"
const Amarrage=preload("res://art/ports/aden/amarrage.gd")
static var _pieces:Array=[]

func _initialize():
 lire_pieces()
 var boite=Resource.new()
 boite.set_meta("pieces",_pieces)
 print(_pieces.size()," pièces : ",ResourceSaver.save(boite,"res://art/ports/aden/pieces.res",ResourceSaver.FLAG_COMPRESS))
 montagne()
 quit()

## Déplie le décor du port et retire les pièces remplacées depuis.
static func lire_pieces():
 var f=FileAccess.get_file_as_bytes(SOURCE)
 var taille=f.decode_u32(0)
 var tab=f.slice(4).decompress(taille,FileAccess.COMPRESSION_DEFLATE)
 var p=0
 while p<tab.size():
  var id=tab.decode_u32(p)
  var style=tab.decode_u32(p+4)
  var n=tab.decode_u32(p+8)
  var indices=tab.decode_u32(p+12)
  p+=16
  # Les quinze anciens secteurs du relief sont remplacés par un seul maillage.
  if id==3 and style==3:
   p+=48*n+4*indices
   continue
  var a=[]
  a.resize(Mesh.ARRAY_MAX)
  a[Mesh.ARRAY_VERTEX]=tab.slice(p,p+n*12).to_vector3_array()
  p+=12*n
  a[Mesh.ARRAY_NORMAL]=tab.slice(p,p+n*12).to_vector3_array()
  p+=12*n
  a[Mesh.ARRAY_COLOR]=tab.slice(p,p+n*16).to_color_array()
  p+=16*n
  a[Mesh.ARRAY_TEX_UV]=tab.slice(p,p+n*8).to_vector2_array()
  p+=8*n
  a[Mesh.ARRAY_INDEX]=tab.slice(p,p+4*indices).to_int32_array()
  p+=4*indices
  if id in [4,43,44,20,21,26,27] or (id in [1,2] and style==2):continue
  if id in [1,2] and style==1:
   var points:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
   var triangles:PackedInt32Array=a[Mesh.ARRAY_INDEX]
   var dedans=PackedInt32Array()
   for j in range(0,indices,3):
    if maxf(points[triangles[j]].z,maxf(points[triangles[j+1]].z,points[triangles[j+2]].z))<=.001:
     dedans.append(triangles[j])
     dedans.append(triangles[j+1])
     dedans.append(triangles[j+2])
   a[Mesh.ARRAY_INDEX]=dedans
  # Bureau de Bardey. Le flacon et le porte-plume sont maintenant une pièce unique.
  # Réserve de Bardey. Dépose des panneaux, des jarres et des poignées du décor initial.
  if id==10 and style==2:
   a[Mesh.ARRAY_INDEX]=a[Mesh.ARRAY_INDEX].slice(0,140*3)
  if id==9 and style==2 and n==6720:
   # Les dix sacs de la réserve sont remplacés par les cols noués.
   var interieur:PackedInt32Array=a[Mesh.ARRAY_INDEX]
   a[Mesh.ARRAY_INDEX]=interieur.slice(0,640*3)+interieur.slice(1600*3)
  if (id==9 and style==2 and n==6720) or (id==72 and style==1):
   # L'ancien tapis de Saïd, fait de rectangles unis, est remplacé par un tissage.
   var pts:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
   var ix_tapis:PackedInt32Array=a[Mesh.ARRAY_INDEX]
   var garde=PackedInt32Array()
   for j in range(0,ix_tapis.size(),3):
    var bas=pts[ix_tapis[j]].min(pts[ix_tapis[j+1]]).min(pts[ix_tapis[j+2]])
    var haut=pts[ix_tapis[j]].max(pts[ix_tapis[j+1]]).max(pts[ix_tapis[j+2]])
    if haut.y<.036 and bas.y>-.01 and bas.x>-7.71 and haut.x<-2.29 and bas.z>-3.74 and haut.z<-.58:continue
    garde.append_array(ix_tapis.slice(j,j+3))
   a[Mesh.ARRAY_INDEX]=garde
  if id==9 and style<2:
   # Deux potences en T sur le comptoir de Saïd, sans plateaux, à côté de la vraie balance.
   var pts_t:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
   var ix_t:PackedInt32Array=a[Mesh.ARRAY_INDEX]
   var garde_t=PackedInt32Array()
   var potences=AABB(Vector3(-7.9,1.095,-5.3),Vector3(5.8,.9,.5))
   for j in range(0,ix_t.size(),3):
    if potences.has_point(pts_t[ix_t[j]]) and potences.has_point(pts_t[ix_t[j+1]]) and potences.has_point(pts_t[ix_t[j+2]]):continue
    garde_t.append_array(ix_t.slice(j,j+3))
   a[Mesh.ARRAY_INDEX]=garde_t
  if id==96 and style==2:
   var reserve_initiale:PackedInt32Array=a[Mesh.ARRAY_INDEX]
   a[Mesh.ARRAY_INDEX]=reserve_initiale.slice(0,2460*3)+reserve_initiale.slice(3126*3,3522*3)+reserve_initiale.slice(4207*3,4487*3)
  if id==10 and style==0:
   a[Mesh.ARRAY_INDEX]=a[Mesh.ARRAY_INDEX].slice(144*3)
  if id==10 and style==1:
   # La pile de trois registres reliés remplace les boîtes planes.
   var livres:PackedInt32Array=a[Mesh.ARRAY_INDEX]
   a[Mesh.ARRAY_INDEX]=livres.slice(0,494*3)+livres.slice(830*3,888*3)+livres.slice(932*3)
  if id==70 and style==2:
   # Les bols et leur contenu suivent la vannerie fine de l’échoppe.
   var bols:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
   for j in bols.size():
    var v=bols[j]
    if v.x> -6.52 and v.x< -5.25 and v.z> -4.66 and v.z< -4.24 and v.y>1.084 and v.y<1.273:
     bols[j].x-=.30 if v.x< -6.115 else (.36 if v.x< -5.66 else .44)
   a[Mesh.ARRAY_VERTEX]=bols
  if id==71 and style==2:
   # Sceau, ombre du flacon et ancienne plume entre la réglure et les accessoires.
   var ecritoire:PackedInt32Array=a[Mesh.ARRAY_INDEX]
   a[Mesh.ARRAY_INDEX]=ecritoire.slice(48*3,734*3)+ecritoire.slice(942*3)
  # Le décor d’origine répartit les rouleaux et les jarres entre quatre lots de murs.
  # Chaque lot finit par neuf jarres ou quatre rouleaux, parfois divisés en deux. La rangée centrale est coupée en deux.
  if id==0 and style in [0,1]:
   var section=([3403,1918,1930,3371] if style==0 else [2171,2182,1670,1544]).find(n)
   if section>=0:
    var debut=([187,192,198,171] if style==0 else [975,1020,764,648])[section]*3
    var fin=([1483,840,846,1467] if style==0 else [1059,1062,806,732])[section]*3
    if indices==fin:
     var ix:PackedInt32Array=a[Mesh.ARRAY_INDEX]
     a[Mesh.ARRAY_INDEX]=ix.slice(0,debut)
  if id in [22,23,24]:
   # Conserver le bois et les tissus du dépliage, puis relayer les six paniers à 20 m.
   var table:PackedInt32Array=a[Mesh.ARRAY_INDEX]
   a[Mesh.ARRAY_INDEX]=table.slice(660*3,1008*3)
  if id==87:
   # Dans le lot de pesée, conserver le carnet, le meuble et la balance.
   # Les 28 triangles de la plume fixe du carnet doublent celle de la main.
   var pesee:PackedInt32Array=a[Mesh.ARRAY_INDEX].slice(7228*3)
   a[Mesh.ARRAY_INDEX]=pesee.slice(0,36*3)+pesee.slice(64*3)
  if id==100:
   # Sous la ceinture, la tunique longue et les sandales restent celles du quai.
   var bas_said:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
   var corps_quai=PackedInt32Array()
   var triangles=a[Mesh.ARRAY_INDEX]
   for j in range(0,triangles.size(),3):
    if minf(bas_said[triangles[j]].y,minf(bas_said[triangles[j+1]].y,bas_said[triangles[j+2]].y))<.785:
     corps_quai.append(triangles[j])
     corps_quai.append(triangles[j+1])
     corps_quai.append(triangles[j+2])
   a[Mesh.ARRAY_INDEX]=corps_quai
  if (id==0 and ((style==1 and n==3932) or style==6)) or id in [25,102,103,106]:
   if id==0 and style==1:oter_vieux_tours(a)
   Amarrage.adapter(a,false,id in [102,106])
  if id==0 and style==1:menuiserie(a)
  if id in [74,75,76,77]:bout_de_rue(a,id,style)
  # Cordes et cercles du ponton : dix-neuf mètres d'un seul tenant, tracés en entier même dans le dos.
  if id in [102,103]:
   var troncons=morceler(a,func(c:Vector3)->int:return clampi(int((c.z-10.2)/18.98*5.),0,4))
   _pieces.append([id,style,n,indices,troncons[0],troncons.slice(1)])
   continue
  _pieces.append([id,style,n,indices,serrer(a) if id!=88 else ArrayMesh.new()])

## Coupe un modèle en morceaux, selon le milieu de chaque triangle : ce qui est hors du regard
## n'est plus tracé. Mêmes points, même image.
static func morceler(a:Array,rang:Callable)->Array:
 var paquets={}
 var pts:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
 var ix:PackedInt32Array=a[Mesh.ARRAY_INDEX]
 for j in range(0,ix.size(),3):
  var k:int=rang.call((pts[ix[j]]+pts[ix[j+1]]+pts[ix[j+2]])/3.)
  if not paquets.has(k):paquets[k]=PackedInt32Array()
  paquets[k].append_array(ix.slice(j,j+3))
 var cles=paquets.keys()
 cles.sort()
 var sortie=[]
 for k in cles:
  var b=a.duplicate()
  b[Mesh.ARRAY_INDEX]=paquets[k]
  sortie.append(serrer(b))
 return sortie

## La montagne entoure le port : six secteurs, pour ne tracer que ceux qu'on regarde.
static func montagne():
 var a=load("res://docs/atelier/memoire/sources/shamsan.res").surface_get_arrays(0)
 a[Mesh.ARRAY_TANGENT]=null   # la roche ne s'en sert pas
 # Un pli de la montagne perçait le sol au bout ouest du marché.
 var pts:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
 var roche:PackedInt32Array=a[Mesh.ARRAY_INDEX]
 var garde=PackedInt32Array()
 for j in range(0,roche.size(),3):
  if not range(3).any(func(k):return absf(pts[roche[j+k]].x)<63. and pts[roche[j+k]].z>-24.):garde.append_array(roche.slice(j,j+3))
 print("  montagne : ",(roche.size()-garde.size())/3," triangles retirés dans la rue")
 a[Mesh.ARRAY_INDEX]=garde
 var boite=Resource.new()
 boite.set_meta("secteurs",morceler(a,func(c:Vector3)->int:return clampi(int((atan2(c.x,-c.z)+PI)/TAU*12.),0,11)))
 print(boite.get_meta("secteurs").map(func(m):return m.surface_get_array_index_len(0)/3)," triangles par secteur : ",
  ResourceSaver.save(boite,"res://art/ports/aden/shamsan.res",ResourceSaver.FLAG_COMPRESS))

## Anciens tours de corde des pieux, unis et jaunes : ils perçaient par éclats la corde à torons.
static func oter_vieux_tours(a:Array):
 var pts:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
 var garde=PackedInt32Array()
 var ix:PackedInt32Array=a[Mesh.ARRAY_INDEX]
 for j in range(0,ix.size(),3):
  var v=pts[ix[j]]
  if absf(v.x)>1.2 and absf(v.x)<1.75 and v.z>10. and v.y>.12 and a[Mesh.ARRAY_COLOR][ix[j]].is_equal_approx(Color("ffdea0")):continue
  garde.append_array(ix.slice(j,j+3))
 print("  tours retirés : ",(ix.size()-garde.size())/3," triangles")
 a[Mesh.ARRAY_INDEX]=garde

## Ne garde que les points dessinés. Points exacts, jamais serrés : les matières du port reconnaissent
## une manche, une voile ou un montant à une valeur précise de UV, et l'arrondi les faisait changer.
static func serrer(a:Array)->ArrayMesh:
 var rang={}
 var ix:PackedInt32Array=a[Mesh.ARRAY_INDEX]
 var gardes=PackedInt32Array()
 for j in ix.size():
  if not rang.has(ix[j]):
   rang[ix[j]]=gardes.size()
   gardes.append(ix[j])
  ix[j]=rang[ix[j]]
 a[Mesh.ARRAY_INDEX]=ix
 for c in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV]:
  var source=a[c]
  if source==null:continue
  var pris=source.duplicate()
  pris.resize(gardes.size())
  for j in gardes.size():pris[j]=source[gardes[j]]
  a[c]=pris
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
 return mesh

## Les deux bouts d'Aden (Gwendal, 23 déc. : « un problème encore de rocher au milieu de la rue »).
## Des cailloux et des blocs de lave traînaient sur les pavés, devant les portes et autour des bancs, et
## la rue s'arrêtait en son milieu sur un mur invisible. On les retire jusqu'aux façades. Un muret de
## pierre continu ferme la rue, d'une maison à l'autre et jusqu'à l'eau ; la lave commence derrière.
const MAISONS={1:[Vector2(0.,8.),Vector2(-25.5,-18.5)],-1:[Vector2(-4.,4.),Vector2(-25.5,-18.5)]}
## Morceaux de muret ajoutés entre les bancs : milieu du mur (x), début, fin
const MURETS={1:[Vector3(62.27,11.2,17.),Vector3(62.5,-17.6,-11.9),Vector3(62.5,-5.1,-.1)],
 -1:[Vector3(-62.4,11.2,17.),Vector3(-62.5,4.,7.),Vector3(-62.4,-17.6,-11.9),Vector3(-62.5,-5.1,-4.)]}
static func bout_de_rue(a:Array,id:int,style:int):
 var cote=1 if id in [75,77] else -1
 var pts:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
 var ix:PackedInt32Array=a[Mesh.ARRAY_INDEX]
 if style==3:
  var garde=PackedInt32Array()
  for bloc in blocs(pts,ix):
   var b:AABB=bloc[0]
   var pres=b.position.x if cote>0 else -b.end.x
   var gros=b.end.y>.42
   var gene=pres<(62.9 if gros else 66.)
   for m in MAISONS[cote]:
    if pres<64.6 and b.end.z>m.x-.2 and b.position.z<m.y+.2:gene=true
   # La grève, au pied du quai, garde ses rochers.
   if b.position.z>21.5 and b.end.y>.01 and (gros or pres>62.9):gene=false
   # Le pied de la côte est d'un seul tenant : on n'y touche pas.
   if maxf(b.size.x,b.size.z)>9.:gene=false
   if not gene:garde.append_array(bloc[1])
  print("  bout de rue ",id," : ",(ix.size()-garde.size())/3," triangles de rochers retirés sur ",ix.size()/3)
  a[Mesh.ARRAY_INDEX]=garde
 elif style==0:
  var socle=[]
  var dalle=[]
  for bloc in blocs(pts,ix):
   var b:AABB=bloc[0]
   if b.position.z>16.8 and b.position.y<0. and b.end.y>.7:socle=bloc
   elif b.position.z>16.8 and b.position.y>.7 and b.end.y<.9 and dalle.is_empty():dalle=bloc
  var alea=RandomNumberGenerator.new()
  alea.seed=1880
  for m in MURETS[cote]:
   var long=m.z-m.y
   copier(a,socle,AABB(Vector3(m.x-.29,-.05,m.y),Vector3(.58,.79,long)))
   var n=maxi(1,roundi(long/1.4))
   for k in n:
    var h=alea.randf_range(0.,.02)
    copier(a,dalle,AABB(Vector3(m.x-.38+alea.randf_range(-.01,.01),.73-h*.5,m.y+long*k/n),Vector3(.76,.125+h,long/n-.012)))

## Pièces séparées d'un même maillage : [emprise, triangles]
static func blocs(pts:PackedVector3Array,ix:PackedInt32Array)->Array:
 var chef={}
 var trouver=func(c):
  while chef[c]!=c:c=chef[c]
  return c
 for k in ix:
  var c=Vector3i((pts[k]*200.).round())
  chef[c]=c
 for j in range(0,ix.size(),3):
  var r=trouver.call(Vector3i((pts[ix[j]]*200.).round()))
  for k in [1,2]:
   var s=trouver.call(Vector3i((pts[ix[j+k]]*200.).round()))
   if s!=r:chef[s]=r
 var sortie={}
 for j in range(0,ix.size(),3):
  var r=trouver.call(Vector3i((pts[ix[j]]*200.).round()))
  if not sortie.has(r):sortie[r]=[AABB(pts[ix[j]],Vector3.ZERO),PackedInt32Array()]
  for k in 3:
   sortie[r][0]=sortie[r][0].expand(pts[ix[j+k]])
   sortie[r][1].append(ix[j+k])
 return sortie.values()

## Recopie une pièce dans une autre emprise.
static func copier(a:Array,bloc:Array,ou:AABB):
 var de:AABB=bloc[0]
 var rang={}
 for k in bloc[1]:
  if not rang.has(k):
   rang[k]=a[Mesh.ARRAY_VERTEX].size()
   a[Mesh.ARRAY_VERTEX].append(ou.position+(a[Mesh.ARRAY_VERTEX][k]-de.position)/de.size*ou.size)
   for c in [Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV]:a[c].append(a[c][k])
  a[Mesh.ARRAY_INDEX].append(rang[k])

## Volets des ruelles et poignées des portes, faits à l'origine de gros pavés unis.
## Les pavés d'un volet se rejoignent et portent leur largeur dans COLOR.a : la matière
## y dessine deux battants à lamelles. Les poignées deviennent de fines barres de fer.
static func menuiserie(a:Array):
 var pts:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
 var normales:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
 var teintes:PackedColorArray=a[Mesh.ARRAY_COLOR]
 var ix:PackedInt32Array=a[Mesh.ARRAY_INDEX]
 var bleu=Color("276063")
 var laiton=Color("d7a24e")
 var volets=[]
 var j=0
 while j+30<=ix.size():
  var c=teintes[ix[j]]
  var est_bleu=c.is_equal_approx(bleu) or c.to_html(false)=="276063"
  if not est_bleu and c.to_html(false)!=laiton.to_html(false):
   j+=3
   continue
  var boite=AABB(pts[ix[j]],Vector3.ZERO)
  for k in range(j,j+30):boite=boite.expand(pts[ix[k]])
  var t=boite.size
  if est_bleu and absf(t.x-.39)<.02 and absf(t.y-.2)<.02 and t.z<1.4:
   volets.append([boite,ix.slice(j,j+30)])
   j+=30
  elif not est_bleu and absf(t.x-.055)<.01 and absf(t.y-.26)<.02 and absf(t.z-.09)<.02:
   var milieu=boite.get_center()
   var faits={}
   for k in range(j,j+30):faits[ix[k]]=true
   for k in faits:
    var v=pts[k]
    pts[k]=Vector3(milieu.x+(v.x-milieu.x)*.42,milieu.y+(v.y-milieu.y)*.72,milieu.z+(v.z-milieu.z)*.8)
    teintes[k]=Color("41362c")
   j+=30
  else:j+=3
 for volet in volets:
  var b:AABB=volet[0]
  var suivant=false
  for autre in volets:
   if absf(autre[0].position.y-b.end.y-.12)<.02 and autre[0].position.distance_to(b.position)<.4:suivant=true
  var faits={}
  for k in volet[1]:faits[k]=true
  for k in faits:
   if absf(normales[k].x)>.8:teintes[k].a=.9*(pts[k].z-b.position.z)/b.size.z
   if suivant and pts[k].y>b.get_center().y:pts[k].y+=.12
 a[Mesh.ARRAY_VERTEX]=pts
 a[Mesh.ARRAY_COLOR]=teintes
