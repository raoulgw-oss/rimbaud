extends SceneTree
# Un seul changement permis dans les attributs du Bas, le patron UV du cuir.
func _initialize():
 var a=load("res://bas31.res")
 var b=load("res://bas36.res")
 var erreurs=0
 var s=a.get("_surfaces")[0]
 var t=b.get("_surfaces")[0]
 for cle in ["vertex_data","blend_shapes","skin_data","bone_aabbs","index_data","lods","vertex_count","index_count","aabb"]:
  if s[cle]!=t[cle]:
   print("différence ",cle)
   erreurs+=1
 if (s.format|Mesh.ARRAY_FORMAT_TEX_UV)!=t.format:erreurs+=1
 var x=a.surface_get_arrays(0)
 var y=b.surface_get_arrays(0)
 for j in x.size():
  if j!=Mesh.ARRAY_TEX_UV and x[j]!=y[j]:erreurs+=1
 var uv=y[Mesh.ARRAY_TEX_UV]
 var n=0
 var max_y=0.
 for j in uv.size():
  if uv[j]==Vector2.ZERO:continue
  n+=1
  max_y=maxf(max_y,y[0][j].y)
  if uv[j]!=Vector2(y[0][j].z,y[0][j].y)*1000.:erreurs+=1
 if n!=1144 or max_y>.155:erreurs+=1
 print("sommets ",uv.size()," cuir ",n," y max ",max_y)
 var jeux=[y[Mesh.ARRAY_INDEX]]
 for niveau in RenderingServer.mesh_get_surface(b.get_rid(),0).lods:
  var brut=niveau.index_data
  var idx=PackedInt32Array()
  for k in range(0,brut.size(),2):idx.append(brut.decode_u16(k))
  jeux.append(idx)
 for indices in jeux:
  var mixtes=0
  for i in range(0,indices.size(),3):
   var nombre=0
   for j in 3:nombre+=int(uv[indices[i+j]]!=Vector2.ZERO)
   if nombre==1 or nombre==2:mixtes+=1
  print("triangles ",indices.size()/3," mixtes cuir et tissu ",mixtes)
  erreurs+=mixtes
 print("erreurs ",erreurs)
 quit(int(erreurs>0))
