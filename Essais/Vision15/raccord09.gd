extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(1280,640)
 var c=Camera3D.new()
 root.add_child(c)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=1.30
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 c.position=Vector3(0,1.095,5)
 var sujets=[]
 for j in 2:
  var cadre=Node3D.new()
  root.add_child(cadre)
  cadre.position.x=(j-.5)*1.30
  cadre.rotation.y=1.10
  var h=load("res://pas.gd").new()
  h.lecture=false
  h.trajet=load("res://foulee.gd").new(1.38,PI/2)
  cadre.add_child(h)
  h.ajuster(1.)
  sujets.append(h)
 for i in 2:
  # Fin du premier segment à 4,62 s, puis entrée du deuxième au même instant.
  sujets[0].sequence(0.,4.22 if i==0 else 0.)
  sujets[1].sequence(0.,4.62)
  await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(OS.get_environment("DEST")+"/r%d.png"%i)
 quit()
