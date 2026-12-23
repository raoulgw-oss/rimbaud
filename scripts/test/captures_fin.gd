extends SceneTree
## Captures du bilan de fin de saison (victoire et défaite, toutes histoires) :
## godot --path . --resolution 1600x900 -s res://scripts/test/captures_fin.gd


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	for victoire in [true, false]:
		var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
		root.add_child(jeu)
		await _attendre(20)
		jeu.thalers = 612 if victoire else 388
		jeu.meilleur_voyage = 142
		jeu.quete = {"etat": "faite", "caravane": "partie", "caravane_comment": "dattes", "commande": "livree", "foire": "livree", "moutons_livres": 10, "fugitif": "libre"}
		jeu.fini = true
		jeu._fin(victoire)
		await _attendre(150)
		root.get_viewport().get_texture().get_image().save_png("/tmp/cap/fin_%s.png" % ("gagne" if victoire else "perdu"))
		jeu.queue_free()
		await _attendre(5)
	print("captures de fin faites")
	quit()
