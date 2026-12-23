extends SceneTree
## Le capitaine et Cowasjee côte à côte, à la taille d'avant (1,00) puis à celle du jeu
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
	await _attendre(60)
	var s = jeu.port.quai_couche.scene
	s.epaule = true
	s.aller_a("arrivee_bateau")
	await _attendre(25)
	var t: float = s.nakhoda.scale.x
	print("échelle donnée par le jeu : ", t)
	s.position_sol = Vector2(0, 14.0)
	await _attendre(12)
	root.get_texture().get_image().save_png("/tmp/cap/taille-vue-v.png")
	s.set_process(false)
	jeu.port.quai_couche.set_process(false)
	for l in jeu.find_children("*", "CanvasLayer", true, false):
		if l != jeu.port.quai_couche.get_parent():
			for x in l.get_children():
				if x is Control:
					x.hide()
	var c: Node3D = s.get_meta("acteurs_du_jeu").cowasjee
	var g := c.global_position
	s.capitaine.show()
	s.capitaine.global_position = g + Vector3(0.95, 0.012 - g.y, 0)
	s.capitaine.rotation.y = PI
	var cam := Camera3D.new()
	s.add_child(cam)
	cam.fov = 34.0
	cam.global_position = g + Vector3(0.48, 1.25, 4.1)
	cam.look_at(g + Vector3(0.48, 0.98, 0))
	cam.make_current()
	for e in [1.0, t]:
		s.nakhoda.scale = Vector3.ONE * e
		s.nakhoda.dernier_poids = -1.0
		s.nakhoda.avancer(0.0, 0.0, cam)
		await _attendre(4)
		root.get_texture().get_image().save_png("/tmp/cap/taille-%d.png" % roundi(e * 100))
	print("RÉSULTAT : ", "OK" if t > 1.05 else "ÉCHEC")
	quit()
