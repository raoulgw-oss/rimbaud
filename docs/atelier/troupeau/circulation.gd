extends SceneTree
func _initialize():go.call_deferred()
func go():
 assert(not OS.get_environment("DEST").is_empty())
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
 s.montrer_a_bord("moutons",10)
 s.capitaine.hide()
 s.debarquer_moutons(10,true)
 s.cam.fov=52
 Engine.time_scale=0.
 s.position_sol=Vector2(-3,4)
 for i in 4:
  var k=[1,2,4,5][i]
  var v=.78+.13*(k%4)
  s.temps=(85.4-k*14.23-(5.6 if k==5 else 0.))/v
  var cible=Vector3(-5.4,.45,5.1)
  s.cam.position=cible+[Vector3(0,10,.01),Vector3(5,2.5,-3),Vector3(-5,2,-3),Vector3(-1,5,6)][i]
  s.cam.look_at(cible)
  s.vie()
  assert(not s.troupeau.EMPRISE.has_point(Vector2(s.troupe[k].position.x,s.troupe[k].position.z)))
  print("passant ",k," ",s.troupe[k].position," visible ",s.troupe[k].visible)
  for j in 2:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(OS.get_environment("DEST")+str(i)+".png")
 var intrusions=0
 var echantillons=0
 for voie in s.troupeau.passages:
  for j in 1601:
   var point=voie.sample_baked(voie.get_baked_length()*j/1600.)
   if s.troupeau.EMPRISE.grow(.4).has_point(point):intrusions+=1
   echantillons+=1
 print("intrusions ",intrusions," sur ",echantillons)
 assert(intrusions==0)
 s.debarquer_moutons(0)
 s.montrer_a_bord("moutons",10)
 s.vie()
 var depart=s.troupe[5].position
 s.debarquer_moutons(10)
 s.vie()
 assert(s.troupe[5].position.is_equal_approx(depart))
 var maxi=0.
 var phase=s.troupe[5].material_override.get_shader_parameter("phase")
 var trajet=0.
 for j in 120:
  s.temps+=.05
  s.troupeau.avancer(.05,s.temps)
  s.vie()
  trajet+=depart.distance_to(s.troupe[5].position)
  maxi=maxf(maxi,depart.distance_to(s.troupe[5].position))
  depart=s.troupe[5].position
  if s.troupeau.barriere.visible:assert(not s.troupeau.EMPRISE.has_point(Vector2(depart.x,depart.z)))
 assert(s.troupeau.barriere.visible)
 assert(maxi<.10)
 var animation=(s.troupe[5].material_override.get_shader_parameter("phase")-phase)*s.COUPES[5%s.COUPES.size()].z/5.7
 print("trajet ",trajet," phase convertie ",animation)
 assert(absf(animation-trajet)<.02)
 s.debarquer_moutons(0)
 s.vie()
 assert(is_equal_approx(s.troupe[5].position.z,6.7))
 print("deplacement maximal sur 50 ms ",maxi)
 quit()
