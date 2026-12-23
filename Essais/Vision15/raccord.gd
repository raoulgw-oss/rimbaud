extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var bassin=sk.find_bone("pelvis")
 var tete=sk.find_bone("head")
 var repos=sk.get_bone_global_rest(tete).basis.inverse()
 print("distance_m,volume,angle_deg,temps_ms,lateral_mm,haut_mm,cap_deg,tete_deg")
 for q in [0.,.5,1.]:
  h.ajuster(q)
  for cas in [[1.84,90.],[1.84,-90.],[2.30,45.],[2.30,-45.],[.07,15.],[.07,-15.],[0.,90.],[1.84,180.]]:
   h.trajet=load("res://foulee.gd").new(cas[0],deg_to_rad(cas[1]))
   var fin=roundi((h.trajet.duree-h.trajet.debut_pivot)/.004)
   for i in range(-10,fin+11 if OS.get_cmdline_user_args().has("--complet") else 86):
    h.sequence(maxf(0.,h.trajet.debut_pivot+i*.004))
    var b=sk.get_bone_global_pose(bassin).origin
    var axe=h.basis*sk.get_bone_global_pose(tete).basis*repos*Vector3.BACK
    print("%.2f,%.1f,%.1f,%d,%.5f,%.5f,%.4f,%.4f"%[cas[0],q,cas[1],i*4,b.x*1000,b.y*1000,rad_to_deg(h.rotation.y),rad_to_deg(atan2(axe.x,axe.z))])
 quit()
