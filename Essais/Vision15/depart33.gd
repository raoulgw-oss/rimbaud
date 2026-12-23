extends SceneTree
# Premier transfert depuis le repos, à phase respiratoire égale.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var d=OS.get_environment("DEST")
 var f=FileAccess.open(d+"/depart.csv",FileAccess.WRITE)
 f.store_line("version,volume,cap,ms,bassin_x,bassin_y,tete_x,tete_y,tete_z,cheville_g_x,cheville_g_y,cheville_d_x,cheville_d_y")
 var ids=[]
 for nom in ["pelvis","head","foot_l","foot_r"]:ids.append(sk.find_bone(nom))
 for path in OS.get_cmdline_user_args():
  for q in 2:
   h.ajuster(float(q))
   for angle in [45.,-45.,135.,-135.]:
    h.trajet=load(path).new(0.,deg_to_rad(angle))
    for j in 86:
     h.sequence(.004*j)
     var p=[]
     for id in ids:p.append(sk.global_transform*sk.get_bone_global_pose(id).origin*1000.)
     var v=path.get_file().get_basename()
     f.store_line("%s,%d,%.0f,%d,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f"%[v,q,angle,j*4,p[0].x,p[0].y,p[1].x,p[1].y,p[1].z,p[2].x,p[2].y,p[3].x,p[3].y])
 f.close()
 quit()
