extends SceneTree
func _initialize():go.call_deferred()
func go():
 assert(not OS.get_environment("DEST").is_empty())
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
 s.montrer_a_bord("moutons",10)
 var lot=s.cargaison.objets["moutons"]
 print("mesh ",lot.multimesh.mesh.get_aabb()," ",lot.global_position)
 s.capitaine.hide()
 s.debarquer_moutons(10)
 s.debarquer_moutons(10)
 s.cam.fov=50
 Engine.time_scale=0.
 for i in (0 if OS.get_environment("RAPIDE") else 6):
  s.troupeau.avancer([0.,6.,8.,5.,17.,0.][i],0.)
  var cible=[Vector3(0,.45,24),Vector3(0,.42,16),Vector3(0,.25,9),Vector3(-5,.38,6.25),Vector3(-5,.46,6.25),Vector3(-5.5,.42,6.25)][i]
  s.cam.position=cible+[Vector3(4,3,-5),Vector3(3,1.2,-3),Vector3(0,12,.1),Vector3(5,3,-4),Vector3(3,1,1),Vector3(-3.6,1.45,-1.9)][i]
  s.cam.look_at(cible)
  for j in 2:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(OS.get_environment("DEST")+str(i)+".png")
 if OS.get_environment("RAPIDE"):s.troupeau.avancer(36.,0.)
 var lot_quai=s.troupeau
 assert(s.troupeau.contacts.multimesh.visible_instance_count==-1 or s.troupeau.contacts.multimesh.visible_instance_count==10)
 assert(not s.cargaison.contacts.is_visible_in_tree())
 print("arrive ",lot_quai.arrive," porte ",lot_quai.porte.visible," a bord ",lot.visible)
 assert(not s.libre(Vector2(-5,6)) and s.libre(Vector2(-5,6),true))
 assert(lot_quai.arrive and lot_quai.porte.visible and not lot.visible)
 s.debarquer_moutons(10,true)
 assert(s.troupeau==lot_quai)
 s.debarquer_moutons(0)
 assert(s.troupeau==null)
 s.debarquer_moutons(4,true)
 assert(s.troupeau.arrive and s.troupeau.betes.instance_count==4)
 s.montrer_a_bord("moutons",10)
 assert(s.troupeau==null and lot.visible)
 assert(s.cargaison.contacts.multimesh.visible_instance_count==10)
 s.montrer_a_bord("moutons",3)
 assert(s.cargaison.contacts.multimesh.visible_instance_count==3)
 s.montrer_a_bord("moutons",10)
 s.debarquer_moutons(10)
 var mini=100.
 var pire=100.
 var duo=[]
 for k in 760:
  s.troupeau.avancer(.05,k*.05)
  var mm=s.troupeau.betes
  for i in 10:
   for j in i:
    var rel=mm.get_instance_transform(i).affine_inverse()*mm.get_instance_transform(j).origin
    var ratio=Vector2(rel.x/.43,rel.z/.94).length()
    if ratio<pire:
     pire=ratio
     duo=[i,j,k*.05,rel,mm.get_instance_transform(i).origin]
    mini=minf(mini,mm.get_instance_transform(i).origin.distance_to(mm.get_instance_transform(j).origin))
 print("separation ",pire," ",duo)
 print("tests OK distance mini ",mini)
 quit()
