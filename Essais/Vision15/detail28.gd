extends SceneTree
# Témoin et variante au même instant, face à la caméra de trois quarts.
func _initialize():go.call_deferred()
func go():
 var d=OS.get_environment("DEST")
 var c=Camera3D.new()
 root.add_child(c)
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 root.size=Vector2i(1280,600)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.68
 var sujets=[]
 for j in 2:
  var h=load(["res://pas27.gd","res://pas.gd"][j]).new()
  h.lecture=false
  var support=Node3D.new()
  root.add_child(support)
  support.add_child(h)
  sujets.append(h)
 var n=0
 for q in 2:
  for j in 2:
   sujets[j].ajuster(float(q))
   sujets[j].trajet=load(["res://foulee27.gd","res://foulee.gd"][j]).new(1.84,deg_to_rad(45. if not q else -45.))
  var centre=Vector3(0,.27,1.80)
  c.position=centre+Vector3(.88 if not q else -.88,.19,.82)
  c.look_at(centre)
  for j in 2:sujets[j].get_parent().position=c.basis.x*(j-.5)*c.size*640./600.
  for i in 84:
   if q==0:c.position=centre+Vector3(.88,.19,.82)+c.basis.x*.107*(1.-smoothstep(10.,25.,i))
   if OS.get_cmdline_user_args().has("--amorce") and (q!=0 or i>=25):continue
   for h in sujets:h.sequence(2.06+i*.02)
   await process_frame
   await RenderingServer.frame_post_draw
   if root.get_texture().get_image().save_png(d+"/%04d.png"%n)!=OK:quit(1);return
   n+=1
 quit()
