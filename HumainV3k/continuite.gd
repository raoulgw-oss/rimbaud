extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://humain_v3.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 for q in [0.,1.]:
  h.ajuster(q)
  var prev={}
  var ecarts={}
  for i in 201:
   h.echantillon(&"marche",i*h.lecteur.get_animation("marche").length/200.)
   for nom in ["hand_l","hand_r","foot_l","foot_r","head"]:
    var v=sk.get_bone_global_pose(sk.find_bone(nom)).origin
    if prev.has(nom):ecarts[nom]=maxf(ecarts.get(nom,0.),v.distance_to(prev[nom])*1000.)
    prev[nom]=v
  print(q," déplacements max en mm ",ecarts)
 quit()
