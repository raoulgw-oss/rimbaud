extends SceneTree
## Essai de la descente à terre à Aden : godot --path . -s res://scripts/test/essai_quai.gd

func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.port.descendre_a_terre()
	await _attendre(40)
	root.get_texture().get_image().save_png("/tmp/cap/k1-quai.png")
	var q: Control = jeu.port.quai_couche.get_child(0)
	print("capitaine ", q.capitaine, " porte proche ", q.porte_proche)
	Input.action_press("ui_right")
	await _attendre(125)
	Input.action_release("ui_right")
	Input.action_press("ui_up")
	await _attendre(40)
	Input.action_release("ui_up")
	await _attendre(10)
	print("capitaine ", q.capitaine, " caméra ", q.camera_x, " porte proche ", q.porte_proche)
	root.get_texture().get_image().save_png("/tmp/cap/k2-marche.png")
	# Marcher jusqu'à la porte de Bardey, puis entrer (il passe la porte avant que la scène s'ouvre)
	q.cible = Vector2(1242, 574)
	for i in 600:
		if q.porte_proche == "bardey":
			break
		await process_frame
	print("devant la porte : ", q.porte_proche, " capitaine ", q.capitaine)
	q.entrer("bardey")
	await _attendre(10)
	print("en train d'entrer : ", q.entree)
	await _attendre(60)
	root.get_texture().get_image().save_png("/tmp/cap/k3-bardey.png")
	quit()
