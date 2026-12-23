extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(640,720)
 root.msaa_3d=Viewport.MSAA_4X
 var c=Camera3D.new()
 root.add_child(c)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.34
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 h.trajet=load("res://foulee.gd").new(1.84,PI*.5)
 var sk=h.squelette
 for q in 2:
  h.ajuster(q)
  for s in [-1,1]:
   var id=sk.find_bone("hand_l" if s==1 else "hand_r")
   for k in 4:
    h.sequence([0.,.54,1.08,3.02][k])
    var cible=h.transform*sk.get_bone_global_pose(id).origin+Vector3.DOWN*.045
    c.position=cible+h.basis*Vector3(3*s,.2,[2.,.4,-1.,1.][k])
    c.look_at(cible)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(OS.get_environment("DEST")+"/%d_%d_%d.png"%[q,s,k])
 quit()
