extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(1280,720)
 var s=load("res://art/ports/aden/aden.tscn").instantiate()
 root.add_child(s)
 s.set_process(false)
 s.set_physics_process(false)
 s.aller_a("vue_bout_du_quai")
 s.aide=false
 s.stats.hide()
 s.message.hide()
 s.qualite="detail"
 s.epaule=true
 s.cam.make_current()
 s.direction_vue=s.angle
 s.recul=1.
 s.suivre(.033,s.position_sol)
 s.capitaine.hide()
 var dest=OS.get_environment("DEST")
 s.aller_a("arrivee_bateau")
 for v in [Vector2(4.95,21.4),Vector2(.1,21.4),Vector2(.1,8.4),Vector2(.1,21.4),Vector2(4.95,21.4)]:
  s.avancer(v-s.position_sol)
  print("TRAJET ",v," ",s.position_sol)
 s.position_sol=Vector2(.65,21.4)
 s.angle=-PI/2
 s.direction_vue=s.angle
 s.inclinaison=-.32
 s.recul=.48
 s.suivre(.016,s.position_sol)
 await photo(s,"vueV")
 s.capitaine.hide()
 s.cam.position=Vector3(.1,1.35,20.72)
 s.cam.look_at(Vector3(2.4,.15,21.4))
 await photo(s,"pres")
 s.montrer_a_bord("moutons",10)
 s.debarquer_moutons(10)
 var mini=99.
 var passages={}
 var distance=99.
 for i in 900:
  s.troupeau.avancer(.05,i*.05)
  for j in 10:
   var p=s.troupeau.betes.get_instance_transform(j).origin
   if p.x>1.3 and p.x<3.12 and p.z>19.:
    passages[j]=true
    for k in 10:
     if j==k:continue
     distance=minf(distance,p.distance_to(s.troupeau.betes.get_instance_transform(k).origin))
    mini=minf(mini,p.y-s.Amarrage.hauteur(p.x,p.z))
  if i in [68,158,235]:
   s.cam.position=Vector3(-.25,1.65,19.65)
   s.cam.look_at(Vector3(2.5,.4,21.4))
   await photo(s,"moutons"+str(i))
 print("PASSAGES ",passages.size()," appui ",mini," distance ",distance)
 s.arriver()
 for t in [0.,3.8,5.6,8.6,11.3,12.]:
  s.temps=t
  s._process(0.)
  print("POSE ",t," ",s.groupes[4].position," ",s.arrive)
  await photo(s,"phase"+str(t))
 quit()
func photo(s,nom):
 for i in 3:await process_frame
 root.get_texture().get_image().save_png(OS.get_environment("DEST")+nom+".png")
