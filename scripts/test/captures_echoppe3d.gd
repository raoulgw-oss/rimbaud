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
	var t0: int = jeu.thalers
	await _clic(e.ZONE_LUI.get_center())
	print("achat au clic : thalers ", t0, " → ", jeu.thalers, " · cale ", jeu.cale)
	var zv: Rect2 = e._zone_vente()
	var t1: int = jeu.thalers
	await _clic(zv.get_center())
	print("vente au clic : thalers ", t1, " → ", jeu.thalers, " · cale ", jeu.cale)
	await _attendre(20)
	root.get_texture().get_image().save_png("/tmp/cap/echoppe3d-apres.png")
	quit()
