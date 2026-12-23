extends SceneTree
## Planche d'une allure : profil, dos et trois quarts, huit phases. DEST, ALLURE.
func _initialize():go.call_deferred()
func go():
 var nom=OS.get_environment("ALLURE")
 root.size=Vector2i(1760,900)
 var monde=Node3D.new();root.add_child(monde)
 var env=WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_COLOR;env.environment.background_color=Color("b9a78a");monde.add_child(env)
 var sol=MeshInstance3D.new();sol.mesh=PlaneMesh.new();sol.mesh.size=Vector2(60,60);sol.material_override=StandardMaterial3D.new();sol.material_override.shading_mode=0;sol.material_override.albedo_color=Color("8f7f66");monde.add_child(sol)
 var cam=Camera3D.new();cam.projection=Camera3D.PROJECTION_ORTHOGONAL;cam.size=float(OS.get_environment("TAILLE")) if OS.has_environment("TAILLE") else 6.4;monde.add_child(cam)
 for l in 3:
  for i in 8:
   var a=load("res://art/bibliotheque/personnages/capitaine.gd").new()
   monde.add_child(a)
   a.position=Vector3((i-3.5)*1.4,0.,0.)
   a.rotation.y=[PI/2.,0.,PI*.8][l]
   a.position.y=(1-l)*2.15
   a.allure=nom
   a.phase=i/8.
   a.poids=1.
   a.corps.material_override=a.corps.material_override.duplicate()
   a.poser()
 sol.hide()
 cam.position=Vector3(0.,.9 if cam.size>3. else 3.2,20.)
 for i in 3:await process_frame
 root.get_texture().get_image().save_png(OS.get_environment("DEST"))
 quit()
