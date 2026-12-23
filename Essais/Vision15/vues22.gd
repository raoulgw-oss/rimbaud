extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(540,640)
 var c=Camera3D.new()
 root.add_child(c)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.375
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 var h=load("res://pas.gd").new()
 root.add_child(h)
 h.lecture=false
 h.trajet=load("res://foulee.gd").new(0.,-PI/2.)
 h.trajet.apres_marche=true
 var dest=OS.get_environment("DEST")
 for q in 2:
  h.ajuster(float(q))
  for i in 4:
   h.sequence([.22,.275,.30,.275][i],0.)
   var centre=h.global_transform*Vector3(.20+.065*q,.84,.075)
   c.position=centre+h.global_basis*(Vector3(0,.4,3) if i<3 else Vector3(1.4,.4,3))
   c.look_at(centre)
   await process_frame
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(dest+"/%d_%d.png"%[q,i])
 quit()
