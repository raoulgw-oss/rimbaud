extends SceneTree
func _initialize():go.call_deferred()
func touche(code,etat=true):
 var e=InputEventKey.new()
 e.keycode=code
 e.pressed=etat
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func go():
 root.size=Vector2i(1440,720)
 var sujets=[]
 for q in 2:
  var pilote=load("res://clavier.tscn").instantiate()
  root.add_child(pilote)
  pilote.humain.ajuster(float(q))
  pilote.set_physics_process(false)
  pilote.info.hide()
  sujets.append(pilote)
 var c=Camera3D.new()
 root.add_child(c)
 c.make_current()
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=2.05
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 var d=OS.get_environment("DEST")
 var mesures=null
 if OS.get_cmdline_user_args().has("--contacts"):
  mesures=load(get_script().resource_path.get_base_dir().path_join("contacts22.gd")).new(sujets[0].humain,d)
 var fichier=FileAccess.open(d+"/parcours.csv",FileAccess.WRITE)
 fichier.store_line("image,secondes,etat,cap,x,z,allure")
 for i in 420:
  match i:
   10:touche(KEY_DOWN)
   64:
    touche(KEY_DOWN,false)
    touche(KEY_RIGHT)
   117,121,125:
    touche(KEY_PLUS)
    touche(KEY_PLUS,false)
   159:
    touche(KEY_RIGHT,false)
    touche(KEY_DOWN)
   218,222,226,230,234:
    touche(KEY_MINUS)
    touche(KEY_MINUS,false)
   251:
    touche(KEY_DOWN,false)
    touche(KEY_UP)
   376:touche(KEY_UP,false)
  for j in 2:
   var p=sujets[j]
   for k in 4:p._physics_process(.01)
   p.position.x=(j-.5)*c.size
  var pilote=sujets[0]
  var h=pilote.humain
  var centre=h.global_position+Vector3(c.size*.5,.855,0)
  c.position=centre+Vector3(0,.42,5)
  c.look_at(centre)
  var etat="repos"
  if pilote.actif:etat="pivot" if h.trajet.tours else "marche"
  fichier.store_line("%d,%.2f,%s,%.4f,%.5f,%.5f,%.5f"%[i,(i+1)*.04,etat,h.global_rotation_degrees.y,centre.x,centre.z,pilote.vitesse])
  if mesures:
   for personne in sujets:mesures.ecrire(personne.humain)
   continue
  if OS.get_cmdline_user_args().has("--test"):continue
  if OS.get_cmdline_user_args().has("--extraits") and i%15:continue
  await process_frame
  await RenderingServer.frame_post_draw
  if root.get_texture().get_image().save_png(d+"/%04d.png"%i)!=OK:quit(1);return
 if mesures:mesures.fermer()
 fichier.close()
 quit(1 if sujets[0].actif else 0)
