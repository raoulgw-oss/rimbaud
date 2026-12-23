extends SceneTree
func _initialize():go.call_deferred()
func go():
 var p=load("res://clavier.tscn").instantiate()
 root.add_child(p)
 p.set_physics_process(false)
 p.info.hide()
 var d=OS.get_environment("DEST")
 var h=p.humain
 var sk=h.squelette
 var vues=OS.get_cmdline_user_args().has("--vues")
 var mesures=null
 if OS.get_cmdline_user_args().has("--contacts"):
  mesures=load(get_script().resource_path.get_base_dir().path_join("contacts22.gd")).new(h,d)
 var c=p.camera
 root.size=Vector2i(750,740)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.rotation=Vector3.ZERO
 c.size=1.98
 c.position=Vector3(1.6,.87,5.)
 var f=FileAccess.open(d+"/parcours.csv",FileAccess.WRITE)
 f.store_line("image,etat,angle,origine,t,distance")
 var i=0
 for n in [3,4]:
  for angle in [90.,-90.,180.]:
   for retard in [.025,.08,.12]:
    if vues and not (n==3 and angle==90. and retard==.08):continue
    p.cadre.transform=Transform3D(Basis(Vector3.UP,PI*.5),Vector3.ZERO)
    p.origine=0.
    p.vitesse=.45
    p.cible=.45
    p.avancer((n+retard)*.46/p.vitesse,Vector2.RIGHT)
    var dir=Vector2(sin(PI*.5+deg_to_rad(angle)),cos(PI*.5+deg_to_rad(angle))).round()
    for k in 90:
     if k>0:p.avancer(.02,dir)
     var etat="pivot" if h.trajet.tours else "marche"
     f.store_line("%d,%s,%.1f,%.3f,%.3f,%.6f"%[i,etat,angle,retard,k*.02,h.global_position.x])
     for q in 2:
      h.ajuster(float(q))
      h.sequence(p.temps,p.origine)
      if mesures:mesures.ecrire(h)
      if vues and k in [0,25,50,75]:
       await process_frame
       await RenderingServer.frame_post_draw
       root.get_texture().get_image().save_png(d+"/%d_%d.png"%[q,k])
     i+=1
    for k in 200:
     if not p.actif:break
     p.avancer(.02,Vector2.ZERO)
    if p.actif:quit(1);return
 if mesures:mesures.fermer()
 f.close()
 print(i," poses")
 quit()
