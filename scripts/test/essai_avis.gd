extends SceneTree
## Essai : le message sur la carte quand la quête de Rimbaud devient disponible (10 novembre)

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
	jeu.port.prendre_la_mer()
	while jeu.ecran != jeu.carte:
		await process_frame
	await _attendre(30)
	jeu.temps_jeu = 8.97 * Reglages.SECONDES_PAR_JOUR
	jeu.jour_depart = jeu.jour()
	print("avant : avis ", is_instance_valid(jeu.carte.avis_panel), " quête ", jeu.quete.etat)
	jeu.carte.aller_vers("zeila")
	for i in 200:
		if is_instance_valid(jeu.carte.avis_panel):
			break
		await process_frame
	await _attendre(15)
	print("après : avis ", is_instance_valid(jeu.carte.avis_panel), " quête ", jeu.quete.etat, " port signalé ", jeu.carte.port_signale)
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	root.get_texture().get_image().save_png("/tmp/cap/carte-avis.png")
	quit()
