extends SceneTree
## Les trois modèles de boutons des bandeaux (BOUTONS=A|B|C) : agence Bardey et comptoir de Saïd.

func _initialize() -> void:
	_go.call_deferred()

func _attendre(n: int) -> void:
	for i in n:
		await process_frame

func _go() -> void:
	var mod := OS.get_environment("BOUTONS")
	Style.modele_bandeau = mod if mod != "" else "A"
	if OS.get_environment("REPERE") != "":
		Style.repere_choix = OS.get_environment("REPERE")
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.port.descendre_a_terre()
	await _attendre(20)
	jeu.temps_jeu = 9.2 * Reglages.SECONDES_PAR_JOUR
	jeu.quete.etat = "offre"
	jeu.quete.foire = "refusee"
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	jeu.cale = {"cafe": 6}
	jeu.maj_bourse()
	var s: Node = jeu.port.quai_couche.scene
	s.aller_a("comptoir_bardey")
	await _attendre(200)
	root.get_texture().get_image().save_png("/tmp/cap/boutons-%s-%s-bardey.png" % [Style.modele_bandeau, Style.repere_choix])
	quit()
