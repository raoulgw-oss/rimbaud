extends SceneTree
## Le pied qui porte ne doit pas glisser, aux trois vitesses du jeu.
func _initialize():go.call_deferred()
func go():
 var h=load("res://art/bibliotheque/personnages/capitaine.gd").new()
 root.add_child(h)
 h.scale=Vector3.ONE*1.07
 var s=h.squelette
 var cam=Camera3D.new()
 root.add_child(cam)
 cam.position=Vector3(0,2,2)
 var pire=0.
 for v in [2.25,2.85,3.65]:
  var appuis={}
  var glisse=[]
  for i in 480:
   h.position.z-=v/120.
   h.marcher(1./120.,v/120.,false,cam)
   if i<150:continue
   for cote in ["_l","_r"]:
    var pied=s.global_transform*s.get_bone_global_pose(s.find_bone("foot"+cote))
    var repos=s.get_bone_global_rest(s.find_bone("foot"+cote))
    for bout in [-.045,.1213]:
     var p=pied*(repos.affine_inverse()*Vector3(repos.origin.x,.0015,bout))
     var cle=cote+str(bout)
     if p.y<.006:
      if not appuis.has(cle):appuis[cle]=[p,p,0]
      appuis[cle][1]=p
      appuis[cle][2]+=1
     elif appuis.has(cle):
      if appuis[cle][2]>4:glisse.append([(appuis[cle][1]-appuis[cle][0]).length()*100.,appuis[cle][2]/120.])
      appuis.erase(cle)
  var m=0.
  for g in glisse:m=maxf(m,g[0])
  pire=maxf(pire,m)
  print("APPUIS %.2f m/s %s : %.2f pas par seconde, glissement le plus long %.1f cm sur %d appuis, bassin %.3f"%[v,h.allure,2.*h.vitesse/h.foulee(h.allure),m,glisse.size(),s.get_bone_global_pose(s.find_bone("pelvis")).origin.y])
 quit(int(pire>4.))
