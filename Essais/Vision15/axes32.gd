extends SceneTree
# Contrôler les os en coordonnées monde avant et après le changement de courbe.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var d=OS.get_environment("DEST")
 var f=FileAccess.open(d+"/axes.csv",FileAccess.WRITE)
 f.store_line("version,volume,cap,transfert,ms,lacet_deg,hauteur_cheville_mm")
 var os=[]
 for nom in ["pelvis","head","hand_l","hand_r","spine_03"]:
  var id=sk.find_bone(nom)
  assert(id>=0)
  os.append(id)
 var ecart=0.
 var orientation=0.
 var ecart_pose=0.
 var n=0
 for q in 2:
  h.ajuster(float(q))
  for angle in [45.,-45.,135.,-135.]:
   var trajets=[]
   for nom in OS.get_cmdline_user_args():trajets.append(load(nom).new(1.84,deg_to_rad(angle)))
   assert(trajets.size()==2)
   for k in range(trajets[0].tours+1):
    var s=(1 if k%2==0 else -1)*signi(int(angle))
    var pied=sk.find_bone("foot_l" if s==1 else "foot_r")
    var support=sk.find_bone("foot_r" if s==1 else "foot_l")
    for j in 81:
     var temoin=[]
     for r in 2:
      h.trajet=trajets[r]
      h.sequence(h.trajet.debut_pivot+(k+j/80.)*.32)
      var tr=sk.global_transform*sk.get_bone_global_pose(pied)
      var axe=tr.basis*sk.get_bone_global_rest(pied).basis.inverse()
      var cap=rad_to_deg(atan2(axe.z.x,axe.z.z))
      f.store_line("%d,%d,%.0f,%d,%d,%.7f,%.6f"%[31+r,q,angle,k,4*j,cap,tr.origin.y*1000.])
      var controles=os+[support]
      if j==0 or j==80:controles.append(pied)
      for l in controles.size():
       var pose=sk.global_transform*sk.get_bone_global_pose(controles[l])
       if not r:
        temoin.append(pose)
        continue
       n+=1
       var delta=pose.origin.distance_to(temoin[l].origin)*1000.
       if l<os.size():ecart=maxf(ecart,delta)
       else:ecart_pose=maxf(ecart_pose,delta)
       for c in 3:orientation=maxf(orientation,rad_to_deg(pose.basis[c].angle_to(temoin[l].basis[c])))
 f.close()
 print(n," comparaisons, haut du corps mm ",ecart,", appuis mm ",ecart_pose,", axes degrés ",orientation)
 quit(int(ecart>.001 or ecart_pose>.001 or orientation>.001))
