extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(1344,560)
 var c=Camera3D.new()
 root.add_child(c)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=2.04
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 c.position=Vector3(0,.87,5)
 var sujets=[]
 for q in [0.,1.]:
  for angle in [90.,-90.]:
   var cadre=Node3D.new()
   root.add_child(cadre)
   cadre.position.x=(sujets.size()-1.5)*1.224
   var h=load("res://pas.gd").new()
   h.lecture=false
   h.trajet=load("res://foulee.gd").new(1.84,deg_to_rad(angle))
   cadre.add_child(h)
   h.ajuster(q)
   sujets.append(h)
 var dest=OS.get_environment("DEST")
 for i in 55:
  for h in sujets:h.sequence(h.trajet.debut_pivot+(i-17)*.04)
  await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(dest+"/%02d.png"%i)
 quit()
