extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(1280,720)
 var c=Camera3D.new()
 root.add_child(c)
 c.fov=45.
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 h.set_process(false)
 h.visage_b(false)
 print("volume,metres,mode,triangles,appels")
 for q in 2:
  h.ajuster(float(q))
  h.sequence(.24)
  for d in [1.5,2.5,4.,7.,12.,20.]:
   var cible=h.position+Vector3.UP*(1.26 if d<2. else .87)
   c.position=cible+Vector3(-.6,0,.8)*d
   c.look_at(cible)
   for mode in ["reference","regle","tunique","bas"]:
    for m in h.morceaux:m.lod_bias=100. if mode=="reference" else 1.
    if mode!="reference":h.regler_detail(c)
    for m in h.morceaux:m.visible=mode in ["regle","reference"] or m.name.to_lower()==mode
    for i in 3:await RenderingServer.frame_post_draw
    var tri=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
    var appels=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
    print("%d,%.1f,%s,%d,%d"%[q,d,mode,tri,appels])
    if mode=="regle":root.get_texture().get_image().save_png(OS.get_environment("DEST")+"/%d_%.1f_%s.png"%[q,d,mode])
 quit()
