extends SceneTree
# Coût de chaque programme de matière d'Aden, au pied de la passerelle.
# On remplace un programme à la fois par une matière unie et on mesure.
# Mesure sur llvmpipe : seul l'ordre compte, F10 sur le Latitude fait foi.
func _initialize():go.call_deferred()
var simple:ShaderMaterial
func temps(n:=10)->float:
 for i in 3:await process_frame
 var t=Time.get_ticks_usec()
 for i in n:await process_frame
 return (Time.get_ticks_usec()-t)/1000./n
func go():
 root.size=Vector2i(1280,720)
 Engine.max_fps=0
 var s=load("res://art/ports/aden/aden.tscn").instantiate()
 root.add_child(s)
 Engine.max_fps=0
 s.aller_a(OS.get_environment("LIEU") if OS.get_environment("LIEU")!="" else "pied_passerelle")
 s.aide=false
 s.qualite="detail"
 s.epaule=true
 s.recul=1.
 s.direction_vue=s.angle
 for i in 5:await process_frame
 s.set_process(false)
 s.set_physics_process(false)
 simple=ShaderMaterial.new()
 var sh=Shader.new()
 sh.code="shader_type spatial;\nrender_mode unshaded,cull_disabled;\nvoid fragment(){ALBEDO=vec3(.6,.55,.5);}"
 simple.shader=sh
 root.get_texture().get_image().save_png("/tmp/banc_vue.png")
 var familles={}
 for g in s.find_children("*","GeometryInstance3D",true,false):
  var m=g.material_override
  if m is ShaderMaterial and m.shader:
   var cle=m.shader.code.substr(0,90).replace("\n"," ")
   if m.shader.resource_path!="":cle=m.shader.resource_path
   if not familles.has(cle):familles[cle]=[]
   familles[cle].append(g)
 var base=await temps(16)
 print("BASE ",base)
 var res=[]
 for cle in familles:
  var gs=familles[cle]
  var orig=[]
  for g in gs:
   orig.append(g.material_override)
   g.material_override=simple
  var t=await temps()
  for k in gs.size():gs[k].material_override=orig[k]
  res.append([base-t,cle,gs.size()])
 res.sort_custom(func(a,b):return a[0]>b[0])
 for r in res.slice(0,25):print("GAIN %.1f ms  (%d objets)  %s"%[r[0],r[2],r[1]])
 for g in s.find_children("*","GeometryInstance3D",true,false):
  if g.material_override is ShaderMaterial:g.material_override=simple
 print("TOUT SIMPLE ",await temps(16))
 quit()
