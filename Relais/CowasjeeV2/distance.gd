extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(850,1100)
 root.msaa_3d=Viewport.MSAA_4X
 var doc=GLTFDocument.new()
 var state=GLTFState.new()
 if doc.append_from_file("res://Cowasjee.glb",state)!=OK:
  quit(1)
  return
 var h=doc.generate_scene(state)
 root.add_child(h)
 var mat=ShaderMaterial.new()
 mat.shader=load("res://pigment.gdshader")
 for m in h.find_children("*","MeshInstance3D",true,false):m.material_override=mat
 var lecteur=h.find_children("*","AnimationPlayer",true,false)[0]
 print(lecteur.get_animation_list())
 lecteur.play("Attente")
 lecteur.seek(0.,true)
 lecteur.pause()
 var cam=Camera3D.new()
 root.add_child(cam)
 cam.environment=Environment.new()
 cam.environment.background_mode=Environment.BG_COLOR
 cam.environment.background_color=Color("dfd2bd")
 cam.projection=Camera3D.PROJECTION_ORTHOGONAL
 root.size=Vector2i(2560,1440)
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 cam.fov=43
 for k in 3:
  var dist=[1.5,3.,1.5][k]
  cam.position=Vector3(0,1.58,dist)
  cam.look_at(Vector3(0,[1.31,.91,1.31][k],0))
  h.rotation.y=deg_to_rad([20,0,-38][k])
  await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(OS.get_environment("DEST")+str(k)+".png")
 quit()
