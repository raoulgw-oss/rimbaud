extends SceneTree
## Arrêt contre marche, au même endroit (retour de Gwendal 0.14.4 : la chute vient en marchant).
## godot --path . --resolution 1280x720 -s res://scripts/test/mesure_marche.gd

func _initialize() -> void:
	_go.call_deferred()

func _attendre(n: int) -> void:
	for i in n:
		await process_frame

func _touche(k: Key, appui: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = appui
	Input.parse_input_event(e)

func _mesure(s: float) -> Array:
	var t0 := Time.get_ticks_usec()
	var f := 0
	var pire := 0.0
	var avant := t0
	var prim := 0
	while Time.get_ticks_usec() - t0 < s * 1e6:
		await process_frame
		var now := Time.get_ticks_usec()
		pire = maxf(pire, (now - avant) / 1000.0)
		avant = now
		f += 1
		prim = maxi(prim, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	return [f * 1e6 / (Time.get_ticks_usec() - t0), pire, prim / 1000]

func _port(nom: String, s, rep: String) -> void:
	s.aller_a(rep)
	await _attendre(40)
	var a := await _mesure(4.0)
	_touche(KEY_UP, true)
	var b := await _mesure(4.0)
	_touche(KEY_UP, false)
	await _attendre(10)
	_touche(KEY_LEFT, true)
	var c := await _mesure(3.0)
	_touche(KEY_LEFT, false)
	print("%s %s · arrêt %.1f i/s (pire %d ms, %dk) · marche %.1f (pire %d ms, %dk) · tourne %.1f (pire %d ms, %dk)" % [nom, rep, a[0], a[1], a[2], b[0], b[1], b[2], c[0], c[1], c[2]])

func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	await _attendre(60)
	await _port("Aden", jeu.port.quai_couche.scene, "pied_passerelle")
	await _port("Aden", jeu.port.quai_couche.scene, "porte_said")
	jeu.quete.etat = "faite"
	jeu.lieu = "zeila"
	jeu._on_arrivee("zeila")
	while jeu.port.quai_couche == null or jeu.port.port_id != "zeila":
		await process_frame
	await _attendre(60)
	await _port("Zeila", jeu.port.quai_couche.scene, "arrivee_bateau")
	await _port("Zeila", jeu.port.quai_couche.scene, "porte_abdi")
	quit()
