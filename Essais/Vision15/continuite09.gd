extends SceneTree
func _initialize():go.call_deferred()
func pose(h,base:Transform3D,t:float,origine:float):
 h.sequence(t,origine)
 var resultat=[]
 for j in h.squelette.get_bone_count():
  resultat.append(base*h.transform*h.squelette.get_bone_global_pose(j))
 return resultat
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var parcours=load(get_script().resource_path.get_base_dir().path_join("parcours09.gd"))
 var erreur=0.
 for q in [0.,.5,1.]:
  h.ajuster(q)
  var base=Transform3D(Basis(Vector3.UP,PI/2),Vector3(-.955,0,-.69))
  var debut=.40
  var avant=[]
  for segment in parcours.PARCOURS:
   var r=load("res://foulee.gd").new(segment[0],deg_to_rad(segment[1]))
   h.trajet=r
   var apres=pose(h,base,0.,debut)
   var position=0.
   var rotation=0.
   for j in avant.size():
    position=maxf(position,avant[j].origin.distance_to(apres[j].origin)*1000)
    var delta=avant[j].basis*apres[j].basis.inverse()
    var rot=delta.get_rotation_quaternion()
    rotation=maxf(rotation,rad_to_deg(2.*atan2(Vector3(rot.x,rot.y,rot.z).length(),absf(rot.w))))
   if avant.size():print(q," t=",debut," os=",avant.size()," mm=",position," deg=",rotation)
   erreur=maxf(erreur,maxf(position,rotation))
   var duree=r.duree+segment[2]
   avant=pose(h,base,duree,debut)
   base=base*Transform3D(Basis(Vector3.UP,r.angle),Vector3.BACK*r.longueur)
   debut+=duree
 quit(1 if erreur>.01 else 0)
