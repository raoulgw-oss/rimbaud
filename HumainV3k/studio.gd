extends Node3D
var duo=[]
func _ready():
 var monde=WorldEnvironment.new()
 var e=Environment.new()
 e.background_mode=Environment.BG_COLOR
 e.background_color=Color("dfd8cc")
 e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 e.ambient_light_color=Color("ffede0")
 e.ambient_light_energy=.506
 e.fog_enabled=true
 e.fog_density=.0016
 e.fog_light_color=Color("ffd4ac")
 e.fog_sky_affect=.07
 monde.environment=e
 add_child(monde)
 var soleil=DirectionalLight3D.new()
 add_child(soleil)
 soleil.shadow_enabled=false
 soleil.light_color=Color("ffda9d")
 soleil.light_energy=2.91
 soleil.look_at(Vector3(-.93,-.47,-.61),Vector3.UP)
 var sol=MeshInstance3D.new()
 sol.mesh=PlaneMesh.new()
 sol.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 sol.mesh.size=Vector2(100,100)
 var m=StandardMaterial3D.new()
 m.albedo_color=Color("696973")
 sol.material_override=m
 add_child(sol)
 var cam=Camera3D.new()
 cam.projection=Camera3D.PROJECTION_ORTHOGONAL
 cam.size=1.89
 add_child(cam)
 cam.position=Vector3(0,1.31,5)
 cam.look_at(Vector3(0,.84,0))
 for q in 2:
  var h=preload("res://humain_v3.gd").new()
  h.lecture=false
  h.ajuster(q)
  add_child(h)
  duo.append(h)
  h.position.x=(float(q)-.5)*1.02
  assert(h.squelette.get_bone_count()==53)
  print("Os ",h.squelette.get_bone_count()," volume ",h.largeur)
 for i in duo[0].morceaux.size():
  var a=duo[0].morceaux[i]
  var b=duo[1].morceaux[i]
  assert(a.mesh==b.mesh and a.material_override==b.material_override)
  print(a.name," ",a.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3," triangles")
 if "--mesure" in OS.get_cmdline_user_args():
  cam.projection=Camera3D.PROJECTION_PERSPECTIVE
  cam.fov=62.
  cam.position=Vector3(0,1.24,1.5)
  cam.look_at(Vector3(0,.94,0))
  for h in duo:
   h.position.x=(duo.find(h)-.5)*.8
   h.visage_b(h==duo[1])
   if h==duo[1]:h.choisir_peau(Color("785043"))
   h.pose=&"marche"
   h.lecture=true
  for i in 20:await RenderingServer.frame_post_draw
  var temps=[]
  var debut=Time.get_ticks_usec()
  var t=debut
  for i in 100:
   await RenderingServer.frame_post_draw
   var fin=Time.get_ticks_usec()
   temps.append((fin-t)/1000.)
   t=fin
  temps.sort()
  print("MESURE ",get_viewport().size," fps ",100000000./(t-debut)," ms médiane ",temps[49]," p95 ",temps[94])
  get_tree().quit()
  return
 soleil.shadow_enabled=true
 soleil.directional_shadow_max_distance=10
 soleil.shadow_bias=.12
 soleil.shadow_normal_bias=1.5
 var vues=[0.,.10,.23,.38,.50,.60,.73,.88]
 for i in vues.size():
  cam.size=1.84
  cam.position=Vector3(0,1.08,5)
  cam.look_at(Vector3(0,.84,0))
  for q in 2:
   var h=duo[q]
   h.position.x=(q-.5)*1.12-.06
   h.rotation.y=deg_to_rad(75.)
   h.echantillon(&"marche",vues[i]*h.lecteur.get_animation("marche").length)
  await capture("pas"+str(i))
 for angle in [0,37]:
  cam.size=.43
  cam.position=Vector3(0,1.67,5)
  cam.look_at(Vector3(0,1.53,0))
  for q in 2:
   var h=duo[q]
   h.ajuster(0.)
   h.position.x=(q-.5)*.28
   h.rotation.y=deg_to_rad(angle)
   h.visage_b(q==1)
   h.echantillon(&"repos",0.)
  await capture("portrait"+str(angle))
 for h in duo:h.configurer_pilosite(false,false)
 await capture("anatomie")
 get_tree().quit()

func capture(nom):
 for i in 2:await RenderingServer.frame_post_draw
 get_viewport().get_texture().get_image().save_png("res://rendus/"+nom+".png")
