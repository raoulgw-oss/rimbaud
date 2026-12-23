extends SceneTree
## Un personnage vu dans son port comme le joueur le voit : à 1,3 m, 3 m, 6 m et 12 m, avec son poids.
## Une tête jugée belle à l'atelier peut être blanche comme de la craie dans la rue : regarder ici avant de la montrer.
## xvfb-run -a -s "-screen 0 1600x900x24" godot --rendering-method gl_compatibility -s docs/atelier/tetes/dans_le_port.gd -- aden rimbaud dossier
## (à Zeila : -- zeila Expedition dossier). Réglages : OU="x,z", CAP=degrés, TOUR=degrés autour de lui.


func _initialize() -> void:
	_faire.call_deferred()


func _images(n: int) -> void:
	for i in n:
		await process_frame


func _triangles() -> int:
	return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)


func _faire() -> void:
	var a := OS.get_cmdline_user_args()
	root.size = Vector2i(1600, 900)
	var port: Node3D = load("res://art/ports/%s/%s.tscn" % [a[0], a[0]]).instantiate()
	root.add_child(port)
	await _images(4)
	var qui: Node3D = null
	if "personnages" in port and port.personnages.has(a[1]):
		qui = port.personnages[a[1]]
	else:
		qui = port.get_node_or_null(a[1])
	if qui == null:
		print("PORT : ", a[1], " n'est pas ici. Il y a ", port.personnages.keys() if "personnages" in port else port.get_children())
		quit()
		return
	port.set_process(false)
	port.set_physics_process(false)
	for c in port.find_children("*", "CanvasLayer", true, false):
		c.hide()
	qui.show()
	var ou := OS.get_environment("OU").split_floats(",")
	if ou.size() == 2:
		qui.global_position = Vector3(ou[0], qui.global_position.y, ou[1])
	if OS.get_environment("CAP") != "":
		qui.global_rotation.y = deg_to_rad(float(OS.get_environment("CAP")))
	for m in qui.get_children():
		if m is Node3D:
			m.visible = m.name != "Lointain"
	var face := qui.global_basis.z.normalized().rotated(Vector3.UP, deg_to_rad(float(OS.get_environment("TOUR"))))
	var tete := qui.global_position + Vector3(0, 1.62, 0)
	var cam := root.get_camera_3d()
	cam.fov = 45.0
	for d: float in [1.3, 3.0, 6.0, 12.0]:
		cam.global_position = tete + face * d
		cam.look_at(tete - Vector3(0, 0.12, 0))
		if port.has_method("voir_utile"):
			port.voir_utile()
		await _images(5)
		var avec := _triangles()
		root.get_texture().get_image().save_jpg("%s/%s-%s-%02d.jpg" % [a[2], a[0], a[1].to_lower(), int(d)], 0.92)
		qui.hide()
		await _images(3)
		print("PORT à %.1f m : %d milliers de triangles, dont lui %d" % [d, avec / 1000, (avec - _triangles()) / 1000])
		qui.show()
	print("PORT vidéo : %.1f Mo" % (Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0))
	quit()
