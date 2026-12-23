extends SceneTree
func _initialize():
 var d=JSON.parse_string(FileAccess.get_file_as_string("/tmp/mouton_doux.json"))
 var a=[];a.resize(Mesh.ARRAY_MAX)
 var v=PackedVector3Array();var n=PackedVector3Array();var uv=PackedVector2Array();var c=PackedColorArray()
 for k in d.v.size():
  v.append(Vector3(d.v[k][0],d.v[k][1],d.v[k][2]))
  n.append(Vector3(d.n[k][0],d.n[k][1],d.n[k][2]))
  uv.append(Vector2(d.uv[k][0],d.uv[k][1]))
  c.append(Color(d.c[k][0],d.c[k][1],d.c[k][2]))
 a[Mesh.ARRAY_VERTEX]=v;a[Mesh.ARRAY_NORMAL]=n;a[Mesh.ARRAY_TEX_UV]=uv;a[Mesh.ARRAY_COLOR]=c
 var st=SurfaceTool.new()
 st.create_from_arrays(a)
 st.index()
 var m=st.commit()
 print(ResourceSaver.save(m,"res://art/bibliotheque/animaux/mouton.res",ResourceSaver.FLAG_COMPRESS)," ",m.get_aabb())
 quit()
