extends SceneTree
func _initialize():go.call_deferred()
func compression(sk,cote):
 var j=sk.find_bone("calf"+cote)
 var p=sk.find_bone("foot"+cote)
 var axe=sk.get_bone_global_pose(p).basis*sk.get_bone_global_rest(p).basis.inverse()
 var haut=axe.inverse()*sk.get_bone_global_pose(j).basis*sk.get_bone_global_rest(j).basis.inverse()*Vector3.UP
 return smoothstep(4.,24.,rad_to_deg(atan2(haut.z,haut.y)))
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var m=h.morceaux.filter(func(x):return x.name=="Bas")[0]
 var sk=h.squelette
 var d=OS.get_environment("DEST")
 var mat=ShaderMaterial.new()
 mat.shader=Shader.new()
 mat.shader.code=FileAccess.get_file_as_string(d+"/cuir.gdshader")
 m.mesh=load(d+"/bas38.res")
 m.material_override=mat
 var c=Camera3D.new()
 root.add_child(c)
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 root.size=Vector2i(640,450)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.215
 for q in 2:
  h.ajuster(float(q))
  h.trajet=load("res://foulee.gd").new(1.84,PI*.25)
  for j in 6:
   h.sequence([.52,.72,.80,.89,1.05,3.18][j])
   var id=sk.find_bone("foot_r")
   var tr=sk.global_transform*sk.get_bone_global_pose(id)*sk.get_bone_global_rest(id).affine_inverse()
   var centre=tr*Vector3(-.181,.066,.094)
   c.position=centre+[Vector3(-1,.03,.01),Vector3(-.75,.16,.75),Vector3(-.08,.11,1),Vector3(-.9,.04,.4),Vector3(-.9,.1,.4),Vector3(-.45,.1,1)][j]
   c.look_at(centre)
   var facteur=Vector2(compression(sk,"_l"),compression(sk,"_r"))
   print(q," ",j," ",facteur)
   m.set_instance_shader_parameter("compression",facteur)
   for i in 4:
    mat.set_shader_parameter("force_pli",[0.,.45,.75,1.][i])
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(d+"/%d_%d_%d.png"%[q,j,i])
 quit()
