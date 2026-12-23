extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://art/bibliotheque/personnages/cowasjee/cowasjee.tscn").instantiate()
 root.add_child(h)
 h.scale=Vector3.ONE*1.08
 var voisin=load("res://art/bibliotheque/personnages/cowasjee/cowasjee.tscn").instantiate()
 root.add_child(voisin)
 var pic=0.
 h.regarder(Vector3(1,0,-1))
 h.parler(true)
 for i in 90:
  h._process(1./30.)
  pic=maxf(pic,h.tete.get_bone_pose_rotation(h.machoire).get_angle())
 h.regarder(null)
 h.parler(false)
 for i in 90:h._process(1./30.)
 var repos=h.tete.get_bone_pose_rotation(h.machoire).get_angle()
 var autre=voisin.tete.get_bone_pose_rotation(voisin.machoire).get_angle()
 print("pic ° ",rad_to_deg(pic)," repos ",repos," voisin ",autre," cap ",h.rotation.y)
 quit(int(pic<.06 or repos>.001 or autre>.001 or absf(h.rotation.y)>.001))
