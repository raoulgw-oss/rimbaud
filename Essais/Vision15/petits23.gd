extends SceneTree
func _initialize():go.call_deferred()
func go():
 var d=OS.get_environment("DEST")
 var sortie=FileAccess.open(d+"/parcours.csv",FileAccess.WRITE)
 sortie.store_line("image,etat,longueur,origine,t")
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var mesures=load(get_script().resource_path.get_base_dir().path_join("contacts22.gd")).new(h,d)
 var i=0
 for longueur in [.07,.09,.12,.16,.20,.25,.30,.32]:
  h.trajet=load("res://foulee.gd").new(longueur,0.)
  for origine in [0.,1.50]:
   for k in 54:
    var t=.02*k
    sortie.store_line("%d,marche,%.2f,%.2f,%.3f"%[i,longueur,origine,t])
    for q in 2:
     h.ajuster(float(q))
     h.sequence(t,origine)
     mesures.ecrire(h)
    i+=1
 mesures.fermer()
 sortie.close()
 quit()
