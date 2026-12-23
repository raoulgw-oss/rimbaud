extends SceneTree
func _initialize():go.call_deferred()
func point(sk:Skeleton3D,nom:String)->Vector3:
 return sk.get_bone_global_pose(sk.find_bone(nom)).origin
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 print("volume,t_s,buste_deg,tete_deg,poignet_d_mm,pied_d_mm,bassin_mm")
 for q in [0.,.5,1.]:
  h.ajuster(q)
  for i in 301:
   var t=i*.009
   h.sequence(t)
   var e=(point(sk,"upperarm_l")+point(sk,"upperarm_r"))*.5
   var b=e-(point(sk,"thigh_l")+point(sk,"thigh_r"))*.5
   var id=sk.find_bone("head")
   var f=(sk.get_bone_global_pose(id).basis*sk.get_bone_global_rest(id).basis.inverse())*Vector3.BACK
   print("%.1f,%.3f,%.3f,%.3f,%.2f,%.2f,%.3f"%[q,t,rad_to_deg(atan2(b.z,b.y)),rad_to_deg(asin(clampf(f.y,-1.,1.))),1000*point(sk,"hand_r").z,1000*point(sk,"foot_r").z,1000*point(sk,"pelvis").y])
 quit()
