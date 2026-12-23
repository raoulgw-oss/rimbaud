extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://art/bibliotheque/personnages/capitaine.gd").new()
 root.add_child(h)
 var s=h.squelette
 var cam=Camera3D.new()
 root.add_child(cam)
 cam.position=Vector3(0,2,2)
 var err=0.
 var debut={}
 for i in 241:
  var phase=i/240.
  h.position.z=-1.08*phase
  h.avancer(TAU*phase,1.,cam)
  assert(h.corps.mesh==h.DOS)
  for cote in ["_l","_r"]:
   var u=fposmod(phase+(.5 if cote=="_r" else 0.),1.)
   if u<.13 or u>.39:continue
   var ankle=s.to_global(s.get_bone_global_pose(s.find_bone("foot"+cote)).origin)
   if not debut.has(cote):debut[cote]=ankle
   err=maxf(err,ankle.distance_to(debut[cote]))
 cam.position.z=-3
 h.avancer(0.,0.,cam)
 print("derive appui mm ",err*1000," face ",h.corps.mesh==h.TENUE)
 quit(int(err>.003 or h.corps.mesh!=h.TENUE))
