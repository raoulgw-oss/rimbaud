extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var d=OS.get_environment("DEST")
 var f=FileAccess.open(d+"/cheville.csv",FileAccess.WRITE)
 f.store_line("volume,cap,image,temps,segment,cote,flexion,inclinaison,torsion,hauteur,genou_mm,axe_deg")
 for q in 2:
  h.ajuster(float(q))
  for angle in [45.,-45.,135.,-135.,90.,180.]:
   h.trajet=load("res://foulee.gd").new(1.84,deg_to_rad(angle))
   for j in range(ceili(h.trajet.duree*100.)):
    var t=j*.01
    h.sequence(t)
    for cote in ["_l","_r"]:
     var pied=sk.find_bone("foot"+cote)
     var tibia=sk.find_bone("calf"+cote)
     var pied_pose=sk.get_bone_global_pose(pied)
     var genou=sk.get_bone_global_pose(tibia)
     var axe=pied_pose.basis*sk.get_bone_global_rest(pied).basis.inverse()
     var relatif=axe.inverse()*genou.basis*sk.get_bone_global_rest(tibia).basis.inverse()
     var haut=relatif*Vector3.UP
     var torsion=Basis(Quaternion(haut.normalized(),Vector3.UP))*relatif
     var z=torsion.z
     var ligne=axe.inverse()*(genou.origin-pied_pose.origin)
     f.store_line("%d,%.0f,%d,%.2f,%s,%s,%.4f,%.4f,%.4f,%.5f,%.3f,%.4f"%[q,angle,j,t,"marche" if t<h.trajet.debut_pivot else "pivot",cote,rad_to_deg(atan2(haut.z,haut.y)),rad_to_deg(asin(haut.x)),rad_to_deg(atan2(z.x,z.z)),pied_pose.origin.y,ligne.x*1000.,rad_to_deg(atan2(ligne.x,ligne.y))])
 f.close()
 quit()
