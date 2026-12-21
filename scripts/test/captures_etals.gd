extends SceneTree
## Captures des quatre échoppes et du départ : godot --path . -s res://scripts/test/captures_etals.gd

func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	await _attendre(400)
	for id in ["aden", "zeila", "tadjourah", "berbera"]:
		jeu.lieu = id
		jeu.port.construire(id)
		# Une cale mêlée pour voir les lots : 12 de ce qu'il achète, 4 d'autre chose
		var prend: String = Reglages.MARCHES[id].achete
		jeu.cale = {prend: 12, ("sel" if prend != "sel" else "cafe"): 4}
		jeu.thalers = 120
		await _attendre(60)
		jeu.port.ouvrir_marche()
		await _attendre(90)
		root.get_texture().get_image().save_png("/tmp/cap/e-%s.png" % id)
		jeu.port.etal.visible = false
		await _attendre(5)
	# Le départ : la carte attend qu'on choisisse
	jeu.lieu = "aden"
	jeu.port.construire("aden")
	await _attendre(60)
	jeu.port.prendre_la_mer()
	await _attendre(200)
	root.get_texture().get_image().save_png("/tmp/cap/e-depart.png")
	quit()
