extends SceneTree
## Fluidité et chargement : Aden face à Zeila (mode compatibilité, qualité détail)

func _initialize() -> void:
	_go.call_deferred()

func _attendre(n: int) -> void:
	for i in n:
		await process_frame

func _sans_ombres(s) -> void:
	if OS.get_environment("OMBRES") == "0":
		for l in s.find_children("*", "Light3D", true, false):
			l.shadow_enabled = false


func _ips(s, rep: String, n := 3) -> float:
	_sans_ombres(s)
	s.aller_a(rep)
	await _attendre(30)
	var t0 := Time.get_ticks_msec()
	var f := 0
	while Time.get_ticks_msec() - t0 < n * 1000:
		await process_frame
		f += 1
	return f * 1000.0 / (Time.get_ticks_msec() - t0)

func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	await _attendre(60)
	var s = jeu.port.quai_couche.scene
	pass
	var t := Time.get_ticks_msec()
	var p: PackedScene = load("res://art/ports/zeila/zeila.tscn")
	print("chargement Zeila (sans arrière-plan) : %d ms" % (Time.get_ticks_msec() - t))
	t = Time.get_ticks_msec()
	var inst = p.instantiate()
	print("mise en place Zeila : %d ms" % (Time.get_ticks_msec() - t))
	inst.free()
	jeu.quete.etat = "faite"
	jeu.lieu = "zeila"
	jeu._on_arrivee("zeila")
	while jeu.port.quai_couche == null or jeu.port.port_id != "zeila":
		await process_frame
	await _attendre(60)
	s = jeu.port.quai_couche.scene
	for rep in ["arrivee_bateau", "porte_abdi", "porte_caravanserail", "porte_gouverneur"]:
		var v: float = await _ips(s, rep)
		print("Zeila %s : %.1f i/s (%dk)" % [rep, v, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	var info := RenderingServer
	print("objets dessinés Zeila : ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME), " · primitives ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " · appels ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	quit()
