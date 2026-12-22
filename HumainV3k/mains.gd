extends SceneTree
func _initialize():go.call_deferred()
func go():
 for q in [0.,.5,1.]:
  var h=preload("res://humain_v3.gd").new()
  h.lecture=false
  h.ajuster(q)
  root.add_child(h)
  var sk=h.squelette
  for s in ["_l","_r"]:
   var minimum=1000.
   for clip in [&"repos",&"marche"]:
    for k in 36:
     h.echantillon(clip,h.lecteur.get_animation(clip).length*k/36.)
     var th=sk.get_bone_global_pose(sk.find_bone("thumb_03"+s)).origin
     for i in ["index_01","index_02","index_03"]:
      var ix=sk.get_bone_global_pose(sk.find_bone(i+s)).origin
      minimum=minf(minimum,th.distance_to(ix)*1000.)
   print("Écart min des pivots en mm ",q,s," ",minimum)
  h.free()
 quit()
