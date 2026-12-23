extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(640,480)
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var c=Camera3D.new()
 root.add_child(c)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.78
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 var sk=h.squelette
 for q in 2:
  h.ajuster(float(q))
  for j in 9:
   h.sequence(.54+j*.135)
   var points=[]
   for n in ["foot_r","hand_r","hand_l","upperarm_r","upperarm_l"]:
    points.append(roundi(sk.get_bone_global_pose(sk.find_bone(n)).origin.z*1000))
   print(q," ",j," ",points)
  for i in [11,12,13]:
   h.sequence([.54,.81,1.08,1.35,1.08,.54,.81,1.35,.6048,.648,.648,1.026,1.053,1.566][i])
   var cible=h.position+Vector3.UP*.32
   c.position=cible+[Vector3(-3,0,0),Vector3(-3,0,0),Vector3(-3,.26,2),Vector3(0,0,3),Vector3(2,.26,-3),Vector3(3,.26,2),Vector3(-3,.26,2),Vector3(3,0,0),Vector3(-3,0,0),Vector3(-3,0,0),Vector3(-3,.26,2),Vector3(-3,0,0),Vector3(-3,0,0),Vector3(3,.26,2)][i]
   c.look_at(cible)
   await process_frame
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(OS.get_environment("DEST")+"/%d-%d.png"%[q,i])
 quit()
