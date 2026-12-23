extends SceneTree
# Cinématique locale au pas de 2 ms pour observer les cassures du cycle.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var ids=[]
 for nom in ["head","lowerarm_l","hand_l","lowerarm_r","hand_r","pelvis"]:
  ids.append(sk.find_bone(nom))
 var f=FileAccess.open(OS.get_environment("DEST")+"/cycle.csv",FileAccess.WRITE)
 for q in 2:
  h.ajuster(float(q))
  for i in 2001:
   var t=.002*i
   h.sequence(t)
   var ligne=PackedStringArray([str(q),str(i*2)])
   for id in ids:
    var pos=sk.get_bone_global_pose(id).origin
    ligne.append("%.6f,%.6f,%.6f"%[pos.x*1000,pos.y*1000,pos.z*1000])
   f.store_line(",".join(ligne))
 f.close()
 quit()
