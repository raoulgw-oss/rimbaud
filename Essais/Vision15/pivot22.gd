extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var d=OS.get_environment("DEST")
 var sortie=FileAccess.open(d+"/parcours.csv",FileAccess.WRITE)
 sortie.store_line("image,etat,angle,origine,t")
 var mesures=load(get_script().resource_path.get_base_dir().path_join("contacts22.gd")).new(h,d)
 var i=0
 var volumes=[.25,.5] if OS.get_cmdline_user_args().has("--intermediaires") else [0.,1.]
 for angle in [-90.,90.,-180.,180.]:
  h.trajet=load("res://foulee.gd").new(0.,deg_to_rad(angle))
  h.trajet.apres_marche=true
  for origine in [0.,.75,1.50,2.25]:
   for k in 60:
    var t=.12+k*.005
    sortie.store_line("%d,pivot,%.0f,%.2f,%.3f"%[i,angle,origine,t])
    for q in 2:
     h.ajuster(volumes[q])
     h.sequence(t,origine)
     mesures.ecrire(h)
    i+=1
 mesures.fermer()
 sortie.close()
 quit()
