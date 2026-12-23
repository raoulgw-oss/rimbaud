extends SceneTree
## Les moutons livrés descendent du sambouk et vont au parc du quai (Codex #85)
const Foire := preload("res://scripts/quete_foire.gd")
func _initialize() -> void:
	_go.call_deferred()
func _attendre(n: int) -> void:
	for i in n:
		await process_frame
func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.quete.foire = "a_bord"
	jeu.quete.moutons = 10
	jeu.quete.embarque = jeu.jour()
	if jeu.port.quai_couche == null:
		jeu.port.descendre_a_terre()
	await _attendre(90)
	var s = jeu.port.quai_couche.scene
	s.aller_a("arrivee_bateau")
	await _attendre(60)
	var avant: int = s.cargaison.nombres.get("moutons", 0)
	Foire.livrer(jeu)
	for r in jeu.get_children():
		if r is CanvasLayer and r.layer == 12:
			r.queue_free()
	await _attendre(30)
	root.get_texture().get_image().save_png("/tmp/cap/troupeau-1.png")
	await _attendre(150)
	root.get_texture().get_image().save_png("/tmp/cap/troupeau-2.png")
	var ok_descente: bool = s.troupeau != null and s.troupeau.nombre == int(jeu.quete.moutons_livres)
	var pont: int = s.cargaison.nombres.get("moutons", 0)
	print("à bord avant : ", avant, " · après : ", pont, " · au parc : ", s.troupeau.nombre if s.troupeau else 0)
	# Coût du parc : même vue, avec puis sans le troupeau
	for vue in ["arrivee_bateau", "porte_said"]:
		s.aller_a(vue)
		for avec in [true, false, true, false]:
			s.troupeau.visible = avec
			await _attendre(8)
			var t := Time.get_ticks_msec()
			await _attendre(25)
			print("COÛT ", vue, " troupeau=", avec, " : ", snappedf(25000.0 / (Time.get_ticks_msec() - t), 0.01), " i/s")
		s.troupeau.visible = true
	# Retour au port après la livraison : le parc est plein, sans descente rejouée
	s.debarquer_moutons(0)
	jeu.port.quai_couche._a_bord_vus.clear()
	jeu.port.quai_couche._vu = ""
	await _attendre(60)
	var ok_retour: bool = s.troupeau != null and s.troupeau.nombre == int(jeu.quete.moutons_livres)
	print("RÉSULTAT : ", "OK" if avant == 10 and pont == 0 and ok_descente and ok_retour else "ÉCHEC")
	quit()
