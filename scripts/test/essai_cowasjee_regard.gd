extends SceneTree
## Cowasjee se tourne vers le capitaine (tête puis corps) et parle, devant et derrière lui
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
	if jeu.port.quai_couche == null:
		jeu.port.descendre_a_terre()
	await _attendre(90)
	var v = jeu.port.quai_couche
	var s = v.scene
	var c: Node3D = s.get_meta("acteurs_du_jeu", {}).get("cowasjee")
	var base: Vector3 = s.get_node("Reperes/pnj_cowasjee").position
	var ok := true
	var k := 0
	for off in [Vector3(1.0, 0, 0.5), Vector3(-0.3, 0, -1.2)]:
		k += 1
		var m := Marker3D.new()
		m.name = "essai_regard_%d" % k
		s.get_node("Reperes").add_child(m)
		m.position = base + off
		m.rotation.y = atan2(off.x, off.z)
		s.aller_a("arrivee_bateau")
		await _attendre(40)
		print("aller ", s.aller_a(m.name), " avec ", v._avec)
		await _attendre(50)
		var visee: float = atan2(s.position_sol.x - c.global_position.x, s.position_sol.y - c.global_position.z)
		var ecart: float = absf(rad_to_deg(angle_difference(c.global_rotation.y, visee)))
		print("côté ", k, " : avec=", v._avec, " corps tourné à ", snappedf(ecart, 1), "° du capitaine, bouche ", c.bouche.visible if "bouche" in c else "?")
		ok = ok and v._avec == "cowasjee" and ecart < 25.0
		for l in jeu.get_children():
			if l is CanvasLayer and l.layer == 12:
				l.visible = false
		var cam := Camera3D.new()
		s.add_child(cam)
		cam.global_position = c.global_position + (Vector3(s.position_sol.x, 0, s.position_sol.y) - c.global_position).normalized() * 2.0 + Vector3(0.6, 1.6, 0)
		cam.look_at(c.global_position + Vector3(0, 1.45, 0))
		cam.fov = 45.0
		cam.make_current()
		await _attendre(20)
		root.get_texture().get_image().save_png("/tmp/cap/regard-%d.png" % k)
		cam.queue_free()
		for l in jeu.get_children():
			if l is CanvasLayer and l.layer == 12:
				for x in l.get_children():
					x.queue_free()
		await _attendre(5)
	s.aller_a("arrivee_bateau")
	await _attendre(120)
	print("retour au repos : ", snappedf(rad_to_deg(c.rotation.y), 1), "°")
	ok = ok and absf(c.rotation.y) < 0.1
	print("RÉSULTAT : ", "OK" if ok else "ÉCHEC")
	quit()
