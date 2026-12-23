extends SceneTree
# Comparer la marche et le freinage exactement à l'instant de la commande.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 root.add_child(h)
 h.lecture=false
 var sk=h.squelette
 var pire=0.
 for q in [0.,.5,1.]:
  h.ajuster(q)
  var ecart=0.
  var angle=0.
  var difference_v=0.
  var n=0
  for k in [1,2,3,4]:
   for j in range(1,121):
    var r=load("res://foulee.gd").new(.46*(k+1),0.)
    h.trajet=r
    var t=(k+j/1000.)*.54
    h.sequence(t)
    var poses=[]
    for id in sk.get_bone_count():
     poses.append(sk.global_transform*sk.get_bone_global_pose(id))
    r.rassembler(t)
    if r.pas!=k:print("pas inattendu ",k," ",r.pas);quit(1);return
    h.sequence(t)
    for id in poses.size():
     var p=sk.global_transform*sk.get_bone_global_pose(id)
     var d=(p.basis*poses[id].basis.inverse()).get_rotation_quaternion()
     angle=maxf(angle,rad_to_deg(2.*atan2(Vector3(d.x,d.y,d.z).length(),absf(d.w))))
     ecart=maxf(ecart,p.origin.distance_to(poses[id].origin)*1000.)
     n+=1
    var v=(r.avance(r.phase(t+1.e-6))-r.avance(r.phase(t)))/1.e-6
    difference_v=maxf(difference_v,absf(v-.46/.54))
  print("volume ",q," poses os ",n," ecart mm ",ecart," angle deg ",angle," vitesse mm/s ",difference_v*1000.)
  pire=maxf(pire,maxf(ecart,angle))
 quit(1 if pire>.01 else 0)
