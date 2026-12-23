extends SceneTree
## Rimbaud va de la plage à la cour des caravanes : sol, obstacles, durée, images.
const M=preload("res://art/ports/zeila/marche.gd")
func _initialize():lancer.call_deferred()
func lancer():
 var s=load("res://art/ports/zeila/zeila.tscn").instantiate()
 root.add_child(s)
 await process_frame
 s.set_process(false)
 s.qualite="detail"
 var sable=s.get_node("Plage").mesh.generate_triangle_mesh()
 var ecart=0.
 for i in 1200:
  var p=Vector2(lerpf(-30.,17.,fposmod(i*.618034,1.)),-22.*i/1200.)
  if not M.libre(p):continue
  var r=sable.intersect_ray(Vector3(p.x,3,p.y),Vector3.DOWN)
  if r:ecart=maxf(ecart,absf(r.position.y-M.hauteur(p)))
 print("SOL plus grand écart ",ecart)
 var e=s.get_node("Expedition")
 e.position=Vector3(1.7,M.hauteur(Vector2(1.7,-3.2)),-3.2)
 e.rotation.y=-.49
 var fini=[false]
 s.arrive_en_ville.connect(func(_n):fini[0]=true)
 s.faire_partir("rimbaud","ville")
 var cam=Camera3D.new()
 cam.fov=45
 root.add_child(cam)
 cam.make_current()
 var t=0.
 var marge=9.
 var bute=0
 var saut=0.
 var vues={2.:"depart",12.:"plage",25.:"montee",34.:"porte"}
 var avant=e.position
 while not fini[0] and t<150.:
  s.avancer_rimbaud(1./30.)
  t+=1./30.
  var p=Vector2(e.position.x,e.position.z)
  saut=maxf(saut,avant.distance_to(e.position))
  avant=e.position
  if not M.libre(p):bute+=1
  for n in s.obstacles:
   if n!=e and n.visible:marge=minf(marge,p.distance_to(Vector2(n.position.x,n.position.z)))
  for v in vues.keys():
   if t>v:
    var nom=vues[v]
    vues.erase(v)
    var cote=e.basis*Vector3(2.7,1.35,2.2)
    cam.look_at_from_position(e.position+cote,e.position+Vector3(0,.95,0))
    await photo(nom)
 print("ARRIVE ",fini[0]," en ",t," s, hors passage ",bute," voisin ",marge," m, pas max ",saut," fin ",e.position," repere ",s.get_node("Reperes/pnj_rimbaud").position)
 # Le capitaine barre la route : il doit s'arrêter.
 e.position=Vector3(1.7,.25,-3.2)
 s.faire_partir("rimbaud","ville")
 s.position_sol=Vector2(.6,-6.2)
 for i in 300:s.avancer_rimbaud(1./30.)
 print("BARRE distance ",Vector2(e.position.x,e.position.z).distance_to(s.position_sol)," vitesse ",s.vitesse_pas)
 s.position_sol=Vector2(9,-6)
 for i in 90:s.avancer_rimbaud(1./30.)
 print("REPART vitesse ",s.vitesse_pas)
 quit()
func photo(nom):
 for i in 2:await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("DEST")+"rimbaud_"+nom+".png")
