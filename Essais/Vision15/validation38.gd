extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var d=OS.get_environment("DEST")
 var f=FileAccess.open(d+"/validation.csv",FileAccess.WRITE)
 f.store_line("volume,cap,image,cote,angle_deg,compression,ecart")
 var maxi=0.
 for q in 2:
  h.ajuster(float(q))
  for angle in [45.,-45.,135.,-135.,90.,180.]:
   h.trajet=load("res://foulee.gd").new(1.84,deg_to_rad(angle))
   for j in range(ceili(h.trajet.duree*100.)):
    h.sequence(j*.01)
    for k in 2:
     var cote=["_l","_r"][k]
     var p=sk.find_bone("foot"+cote)
     var tibia=sk.find_bone("calf"+cote)
     var axe=sk.get_bone_global_pose(p).basis*sk.get_bone_global_rest(p).basis.inverse()
     var haut=axe.inverse()*sk.get_bone_global_pose(tibia).basis*sk.get_bone_global_rest(tibia).basis.inverse()*Vector3.UP
     var a=rad_to_deg(atan2(haut.z,haut.y))
     var local=h.bottines.get_instance_shader_parameter("compression")[k]
     var err=absf(smoothstep(4.,24.,a)-local)
     maxi=maxf(maxi,err)
     f.store_line("%d,%.0f,%d,%s,%.4f,%.6f,%.9f"%[q,angle,j,cote,a,local,err])
 f.close()
 print("écart max ",maxi)
 quit(int(maxi>.00001))
