extends RefCounted
# Un lot mobile pour le tablier, un second pour les amarres.
var st:SurfaceTool
var mat:ShaderMaterial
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
   amarre(p+Vector3(.155,.09,0),Vector3(paire[2],.54,paire[1]),.22)
 else:
  var z=Z-.564
  for i in 6:
   var l=[.181,.204,.167,.195,.184,.197][i]
   var milieu=z+l*.5
   var couleur=BOIS.lightened([.05,.11,.14,.12,.07,.03][i])
   bois(Vector3(1.23+.01*sin(i),.018,milieu),Vector3(3.11+.012*cos(i),.059,milieu),l-.005,.056,couleur)
   z+=l
  for cote in [-1,1]:
   z=Z+cote*.533
   bois(Vector3(1.51,-.045,z),Vector3(2.61,-.021,z),.086,.092,BOIS)
   bois(Vector3(1.24,.056,z),Vector3(3.09,.097,z),.052,.051,BOIS)
   var pied=Vector3(2.79,0,Z+cote*.652)
   tours(pied+Vector3.UP*.25,.105)
   amarre(Vector3(2.62,.1,z),pied+Vector3(-.09,.31,0),.018)
  for i in 5:
   var x=1.5+i*.332
   var y=.061+(x-1.23)*.022
   bois(Vector3(x,y,Z-.48),Vector3(x,y,Z+.48),.043,.026,BOIS.lightened(.05))
   for dz in [-.415,.415]:
    brin([Vector3(x,y+.012,Z+dz),Vector3(x,y+.017,Z+dz)],.011,FER)
  amarre(Vector3(1.5,.67,22.2),Vector3(2.79,.62,Z+.65),.082)
  amarre(Vector3(1.51,.1,Z-.52),Vector3(1.53,.28,20.62),.029)
  tours(Vector3(1.47,.204,20.5),.147)
 var m=MeshInstance3D.new()
 m.mesh=st.commit()
 if not mat:
  mat=ShaderMaterial.new()
  mat.shader=preload("res://art/ports/aden/platelage.gdshader")
  mat.set_shader_parameter("grain",preload("res://art/ports/aden/weathered_planks_diff_1k.jpg"))
 m.material_override=mat
 port.add_child(m)
 return m
