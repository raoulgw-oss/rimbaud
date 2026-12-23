extends SceneTree
func _initialize() -> void:
	_go.call_deferred()
func _attendre(n: int) -> void:
	for i in n:
		await process_frame
func _sans_ombres(s) -> void:
	if OS.get_environment("OMBRES") == "0":
		for l in s.find_children("*", "Light3D", true, false):
			l.shadow_enabled = false


func _ips(s, rep: String) -> float:
	_sans_ombres(s)
	s.aller_a(rep)
	await _attendre(30)
	var t0 := Time.get_ticks_msec()
	var f := 0
	while Time.get_ticks_msec() - t0 < 3000:
		await process_frame
		f += 1
	return f * 1000.0 / (Time.get_ticks_msec() - t0)
func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	if jeu.port.quai_couche == null:
		jeu.port.descendre_a_terre()
	await _attendre(60)
	var s = jeu.port.quai_couche.scene
	if "qualite" in s:
		s.qualite = "detail"
	var l := []
	for rep in ["arrivee_bateau", "porte_said", "vue_marche", "comptoir_said", "comptoir_bardey"]:
		var v: float = await _ips(s, rep)
		l.append("%.1f (%dk)" % [v, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	await _attendre(2)
	print("MESURE ", " / ".join(l), "   prim ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	quit()
