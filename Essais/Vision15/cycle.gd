extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(336,560)
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var c=Camera3D.new()
 root.add_child(c)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=2.04
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 var sk=h.squelette
 for q in 2:
  h.ajuster(float(q))
  for i in 27:
   h.sequence(.54+i*.04)
   var cible=h.position+Vector3.UP*.87
   c.position=cible+Vector3(-3,0,0)
   c.look_at(cible)
   await process_frame
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(OS.get_environment("DEST")+"/%d-%02d.png"%[q,i])
 quit()
