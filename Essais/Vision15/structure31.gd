extends SceneTree
# Comparer les tableaux du modèle générique de part et d’autre du raccord.
func _initialize():
 var debut=load("res://bas30.res")
 var fin=load("res://bas31.res")
 var a=debut.get("_surfaces")[0]
 var b=fin.get("_surfaces")[0]
 for k in ["index_data","lods","skin_data","attribute_data","format","vertex_count","index_count"]:
  if a[k]!=b[k]:
   push_error(k)
   quit(1)
   return
 var indices=debut.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
 var erreurs=0
 for q in 2:
  var origine=debut.surface_get_arrays(0) if not q else debut.surface_get_blend_shape_arrays(0)[0]
  var cible=fin.surface_get_arrays(0) if not q else fin.surface_get_blend_shape_arrays(0)[0]
  var p=origine[0]
  var v=cible[0]
  var mouvement=0.
  var nb=0
  var normals=0
  var min_y=1.
  var max_y=0.
  var aire_min=INF
  var inverses=0
  for i in v.size():
   if origine[1][i]!=cible[1][i]:normals+=1
   if p[i]==v[i] and origine[1][i]==cible[1][i]:continue
   nb+=1
   min_y=minf(min_y,p[i].y)
   max_y=maxf(max_y,p[i].y)
   mouvement=maxf(mouvement,p[i].distance_to(v[i]))
   if p[i].y<.020 or p[i].y>.075 or p[i].z<.100 or p[i].x!=v[i].x:erreurs+=1
  for t in range(0,indices.size(),3):
   var i=indices[t]
   var j=indices[t+1]
   var k=indices[t+2]
   if p[i]==v[i] and p[j]==v[j] and p[k]==v[k]:continue
   var normal=(v[j]-v[i]).cross(v[k]-v[i])
   if normal.dot((p[j]-p[i]).cross(p[k]-p[i]))<=0.:inverses+=1
   aire_min=minf(aire_min,normal.length()*500000.)
  print("volume ",q," sommets ",nb," normales ",normals," zone mm ",min_y*1000.," à ",max_y*1000.," déplacement max mm ",mouvement*1000.," aire min mm² ",aire_min," faces retournées ",inverses)
  erreurs+=inverses
 quit(int(erreurs>0))
