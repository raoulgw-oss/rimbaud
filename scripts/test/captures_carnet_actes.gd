extends SceneTree
## Vignette du carnet par actes, ouvert à terre dans Aden (touche C) : /tmp/cap/carnet-actes*.png

func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	await _attendre(900)
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	jeu.temps_jeu = 17.0 * Reglages.SECONDES_PAR_JOUR
	jeu.quete.foire = "livree"
	jeu.quete.moutons_livres = 10
	jeu.quete.etat = "faite"
	jeu.quete.caravane = "partie"
	jeu.quete.caravane_comment = "dattes"
	jeu.quete.commande = "ballots"
	jeu.quete.fugitif = "cache"
	jeu.thalers = 262
	await _attendre(30)
	var ev := InputEventKey.new()
	ev.keycode = KEY_C
	ev.pressed = true
	Input.parse_input_event(ev)
	await _attendre(30)
	root.get_texture().get_image().save_png("/tmp/cap/carnet-actes.png")
	print("carnet ouvert : ", is_instance_valid(jeu._carnet) or is_instance_valid(jeu.carte.fenetre_marches))
	quit()
