extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(1280,720)
 var s=load("res://art/ports/aden/aden.tscn").instantiate()
 root.add_child(s)
 s.set_process(false)
 s.set_physics_process(false)
 s.aller_a("comptoir_said")
 s.aide=false
 s.stats.hide()
 s.message.hide()
 s.qualite="detail"
 s.epaule=true
 s.cam.make_current()
 s.direction_vue=s.angle
 s.recul=1.
 s.suivre(.033,s.position_sol)
 s.fond[0].show()
 s.fond_loin[0].hide()
 var c=s.cam
 for i in 4:
  c.position=[Vector3(-5,1.82,-.45),Vector3(-5,1.6,-2),Vector3(-5,1.45,-2),Vector3(-5,1.7,-2.2)][i]
  c.look_at([Vector3(-5,1,-4),Vector3(-7,.8,-3.5),Vector3(-3,.8,-3.5),Vector3(-5,.8,-5)][i])
  for j in 3:await RenderingServer.frame_post_draw
  print("calls ",root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
  root.get_texture().get_image().save_png(OS.get_environment("DEST")+str(i)+".png")
 quit()
