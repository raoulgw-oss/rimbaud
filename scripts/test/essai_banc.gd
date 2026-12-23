extends SceneTree
## F10 de bout en bout : toutes les étapes passent, le fichier s'écrit, tout est remis comme avant.
## HOME=/tmp/jt pour ne pas écrire sur le vrai Bureau.


func _initialize() -> void:
	_go.call_deferred()


func _etat(v) -> Array:
	var vue := root.get_viewport()
	var cam := vue.get_camera_3d()
	return [vue.disable_3d, vue.canvas_cull_mask, vue.scaling_3d_scale, cam.cull_mask, cam.far, v.scene.process_mode, DisplayServer.window_get_vsync_mode()]


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	jeu.image_legere = true
	while jeu.port.etat != "a_quai":
		await process_frame
	if jeu.port.quai_couche == null:
		jeu.port.descendre_a_terre()
	for i in 40:
		await process_frame
	var v = jeu.port.quai_couche
	var avant := _etat(v)
	await v._banc_fluidite()
	for i in 5:
		await process_frame
	var apres := _etat(v)
	print("avant ", avant, "\naprès ", apres)
	print("RÉSULTAT : ", "OK" if avant == apres else "ÉCHEC")
	quit()
