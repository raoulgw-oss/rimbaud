extends SceneTree
# Tête, bassin, genou et appuis au départ de la marche.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var d=OS.get_environment("DEST")
 var f=FileAccess.open(d+"/elan.csv",FileAccess.WRITE)
 f.store_line("version,volume,distance,ms,bassin_x,bassin_y,tete_x,tete_y,tete_z,genou_g,genou_d,cheville_g_x,cheville_d_x")
 var ids=[]
 for nom in ["pelvis","head","thigh_l","calf_l","foot_l","thigh_r","calf_r","foot_r"]:ids.append(sk.find_bone(nom))
 for path in OS.get_cmdline_user_args():
  for q in 2:
   h.ajuster(float(q))
   for longueur in [1.84,.23,.07]:
    h.trajet=load(path).new(longueur,0.)
    for j in 141:
     h.sequence(.004*j)
     var p=[]
     for id in ids:p.append(sk.global_transform*sk.get_bone_global_pose(id).origin*1000.)
     var v=path.get_file().get_basename()
     var g=rad_to_deg((p[3]-p[2]).angle_to(p[4]-p[3]))
     var droite=rad_to_deg((p[6]-p[5]).angle_to(p[7]-p[6]))
     f.store_line("%s,%d,%.2f,%d,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f"%[v,q,longueur,j*4,p[0].x,p[0].y,p[1].x,p[1].y,p[1].z,g,droite,p[4].x,p[7].x])
 f.close()
 quit()
