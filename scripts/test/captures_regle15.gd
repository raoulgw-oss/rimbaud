extends SceneTree
## Règle 15 : ce que disent les textes se voit dans le port d'Aden.
## Trois moments : Rimbaud dans l'entrepôt (rumeur), Rimbaud et Righas qui attendent (offre),
## puis Rimbaud, Righas, les ballots et dix moutons à bord.

func _initialize() -> void:
	_go.call_deferred()

func _attendre(n: int) -> void:
	for i in n:
		await process_frame

func _vue(jeu: Node, s: Node, repere: String, nom: String) -> void:
	jeu.port.quai_couche._synchroniser()
	if not s.aller_a(repere):
		print(repere, " : repère absent")
		return
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	if jeu.port.etal.visible:
		jeu.port.etal.visible = false
	await _attendre(40)
	root.get_texture().get_image().save_png("/tmp/cap/regle15/%s.png" % nom)
	print("capture ", nom)

func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap/regle15")
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.port.descendre_a_terre()
	await process_frame
	var s: Node = jeu.port.quai_couche.scene
	jeu.quete.foire = "refusee"
	jeu.quete.etat = "rumeur"
	await _vue(jeu, s, "porte_bardey", "1-rumeur-entrepot")
	jeu.quete.etat = "offre"
	await _vue(jeu, s, "pnj_rimbaud", "2-offre-rimbaud")
	await _vue(jeu, s, "pied_passerelle", "3-offre-passerelle")
	jeu.quete.etat = "a_bord"
	jeu.quete.foire = "a_bord"
	jeu.quete["moutons"] = 10
	jeu.cale = {"dattes": 6}
	jeu.maj_bourse()
	await _vue(jeu, s, "vue_boutre", "4-a-bord")
	await _vue(jeu, s, "pied_passerelle", "5-a-bord-passerelle")
	quit()
