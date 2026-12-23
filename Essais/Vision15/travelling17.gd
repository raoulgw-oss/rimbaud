extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(1280,720)
 var c=Camera3D.new()
 root.add_child(c)
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var dest=OS.get_environment("DEST")
 var fichier=FileAccess.open(dest+"/mesures.csv",FileAccess.WRITE)
 fichier.store_line("volume,serie,image,metres,fov,triangles,appels,biais")
 for q in 2:
  h.ajuster(float(q))
  h.sequence(.81)
  var cible=h.position+Vector3.UP*.87
  var plans=[]
  if OS.get_cmdline_user_args().has("--scan"):
   for i in 65:plans.append(["recul",i,2.4+i*.05,45.])
  else:
   for i in 31:plans.append(["recul",i,2.5+i*.15,45.])
   for i in 31:plans.append(["retour",i,7.-i*.15,45.])
   for i in 20:plans.append(["oscillation",i,3.475+(.035 if i%2 else -.035),45.])
   for i in 6:plans.append(["zoom",i,7.,45.-6.*i])
   plans.append(["loin",0,20.,45.])
   plans.append(["ortho",0,4.,0.])
   plans.append(["proche",0,2.5,45.])
  for plan in plans:
   c.projection=Camera3D.PROJECTION_ORTHOGONAL if plan[3]==0. else Camera3D.PROJECTION_PERSPECTIVE
   c.size=2.2
   c.fov=maxf(1.,plan[3])
   c.position=cible+Vector3(-.6,0,.8)*plan[2]
   c.look_at(cible)
   await process_frame
   await RenderingServer.frame_post_draw
   var tri=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
   var appels=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
   fichier.store_line("%d,%s,%d,%.3f,%.1f,%d,%d,%.6f"%[q,plan[0],plan[1],plan[2],plan[3],tri,appels,h.morceaux[0].lod_bias])
   if plan[0] in ["ortho","proche","loin"] or (plan[0]=="recul" and plan[1] in [10,30]) or (plan[0]=="oscillation" and plan[1]<2):
    root.get_texture().get_image().save_png(dest+"/%d_%s_%d.png"%[q,plan[0],plan[1]])
  fichier.flush()
  if OS.get_cmdline_user_args().has("--scan"):break
 fichier.close()
 quit()
