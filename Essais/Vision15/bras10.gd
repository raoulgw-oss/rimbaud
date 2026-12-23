extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 print("volume,angle,temps_ms,cote,poignet_x_mm,poignet_y_mm,poignet_z_mm,flexion_deg")
 for q in [0.,.5,1.]:
  h.ajuster(q)
  for angle in [90.,-90.,15.,-45.,180.,-180.]:
   h.trajet=load("res://foulee.gd").new(1.84,deg_to_rad(angle))
   var duree=h.trajet.duree-h.trajet.debut_pivot
   for i in range(-1,roundi(duree/.01)+2):
    h.sequence(h.trajet.debut_pivot+i*.01)
    var torse=sk.get_bone_global_pose(sk.find_bone("spine_03")).basis
    for s in ["_l","_r"]:
     var e=sk.get_bone_global_pose(sk.find_bone("upperarm"+s)).origin
     var c=sk.get_bone_global_pose(sk.find_bone("lowerarm"+s)).origin
     var p=sk.get_bone_global_pose(sk.find_bone("hand"+s)).origin
     var delta=torse.inverse()*(p-e)*1000.
     print("%.1f,%d,%d,%s,%.3f,%.3f,%.3f,%.3f"%[q,angle,i*10,s,delta.x,delta.y,delta.z,rad_to_deg((c-e).angle_to(p-c))])
 quit()
