extends SceneTree
func _initialize():go.call_deferred()
func go():
 var d=OS.get_environment("DEST")
 var sortie=FileAccess.open(d+"/parcours.csv",FileAccess.WRITE)
 sortie.store_line("image,etat,angle,t")
 var pilote=load("res://clavier.tscn").instantiate()
 root.add_child(pilote)
 pilote.set_physics_process(false)
 var h=pilote.humain
 var mesures=load(get_script().resource_path.get_base_dir().path_join("contacts22.gd")).new(h,d)
 var i=0
 for angle in [-45.,45.,-135.,135.]:
  for vitesse in [.45,1.25]:
   pilote.cadre.transform=Transform3D.IDENTITY
   pilote.origine=0.
   pilote.vitesse=vitesse
   pilote.cible=vitesse
   var dir=Vector2(sin(deg_to_rad(angle)),cos(deg_to_rad(angle))).round()
   for k in 360:
    var t=k/60.
    var commande=Vector2.DOWN if k<6 else (dir if k<225 else Vector2.ZERO)
    pilote.avancer(1./60.,commande)
    var etat="repos"
    if pilote.actif:etat="pivot" if h.trajet.tours else "marche"
    sortie.store_line("%d,%s,%.0f,%.4f"%[i,etat,angle,t])
    for q in 2:
     h.ajuster(float(q))
     h.sequence(pilote.temps,pilote.origine)
     mesures.ecrire(h)
    i+=1
   if pilote.actif:quit(2);return
 mesures.fermer()
 sortie.close()
 quit()
