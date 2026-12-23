extends SceneTree
## Barrière du parc : ouverte à l'arrivée, puis fermeture en images.
func _initialize():lancer.call_deferred()
func lancer():
 var scene=load("res://art/ports/aden/aden.tscn").instantiate()
 root.add_child(scene)
 await process_frame
 scene.arrive=true
 scene.set_process(false)
 scene.cargaison.montrer("moutons",10)
 scene.debarquer_moutons(10)
 var t=scene.troupeau
 var rentres=[false]
 var clos=[false]
 scene.moutons_rentres.connect(func():rentres[0]=true)
 scene.barriere_fermee.connect(func():clos[0]=true)
 var cam=Camera3D.new()
 root.add_child(cam)
 cam.fov=50
 cam.look_at_from_position(Vector3(.6,1.67,8.3),Vector3(-4.3,.5,6.))
 cam.make_current()
 scene.fermer_barriere()
 print("OUVERTE ",is_equal_approx(t.porte.rotation.y,t.OUVERTURE))
 var d=0.
 # Aucun mouton ne doit traverser le battant ouvert.
 var marge=9.
 var a=t.GOND
 var b=t.GOND+Basis(Vector3.UP,t.OUVERTURE)*Vector3(0,0,t.LARGEUR)
 var vu=false
 while not rentres[0] and d<90.:
  t.avancer(.05,d)
  d+=.05
  for i in t.nombre:
   var p=t.betes.get_instance_transform(i).origin
   var pres=Geometry3D.get_closest_point_to_segment(Vector3(p.x,0,p.z),a,b)
   marge=minf(marge,pres.distance_to(Vector3(p.x,0,p.z)))
  if not vu and d>17.:
   vu=true
   await photo("passage")
 print("RENTRES ",rentres[0]," a ",d," s ; plus pres du battant ",marge," m")
 await photo("0")
 scene.fermer_barriere()
 for k in 4:
  for i in 14:t.avancer(.05,d)
  await photo(str(k+1))
  print("angle ",t.porte.rotation.y," poignee ",scene.poignee_barriere().global_position)
 print("FERMEE ",clos[0])
 quit()
func photo(nom):
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("DEST")+"barriere_"+nom+".png")
