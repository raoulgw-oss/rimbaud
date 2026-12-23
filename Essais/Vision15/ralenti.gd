extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(640,480)
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var c=Camera3D.new()
 root.add_child(c)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.78
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 h.ajuster(0.)
 for i in 40:
  h.sequence((1.70+i*.01)*.54)
  var cible=h.position+Vector3.UP*.32
  c.position=cible+Vector3(-3,0,0)
  c.look_at(cible)
  await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(OS.get_environment("DEST")+"/%02d.png"%i)
 quit()
