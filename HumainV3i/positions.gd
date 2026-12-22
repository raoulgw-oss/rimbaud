extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=preload("res://humain_v3.gd").new()
 h.lecture=false
 root.add_child(h)
 for s in ["_l","_r"]:
  for n in ["hand","thumb_01","thumb_02","thumb_03","index_01","index_02","index_03","middle_03","pinky_03"]:
   print(n+s," ",h.squelette.get_bone_global_pose(h.squelette.find_bone(n+s)).origin)
 quit()
