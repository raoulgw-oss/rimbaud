extends SceneTree
# Ombre portée du capitaine sur les pavés du quai d'Aden (vue V).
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
 var i=0
 for p in [Vector2(.4,6.2),Vector2(3.,5.)]:
  s.position_sol=p
  s.angle=PI*.9 if i==0 else -PI*.6
  s.direction_vue=s.angle
  s.inclinaison=-.3
  s.recul=1.
  for k in 4:
   s.suivre(.033,s.position_sol)
   await process_frame
  root.get_texture().get_image().save_png(OS.get_environment("DEST")+str(i)+".png")
  i+=1
 quit()
