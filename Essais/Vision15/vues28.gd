extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas27.gd" if OS.get_cmdline_user_args().has("--avant") else "res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var c=Camera3D.new()
 root.add_child(c)
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 root.size=Vector2i(640,500)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.62
 var d=OS.get_environment("DEST")
 for q in 2:
  h.ajuster(float(q))
  for j in 6:
   h.trajet=load("res://foulee.gd").new(1.84,deg_to_rad([45.,45.,45.,135.,-135.,180.][j]))
   h.sequence([2.46,2.50,3.15,3.37,3.37,4.68][j])
   var centre=h.global_position+Vector3.UP*.215
   c.position=centre+[Vector3(1,.04,.48),Vector3(-1,.13,.8),Vector3(.32,.23,1),Vector3(.17,.24,1),Vector3(.09,.16,1),Vector3(0,.15,-1)][j]
   c.look_at(centre)
   await process_frame
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(d+"/%d_%d.png"%[q,j])
 quit()
