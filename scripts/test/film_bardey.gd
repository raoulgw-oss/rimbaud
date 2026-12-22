extends SceneTree
## Plan de 10 s, rendu Ultra (Forward+) : la rue puis l'entrée dans le bureau Bardey.
var s
var t:=0.
var a:Vector3
var b:Vector3
var ya:float
var yb:float
var duree:=float(OS.get_environment("DUREE")) if OS.get_environment("DUREE")!="" else 10.
func _initialize():
	_go.call_deferred()
func _go():
	print("moteur ",RenderingServer.get_current_rendering_method()," ",RenderingServer.get_video_adapter_name())
	s=load("res://art/ports/aden/aden.tscn").instantiate()
	root.add_child(s)
	for i in 5: await process_frame
	s.qualite="detail"
	root.msaa_3d=Viewport.MSAA_4X
	root.scaling_3d_scale=float(OS.get_environment("ECHELLE")) if OS.get_environment("ECHELLE")!="" else 1.
	s.aller_a("comptoir_bardey")
	for i in 3: await process_frame
	b=Vector3(s.position_sol.x,0,s.position_sol.y)
	yb=s.angle
	var porte:Vector3=s.get_node("Reperes/porte_bardey").position
	var dehors=Vector3(porte.x-b.x,0,porte.z-b.z).normalized()
	a=Vector3(porte.x,0,porte.z)+dehors*7.+Vector3(dehors.z,0,-dehors.x)*2.5
	ya=yb+.55
	print("a ",a," b ",b)
	for c in s.find_children("*","CanvasLayer",true,false):c.visible=false
	for c in s.find_children("*","Control",true,false):
		if c.get_parent()==s or c.get_parent() is CanvasLayer:c.visible=false
	print("DEBUT_IMAGE ",Engine.get_frames_drawn())
	process_frame.connect(_poser)
	Engine.max_fps=0
func _poser():
	t+=1./30.
	var u=clampf(t/duree,0.,1.)
	var e=u*u*(3.-2.*u)
	var p=a.lerp(b,e)
	if "epaule" in s:s.epaule=false
	s.cible=Vector2.INF
	s.position_sol=Vector2(p.x,p.z)
	s.angle=lerp_angle(ya,yb,e)
	s.inclinaison=-.06*(1.-e)+s.get_node("Reperes/comptoir_bardey").rotation.x*e
	if t>duree+.05:quit()
