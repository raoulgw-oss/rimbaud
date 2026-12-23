extends SceneTree
# Part de l'image et coût (llvmpipe) des trois familles de matières d'Aden.
func _initialize():go.call_deferred()
func temps(n:=12)->float:
 for i in 3:await process_frame
 var t=Time.get_ticks_usec()
 for i in n:await process_frame
 return (Time.get_ticks_usec()-t)/1000./n
func fam(m)->String:
 if m is ShaderMaterial and m.shader:
  if m.shader.code.begins_with("#define SOL_ADEN"):return "sol"
  if m.shader.code.find("uniform sampler2D chaux")>=0:return "facades"
 return "autres"
func uni(c:Color)->ShaderMaterial:
 var m=ShaderMaterial.new()
 m.shader=Shader.new()
 m.shader.code="shader_type spatial;\nrender_mode unshaded,cull_disabled,fog_disabled;\nvoid fragment(){ALBEDO=vec3(%f,%f,%f);}"%[c.r,c.g,c.b]
 return m
func go():
 root.size=Vector2i(1280,720)
 var s=load("res://art/ports/aden/aden.tscn").instantiate()
 root.add_child(s)
 s.aller_a("pied_passerelle")
 s.aide=false
 s.qualite="detail"
 for i in 5:await process_frame
 s.set_process(false)
 s.set_physics_process(false)
 var gs=s.find_children("*","GeometryInstance3D",true,false)
 var orig={}
 for g in gs:orig[g]=g.material_override
 var simple=ShaderMaterial.new()
 simple.shader=Shader.new()
 simple.shader.code="shader_type spatial;\nvoid fragment(){ALBEDO=vec3(.62,.58,.52);ROUGHNESS=.9;}"
 var couleurs={"sol":Color.RED,"facades":Color.GREEN,"autres":Color.BLUE}
 for g in gs:g.material_override=uni(couleurs[fam(orig[g])])
 for i in 3:await process_frame
 var im=root.get_texture().get_image()
 var n={"sol":0,"facades":0,"autres":0,"ciel":0}
 for y in range(0,720,4):
  for x in range(0,1280,4):
   var c=im.get_pixel(x,y)
   if c.r>.8 and c.g<.3:n.sol+=1
   elif c.g>.8 and c.r<.3:n.facades+=1
   elif c.b>.8 and c.r<.3:n.autres+=1
   else:n.ciel+=1
 print("PART ",n)
 for g in gs:g.material_override=orig[g]
 var mesures={"plein":[],"sol":[],"facades":[],"autres":[],"tout":[]}
 for tour in 3:
  for k in mesures:
   for g in gs:g.material_override=simple if (k=="tout" or fam(orig[g])==k) and k!="plein" else orig[g]
   mesures[k].append(await temps())
 for k in mesures:print("MS ",k," ",mesures[k])
 quit()
