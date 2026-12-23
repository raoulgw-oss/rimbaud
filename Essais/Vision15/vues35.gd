extends SceneTree
# Comparaison sur deux révisions, éclairage, trajectoire et cadrage identiques.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var m=h.morceaux.filter(func(x):return x.name=="Tunique")[0]
 var source=m.mesh
 var c=Camera3D.new()
 root.add_child(c)
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 root.size=Vector2i(700,470)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.49
 var d=OS.get_environment("DEST")
 for chemin in OS.get_cmdline_user_args():
  m.mesh=source if chemin in ["avant","apres"] else load(chemin)
  var nom=chemin if chemin in ["avant","apres"] else chemin.get_base_dir().get_file()
  for q in 2:
   h.ajuster(float(q))
   h.trajet=load("res://foulee.gd").new(1.84,PI*.25)
   for j in 8:
    h.sequence([0.,.24,.32,.40,.82,1.35,1.88,2.88][j])
    var centre=h.global_position+Vector3.UP*.80
    c.position=centre+[Vector3(0,.01,1),Vector3(.1,.05,1),Vector3(.7,.06,1),Vector3(1,.01,.3),Vector3(-.2,.03,1),Vector3(.15,.1,1),Vector3(.4,.1,-1),Vector3(.6,.05,.8)][j]
    c.look_at(centre)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(d+"/%s_%d_%d.png"%[nom,q,j])
 quit()
