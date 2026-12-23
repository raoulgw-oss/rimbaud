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
 var dest=OS.get_environment("DEST")
 var f=FileAccess.open(dest+"/mesures.csv",FileAccess.WRITE)
 f.store_line("gabarit,plan,image,distance,triangles,appels,reference")
 for q in 2:
  h.ajuster(float(q))
  for plan in ["proche","seuil","recul","loin","retour"]:
   for i in 24:
    var d=2.5
    match plan:
     "seuil":d=3.475+(.035 if i%2 else -.035)
     "recul":d=3.51+(12.-3.51)*i/23.
     "loin":d=12.
     "retour":d=12.-9.5*i/23.
    h.sequence(.54+1.08*i/24.)
    var cible=h.position+Vector3.UP*.87
    c.position=cible+Vector3(-.6,0,.8)*d
    c.look_at(cible)
    h.set_process(true)
    await process_frame
    await RenderingServer.frame_post_draw
    var tri=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
    var appels=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
    var ref=-1
    if i%6==0 and plan in ["proche","seuil","loin"]:
     var nom=dest+"/%d_%s_%02d"%[q,plan,i]
     root.get_texture().get_image().save_png(nom+".png")
     h.set_process(false)
     for m in h.morceaux:m.lod_bias=100.
     await process_frame
     await RenderingServer.frame_post_draw
     ref=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
     root.get_texture().get_image().save_png(nom+"_ref.png")
    f.store_line("%d,%s,%d,%.4f,%d,%d,%d"%[q,plan,i,d,tri,appels,ref])
   f.flush()
 f.close()
 quit()
