extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(1280,720)
 var s=load("res://art/ports/aden/aden.tscn").instantiate()
 root.add_child(s)
 s.set_process(false)
 s.set_physics_process(false)
 s.aller_a("vue_bout_du_quai")
 s.aide=false
 s.stats.hide()
 s.message.hide()
 s.qualite="detail"
 s.epaule=true
 s.cam.make_current()
 s.direction_vue=s.angle
 s.recul=1.
 s.suivre(.033,s.position_sol)
 s.capitaine.hide()
 s.cam.fov=50
 Engine.time_scale=0.
 for quai in [false,true]:
  if quai:s.debarquer_moutons(10,true)
  else:s.montrer_a_bord("moutons",10)
  var ombres=s.troupeau.contacts if quai else s.cargaison.contacts
  var cible=Vector3(-5,.46,6.25) if quai else Vector3(0,.45,24)
  s.cam.position=cible+(Vector3(3,1,1) if quai else Vector3(4,3,-5))
  s.cam.look_at(cible)
  for actif in [false,true,false]:
   ombres.visible=actif
   for j in 3:await RenderingServer.frame_post_draw
   print("quai=",quai," ombres=",actif," appels=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," primitives=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
 quit()
