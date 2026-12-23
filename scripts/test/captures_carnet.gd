extends SceneTree
## Capture du carnet de bord, missions à différentes étapes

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
	await _attendre(60)
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	jeu.temps_jeu = 12.0 * Reglages.SECONDES_PAR_JOUR
	jeu.quete.foire = "livree"
	jeu.quete.etat = "faite"
	jeu.quete.caravane = "dattes"
	jeu.quete["commande"] = ""
	jeu.quete.fugitif = "cache"
	jeu.maj_bourse()
	await _attendre(10)
	jeu.carte.ouvrir_carnet()
	await _attendre(20)
	print("missions : ", jeu.carte.fenetre_marches.missions(jeu).size())
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	root.get_texture().get_image().save_png("/tmp/cap/carnet.png")
	quit()
