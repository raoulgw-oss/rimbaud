extends SceneTree
## Essai du plan M « Vue du ciel » : godot --path . -s res://scripts/test/essai_plan.gd

func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _cap(nom: String) -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	root.get_texture().get_image().save_png("/tmp/cap/plan-%s.png" % nom)


func _touche(k: Key) -> void:
	for p in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = p
		Input.parse_input_event(e)
		await process_frame


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	var port: Node2D = jeu.port
	port.descendre_a_terre()
	await _attendre(20)
	jeu.temps_jeu = 9.2 * Reglages.SECONDES_PAR_JOUR
	jeu.quete.etat = "offre"
	await _attendre(40)
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	var v = port.quai_couche
	var s = v.scene
	s.aller_a("pied_passerelle")
	await _attendre(10)
	await _touche(KEY_M)
	await _attendre(6)
	var p = v.plan_ciel
	print("Plan ouvert : ", p.visible, " · celui de la scène ", s.plan.visible, " · 3D figée ", root.disable_3d)
	print("Lieux : ", p.lieux.map(func(l): return l.texte))
	var t := Time.get_ticks_msec()
	for l in p.lieux:
		var c: Array = p.chemin(s.position_sol, l.but, l.tol)
		print("  chemin vers %s : %d points %s" % [l.texte, c.size(), "" if c.is_empty() else str(c[-1])])
	print("Recherche des chemins : %d ms" % (Time.get_ticks_msec() - t))
	# survol de la ligne « Marché » pour l'aperçu en pointillés
	var m := InputEventMouseMotion.new()
	m.position = p._lignes[4].get_center()
	p._gui_input(m)
	await _attendre(3)
	_cap("1-ouvert")
	await _touche(KEY_1)
	await _attendre(2)
	print("Touche 1 : plan fermé ", not p.visible, " · 3D ", not root.disable_3d)
	for i in 900:
		await process_frame
		if v._avec == "said":
			break
	print("Arrivé chez Saïd : avec %s · échoppe %s · position %s" % [v._avec, port.etal.visible, s.position_sol])
	_cap("2-said")
	await _touche(KEY_ESCAPE)
	await _attendre(5)
	await _touche(KEY_M)
	await _attendre(6)
	print("Plan depuis l'échoppe : ", p.visible, " · échoppe fermée ", not port.etal.visible)
	_cap("3-depuis-echoppe")
	await _touche(KEY_5)
	for i in 1500:
		await process_frame
		if v._chemin.is_empty():
			break
	print("Marché : position %s (but (0,-11)) · regard %.2f rad (vers le nord ≈ 0)" % [s.position_sol, wrapf(s.angle, -PI, PI)])
	_cap("4-marche")
	await _touche(KEY_M)
	await _attendre(6)
	var i_com := -1
	for i in p.lieux.size():
		if p.lieux[i].nom == "commis_parsi":
			i_com = i
	print("Commis parsi n° ", i_com + 1)
	if i_com >= 0:
		await _touche(KEY_1 + i_com)
		for i in 1500:
			await process_frame
			if v._chemin.is_empty():
				break
		print("Commis : position %s · avec %s" % [s.position_sol, v._avec])
		await _touche(KEY_M)
		await _attendre(4)
	await _touche(KEY_ESCAPE)
	await _attendre(4)
	print("Échap ferme le plan : ", is_instance_valid(p) and not p.visible, " · toujours à terre ", port.a_terre())
	quit()
