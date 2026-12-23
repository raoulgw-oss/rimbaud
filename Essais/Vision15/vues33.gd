extends SceneTree
# Premier transfert depuis l’arrêt, caméra fixe, deux versions au même instant.
func _initialize():go.call_deferred()
func go():
 var c=Camera3D.new()
 root.add_child(c)
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 root.size=Vector2i(1280,920)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=1.94
 var acteurs=[]
 for j in 2:
  var h=load("res://pas.gd").new()
  h.lecture=false
  var support=Node3D.new()
  root.add_child(support)
  support.add_child(h)
  acteurs.append(h)
 var d=OS.get_environment("DEST")
 for q in 2:
  var centre=Vector3(0.,.865,0.)
  c.position=centre+(Vector3(0,.04,1) if not q else Vector3(.28,.04,-1))
  c.look_at(centre)
  for j in 2:
   acteurs[j].ajuster(float(q))
   acteurs[j].get_parent().position=c.basis.x*(j-.5)*c.size*640./920.
   acteurs[j].trajet=load(OS.get_cmdline_user_args()[j]).new(0.,deg_to_rad(45. if not q else -45.))
  for i in 41:
   if OS.get_cmdline_user_args().has("--extraits") and not i in [0,5,10,15,20,25,30,35,40]:continue
   for h in acteurs:h.sequence(i*.008)
   await process_frame
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(d+"/%04d.png"%(q*41+i))
 quit()
