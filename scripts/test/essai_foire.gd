extends SceneTree
## Essai de la 4e quête « La foire de Berbera » : godot --path . -s res://scripts/test/essai_foire.gd

const Foire := preload("res://scripts/quete_foire.gd")


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _fermer_scenes(jeu: Node) -> void:
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	await _attendre(3)


func _traverser(jeu: Node, vers: String) -> void:
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.port.prendre_la_mer()
	while jeu.ecran != jeu.carte:
		await process_frame
	await _attendre(30)
	var j0: float = jeu.jour()
	jeu.carte.aller_vers(vers)
	var debut := Time.get_ticks_msec()
	var dit := debut
	while jeu.lieu != vers:
		await process_frame
		if Time.get_ticks_msec() - dit > 5000:
			dit = Time.get_ticks_msec()
			print("  en mer : ", jeu.carte.pos, " jour ", snappedf(jeu.jour(), 0.1), " avis ", is_instance_valid(jeu.carte.avis_panel), " échelle ", Engine.time_scale)
		if Time.get_ticks_msec() - debut > 90000:
			print("BLOQUÉ")
			quit()
			return
	print("traversée vers ", vers, " : ", snappedf(jeu.jour() - j0, 0.1), " jours")
	while jeu.port.etat != "a_quai":
		await process_frame


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	await _attendre(400)
	jeu.temps_jeu = 4.0 * Reglages.SECONDES_PAR_JOUR
	Foire.offre(jeu)
	await _attendre(20)
	root.get_texture().get_image().save_png("/tmp/cap/f1-offre.png")
	await _fermer_scenes(jeu)
	jeu.quete.foire = "achat"
	print("offre acceptée, jour ", snappedf(jeu.jour(), 0.1), " thalers ", jeu.thalers)
	await _traverser(jeu, "berbera")
	await _attendre(120)
	root.get_texture().get_image().save_png("/tmp/cap/f2-foire.png")
	print("foire ouverte ", Foire.foire_ouverte(jeu), " place ", jeu.cale_max() - jeu.sacs())
	await _fermer_scenes(jeu)
	Foire.acheter(jeu, false)
	await _attendre(20)
	root.get_texture().get_image().save_png("/tmp/cap/f3-douane.png")
	await _fermer_scenes(jeu)
	jeu.thalers -= 10
	await _attendre(90)
	root.get_texture().get_image().save_png("/tmp/cap/f3b-moutons.png")
	print("à bord : ", jeu.quete.moutons, " moutons, cale max ", jeu.cale_max(), " ligne : ", Foire.ligne_bourse(jeu))
	var avant: int = jeu.thalers
	await _traverser(jeu, "aden")
	await create_timer(12.0).timeout   # payé quand le troupeau est à terre
	root.get_texture().get_image().save_png("/tmp/cap/f4-livraison.png")
	print("livrée : ", jeu.quete.foire, " vivants ", jeu.quete.get("moutons_livres", -1), " gain ", jeu.thalers - avant, " jour ", snappedf(jeu.jour(), 0.1))
	quit()
