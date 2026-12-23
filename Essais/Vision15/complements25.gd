extends SceneTree
# Plans supplémentaires après les 420 images du parcours commun.
func _initialize():go.call_deferred()
func touche(code,etat=true):
 var e=InputEventKey.new()
 e.keycode=code
 e.pressed=etat
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func go():
 root.size=Vector2i(1440,720)
 var d=OS.get_environment("DEST")
 var f=FileAccess.open(d+"/complements.csv",FileAccess.WRITE)
 f.store_line("image,plan,temps,distance_x,angle,profondeur,triangles,appels")
 var c=Camera3D.new()
 root.add_child(c)
 c.fov=45.
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 var n=420
 for plan in ["precision","freinage","detail"]:
  var sujets=[]
  for q in 2:
   var p=load("res://clavier.tscn").instantiate()
   root.add_child(p)
   p.set_physics_process(false)
   p.info.hide()
   p.humain.ajuster(float(q))
   if plan!="detail":p.cadre.rotation.y=PI*.5
   sujets.append(p)
  c.make_current()
  c.projection=Camera3D.PROJECTION_ORTHOGONAL
  c.size=2.04
  c.rotation=Vector3.ZERO
  c.position=Vector3(0,.865,5)
  if plan=="detail":c.projection=Camera3D.PROJECTION_PERSPECTIVE
  else:
   for k in 6:
    touche(KEY_MINUS)
    touche(KEY_MINUS,false)
  var compte={"precision":55,"freinage":145,"detail":150}[plan]
  for i in compte:
   for j in 4:
    var tick=4*i+j
    if plan=="precision":
     if tick in [24,120]:touche(KEY_RIGHT)
     if tick in [34,130]:touche(KEY_RIGHT,false)
    if plan=="freinage":
     if tick==0:touche(KEY_RIGHT)
     if tick==316:
      touche(KEY_RIGHT,false)
      touche(KEY_DOWN)
     if tick==456:touche(KEY_DOWN,false)
    if plan=="detail":
     if tick==0:touche(KEY_DOWN)
     if tick==360:touche(KEY_DOWN,false)
    for p in sujets:p.avancer(.01,p.direction())
   var h=sujets[0].humain
   var profondeur=0.
   var x=sujets[0].cadre.position.x+h.position.z*sin(sujets[0].cadre.rotation.y)
   if plan=="detail":
    var recul=smoothstep(8.,52.,i)
    var retour=smoothstep(56.,110.,i)
    var portrait=smoothstep(110.,134.,i)
    profondeur=2.5+9.5*(recul-retour)-1.81*portrait
    c.position=Vector3(0,lerpf(.865,1.535,portrait),h.global_position.z+profondeur)
    for q in 2:sujets[q].position.x=(q-.5)*profondeur*tan(PI/8.)
   else:
    var centre=.091 if plan=="precision" else minf(x,1.1868)
    for q in 2:sujets[q].position.x=(q-.5)*c.size-centre
   if not OS.get_cmdline_user_args().has("--extraits") or n%10==0 or n in [434,510,538,650,749,769]:
    await process_frame
    await RenderingServer.frame_post_draw
    var tri=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
    var appels=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
    f.store_line("%d,%s,%.2f,%.6f,%.5f,%.4f,%d,%d"%[n,plan,(i+1)*.04,x,h.global_rotation_degrees.y,profondeur,tri,appels])
    if root.get_texture().get_image().save_png(d+"/%04d.png"%n)!=OK:quit(1);return
   n+=1
  print(plan," fin ",sujets[0].cadre.position," angle ",sujets[0].cadre.rotation_degrees.y," actif ",sujets[0].actif)
  for p in sujets:p.free()
  f.flush()
 f.close()
 quit()
