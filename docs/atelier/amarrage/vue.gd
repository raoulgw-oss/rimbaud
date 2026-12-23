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
 var dest=OS.get_environment("DEST")
 for m in s.find_children("*","MeshInstance3D",true,false):
  if not m.mesh is ArrayMesh or not m.is_visible_in_tree():continue
  var b=m.global_transform*m.get_aabb()
  if b.intersects(AABB(Vector3(-1.7,-1.7,12.6),Vector3(3.4,3.,8.5))) or s.groupes[4].is_ancestor_of(m):
   print(m.get_path()," ",b," ",m.mesh.surface_get_array_len(0))
 for v in [["bord",Vector3(-1.1,1.9,18),Vector3(2.4,.35,21.5)],["ponton",Vector3(-.3,1.67,16.4),Vector3(3,.5,22)],["haut",Vector3(3,19,22.01),Vector3(3,0,22)]]:
  s.cam.global_position=v[1]
  s.cam.look_at(v[2], Vector3.UP if v[0]!="haut" else Vector3.FORWARD)
  for i in 4:await process_frame
  root.get_texture().get_image().save_png(dest+v[0]+".png")
  var start=Time.get_ticks_usec()
  for i in 8:await process_frame
  print("FPS ",v[0]," ",8e6/(Time.get_ticks_usec()-start))
 quit()
