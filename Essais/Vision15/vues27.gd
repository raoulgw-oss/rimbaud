extends SceneTree
# Diagnostic à cadrage constant. Imposer les indices sans faire varier le zoom.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var m=h.morceaux.filter(func(x):return x.name=="Bas")[0]
 var c=Camera3D.new()
 root.add_child(c)
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 root.size=Vector2i(640,380)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.29
 var d=OS.get_environment("DEST")
 for chemin in OS.get_cmdline_user_args():
  var source=load(chemin)
  var niveaux=RenderingServer.mesh_get_surface(source.get_rid(),0).lods
  for n in [0,1,3,4,6]:
   var a=source.surface_get_arrays(0)
   if n>0:
    var brut=niveaux[n-1].index_data
    var idx=PackedInt32Array()
    for k in range(0,brut.size(),2):idx.append(brut.decode_u16(k))
    a[Mesh.ARRAY_INDEX]=idx
   var copie=ArrayMesh.new()
   copie.add_blend_shape("Fort")
   copie.blend_shape_mode=source.blend_shape_mode
   copie.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,source.surface_get_blend_shape_arrays(0))
   m.mesh=copie
   for q in 2:
    h.ajuster(float(q))
    for j in 2:
     h.sequence([0.,2.4][j])
     var sk=h.squelette
     var centre=sk.global_transform*sk.get_bone_global_pose(sk.find_bone("foot_l")).origin
     centre.y+=.022
     centre.z+=.04
     c.position=centre+[Vector3(1,.08,.28),Vector3(1,.075,0)][j]
     c.look_at(centre)
     await process_frame
     await RenderingServer.frame_post_draw
     var nom=chemin.get_file().get_basename()
     root.get_texture().get_image().save_png(d+"/%s_%d_%d_%d.png"%[nom,n,q,j])
 quit()
