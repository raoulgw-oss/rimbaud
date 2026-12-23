extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(1280,720)
 var s=load("res://art/ports/aden/aden.tscn").instantiate()
 root.add_child(s)
 s.set_process(false)
 s.set_physics_process(false)
 s.aller_a("vue_marche")
 s.aide=false
 s.stats.hide()
 s.message.hide()
 s.qualite="detail"
 s.epaule=true
 s.cam.make_current()
 s.direction_vue=s.angle
 s.recul=1.
 s.suivre(.033,s.position_sol)
 print("V ",s.capitaine.visible," ",s.recul," ",s.position_sol," ",s.nakhoda!=null)
 if not s.capitaine.visible:quit(1);return
 var h=s.capitaine
 var ancien=1
 for b in [false,true,true,false]:
  h.layers=0 if b else ancien
  s.nakhoda.visible=b
  var debut=0
  var total=0
  var appels=0
  for i in 16:
   if i==4:debut=Time.get_ticks_usec()
   var phase=TAU*i/16.
   if b:s.nakhoda.avancer(phase,1.,s.cam)
   else:
    h.material_override.set_shader_parameter("pas",phase)
    h.material_override.set_shader_parameter("marche",1.)
   s.ombre_capitaine.material_override.set_shader_parameter("pas",phase)
   s.ombre_capitaine.material_override.set_shader_parameter("marche",1.)
   await RenderingServer.frame_post_draw
   if i>=4:
    total+=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
    appels+=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
  print("V ",b," ",12000000./(Time.get_ticks_usec()-debut)," ",total/12," ",appels/12)
  root.get_texture().get_image().save_png(OS.get_environment("DEST")+str(b)+".png")
 s.queue_free()
 for i in 3:await process_frame
 quit()
