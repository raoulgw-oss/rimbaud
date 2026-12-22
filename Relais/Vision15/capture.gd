extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(850,1200)
 root.msaa_3d=Viewport.MSAA_4X
 var h=load("res://studio.tscn").instantiate()
 root.add_child(h)
 for k in range(7):
  h.set_process(true)
  h.appliquer({"mode":0,"angle":[22,30,0,85,40,90,-28][k],"zoom":0.0,"tilt":0,"clip":"repos" if k<3 or k==6 else "marche","volume":1. if k in [4,6] else 0.,"play":false})
  h.phase=[.1,.1,.1,.04,.32,.78,.1][k]
  await process_frame
  await process_frame
  h.set_process(false)
  h.cam.size=[.50,1.93,.42,1.93,1.93,1.93,.55][k]
  h.cam.position.y=1.479 if k in [0,2,6] else .83
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(OS.get_environment("DEST")+str(k)+".png")
 quit()
