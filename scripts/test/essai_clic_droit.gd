extends SceneTree
## Clic droit sur la carte : zoom sur l'endroit visé, le cap du boutre ne change pas.

func _initialize() -> void:
	_go.call_deferred()

func _attendre(n: int) -> void:
	for i in n:
		await process_frame

func _clic(bouton: int, p: Vector2, appui: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = bouton
	e.position = p
	e.global_position = p
	e.pressed = appui
	Input.parse_input_event(e)

func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.quete.foire = "refusee"
	jeu.port.prendre_la_mer()
	while jeu.ecran != jeu.carte:
		await process_frame
	await _attendre(90)
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	await _attendre(5)
	var c: Node = jeu.carte
	var cap0: float = c.cap_vise
	var att0: bool = c.en_attente
	var z0: float = c.zoom
	var point := Vector2(700, 400)
	var pc := point * 0.8   # fenêtre 1600×900 → jeu 1280×720
	var avant: Vector2 = (pc - c.position) / c.zoom
	_clic(MOUSE_BUTTON_RIGHT, point, true)
	await _attendre(2)
	_clic(MOUSE_BUTTON_RIGHT, point, false)
	await _attendre(30)
	var apres: Vector2 = (pc - c.position) / c.zoom
	print("zoom ", snappedf(z0, 0.01), " → ", snappedf(c.zoom, 0.01), " · point visé immobile : ", avant.distance_to(apres) < 3.0, " (", snappedf(avant.distance_to(apres), 0.1), " px)")
	print("cap inchangé : ", is_equal_approx(cap0, c.cap_vise), " · toujours en attente du choix : ", c.en_attente == att0)
	root.get_texture().get_image().save_png("/tmp/cap/clic-droit.png")
	quit()
