extends SceneTree
# Distance, angle signé, temps de repos après le mouvement.
const PARCOURS=[[1.84,-90.,.24],[1.38,90.,.24],[.07,180.,.32],[1.91,0.,.72]]
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(1680,640)
 var c=Camera3D.new()
 root.add_child(c)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=2.28
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 c.position=Vector3(0,1.57,6)
 c.look_at(Vector3(0,.84,0))
 var sujets=[]
 for q in [0.,1.]:
  var cadre=Node3D.new()
  root.add_child(cadre)
  var h=load("res://pas.gd").new()
  h.lecture=false
  cadre.add_child(h)
  h.ajuster(q)
  sujets.append(h)
 var dest=OS.get_environment("DEST")
 var origine=Vector3(-.955,0,-.69)
 var cap=PI*.5
 var debut=.40
 var i=0
 for segment in PARCOURS:
  var r=load("res://foulee.gd").new(segment[0],deg_to_rad(segment[1]))
  for j in 2:
   var cadre=sujets[j].get_parent()
   cadre.position=origine+Vector3.RIGHT*(j-.5)*c.size*840./640.
   cadre.rotation.y=cap
   sujets[j].trajet=r
  var fin=debut+r.duree+segment[2]
  print("segment ",segment," depart ",debut," pivot ",debut+r.debut_pivot," fin ",fin)
  while i/25.<fin-1e-6:
   var t=i/25.
   if not OS.get_cmdline_user_args().has("--extraits") or i%15==0:
    for h in sujets:h.sequence(maxf(0.,t-debut),minf(t,debut))
    await process_frame
    await RenderingServer.frame_post_draw
    var err=root.get_texture().get_image().save_png(dest+"/%04d.png"%i)
    if err!=OK:quit(1);return
   i+=1
  origine+=Basis(Vector3.UP,cap)*Vector3.BACK*r.longueur
  cap+=r.angle
  debut=fin
 print("images ",i," position ",origine)
 quit()
