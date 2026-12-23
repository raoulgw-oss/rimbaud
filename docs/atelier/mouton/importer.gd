extends SceneTree
## godot --headless -s docs/atelier/mouton/importer.gd -- /tmp/mouton.json res://art/bibliotheque/animaux/mouton.res
## Range le modèle et prépare ses versions allégées, que le moteur choisit selon la distance.
func _initialize():
 var args=OS.get_cmdline_user_args()
 var d=JSON.parse_string(FileAccess.get_file_as_string(args[0]))
 var a=[];a.resize(Mesh.ARRAY_MAX)
 var v=PackedVector3Array();var n=PackedVector3Array();var uv=PackedVector2Array();var c=PackedColorArray()
 for k in d.v.size():
  v.append(Vector3(d.v[k][0],d.v[k][1],d.v[k][2]))
  n.append(Vector3(d.n[k][0],d.n[k][1],d.n[k][2]))
  uv.append(Vector2(d.uv[k][0],d.uv[k][1]))
  c.append(Color(d.c[k][0],d.c[k][1],d.c[k][2]))
 a[Mesh.ARRAY_VERTEX]=v;a[Mesh.ARRAY_NORMAL]=n;a[Mesh.ARRAY_TEX_UV]=uv;a[Mesh.ARRAY_COLOR]=c;a[Mesh.ARRAY_INDEX]=PackedInt32Array(d.i)
 var im=ImporterMesh.new()
 im.add_surface(Mesh.PRIMITIVE_TRIANGLES,a)
 im.generate_lods(60.,25.,[])
 for k in im.get_surface_lod_count(0):print("allégé ",k," : ",im.get_surface_lod_indices(0,k).size()/3)
 var m=im.get_mesh()
 print(ResourceSaver.save(m,args[1],ResourceSaver.FLAG_COMPRESS)," ",m.get_aabb())
 quit()
