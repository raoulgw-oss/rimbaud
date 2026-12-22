extends SceneTree
func _initialize():tester.call_deferred()
func tester():
 for g in [0.,.5,1.]:
  var h=preload("res://humain_v3.gd").new()
  h.lecture=false
  h.ajuster(g)
  root.add_child(h)
  assert(h.squelette.get_bone_count()==53)
  for m in h.morceaux:assert(is_equal_approx(m.get_blend_shape_value(0),g))
  for clip in [&"repos",&"marche"]:
   h.echantillon(clip,0.)
   var main=h.squelette.find_bone("hand_r")
   var debut=h.squelette.get_bone_global_pose(main)
   var initial=[]
   for b in 53:initial.append(h.squelette.get_bone_global_pose(b))
   var ecart=0.
   for i in 36:
    h.echantillon(clip,h.lecteur.get_animation(clip).length*i/36.)
    var tr=h.squelette.get_bone_global_pose(main)
    assert(tr.is_finite())
    for b in 53:assert(h.squelette.get_bone_global_pose(b).is_finite())
    ecart=maxf(ecart,tr.origin.distance_to(debut.origin))
   h.echantillon(clip,0.)
   assert(h.squelette.get_bone_global_pose(main).is_equal_approx(debut))
   for b in 53:assert(h.squelette.get_bone_global_pose(b).is_equal_approx(initial[b]))
   print("OK ",g," ",clip," amplitude main ",ecart)
  h.free()
 quit()
