extends SceneTree
# Vues fixes de la passerelle d'Aden. DEST = préfixe des images.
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
 s.cam.make_current()
 s.capitaine.hide()
 var dest=OS.get_environment("DEST")
 for v in [["pres",Vector3(.2,1.55,19.6),Vector3(2.3,.15,21.4)],["ponton",Vector3(-.6,1.7,21.6),Vector3(2.6,.2,21.4)],["rase",Vector3(1.9,.55,17.9),Vector3(2.1,.15,21.6)],["bord",Vector3(4.6,1.6,22.6),Vector3(1.6,.1,21.2)],["dessus",Vector3(2.1,4.5,21.41),Vector3(2.1,0,21.4)]]:
  s.cam.global_position=v[1]
  s.cam.look_at(v[2],Vector3.FORWARD if v[0]=="dessus" else Vector3.UP)
  for i in 4:await process_frame
  root.get_texture().get_image().save_png(dest+v[0]+".png")
 quit()
