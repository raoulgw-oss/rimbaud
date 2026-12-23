extends RefCounted
# Un lot mobile pour le tablier, un second pour les amarres.
var st:SurfaceTool
var mat:ShaderMaterial
## Mou des amarres : 1 = tendues, plus = creux qui pend vers l'eau.
var mou:=1.
const BOIS=Color(.46,.29,.16)
const FER=Color(.21,.16,.13)
const CORDE=Color(.74,.56,.34)
const Z=21.4

func quad(a,b,c,d,teinte,u,v):
 var n=(c-a).cross(b-a).normalized()
 for i in [0,1,2,0,2,3]:
  st.set_normal(n)
  st.set_color(teinte)
  st.set_uv(Vector2(u if i in [1,2] else 0.,(v if i>=2 else 0.)+a.z*.17))
  st.add_vertex([a,b,c,d][i])

# Bois équarri avec chanfreins, fil orienté dans la longueur.
func bois(a:Vector3,b:Vector3,l:float,h:float,col:Color):
 var z=(b-a).normalized().cross(Vector3.UP).normalized()
 var y=z.cross((b-a).normalized())
 var r=minf(.007,minf(l,h)*.2)
 var coins=[]
 for p in [Vector2(-l/2+r,h/2),Vector2(l/2-r,h/2),Vector2(l/2,h/2-r),Vector2(l/2,-h/2+r),Vector2(l/2-r,-h/2),Vector2(-l/2+r,-h/2),Vector2(-l/2,-h/2+r),Vector2(-l/2,h/2-r)]:
  coins.append(z*p.x+y*p.y)
 for i in 8:
  var p=coins[i-1]
  var q=coins[i]
  quad(a+p,b+p,b+q,a+q,col,a.distance_to(b),p.distance_to(q))
 for i in [1,3,5]:
  quad(a+coins[0],a+coins[i],a+coins[i+1],a+coins[i+2],col.darkened(.2),l,h)
  quad(b+coins[0],b+coins[i+2],b+coins[i+1],b+coins[i],col.darkened(.2),l,h)

func brin(points:Array,r:float,c=CORDE):
 var precedent=[]
 var axe=Vector3.RIGHT
 for i in points.size():
  var t=(points[mini(i+1,points.size()-1)]-points[maxi(i-1,0)]).normalized()
  if absf(axe.dot(t))>.98:axe=Vector3.UP
  var v=t.cross(axe).normalized()
  axe=v.cross(t)
  var anneau=[]
  for j in 8:anneau.append(points[i]+r*axe.rotated(t,j*TAU/8.))
  if i:
   for j in 8:quad(precedent[j-1],anneau[j-1],anneau[j],precedent[j],c,points[i].distance_to(points[i-1]),r)
  precedent=anneau

func amarre(a,b,creux):
 var ligne=[]
 for i in 17:
  var t=i/16.
  ligne.append(a.lerp(b,t)-Vector3.UP*4.*creux*t*(1.-t))
 brin(ligne,.023)

func tours(p,rayon):
 var boucle=[]
 for j in 49:
  var t=j/48.
  boucle.append(p+Vector3(cos(4*PI*t)*rayon,.094*t,sin(4*PI*t)*rayon))
 brin(boucle,.022)
 brin([p+Vector3(rayon,.11,0),p+Vector3(rayon+.039,.07,.02),p+Vector3(rayon+.035,-.028,.04),p+Vector3(rayon+.06,-.13,.044)],.019)

func construire(port,liens,montants=false):
 st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 if montants:
  for cote in [-1,1]:
   var pied=Vector3(2.79,0,Z+cote*.652)
   brin([pied,pied+Vector3.UP*.69],.083,BOIS)
   for y in [.12,.55]:brin([pied+Vector3.UP*y,pied+Vector3.UP*(y+.038)],.088,FER)
 elif liens:
  for paire in [[20.5,20.13,3.01],[28.96,29.53,3.12]]:
   var p=Vector3(1.47,.38,paire[0])
   tours(p,.156)
   amarre(p+Vector3(.155,.09,0),Vector3(paire[2],.54,paire[1]),.22*mou)
 else:
  passerelle_bois()
 var m=MeshInstance3D.new()
 m.mesh=st.commit()
 if not mat:
  mat=ShaderMaterial.new()
  mat.shader=preload("res://art/ports/aden/platelage.gdshader")
  mat.set_shader_parameter("grain",preload("res://art/ports/aden/weathered_planks_diff_1k.jpg"))
 m.material_override=mat
 port.add_child(m)
 return m

