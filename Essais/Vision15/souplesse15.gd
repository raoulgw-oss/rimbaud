extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 print("volume,t,cote,coude_deg,poignet_x_mm,poignet_y_mm,poignet_z_mm")
 for q in [0.,1.]:
  h.ajuster(q)
  for i in 271:
   h.sequence(i*.01)
   for s in ["_l","_r"]:
    var a=sk.get_bone_global_pose(sk.find_bone("upperarm"+s)).origin
    var b=sk.get_bone_global_pose(sk.find_bone("lowerarm"+s)).origin
    var c=sk.get_bone_global_pose(sk.find_bone("hand"+s)).origin
    print("%.1f,%.2f,%s,%.3f,%.3f,%.3f,%.3f"%[q,i*.01,s,rad_to_deg((b-a).angle_to(c-b)),c.x*1000,c.y*1000,c.z*1000])
 quit()
