extends SceneTree
# Diagnostic de la bordure, indices imposés à cadrage constant.
func _initialize():go.call_deferred()
func imposer(m,source,n):
 var niveaux=RenderingServer.mesh_get_surface(source.get_rid(),0).lods
 var a=source.surface_get_arrays(0)
 if n>0:
  var brut=niveaux[mini(n,niveaux.size())-1].index_data
  var idx=PackedInt32Array()
  for k in range(0,brut.size(),2):idx.append(brut.decode_u16(k))
  a[Mesh.ARRAY_INDEX]=idx
 var copie=ArrayMesh.new()
 copie.add_blend_shape("Fort")
 copie.blend_shape_mode=source.blend_shape_mode
 copie.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,source.surface_get_blend_shape_arrays(0))
 m.mesh=copie
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var haut=h.morceaux.filter(func(x):return x.name=="Tunique")[0]
 var bas=h.morceaux.filter(func(x):return x.name=="Bas")[0]
 var temoin=load("res://atelier.glb").instantiate()
 var sources=[temoin.find_child("Tunique",true,false).mesh,haut.mesh]
 var pantalon=bas.mesh
 var c=Camera3D.new()
 root.add_child(c)
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 root.size=Vector2i(460,300)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.39
 var d=OS.get_environment("DEST")
 for n in 8:
  imposer(bas,pantalon,n)
  for s in 2:
   imposer(haut,sources[s],n)
   for q in 2:
    h.ajuster(float(q))
    h.sequence(.24)
    var centre=h.global_position+Vector3.UP*.805
    c.position=centre+Vector3(.1,.05,1)
    c.look_at(centre)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(d+"/%d_%d_%d.png"%[n,s,q])
 temoin.free()
 quit()
