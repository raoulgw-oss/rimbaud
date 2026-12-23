extends RefCounted

const AXE=21.4
const ALLONGE=8.5
const CENTRE=Vector3(0,0,5.6)
const CHANVRE=Color("c18b54")
var amarres:MeshInstance3D
## Les amarres passent du mou à la tension après l'accostage.
var tensions:Array[Mesh]=[]
var passerelle:MeshInstance3D
var toile:MeshInstance3D

# Découpe géométrique par demi-espaces. Garder les attributs des arêtes
# partagées et les indices intacts en dehors du passage.
static func couper(a:Array,poly:Array,k:int,h:float,sens:float)->Array:
 var resultat=[]
 var u=poly.back()
 for v in poly:
  var x=a[0][u][k]-h
  var y=a[0][v][k]-h
  if x*y<0.:
   var t=x/(x-y)
   resultat.append(a[0].size())
   for j in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV]:
    if a[j]!=null:a[j].append(a[j][u].lerp(a[j][v],t))
  if y*sens>=0.:resultat.append(v)
  u=v
 return resultat

static func face(indices:PackedInt32Array,poly:Array):
 for j in range(2,poly.size()):
  indices.append(poly[0])
  indices.append(poly[j-1])
  indices.append(poly[j])

# `corde` : la rambarde du ponton. Elle repart du dernier pieu et s'interrompt devant la passerelle.
static func adapter(a:Array,coque:bool,corde=false):
 var p:PackedVector3Array=a[0]
 var idx:PackedInt32Array=a[Mesh.ARRAY_INDEX]
 var sortie=PackedInt32Array() if coque else idx.duplicate()
 var origine=p.size()
 # Dupliquer les travées du ponton en conservant la maille des pieux.
 if not coque:
  for j in [0,1,3,4]:a[j].append_array(a[j].duplicate())
  for i in origine:
   var z=p[i].z+ALLONGE
   # Première travée de rambarde : tirée jusqu'au dernier pieu, sans doubler ses tours de corde.
   if p[i].x<0. and z<21.3 and est_corde(a,i,corde):z=21.3-(21.3-z)*(21.3-20.6)/(21.3-20.77)
   a[0][i+origine].z=z
 for j in range(0,idx.size(),3):
  var i=idx[j]
  var b=idx[j+1]
  var c=idx[j+2]
  var zmax=maxf(p[i].z,maxf(p[b].z,p[c].z))
  if coque:
   if zmax<.5 or minf(p[i].z,minf(p[b].z,p[c].z))>1.7 or minf(p[i].x,minf(p[b].x,p[c].x))> -1.45 or maxf(p[i].y,maxf(p[b].y,p[c].y))<.012:
    sortie.append(i)
    sortie.append(b)
    sortie.append(c)
    continue
   var poly=[i,b,c]
   for limite in [[0,-1.45,-1],[1,.012,1],[2,.5,1],[2,1.7,-1]]:
    if poly.is_empty():break
    face(sortie,couper(a,poly,limite[0],limite[1],-limite[2]))
    poly=couper(a,poly,limite[0],limite[1],limite[2])
  elif zmax>12.13 and absf(p[i].x)<1.75:
   var depuis=21.0315
   if est_corde(a,i,corde):depuis=22.07 if p[i].x>0. else 20.6
   face(sortie,couper(a,[i+origine,b+origine,c+origine],2,depuis,1))
 a[Mesh.ARRAY_INDEX]=sortie

# L'ancienne corde claire, cachée sous celle à torons, suit la même coupe.
static func est_corde(a:Array,i:int,corde:bool)->bool:
 var v=a[Mesh.ARRAY_VERTEX][i]
 return corde or (absf(v.x)>1.2 and v.y>.12 and a[Mesh.ARRAY_COLOR][i].is_equal_approx(CHANVRE))

# Le pare-battage et sa ligne pendaient devant l'ouverture du pavois : la corde,
# coupée avec le pavois, flottait au-dessus de la passerelle. On les retire.
static func oter_pare_battage(a:Array):
 var p:PackedVector3Array=a[0]
 var idx:PackedInt32Array=a[Mesh.ARRAY_INDEX]
 var garde=PackedInt32Array()
 for j in range(0,idx.size(),3):
  var c=(p[idx[j]]+p[idx[j+1]]+p[idx[j+2]])/3.
  var teinte=a[Mesh.ARRAY_COLOR][idx[j]]
  var corde=teinte.r>.8 or (teinte.r>.75 and c.x< -1.9 and c.z>1.1 and c.y> -.6 and c.y<.5)
  if corde and c.x< -1.3 and c.z>.2 and c.z<2.6 and c.y> -.9 and c.y<.8:continue
  garde.append_array([idx[j],idx[j+1],idx[j+2]])
 a[Mesh.ARRAY_INDEX]=garde

