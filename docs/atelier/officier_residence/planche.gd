extends SceneTree
## Planche de contrôle : face, trois quarts, dos, portraits, loin. DEST = dossier.
func _initialize():lancer.call_deferred()
func lancer():
 var fond=WorldEnvironment.new()
 fond.environment=Environment.new()
 fond.environment.background_mode=Environment.BG_COLOR
 fond.environment.background_color=Color("b9a78f")
 root.add_child(fond)
 var o=load("res://art/bibliotheque/personnages/officier_residence/officier_residence.tscn").instantiate()
 root.add_child(o)
 var cam=Camera3D.new()
 root.add_child(cam)
 cam.make_current()
 var vues=[["face",Vector3(.4,1.35,3.6),.93,30.],["quart",Vector3(2.7,1.4,2.4),.93,30.],["dos",Vector3(-1.2,1.4,-3.4),.93,30.],
  ["portrait",Vector3(.22,1.70,.95),1.66,24.],["profil",Vector3(1.0,1.66,.12),1.66,24.],["buste",Vector3(.75,1.45,1.35),1.36,32.],["main",Vector3(1.35,1.1,.55),.98,32.],["bottes",Vector3(.6,.7,1.6),.3,34.]]
 for v in vues:
  cam.fov=v[3]
  cam.look_at_from_position(v[1],Vector3(0,v[2],0))
  for i in 3:await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(OS.get_environment("DEST")+"off_"+v[0]+".png")
  print(v[0]," triangles ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
 quit()
