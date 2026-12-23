extends SceneTree
# Comparer les tableaux sérialisés et le niveau le plus bas sous chaque pied.
func _initialize():
 var m=load("res://bas26.res")
 var b=load("res://bas27.res")
 var a=m.get("_surfaces")
 var c=b.get("_surfaces")
 for k in a[0]:
  if k!="lods" and a[0][k]!=c[0][k]:
   push_error("Écart de près "+k)
   quit(1)
   return
 print("Pleine définition identique hors indices de distance")
 for mesh in [m,b]:
  var pos=mesh.surface_get_arrays(0)[0]
  var n=0
  for lod in RenderingServer.mesh_get_surface(mesh.get_rid(),0).lods:
   n+=1
   var x=lod.index_data
   var y=[1.,1.]
   for i in range(0,x.size(),2):
    var v=pos[x.decode_u16(i)]
    var cote=int(v.x>0)
    y[cote]=minf(y[cote],v.y)
   print("version ",26 if mesh==m else 27," niveau ",n," triangles ",x.size()/6," écart au sol au repos en mm ",(y[0]-.003)*1000.," ",(y[1]-.003)*1000.)
 quit()
