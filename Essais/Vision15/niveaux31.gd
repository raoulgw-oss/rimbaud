extends SceneTree
# Triangles de l'avant de la chaussure à tous les niveaux de détail du Bas.
func _initialize():
 var m=load("res://bas30.res")
 var n=load("res://bas31.res")
 var niveaux=[m.surface_get_arrays(0)[Mesh.ARRAY_INDEX]]
 for lod in RenderingServer.mesh_get_surface(m.get_rid(),0).lods:
  var indices=PackedInt32Array()
  for i in range(0,lod.index_data.size(),2):indices.append(lod.index_data.decode_u16(i))
  niveaux.append(indices)
 var erreurs=0
 print("volume,niveau,triangles_bas,faces_modifiees,aire_min_mm2,variation_max_deg,inversions")
 for q in 2:
  var p=m.surface_get_arrays(0)[0] if not q else m.surface_get_blend_shape_arrays(0)[0][0]
  var v=n.surface_get_arrays(0)[0] if not q else n.surface_get_blend_shape_arrays(0)[0][0]
  for l in niveaux.size():
   var indices=niveaux[l]
   var inv=0
   var aire=INF
   var angle=0.
   var nombre=0
   for t in range(0,indices.size(),3):
    var i=indices[t]
    var j=indices[t+1]
    var k=indices[t+2]
    if p[i]==v[i] and p[j]==v[j] and p[k]==v[k]:continue
    nombre+=1
    var u=(p[j]-p[i]).cross(p[k]-p[i])
    var w=(v[j]-v[i]).cross(v[k]-v[i])
    if u.dot(w)<=0.:inv+=1
    aire=minf(aire,w.length()*500000.)
    angle=maxf(angle,rad_to_deg(u.angle_to(w)))
   print("%d,%d,%d,%d,%.4f,%.3f,%d"%[q,l,indices.size()/3,nombre,aire,angle,inv])
   erreurs+=inv
 quit(int(erreurs>0))
