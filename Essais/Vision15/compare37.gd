extends SceneTree
# Transfert à 45° avant et après vus de trois quarts arrière puis avant.
func _initialize():go.call_deferred()
func go():
 var c=Camera3D.new()
 root.add_child(c)
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 root.size=Vector2i(1280,480)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.693
 var acteurs=[]
 for j in 2:
  var chemin=OS.get_cmdline_user_args()[j]
  var h=load(chemin+"/pas.gd").new()
  h.lecture=false
  var support=Node3D.new()
  root.add_child(support)
  support.add_child(h)
  h.trajet=load(chemin+"/foulee.gd").new(1.84,deg_to_rad(45.))
  acteurs.append(h)
 var d=OS.get_environment("DEST")
 for q in 2:
  var centre=Vector3(0.,.315,1.84)
  c.position=centre+(Vector3(.52,.14,-1) if not q else Vector3(.52,.14,1))
  c.look_at(centre)
  for j in 2:
   acteurs[j].ajuster(float(q))
   acteurs[j].get_parent().position=c.basis.x*(j-.5)*c.size*640./480.
  for i in 100:
   for h in acteurs:h.sequence(2.61+i*.011)
   await process_frame
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(d+"/%04d.png"%(q*100+i))
 quit()