# Pente de la passerelle : du platelage du ponton au seuil du pavois.
const X0=1.2
const X1=2.9
const Y0=.034
const Y1=.268
static func pente(x:float)->float:
 return lerpf(Y0,Y1,clampf((x-X0)/(X1-X0),0.,1.))

func clou(p:Vector3):
 brin([p,p+Vector3.UP*.006],.0085,FER)

# Passerelle de boutre : cinq madriers inégaux sur deux longrines, tasseaux
# cloués en travers, seuil posé dans l'ouverture du pavois, marchepied à bord,
# main courante en corde d'un seul côté.
func passerelle_bois():
 var largeurs=[.214,.236,.198,.227,.209]
 var teintes=[.04,.12,.16,.09,.01]
 var retraits=[[.012,.0],[.0,.021],[.026,.006],[.004,.015],[.017,.0]]
 var z=Z-.556
 for i in 5:
  var l=largeurs[i]
  var c=z+l*.5
  var col=BOIS.lightened(teintes[i]).lerp(Color(.5,.42,.33),.12*(i%2))
  var a=X0+retraits[i][0]
  var b=X1+.06-retraits[i][1]
  # Madrier épais, fléchi au milieu, rives inégales et bouts ébréchés.
  var e=.032
  var pts=[a,lerpf(a,b,.34),lerpf(a,b,.67),b]
  var rives=[.0,-.011*(1+i%2),.007,-.004*i]
  for k in 3:
   var x0=pts[k]
   var x1=pts[k+1]
   var f0=-.006*sin(PI*(x0-a)/(b-a))
   var f1=-.006*sin(PI*(x1-a)/(b-a))
   var w=l-.009+rives[k]*.5+rives[k+1]*.5
   var c2=c+.0025*(i-2)*(k-1)+.004*sin(i*3.+k)
   var teinte=col.lerp(Color(.62,.5,.36),.035*k*(1-i%2))
   bois(Vector3(x0,pente(x0)+e+f0,c2),Vector3(x1,pente(x1)+e+f1,c2),w,.064,teinte)
  z+=l
 # Longrines sous les madriers, débordant à terre pour caler sur le ponton.
 for cote in [-1,1]:
  var zz=Z+cote*.43
  bois(Vector3(X0-.05,pente(X0)-.052,zz),Vector3(X1+.03,pente(X1)-.052,zz),.082,.06,BOIS.darkened(.18))
 # Tasseaux antidérapants, espacés à la main, deux clous à chaque madrier.
 for x in [1.37,1.63,1.88,2.16,2.41,2.67]:
  var y=pente(x)+.064+.013
  var biais=.012*sin(x*9.)
  bois(Vector3(x-biais,y,Z-.53),Vector3(x+biais,y,Z+.53),.046,.026,BOIS.lightened(.07))
  for dz in [-.45,-.22,.0,.23,.44]:clou(Vector3(x,y+.013,Z+dz))
 # Seuil dans l'ouverture du pavois et marchepied à bord.
 bois(Vector3(X1+.02,Y1-.098,Z-.64),Vector3(X1+.02,Y1-.098,Z+.64),.17,.13,BOIS.darkened(.08))
 # Marchepied : une marche sur deux joues, usée au milieu.
 bois(Vector3(X1+.34,.122,Z-.44),Vector3(X1+.34,.122,Z+.44),.24,.04,BOIS.lightened(.04))
 for dz in [-.4,.4]:bois(Vector3(X1+.34,.05,Z+dz),Vector3(X1+.34,.05,Z+dz*1.06),.22,.1,BOIS.darkened(.12))
 # Garcettes : la tête de la passerelle est saisie aux deux montants.
 for cote in [-1,1]:
  var pied=Vector3(2.79,0,Z+cote*.652)
  tours(pied+Vector3.UP*.33,.105)
  var bout=Vector3(X1-.03,Y1+.01,Z+cote*.43)
  amarre(bout,pied+Vector3(-.09,.36,0),.02)
  brin([bout+Vector3(0,-.07,cote*-.05),bout+Vector3(0,.03,cote*.05),bout+Vector3(.04,.04,cote*.06),bout+Vector3(.05,-.07,cote*-.04)],.014)
 # Pied de la passerelle amarré au pieu du ponton.
 tours(Vector3(1.47,.204,20.5),.147)
 amarre(Vector3(X0+.05,pente(X0)+.02,Z-.43),Vector3(1.53,.28,20.62),.03)
 # Main courante en corde, côté avant : du pieu du ponton au montant du pavois.
 tours(Vector3(1.47,.24,22.25),.142)
 amarre(Vector3(1.47,.33,22.25)+Vector3(.12,0,-.06),Vector3(2.79,.66,Z+.66),.035)
