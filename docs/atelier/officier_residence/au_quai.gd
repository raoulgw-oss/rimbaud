extends SceneTree
## L'officier à sa place sur le quai d'Aden : de près, de loin, puis tourné vers le joueur.
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(1600,900)
 var s=load("res://art/ports/aden/aden.tscn").instantiate()
 root.add_child(s)
 s.aller_a("pied_passerelle")
 s.aide=false
 s.stats.hide()
 s.message.hide()
 s.qualite="detail"
 await process_frame
 var r=Marker3D.new()
 r.position=Vector3(4.2,0,7.4)
 r.rotation.y=-.5
 s.add_child(r)
 var c=load("res://art/bibliotheque/personnages/cowasjee/cowasjee.tscn").instantiate()
 c.position=Vector3(-2.,0,7.6)
 c.scale*=1.08
 s.add_child(c)
 await process_frame
 s.set_process(false)
 s.set_physics_process(false)
 var avant=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
 var o=load("res://art/bibliotheque/personnages/officier_residence/officier_residence.tscn").instantiate()
 r.add_child(o)
 for v in [["pres",Vector3(3.2,1.7,9.6),Vector3(4.6,1.1,6.9),40.],["loin",Vector3(-1.,1.7,14.5),Vector3(2.4,1.1,6.9),55.],["parle",Vector3(6.6,1.7,7.6),Vector3(4.6,1.35,6.9),45.]]:
  s.cam.global_position=v[1]
  s.cam.look_at(v[2])
  s.cam.fov=v[3]
  if v[0]=="pres":print("OMBRE ",o.ombre.global_transform," ",o.ombre.is_visible_in_tree())
  if v[0]=="parle":
   o.regarder(v[1])
   for i in 90:o._process(.033)
  for i in 3:await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(OS.get_environment("DEST")+"quai_"+v[0]+".png")
  o.hide()
  for i in 2:await process_frame
  var sans=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
  o.show()
  for i in 2:await process_frame
  print(v[0]," officier ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)-sans," triangles")
 quit()
