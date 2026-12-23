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
 var mat=ShaderMaterial.new()
 mat.shader=load("res://cuir36.gdshader")
 var ancien=ShaderMaterial.new()
 ancien.shader=load("res://pigment.gdshader")
 var essais=[[0.,0.,0.],[.82,.55,0.],[.82,.55,.68],[.73,0.,.60],[.95,.38,.84]]
 for i in essais.size():
  m.mesh=load("res://bas31.res" if i==0 else "res://bas36.res")
  m.material_override=ancien if i==0 else mat
  mat.set_shader_parameter("couture",essais[i][0])
  mat.set_shader_parameter("pli",essais[i][1])
  mat.set_shader_parameter("bout",essais[i][2])
  var nom=str(i)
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
