extends SceneTree
func _initialize():go.call_deferred()
func touche(code,etat=true):
 var e=InputEventKey.new()
 e.keycode=code
 e.pressed=etat
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func go():
 var capitaine=OS.get_cmdline_user_args().has("--capitaine")
 var pilote=load("res://capitaine.tscn" if capitaine else "res://clavier.tscn").instantiate()
 root.add_child(pilote)
 pilote.set_physics_process(false)
 var temoin=load("res://pas.gd").new()
 temoin.lecture=false
 root.add_child(temoin)
 temoin.trajet=load("res://foulee.gd").new(4.60,0.)
 var dest=OS.get_environment("DEST")
 var erreur=0.
 var id=temoin.squelette.find_bone("head")
 var n=0
 for volume in [0.,1.]:
  temoin.ajuster(volume)
  pilote.humain.ajuster(volume)
  for allure in [.45,pilote.BASE,1.25]:
   pilote.cadre.transform=Transform3D.IDENTITY
   pilote.origine=0.
   pilote.cible=allure
   pilote.vitesse=allure
   touche(KEY_DOWN)
   if pilote.direction()!=Vector2.DOWN:quit(2);return
   for i in range(1,331):
    if i==301:touche(KEY_DOWN,false)
    pilote.avancer(.46/allure/30.,pilote.direction())
    temoin.sequence(i*.54/30.)
    var a=temoin.squelette.global_transform*temoin.squelette.get_bone_global_pose(id)
    var b=pilote.humain.squelette.global_transform*pilote.humain.squelette.get_bone_global_pose(id)
    if capitaine:a.origin.y+=.001832
    erreur=maxf(erreur,a.origin.distance_to(b.origin)*1000.)
    n+=1
    if dest and i==75 and allure==pilote.BASE:
     for j in 2:
      pilote.humain.visible=j==1
      temoin.visible=j==0
      pilote.suivre()
      await process_frame
      await RenderingServer.frame_post_draw
      if root.get_texture().get_image().save_png(dest+"/%d_%d.png"%[volume,j])!=OK:quit(3);return
     pilote.humain.visible=true
     temoin.visible=true
   print("volume=",volume," cible=",allure," distance=",pilote.cadre.position.z," actif=",pilote.actif)
   if pilote.actif or absf(pilote.cadre.position.z-4.6)>.0001:quit(4);return
 print("tete mm max=",erreur," sur ",n)
 if erreur>.01:quit(5);return
 for i in 12:
  touche(KEY_MINUS)
  touche(KEY_MINUS,false)
 if pilote.cible!=.45:quit(6);return
 touche(KEY_D)
 for i in 240:
  if i%15==0:
   touche(KEY_PLUS)
   touche(KEY_PLUS,false)
  pilote._physics_process(1./60.)
 touche(KEY_D,false)
 for i in 180:pilote._physics_process(1./60.)
 print("virage et acceleration ",pilote.cadre.position," cap ",pilote.cadre.rotation_degrees.y," cible ",pilote.cible)
 if pilote.cible!=1.25 or pilote.actif or pilote.cadre.position.x<2. or absf(pilote.cadre.position.z-4.6)>.001:quit(7);return
 quit()
