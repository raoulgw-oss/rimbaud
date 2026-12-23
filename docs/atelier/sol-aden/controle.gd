extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(1280,720)
 var s=load("res://art/ports/aden/aden.tscn").instantiate()
 root.add_child(s)
 s.set_process(false)
 s.set_physics_process(false)
 s.aller_a("vue_marche")
 s.aide=false
 s.stats.hide()
 s.message.hide()
 s.qualite="detail"
 s.epaule=true
 s.cam.make_current()
 s.direction_vue=s.angle
 s.recul=1.
 s.suivre(.033,s.position_sol)
 var sols=[]
 var avant=Shader.new()
 for el in s.find_children("*","MeshInstance3D",true,false):
  var m=el.material_override
  if m is ShaderMaterial and m.shader and m.shader.code.begins_with("#define SOL_ADEN"):
   if avant.code=="":avant.code=m.shader.code.trim_prefix("#define SOL_ADEN\n").replace("voisin>.001 && point.z>-.25 && point.z<10.25","voisin>.001")
   var temoin=m.duplicate()
   temoin.shader=avant
   for par in m.shader.get_shader_uniform_list():
    var valeur=m.get_shader_parameter(par.name)
    if valeur!=null:temoin.set_shader_parameter(par.name,valeur)
   sols.append([el,temoin,m])
 print("sols ",sols.size())
 if sols.size()<2:quit(1);return
 Engine.time_scale=0.
 for i in ["vue_bout_du_quai","vue_marche","vue_douane"]:
  s.aller_a(i)
  s.direction_vue=s.angle
  s.suivre(.033,s.position_sol)
  var mesure=OS.get_environment("MESURE")=="1" and i!="vue_douane"
  var rep=0
  for k in ([1,2,2,1] if mesure else [1,2,2]):
   for lot in sols:lot[0].material_override=lot[k]
   for j in 4:await RenderingServer.frame_post_draw
   var t=Time.get_ticks_usec()
   var n=12 if mesure else 1
   for j in n:await RenderingServer.frame_post_draw
   print(i," ",k," ",(Time.get_ticks_usec()-t)/1000./n," ms ",root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
   rep+=1
   root.get_texture().get_image().save_png(OS.get_environment("DEST")+i+str(rep)+".png")
 print("fin")
 quit()
