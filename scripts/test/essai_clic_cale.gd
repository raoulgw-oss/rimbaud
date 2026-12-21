extends SceneTree
func _initialize(): go.call_deferred()
func souris(p: Vector2, etat: int):
 var ev=InputEventMouseMotion.new() if etat<0 else InputEventMouseButton.new()
 ev.position=p*Vector2(root.size)/Vector2(1280,720)
 if etat>=0:
  ev.button_index=MOUSE_BUTTON_LEFT
  ev.pressed=etat>0
 Input.parse_input_event(ev)
 await process_frame
 await process_frame
func go():
 var jeu=load("res://scenes/jeu.tscn").instantiate()
 root.add_child(jeu)
 root.mode=Window.MODE_WINDOWED
 await process_frame
 root.size=Vector2i(1280,720) if OS.get_environment("PETIT")=="1" else Vector2i(1600,900)
 await create_timer(.6).timeout
 jeu.lieu="zeila"
 jeu.port.construire("zeila")
 jeu.port.etat="a_quai"
 await process_frame
 jeu.cale={"dattes":5,"sel":6,"peaux":5,"cafe":4}
 jeu.port.ouvrir_marche()
 var e=jeu.port.etal
 await create_timer(.7).timeout
 var erreurs=0
 for x in [850,960,1180,1070]:
  jeu.cale={"dattes":5,"sel":6,"peaux":5,"cafe":4}
  await process_frame
  await process_frame
  var p=Vector2(x,552)
  await souris(p,-1)
  await souris(p,1)
  if x==1070: await create_timer(1.2).timeout
  await souris(p,0)
  print("CLIC ",root.size," x=",x," ",jeu.cale," actif=",e.m.achete)
  if jeu.cale.sel!=(5 if x==1070 else 6) or jeu.cale.dattes!=5 or jeu.cale.cafe!=4 or jeu.cale.peaux!=5: erreurs+=1
 print("ECARTS ",erreurs)
 quit(0 if erreurs==0 else 1)
