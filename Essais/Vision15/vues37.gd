extends SceneTree
# Caméra dans l’axe du pied porteur puis diagonale, distance constante.
func _initialize():go.call_deferred()
func go():
 var c=Camera3D.new()
 root.add_child(c)
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 root.size=Vector2i(530,720)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.695
 var d=OS.get_environment("DEST")
 for chemin in OS.get_cmdline_user_args():
  var h=load(chemin+"/pas.gd").new()
  h.lecture=false
  root.add_child(h)
  var nom=chemin.get_file()
  for q in 2:
   h.ajuster(float(q))
   for j in 6:
    var angle=[45.,45.,-45.,135.,-135.,180.][j]
    h.trajet=load(chemin+"/foulee.gd").new(1.84,deg_to_rad(angle))
    h.sequence([2.87,3.17,3.18,3.5,3.82,4.45][j])
    var centre=h.global_position+Vector3.UP*.326
    var axe=Vector3(0.,.04,1.)
    if j in [2,3,4]:axe=Vector3(.34,.08,-1.)
    c.position=centre+h.global_basis*axe
    c.look_at(centre)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(d+"/%s_%d_%d.png"%[nom,q,j])
  root.remove_child(h)
  h.free()
 quit()
