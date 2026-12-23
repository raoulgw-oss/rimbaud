extends SceneTree
# Échantillonner le démarrage autour d’un cycle entier de respiration.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var duree=h.lecteur.get_animation("repos").length
 print("cycle ",duree)
 var id=sk.find_bone("head")
 var f=FileAccess.open(OS.get_environment("DEST")+"/phases.csv",FileAccess.WRITE)
 f.store_line("version,volume,phase,v_depart,v_pic,amplitude,retour,delta_depart")
 for path in OS.get_cmdline_user_args():
  h.trajet=load(path).new(0.,deg_to_rad(45.))
  for q in 2:
   h.ajuster(float(q))
   for j in 12:
    var origine=duree*(1.+j/12.)
    var x=[]
    h.sequence(0.,origine-.004)
    var repos=sk.get_bone_global_pose(id).origin.x*1000.
    for i in 81:
     h.sequence(.004*i,origine)
     x.append(sk.get_bone_global_pose(id).origin.x*1000.)
    var v=0.
    var distance=0.
    for i in 80:
     var dl=absf(x[i+1]-x[i])
     v=maxf(v,dl/.004)
     distance+=dl
    var debut=(x[1]-x[0])/.004
    f.store_line("%s,%d,%d,%.3f,%.3f,%.3f,%.3f,%.3f"%[path.get_file().get_basename(),q,j,debut,v,x.max()-x.min(),distance-absf(x[-1]-x[0]),absf(debut-(x[0]-repos)/.004)])
 f.close()
 quit()
