extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://art/bibliotheque/personnages/cowasjee/cowasjee.tscn").instantiate()
 root.add_child(h)
 h.scale=Vector3.ONE*1.08
 h.rotation.y=.58
 var err=0.
 var glisse=0.
 for fps in [10,30,60]:
  for deg in [63.435,-165.96,180.,-90.,17.]:
   var point=h.to_global(Basis(Vector3.UP,deg_to_rad(deg))*Vector3.BACK)
   h.regarder(point)
   var avant={}
   for i in 3*fps:
    h._process(1./fps)
    if h.pas!=null:
     var phase=h.pas.phase
     var signe=1 if floori(phase)%2==0 else -1
     if h.pas.pivot.angle<0:signe=-signe
     var id=h.tete.find_bone("foot_r" if signe==1 else "foot_l")
     var pt=h.tete.to_global(h.tete.get_bone_global_pose(id).origin)
     var k=floori(phase)
     if avant.has(k):glisse=maxf(glisse,pt.distance_to(avant[k]))
     else:avant[k]=pt
   err=maxf(err,absf(angle_difference(h.rotation.y,.58+(deg_to_rad(deg) if absf(deg)>28 else 0.))))
   h.regarder(null)
   for i in 3*fps:h._process(1./fps)
   err=maxf(err,absf(angle_difference(h.rotation.y,.58)))
  print(fps," erreur deg ",rad_to_deg(err)," variation cheville mm ",1000*glisse," échelle ",h.scale)
 quit(int(err>.001 or glisse>.002))
