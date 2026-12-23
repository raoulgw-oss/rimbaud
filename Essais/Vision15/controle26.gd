extends SceneTree
# Comparer les tableaux réimportés des deux extrêmes.
func _initialize():
 var o=load("res://atelier.glb").instantiate()
 var ancien=o.find_child("Bas",true,false).mesh
 var nouveau=load("res://bas26.res")
 var ia=ancien.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
 var ib=nouveau.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
 print("Triangles Bas ",ia.size()/3," puis ",ib.size()/3)
 assert(ia==ib.slice(0,ia.size()))
 assert(ib.size()==ia.size()+84*3)
 var erreurs=0
 for q in 2:
  var a=ancien.surface_get_arrays(0) if not q else ancien.surface_get_blend_shape_arrays(0)[0]
  var b=nouveau.surface_get_arrays(0) if not q else nouveau.surface_get_blend_shape_arrays(0)[0]
  var v=a[0]
  var w=b[0]
  var deplaces=0
  var minimum=INF
  var maximum=-INF
  var aire=INF
  var inverses=0
  var mince=INF
  var epais=-INF
  var avant=INF
  var talon=INF
  for i in v.size():
   if v[i]!=w[i]:
    deplaces+=1
    if v[i].y>.201:erreurs+=1
   if v[i].y<.004:
    minimum=minf(minimum,w[i].z)
    maximum=maxf(maximum,w[i].z)
   if roundi(v[i].y*1000.)==19:
    var h=w[i].y*1000.-3.
    if v[i].z>.150:
     mince=minf(mince,h)
     epais=maxf(epais,h)
    if v[i].z<0.:talon=minf(talon,h)
    avant=minf(avant,h)
  for t in range(0,ib.size(),3):
   var i=ib[t]
   var j=ib[t+1]
   var k=ib[t+2]
   if v[i].y>.22:continue
   var n=(w[j]-w[i]).cross(w[k]-w[i])
   aire=minf(aire,n.length()*500000.)
   if t>=ia.size():
    if n.y<=0.:inverses+=1
   elif n.dot((v[j]-v[i]).cross(v[k]-v[i]))<=0.:inverses+=1
  print("volume ",q," sommets déplacés ",deplaces," aire min mm² ",aire," orientations opposées ",inverses)
  print("z bas mm ",minimum*1000.," à ",maximum*1000.," hauteur trépointe avant mm ",mince," à ",epais," talon ",talon)
  if inverses or aire<.001:erreurs+=1
 o.free()
 quit(int(erreurs>0))
