extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var pieds=[sk.find_bone("foot_r"),sk.find_bone("foot_l")]
 var semelles=[[],[]]
 for m in h.morceaux:
  if m.name=="Bas":
   for v in m.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
    if v.y<.005:semelles[int(v.x>0)].append(v)
 for j in 2:
  semelles[j].sort_custom(func(a,b):return a.z<b.z)
  var origine=sk.get_bone_global_rest(pieds[j]).origin
  print("repères ",semelles[j].front()-origine," ",semelles[j].back()-origine)
 print("volume,pas,phase,talon_mm,pointe_mm,z_pointe_mm,z_talon_mm,flexion_deg")
 for q in [0.,.5,1.]:
  h.ajuster(q)
  for k in [1,2]:
   var j=k-1
   var id=pieds[j]
   var genou=sk.get_bone_parent(id)
   var hanche=sk.get_bone_parent(genou)
   for i in 101:
    h.sequence((k+i*.01)*.54)
    var pied=sk.get_bone_global_pose(id)
    var tr=h.transform*pied*sk.get_bone_global_rest(id).affine_inverse()
    var talon=tr*semelles[j].front()
    var pointe=tr*semelles[j].back()
    var b=sk.get_bone_global_pose(genou).origin
    var a=sk.get_bone_global_pose(hanche).origin
    print("%.1f,%d,%.2f,%.4f,%.4f,%.4f,%.4f,%.3f"%[q,k,i*.01,talon.y*1000,pointe.y*1000,pointe.z*1000,talon.z*1000,rad_to_deg((b-a).angle_to(pied.origin-b))])
 quit()
