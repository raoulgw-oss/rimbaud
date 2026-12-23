extends SceneTree
## Le capitaine en vue V : marche avant, marche arrière, pivot, repos (Codex #77/#85)
func _initialize() -> void:
	_go.call_deferred()
func _attendre(n: int) -> void:
	for i in n:
		await process_frame
func _touche(k: Key, oui: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = oui
	Input.parse_input_event(e)
func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	if jeu.port.quai_couche == null:
		jeu.port.descendre_a_terre()
	await _attendre(90)
	var s = jeu.port.quai_couche.scene
	s.aller_a("porte_said")
	await _attendre(40)
	var etapes := [["avant", KEY_UP, 14], ["arriere", KEY_DOWN, 14], ["pivot", KEY_LEFT, 10]]
	for e in etapes:
		_touche(e[1], true)
		await _attendre(e[2])
		root.get_texture().get_image().save_png("/tmp/cap/v-%s.png" % e[0])
		_touche(e[1], false)
		await _attendre(4)
	await _attendre(30)
	root.get_texture().get_image().save_png("/tmp/cap/v-repos.png")
	print("RÉSULTAT : OK")
	quit()
