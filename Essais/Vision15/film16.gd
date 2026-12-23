extends SceneTree
func _initialize():go.call_deferred()
func touche(code,etat=true):
 var e=InputEventKey.new()
 e.keycode=code
 e.pressed=etat
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func go():
 root.size=Vector2i(1280,640)
 var sujets=[]
 for nom in ["clavier","capitaine"]:
  var pilote=load("res://"+nom+".tscn").instantiate()
  root.add_child(pilote)
  pilote.set_physics_process(false)
  pilote.info.hide()
  sujets.append(pilote)
 var c=Camera3D.new()
 root.add_child(c)
 c.make_current()
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=2.10
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 var d=OS.get_environment("DEST")
 for i in 325:
  match i:
   10:touche(KEY_DOWN)
   34,39,44:
    touche(KEY_PLUS)
    touche(KEY_PLUS,false)
   68:
    touche(KEY_DOWN,false)
    touche(KEY_RIGHT)
   139,144,149,154,159:
    touche(KEY_MINUS)
    touche(KEY_MINUS,false)
   175:
    touche(KEY_RIGHT,false)
    touche(KEY_UP)
   283:touche(KEY_UP,false)
  for j in 2:
   var p=sujets[j]
   for k in 4:p._physics_process(.01)
   p.position.x=(j-.5)*c.size
  var centre=sujets[0].humain.global_position+Vector3(c.size*.5,.855,0)
  c.position=centre+Vector3(0,.42,5)
  c.look_at(centre)
  if i%5==0:print(i," ",sujets[0].actif," ",sujets[0].vitesse," ",sujets[0].humain.global_position," ",sujets[0].humain.global_rotation_degrees.y)
  if OS.get_cmdline_user_args().has("--test"):continue
  await process_frame
  await RenderingServer.frame_post_draw
  if root.get_texture().get_image().save_png(d+"/%04d.png"%i)!=OK:quit(1);return
 quit()
