extends SceneTree
## Essai à la souris de l'étal : godot --path . --resolution 1280x720 -s res://scripts/test/essai_etal.gd

func _initialize() -> void:
	_go.call_deferred()


func _bouger(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	root.push_input(e)


func _clic(p: Vector2, appuye: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = p
	e.global_position = p
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = appuye
	root.push_input(e)


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	await _attendre(400)   # le sambouk arrive à quai
	_bouger(Vector2(900, 250))
	await _attendre(10)
	root.get_texture().get_image().save_png("/tmp/cap/e1-survol-marche.png")
	_clic(Vector2(900, 250), true)
	_clic(Vector2(900, 250), false)
	await _attendre(10)
	_bouger(Vector2(380, 600))
	await _attendre(5)
	for i in 3:
		_clic(Vector2(380, 600), true)
		_clic(Vector2(380, 600), false)
		await _attendre(3)
	print("après 3 clics : thalers ", jeu.thalers, " cale ", jeu.cale)
	await _attendre(5)
	root.get_texture().get_image().save_png("/tmp/cap/e2-etal-achat.png")
	_bouger(Vector2(1000, 600))
	await _attendre(5)
	root.get_texture().get_image().save_png("/tmp/cap/e3-etal-nous.png")
	quit()
