extends SceneTree
## Temps d'ouverture des vues 3D : Aden au départ, Zeila, puis le retour à Aden.
func _initialize() -> void:
	_go.call_deferred()
func _attendre(n: int) -> void:
	for i in n: await process_frame
func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	await _attendre(60)
	for dest in ["zeila", "aden"]:
		jeu.port.prendre_la_mer()
		while jeu.ecran != jeu.carte:
			await process_frame
		await _attendre(30)
		jeu.carte.aller_vers(dest)
		jeu.facteur_test = 1.0
		var pire_carte := 0.0
		var nb := 0
		while jeu.lieu != dest:
			var a := Time.get_ticks_msec()
			await process_frame
			nb += 1
			if nb > 5:
				pire_carte = maxf(pire_carte, (Time.get_ticks_msec() - a) / 1000.0)
		print("%s : pire image sur la carte pendant la traversée %.2f s (%d images)" % [dest, pire_carte, nb])
		jeu.facteur_test = 0.0
		var t0 := Time.get_ticks_msec()
		while jeu.port.quai_couche == null:
			await process_frame
		var t1 := Time.get_ticks_msec()
		var pire := 0.0
		var lentes := 0.0
		for i in 40:
			var a := Time.get_ticks_msec()
			await process_frame
			var d := (Time.get_ticks_msec() - a) / 1000.0
			pire = maxf(pire, d)
			if d > 0.3: lentes += d
		print("%s : arrivée → vue 3D %.1f s ; 40 images suivantes : pire %.2f s, images > 0,3 s : %.1f s au total" % [dest, (t1 - t0) / 1000.0, pire, lentes])
	quit()
