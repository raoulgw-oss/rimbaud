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
 sol.mesh.size=Vector2(100,100)
 var m=StandardMaterial3D.new()
 m.albedo_color=Color("938e83")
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
 for pose in [["peauA",0,0],["peauB",0,1],["a",0,0],["b",0,1],["a34",39,0],["b34",39,1],["nuque",156,0],["face",0,0],["trois",42,1],["profil",90,0],["pas",26,1]]:
  if "--complement" in OS.get_cmdline_user_args() and pose[0]!="moustacheA":continue
  var pied=pose[0] in ["face","trois","profil","pas"]
  cam.projection=Camera3D.PROJECTION_ORTHOGONAL if pied else Camera3D.PROJECTION_PERSPECTIVE
  cam.size=1.89
  cam.fov=17.
  cam.position=Vector3(0,1.31,5) if pied else Vector3(0,1.485,1.5)
  cam.look_at(Vector3(0,.84,0) if pied else Vector3(0,1.485,0))
  for h in duo:
   h.position.x=(duo.find(h)-.5)*(1.02 if pied else 0.)
   h.configurer_pilosite(true,pose[0].begins_with("moustache"))
   h.choisir_peau(Color("785043") if pose[0].begins_with("peau") else h.PEAU_BASE)
   h.visage_b(pose[2]==1)
   h.rotation.y=deg_to_rad(pose[1])
   if pose[0]=="pas":h.echantillon(&"marche",.25)
   else:h.echantillon(&"repos",0.)
  for idx in (1 if pied else 2):
   for j in 2:duo[j].visible=pied or j==idx
   for i in 2:await RenderingServer.frame_post_draw
   var fichier=pose[0]+("" if pied else str(idx))
   get_viewport().get_texture().get_image().save_png("res://rendus/"+fichier+".png")
 get_tree().quit()
