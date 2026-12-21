extends SceneTree
## Captures de la carte de Codex (ticket 71) : départ, recul maximal (région), retour au golfe, zoom.
var jeu: Node

func _attendre(n: int) -> void:
	for i in n:
		await process_frame

func _photo(nom: String) -> void:
	root.get_texture().get_image().save_png("/tmp/cap/atlas-%s.png" % nom)

func _initialize() -> void:
	_go.call_deferred()

func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	jeu = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	await _attendre(200)
	jeu.quete.foire = "refusee"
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
	_photo("depart")
	for i in 8:
		jeu.carte.zoom_manuel(0.6)
		await _attendre(20)
	await _attendre(20)
	print("zoom recul ", jeu.carte.zoom)
	_photo("region")
	jeu.carte.zoom_manuel(1.0 / 0.6)
	await _attendre(25)
	_photo("entre-deux")
	for i in 8:
		jeu.carte.zoom_manuel(1.0 / 0.6)
		await _attendre(20)
	print("zoom avant ", jeu.carte.zoom)
	_photo("rapproche")
	quit()