# Le galhauban arrière tribord montait à mi-mât : il barrait la vue du capitaine au-dessus du
# pont. Du côté de la voile, l'équipage le largue. Les autres montent en tête de mât ou bordent l'avant.
static func larguer_galhauban(a:Array):
 var p:PackedVector3Array=a[0]
 var pied=Vector3(1.65,1.15,-.2)
 var haut=Vector3(0.,4.55,6.1)
 var garde=PackedInt32Array()
 var idx:PackedInt32Array=a[Mesh.ARRAY_INDEX]
 for j in range(0,idx.size(),3):
  var dessus=true
  for k in 3:
   var v=p[idx[j+k]]
   if Geometry3D.get_closest_point_to_segment(v,pied,haut).distance_to(v)>.05:dessus=false
  if not dessus:garde.append_array([idx[j],idx[j+1],idx[j+2]])
 a[Mesh.ARRAY_INDEX]=garde

static func hauteur(x:float,z:float)->float:
 if absf(z-AXE)>.59:return 0.
 # Ponton, passerelle en pente, seuil du pavois, marchepied, pont.
 var Pl=preload("res://art/ports/aden/platelage.gd")
 var monte=smoothstep(Pl.X0-.08,Pl.X0+.12,x)*(Pl.pente(x)+.09)
 var seuil=Pl.Y1+.09
 var marche=.14
 if x<Pl.X1:return monte
 if x<Pl.X1+.16:return seuil
 if x<Pl.X1+.22:return lerpf(seuil,marche,(x-Pl.X1-.16)/.06)
 if x<Pl.X1+.5:return marche
 return marche*(1.-smoothstep(Pl.X1+.5,Pl.X1+.6,x))

func installer(port,navire):
 for nom in ["Carene","Detail","Ferrures"]:
  var piece=navire.get_node("sambouk/"+nom)
  var a=piece.mesh.surface_get_arrays(0)
  a[Mesh.ARRAY_TANGENT]=null
  adapter(a,true)
  if nom=="Detail":oter_pare_battage(a)
  piece.mesh=ArrayMesh.new()
  piece.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
 var greement=navire.get_node("sambouk/Greement")
 var brins=greement.mesh.surface_get_arrays(0)
 larguer_galhauban(brins)
 greement.mesh=ArrayMesh.new()
 greement.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,brins)
 toile=navire.get_node("sambouk/Toile")
 var dessin=preload("res://art/ports/aden/platelage.gd").new()
 passerelle=dessin.construire(port,false)
 amarres=dessin.construire(port,true)
 for mou in [3.6,2.3,1.5,1.]:
  dessin.mou=mou
  var etat=dessin.construire(port,true)
  tensions.append(etat.mesh)
  etat.free()
 dessin.mou=1.
 var montants=dessin.construire(navire,false,true)
 montants.position=Vector3(-4.95,0,-20.3)

func poser(t:float):
 amarres.visible=t>0.
 if not tensions.is_empty():amarres.mesh=tensions[clampi(int(t*4.),0,3)]
 passerelle.visible=t>.42
 passerelle.position.y=.48*(1.-smoothstep(.42,1.,t))

func manoeuvre(navire,temps:float,sortie:bool):
 var pivot=smoothstep(3.,6.9,temps)
 var angle=0. if sortie else -PI*.5*(1.-pivot)
 var centre=Vector3(4.95,0,25.9)
 if sortie:
  centre.z+=19.*pow(clampf((temps-.85)/2.15,0.,1.),1.6)
  poser(1.-temps/.85)
 else:
  var recul=smoothstep(6.6,10.6,temps)
  centre=Vector3(5.6+27.*pow(maxf(0.,1.-temps/4.7),1.45),0,51.-7.5*smoothstep(3.1,6.6,temps))
  centre=centre.lerp(Vector3(4.95,0,25.9),recul)
  poser((temps-10.6)/1.4)
 var ris=1.-smoothstep(8.9,10.6,temps) if not sortie else 0.
 toile.material_override.set_shader_parameter("ris",ris)
 navire.rotation.y=angle
 navire.position=centre-CENTRE.rotated(Vector3.UP,angle)
