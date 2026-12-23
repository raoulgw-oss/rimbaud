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
 Engine.time_scale=0.
 var env=s.cam.environment
 var ultra=env.volumetric_fog_enabled
 print("initial ",env.fog_enabled," volume ",ultra)
 for vue in ["vue_bout_du_quai","vue_marche"]:
  s.aller_a(vue)
  s.direction_vue=s.angle
  s.suivre(.033,s.position_sol)
  for k in [0,1,2,3]:
   var active=k==0 or k==3
   env.fog_enabled=active
   if ultra:env.volumetric_fog_enabled=active
   for j in (2 if ultra else 5):await RenderingServer.frame_post_draw
   var n=4 if ultra else 14
   var t=Time.get_ticks_usec()
   for j in n:await RenderingServer.frame_post_draw
   print(vue," ",active," ",(Time.get_ticks_usec()-t)/1000./n," ms")
   if k<2:root.get_texture().get_image().save_png(OS.get_environment("DEST")+vue+str(k)+".png")
 quit()
