extends SceneTree
# Part de l'image et coût (llvmpipe) de chaque programme de matière, au quai.
func _initialize():go.call_deferred()
func temps(n:=12)->float:
 for i in 3:await process_frame
 var t=Time.get_ticks_usec()
 for i in n:await process_frame
 return (Time.get_ticks_usec()-t)/1000./n
func cle(g)->String:
 var m=g.material_override
 if m==null and g is MeshInstance3D and g.mesh and g.mesh.get_surface_count():m=g.get_active_material(0)
 if m==null and g is MultiMeshInstance3D and g.multimesh and g.multimesh.mesh:m=g.multimesh.mesh.surface_get_material(0)
 if m is ShaderMaterial and m.shader:
  return m.shader.resource_path if m.shader.resource_path!="" else m.shader.code.substr(0,400).replace("\n"," ")
 return str(m)
func uni(c:Color)->ShaderMaterial:
 var m=ShaderMaterial.new()
 m.shader=Shader.new()
 m.shader.code="shader_type spatial;\nrender_mode unshaded,cull_disabled,fog_disabled;\nvoid fragment(){ALBEDO=vec3(%f,%f,%f);}"%[c.r,c.g,c.b]
 return m
func go():
 root.size=Vector2i(1280,720)
 var s=load("res://art/ports/aden/aden.tscn").instantiate()
 root.add_child(s)
 s.aller_a(OS.get_environment("LIEU") if OS.get_environment("LIEU")!="" else "pied_passerelle")
 s.aide=false
 s.qualite="detail"
 for i in 5:await process_frame
 s.set_process(false)
 # Même endroit et même regard que le F10 de Gwendal (23/12, 9 h 18).
 s.cam.global_position=Vector3(1.,2.2,12.)
 s.cam.look_at(s.cam.global_position+Vector3(-.3,-.2,-.93))
 s.set_physics_process(false)
 var gs=s.find_children("*","GeometryInstance3D",true,false)
 var orig={}
 var groupes={}
 for g in gs:
  orig[g]=g.material_override
  var k=cle(g)
  if not groupes.has(k):groupes[k]=[]
  groupes[k].append(g)
 var cles=groupes.keys()
 for i in cles.size():
  var c=Color8(i%16*16+8,(i/16)%16*16+8,200)
  for g in groupes[cles[i]]:g.material_override=uni(c)
 for i in 3:await process_frame
 var im=root.get_texture().get_image()
 var n={}
 for y in range(0,720,2):
  for x in range(0,1280,2):
   var c=im.get_pixel(x,y)
   if absf(c.b-200/255.)>.02:continue
   var i=int(c.r*255.)/16+16*(int(c.g*255.)/16)
   n[i]=n.get(i,0)+1
 var total=640*360
 var simple=ShaderMaterial.new()
 simple.shader=Shader.new()
 simple.shader.code="shader_type spatial;\nvoid fragment(){ALBEDO=vec3(.62,.58,.52);ROUGHNESS=.9;}"
 for g in gs:g.material_override=orig[g]
 for i in 4:await process_frame
 root.get_texture().get_image().save_png("/tmp/parts_vue.png")
 var rang=n.keys()
 rang.sort_custom(func(a,b):return n[a]>n[b])
 for i in rang.slice(0,14):
  for g in groupes[cles[i]]:g.material_override=simple
  var t=0.
  var t2=0.
  for tour in 3:
   for g in groupes[cles[i]]:g.material_override=simple
   t+=await temps(8)
   for g in groupes[cles[i]]:g.material_override=orig[g]
   t2+=await temps(8)
  t/=3.
  t2/=3.
  print("PART %4.1f %%  gain %5.1f ms  %d obj  %s"%[100.*n[i]/total,(t2-t),groupes[cles[i]].size(),cles[i].substr(40,330)])
 quit()
