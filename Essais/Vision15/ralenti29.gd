extends SceneTree
# Deux appuis vus de profil puis de dos. Les 100 dernières millisecondes
# sont étirées pour que le contact de l’avant et la pose du talon soient lisibles.
func _initialize():go.call_deferred()
func go():
 var c=Camera3D.new()
 root.add_child(c)
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 root.size=Vector2i(1280,480)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.354
 var acteurs=[]
 for j in 2:
  var h=load(["res://pas_temoin29.gd","res://pas.gd"][j]).new()
  h.lecture=false
  var support=Node3D.new()
  root.add_child(support)
  support.add_child(h)
  acteurs.append(h)
 var n=0
 var d=OS.get_environment("DEST")
 for q in 2:
  var distance=1.84 if not q else 1.38
  var centre=Vector3(0.,.122,distance+.025)
  c.position=centre+(Vector3(1,.025,.1) if not q else Vector3(.26,.08,-1))
  c.look_at(centre)
  for j in 2:
   acteurs[j].ajuster(float(q))
   acteurs[j].get_parent().position=c.basis.x*(j-.5)*c.size*640./480.
   acteurs[j].trajet=load(["res://foulee_temoin29.gd","res://foulee.gd"][j]).new(distance,deg_to_rad(45. if not q else -45.))
  for i in 51:
   var ms=360+i*4
   for h in acteurs:h.sequence(h.trajet.pas*.54+ms*.001)
   if not OS.get_cmdline_user_args().has("--extraits") or i in [0,20,30,35,40,45,50]:
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(d+"/%04d.png"%n)
   n+=1
 quit()
