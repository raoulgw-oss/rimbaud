extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var m=h.morceaux.filter(func(x):return x.name=="Bas")[0]
 var sk=h.squelette
 var c=Camera3D.new()
 root.add_child(c)
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 root.size=Vector2i(640,450)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.204
 var d=OS.get_environment("DEST")
 for chemin in OS.get_cmdline_user_args():
  m.mesh=load(chemin)
  var nom=chemin.get_base_dir().get_file()
  if chemin.begins_with("res://"):nom="avant"
  for q in 2:
   h.ajuster(float(q))
   h.trajet=load("res://foulee.gd").new(1.84,PI*.25)
   for j in 4:
    h.sequence([0.,2.46,2.60,3.15][j])
    var id=sk.find_bone("foot_l")
    var tr=sk.global_transform*sk.get_bone_global_pose(id)*sk.get_bone_global_rest(id).affine_inverse()
    var centre=tr*Vector3(.181,.066,.094)
    c.position=centre+[Vector3(1,.03,.01),Vector3(.75,.16,.75),Vector3(.08,.11,1),Vector3(-.9,.04,.4)][j]
    c.look_at(centre)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(d+"/%s_%d_%d.png"%[nom,q,j])
 quit()
