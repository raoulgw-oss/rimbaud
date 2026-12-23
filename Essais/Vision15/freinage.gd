extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var bassin=sk.find_bone("pelvis")
 print("distance_m,volume,t_s,x_mm,y_mm,z_mm")
 for d in [1.84,.07,2.30]:
  h.trajet=load("res://foulee.gd").new(d,0.)
  for q in [0.,.5,1.]:
   h.ajuster(q)
   for i in range(-120,11):
    var t=h.trajet.duree+i*.0054
    h.sequence(t)
    var b=h.transform*sk.get_bone_global_pose(bassin).origin
    print("%.2f,%.1f,%.5f,%.6f,%.5f,%.5f"%[d,q,t,1000*b.x,1000*b.y,1000*b.z])
 quit()
