extends SceneTree
## Commerce direct dans l'échoppe de Saïd en 3D : capture, puis un achat et une vente au clic.

func _initialize() -> void:
	_go.call_deferred()

func _attendre(n: int) -> void:
	for i in n:
		await process_frame

func _clic(p: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = p * 1.25
	e.global_position = p * 1.25
	e.pressed = true
	Input.parse_input_event(e)
	await _attendre(2)
	var r := e.duplicate()
	r.pressed = false
	Input.parse_input_event(r)
	await _attendre(10)

func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.port.descendre_a_terre()
	await process_frame
	jeu.quete.foire = "refusee"
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	jeu.cale = {"cafe": 6, "sel": 4}
	jeu.cout_achat = {"cafe": 48, "sel": 12}
	jeu.maj_bourse()
	var s: Node = jeu.port.quai_couche.scene
	s.aller_a("comptoir_said")
	await _attendre(20)
	if not jeu.port.etal.visible:
		jeu.port.ouvrir_marche()
	await _attendre(60)
	root.get_texture().get_image().save_png("/tmp/cap/echoppe3d.png")
	var e: Control = jeu.port.etal
	print("en scène : ", e.en_scene, " · zone paniers ", e.ZONE_LUI)
	print("bandeau visible : ", e.bandeau.visible, " · marche bloquée : ", jeu.port.quai_couche.bloque, " · bandeau ", e.bandeau.get_rect())
	var t0: int = jeu.thalers
	e.b_achats[0].pressed.emit()
	await _attendre(10)
	print("achat 1 sac : thalers ", t0, " → ", jeu.thalers, " · cale ", jeu.cale)
	e.b_achats[1].pressed.emit()
	await _attendre(10)
	print("achat 5 sacs : cale ", jeu.cale, " · thalers ", jeu.thalers)
	var t1: int = jeu.thalers
	e.b_ventes[1].pressed.emit()
	await _attendre(10)
	print("vente 5 : thalers ", t1, " → ", jeu.thalers, " · cale ", jeu.cale)
	await _attendre(30)
	print("bandeau après vente : ", e.bandeau.get_rect())
	root.get_texture().get_image().save_png("/tmp/cap/echoppe3d-apres.png")
	# On s'éloigne : le bandeau s'efface tout seul
	s.aller_a("porte_bardey")
	await _attendre(150)
	print("loin du comptoir : bandeau ", e.visible, " · bilan ", e.bilan != null and e.bilan.visible)
	quit()
