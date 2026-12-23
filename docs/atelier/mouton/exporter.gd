extends SceneTree
func _initialize():
 var s=load("res://art/ports/aden/aden.tscn").instantiate()
 root.add_child(s)
 await process_frame
 var m:Mesh=s.cargaison.objets["moutons"].multimesh.mesh
 var a=m.surface_get_arrays(0)
 var d={"v":[],"n":[],"uv":[],"c":[],"i":Array(a[Mesh.ARRAY_INDEX])}
 for k in a[0].size():
  d.v.append([a[0][k].x,a[0][k].y,a[0][k].z])
  d.uv.append([a[4][k].x,a[4][k].y])
  d.c.append([a[3][k].r,a[3][k].g,a[3][k].b])
 var f=FileAccess.open("/tmp/mouton.json",FileAccess.WRITE)
 f.store_string(JSON.stringify(d))
 quit()
