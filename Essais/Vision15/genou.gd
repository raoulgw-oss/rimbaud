extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 print("volume,instant,cote,flexion_deg,bassin_mm,cheville_mm")
 for q in [0.,.5,1.]:
  h.ajuster(q)
  for i in range(301):
   var t=i*.009
   h.sequence(t)
   for s in ["_l","_r"]:
    var a=sk.get_bone_global_pose(sk.find_bone("thigh"+s)).origin
    var b=sk.get_bone_global_pose(sk.find_bone("calf"+s)).origin
    var c=sk.get_bone_global_pose(sk.find_bone("foot"+s)).origin
    var y=sk.get_bone_global_pose(sk.find_bone("pelvis")).origin.y
    print("%.1f,%.3f,%s,%.3f,%.3f,%.3f"%[q,t,s,rad_to_deg((b-a).angle_to(c-b)),y*1000,c.y*1000])
 quit()
