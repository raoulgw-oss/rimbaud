extends SceneTree
# Cache une à une les pièces autour de la passerelle (recherche d'un objet).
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
 s.cam.make_current()
 s.capitaine.hide()
 s.cam.global_position=Vector3(.2,1.55,19.6)
 s.cam.look_at(Vector3(2.3,.15,21.4))
 var dest=OS.get_environment("DEST")
 var b=s.groupes[4].get_node("sambouk")
 var pieces={"rien":null,"greement":b.get_node("Greement"),"detail":b.get_node("Detail"),"ferrures":b.get_node("Ferrures"),"passerelle":s.amarrage.passerelle}
 for k in pieces:
  if pieces[k]:pieces[k].hide()
  for i in 3:await process_frame
  root.get_texture().get_image().save_png(dest+k+".png")
  if pieces[k]:pieces[k].show()
 quit()
