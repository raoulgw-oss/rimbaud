extends SceneTree
# Le signe de la hauteur repère le côté sans ajouter de canal.
func _initialize():
 var a=load("res://bas36.res")
 var b=load(OS.get_cmdline_user_args()[0])
 var erreurs=0
 var s=a.get("_surfaces")[0]
 var t=b.get("_surfaces")[0]
 for cle in ["vertex_data","blend_shapes","skin_data","bone_aabbs","index_data","lods","vertex_count","index_count","aabb","format"]:
  if s[cle]!=t[cle]:
   print("différence ",cle)
   erreurs+=1
 var x=a.surface_get_arrays(0)
 var y=b.surface_get_arrays(0)
 for j in x.size():
  if j!=Mesh.ARRAY_TEX_UV and x[j]!=y[j]:erreurs+=1
 var uv=y[Mesh.ARRAY_TEX_UV]
 var n=[0,0]
 for j in uv.size():
  if x[Mesh.ARRAY_TEX_UV][j]!=Vector2(uv[j].x,absf(uv[j].y)):erreurs+=1
  if uv[j]==Vector2.ZERO:continue
  n[int(uv[j].y>0)]+=1
  if signf(y[0][j].x)!=signf(uv[j].y):erreurs+=1
 print("sommets ",uv.size()," cuir par côté ",n)
 var jeux=[y[Mesh.ARRAY_INDEX]]
 for niveau in RenderingServer.mesh_get_surface(b.get_rid(),0).lods:
  var brut=niveau.index_data
  var idx=PackedInt32Array()
  for k in range(0,brut.size(),2):idx.append(brut.decode_u16(k))
  jeux.append(idx)
 for indices in jeux:
  var mixtes=0
  for i in range(0,indices.size(),3):
   for j in [1,2]:
    if signf(uv[indices[i+j]].y)!=signf(uv[indices[i]].y):
     mixtes+=1
     break
  print("triangles ",indices.size()/3," mixtes ",mixtes)
  erreurs+=mixtes
 print("erreurs ",erreurs)
 quit(int(erreurs>0))
