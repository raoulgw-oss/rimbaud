extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(784,560)
 var c=Camera3D.new()
 root.add_child(c)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=2.04
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 c.position=Vector3(0,.87,5)
 var sujets=[]
 for profil in [false,true]:
  var cadre=Node3D.new()
  root.add_child(cadre)
  cadre.rotation.y=PI/2 if profil else 0.
  cadre.position.x=-1.02 if profil else -.80
  var h=load("res://pas.gd").new()
  h.lecture=false
  h.trajet=load("res://foulee.gd").new(1.84,0.)
  cadre.add_child(h)
  sujets.append(h)
 var dest=OS.get_environment("DEST")
 for q in 2:
  for h in sujets:h.ajuster(float(q))
  for i in 36:
   var t=1.74+.04*i
   for h in sujets:h.sequence(t)
   await process_frame
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(dest+"/%d-%02d.png"%[q,i])
 quit()
