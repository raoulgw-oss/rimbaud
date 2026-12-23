extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(1080,720)
 root.msaa_3d=Viewport.MSAA_4X
 var h=load("res://art/bibliotheque/personnages/capitaine.gd").new()
 root.add_child(h)
 var c=Camera3D.new()
 root.add_child(c)
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("c9b69a")
 c.fov=41.
 for i in 7:
  var v=[Vector3(0,0,-.46),Vector3(-.28,0,-.4),Vector3(.45,0,-.14),Vector3(0,0,1.2),Vector3(.47,0,1.12),Vector3(-1.28,0,.85),Vector3(0,0,1.64)][i]
  var centre=Vector3.UP*[1.54,1.54,1.54,1.33,1.33,.82,.72][i]
  c.position=centre+v
  c.look_at(centre)
  h.avancer([0.,.25,.63,.25,.75,.75,.25][i]*TAU,1.,c)
  await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(OS.get_environment("DEST")+str(i)+".png")
 quit()
