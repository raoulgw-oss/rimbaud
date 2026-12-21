extends SceneTree
## La carte entière au départ (choix du port) : godot --path . --resolution 1600x900 -s res://scripts/test/captures_carte.gd


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	await _attendre(200)
	jeu.quete.foire = "achat"
	jeu.cale = {"dattes": 12}
	jeu.cout_achat = {"dattes": 36}
	jeu.maj_bourse()
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.port.prendre_la_mer()
	while jeu.ecran != jeu.carte:
		await process_frame
	await _attendre(90)
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	await _attendre(5)
	root.get_texture().get_image().save_png("/tmp/cap/carte-depart.png")
	jeu.noter_prix("aden")
	jeu.carte.ouvrir_marches()
	await _attendre(30)
	root.get_texture().get_image().save_png("/tmp/cap/carte-marches.png")
	jeu.carte.fenetre_marches.queue_free()
	await _attendre(5)
	jeu.carte.zoomer(1.6, Vector2(1100, 150))
	await _attendre(5)
	jeu.carte.aller_vers("berbera")
	await _attendre(12)
	root.get_texture().get_image().save_png("/tmp/cap/carte-zoom.png")
	jeu.carte.zoomer(0.1)
	await _attendre(3)
	root.get_texture().get_image().save_png("/tmp/cap/carte-dezoom.png")
	print("carte capturée")
	quit()
