extends SceneTree
## Touches d'essai F9 (image) et F10 (contenu) : chaque étape coupe bien ce qu'elle dit.
## Captures dans /tmp/cap/f9/, mesures imprimées.
func _initialize() -> void:
	_go.call_deferred()
func _ips(n := 3.0) -> float:
	var t0 := Time.get_ticks_msec(); var f := 0
	while Time.get_ticks_msec() - t0 < n * 1000:
		await process_frame; f += 1
	return f * 1000.0 / (Time.get_ticks_msec() - t0)
func _touche(q, k: Key) -> void:
	var e := InputEventKey.new(); e.keycode = k; e.pressed = true
	q._input(e)
func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap/f9")
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	for i in 60: await process_frame
	var q = jeu.port.quai_couche
	q.scene.aller_a(OS.get_environment("REP") if OS.get_environment("REP") != "" else "pied_passerelle")
	for i in 40: await process_frame
	for k in q.ESSAIS_IMAGE.size():
		if k > 0: _touche(q, KEY_F9)
		for i in 20: await process_frame
		root.get_texture().get_image().save_png("/tmp/cap/f9/f9-%d.png" % k)
		print("F9 %d %s : %.1f i/s" % [k + 1, q.ESSAIS_IMAGE[q._essai_image][0], await _ips()])
	_touche(q, KEY_F9)
	for k in q.ESSAIS_CONTENU.size():
		if k > 0: _touche(q, KEY_F10)
		for i in 20: await process_frame
		root.get_texture().get_image().save_png("/tmp/cap/f9/f10-%d.png" % k)
		print("F10 %d %s : %.1f i/s · %dk triangles · %d dessins" % [k + 1, q.ESSAIS_CONTENU[q._essai_contenu][0], await _ips(), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	quit()
