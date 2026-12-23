extends SceneTree
## Portrait de Cowasjee Dinshaw : le personnage du jeu sur le quai d'Aden, tel qu'on le rencontre.
## xvfb-run godot --rendering-method gl_compatibility -s portrait_cowasjee.gd -- sortie.png
func _initialize() -> void:
	_faire.call_deferred()


func _faire() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(960, 1200)
	root.msaa_3d = Viewport.MSAA_8X
	var s = load("res://art/ports/aden/aden.tscn").instantiate()
	root.add_child(s)
	s.aller_a("pied_passerelle")
	s.aide = false
	var o = load("res://art/bibliotheque/personnages/cowasjee/cowasjee.tscn").instantiate()
	s.add_child(o)
	o.position = Vector3(1.9, 0, 6.6)
	o.rotation.y = -.16
	for i in 40:
		await process_frame
	s.set_process(false)
	s.set_physics_process(false)
	for c in root.find_children("*", "CanvasLayer", true, false):
		c.visible = false
	for n in ["capitaine"]:
		if s.get(n) is Node3D:
			s.get(n).visible = false
	root.scaling_3d_scale = 1.0
	var c := root.get_camera_3d()
	c.fov = 24.0
	c.h_offset = 0.0
	c.v_offset = 0.0
	c.top_level = true
	var a := [.30, 1.32, 1.60, 1.52]   # angle, distance, hauteur de l'œil, hauteur visée
	var but := Vector3(1.9 + .02, a[3], 6.6)
	c.global_position = but + Vector3(sin(a[0]) * a[1], a[2] - a[3], cos(a[0]) * a[1])
	c.look_at(but)
	for i in 8:
		await process_frame
	# Une image avec lui, une sans : la différence donne sa silhouette au peintre.
	var sortie := OS.get_cmdline_user_args()[0]
	root.get_texture().get_image().save_png(sortie)
	o.visible = false
	for i in 4:
		await process_frame
	root.get_texture().get_image().save_png(sortie.replace(".png", "_fond.png"))
	quit()
