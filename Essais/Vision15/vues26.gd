extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var c=Camera3D.new()
 root.add_child(c)
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 root.size=Vector2i(640,380)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.30
 var d=OS.get_environment("DEST")
 for q in 2:
  h.ajuster(float(q))
  for j in 4:
   h.sequence([0.,0.,0.,.54*1.07][j])
   var sk=h.squelette
   var centre=sk.global_transform*sk.get_bone_global_pose(sk.find_bone("foot_l")).origin
   centre.y=.10
   centre.z+=.044
   if j in [1,2]:centre.x=0.
   c.size=[.26,.34,.29,.28][j]
   c.position=centre+[Vector3(1,.045,0),Vector3(.65,.38,1),Vector3(0,.27,1),Vector3(1,.12,0)][j]
   c.look_at(centre)
   await process_frame
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(d+"/%d_%d.png"%[q,j])
 quit()
