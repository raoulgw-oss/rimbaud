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
	jeu.port.remonter_a_bord()   # on teste l'étal depuis la rade peinte (la partie commence dans la rue 3D)
	jeu.quete.foire = "refusee"  # sans l'offre du commis parsi, qui s'ouvre au premier jour
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	await _attendre(5)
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
	# Le bouton « Le plein » (troisième de la rangée du marchand)
	var etal: Node = jeu.find_children("*", "", true, false).filter(func(n): return "lots_lui" in n and n.is_visible_in_tree())[0]
	var b: Button = etal.lots_lui.get_child(2)
	var c := b.get_global_rect().get_center() * Vector2(root.size) / Vector2(1280, 720)
	_bouger(c)
	await _attendre(5)
	print("bouton ", b.get_path(), " filtre ", b.mouse_filter, " hbox ", etal.lots_lui.mouse_filter, " ", etal.lots_lui.get_global_rect(), " ", b.get_global_rect(), " c ", c, " desactive ", b.disabled, " visible ", b.is_visible_in_tree(), " survol ", root.gui_get_hovered_control().get_path(), " ", root.gui_get_hovered_control().get_rect(), " ", etal.get_path())
	root.get_texture().get_image().save_png("/tmp/cap/e4-survol-plein.png")
	_clic(c, true)
	_clic(c, false)
	await _attendre(10)
	print("après Le plein : thalers ", jeu.thalers, " cale ", jeu.cale)
	root.get_texture().get_image().save_png("/tmp/cap/e5-plein.png")
	quit()
