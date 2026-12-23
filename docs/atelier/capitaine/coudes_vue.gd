extends SceneTree
## Coudes vus de dos, de trois quarts et de côté : arrêt, marche, trot, course. DEST = image ; MAILLE et DOS = autres modèles à comparer.
## godot --rendering-method gl_compatibility -s docs/atelier/capitaine/coudes_vue.gd
func _initialize():go.call_deferred()
func go():
 root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED;root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_IGNORE;root.size=Vector2i(420,460)
 root.msaa_3d=Viewport.MSAA_4X
 var h=load("res://art/bibliotheque/personnages/capitaine.gd").new()
 root.add_child(h)
 var M=OS.get_environment("MAILLE");var D=OS.get_environment("DOS")
 if M!="":h.tenue=load(M)
 if D!="":h.dos=load(D)
 var c=Camera3D.new();root.add_child(c)
 c.environment=Environment.new();c.environment.background_mode=Environment.BG_COLOR;c.environment.background_color=Color("c9a66a")
 var A=[["marche",0.,0.],["marche",.0,1.],["marche",.5,1.],["trot",.0,1.],["trot",.25,1.],["trot",.5,1.],["course",.0,1.],["course",.25,1.],["course",.5,1.],["course",.75,1.]]
 var I=Image.create(A.size()*420,3*460,false,Image.FORMAT_RGB8)
 for i in A.size():
  for l in 3:
   var o=Vector3(0,1.22,0)
   c.fov=38.;c.position=o+[Vector3(0,.45,1.75),Vector3(-1.3,.25,1.2),Vector3(1.75,.1,-.3)][l];c.look_at(o)
   h.allure=StringName(A[i][0]);h.precedente=h.allure;h.fondu=1.
   h.avancer(A[i][1]*TAU,A[i][2],c)
   for k in 2:await process_frame
   await RenderingServer.frame_post_draw
   var g=root.get_texture().get_image();g.convert(Image.FORMAT_RGB8);I.blit_rect(g,Rect2i(0,0,420,460),Vector2i(i*420,l*460))
 I.save_png(OS.get_environment("DEST"));quit()
