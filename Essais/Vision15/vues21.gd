extends SceneTree
func _initialize():go.call_deferred()
func touche(etat):
 var e=InputEventKey.new()
 e.keycode=KEY_RIGHT
 e.pressed=etat
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func go():
 root.size=Vector2i(600,640)
 var p=load("res://clavier.tscn").instantiate()
 root.add_child(p)
 p.set_physics_process(false)
 p.info.hide()
 var c=p.camera
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=1.94
 c.position=Vector3(.23,.86,4)
 c.rotation=Vector3.ZERO
 var d=OS.get_environment("DEST")
 for q in 2:
  p.humain.ajuster(float(q))
  p.cadre.transform=Transform3D(Basis(Vector3.UP,PI*.5),Vector3.ZERO)
  p.vitesse=.45
  p.cible=.45
  p.origine=0.
  touche(true)
  for k in range(1,253):
   if k==13:touche(false)
   p.avancer(1./120.,p.direction())
   if k in [12,48,96,156,252]:
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(d+"/%d_%03d.png"%[q,k])
  print("volume ",q," arret ",p.cadre.position)
 quit()
