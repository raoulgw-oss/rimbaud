extends SceneTree
## Cowasjee s'avance vers le capitaine, parle, puis retourne à sa place à pied (Codex #85)
func _initialize() -> void:
	_go.call_deferred()
func _attendre(n: int) -> void:
	for i in n:
		await process_frame
func _rencontre(jeu) -> Control:
	for l in jeu.get_children():
		if l is CanvasLayer and l.layer == 12:
			for x in l.get_children():
				if not x.is_queued_for_deletion():
					return x
	return null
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
	var rep: Node3D = s.get_node("Reperes/place_cowasjee")
	var ok := true
	var m := Marker3D.new()
	m.name = "essai_marche"
	s.get_node("Reperes").add_child(m)
	m.position = rep.position + Vector3(0.8, 0, -3.2)
	m.rotation.y = PI + 0.25
	s.aller_a("arrivee_bateau")
	await _attendre(30)
	print("aller : ", s.aller_a(m.name))
	var vu_marcher := false
	var photo := false
	var t := 0
	while _rencontre(jeu) == null and t < 400:
		await process_frame
		t += 1
		if c.en_marche():
			vu_marcher = true
			if not photo and t > 25:
				photo = true
				var cam := Camera3D.new()
				s.add_child(cam)
				cam.global_position = c.global_position + Vector3(3.2, 1.7, 0.6)
				cam.look_at(c.global_position + Vector3(0, 1.0, 0))
				cam.fov = 45.0
				cam.make_current()
				await _attendre(2)
				root.get_texture().get_image().save_png("/tmp/cap/marche-cowasjee.png")
				cam.queue_free()
	var r := _rencontre(jeu)
	var d: float = c.global_position.distance_to(rep.global_position)
	print("il a marché : ", vu_marcher, " ; rencontre : ", r.titre if r else "aucune", " ; à ", snappedf(d, 0.1), " m de sa place")
	ok = ok and vu_marcher and r != null and d > 0.5
	await _attendre(60)
	s.aller_a("arrivee_bateau")
	t = 0
	var revenu := false
	while t < 600:
		await process_frame
		t += 1
		if t > 20 and not c.en_marche() and c.global_position.distance_to(rep.global_position) < 0.4:
			revenu = true
			break
	print("revenu à sa place : ", revenu, " (", snappedf(c.global_position.distance_to(rep.global_position), 0.01), " m, ", t, " images)")
	ok = ok and revenu
	print("RÉSULTAT : ", "OK" if ok else "ÉCHEC")
	quit()
