extends SceneTree
# Témoin et variante au même instant du premier grand changement de cap.
func _initialize():go.call_deferred()
func go():
 var c=Camera3D.new()
 root.add_child(c)
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 root.size=Vector2i(1280,480)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.54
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
  var centre=Vector3(0.,.20,1.84)
  c.position=centre+(Vector3(.32,.44,1) if not q else Vector3(-.32,.37,-1))
  c.look_at(centre)
  for j in 2:
   acteurs[j].ajuster(float(q))
   acteurs[j].get_parent().position=c.basis.x*(j-.5)*c.size*640./480.
   acteurs[j].trajet=load(OS.get_cmdline_user_args()[j]).new(1.84,deg_to_rad(135. if not q else -135.))
  for i in 81:
   if OS.get_cmdline_user_args().has("--extraits") and not i in [9,17,26,40,54,63,71]:continue
   for h in acteurs:h.sequence(h.trajet.debut_pivot+.32+i*.004)
   await process_frame
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(d+"/%04d.png"%(q*81+i))
 quit()
