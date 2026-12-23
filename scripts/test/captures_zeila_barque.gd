extends SceneTree
## Zeila : Rimbaud et Righas arrivent dans la barque avec le capitaine (Gwendal, 0.14.10)
func _initialize() -> void:
	_go.call_deferred()
func _attendre(n: int) -> void:
	for i in n:
		await process_frame
func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	var P3 = load("res://scripts/port3d.gd")
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	await _attendre(60)
	P3.essai_auto = false
	jeu.temps_jeu = 12.0 * Reglages.SECONDES_PAR_JOUR
	jeu.quete.etat = "a_bord"
	jeu.lieu = "zeila"
	jeu._on_arrivee("zeila")
	while jeu.port.quai_couche == null or jeu.port.port_id != "zeila":
		await process_frame
	await _attendre(5)
	var s = jeu.port.quai_couche.scene
	print("dans la barque : ", s.get_node("Barque").get_node_or_null("Expedition") != null, s.get_node("Barque").get_node_or_null("Righas") != null)
	for m in s.get_node("Barque").find_children("*", "MeshInstance3D", true, false):
		print("piece ", m.name, " ", m.get_parent().name, " aabb ", m.get_parent().transform * m.transform * m.get_aabb() if m.get_parent() != s.get_node("Barque") else m.transform * m.get_aabb())
	print("cam ", s.get_viewport().get_camera_3d().global_position, " barque ", s.get_node("Barque").global_position)
	s.attente_rade = false
	await _attendre(15)
	root.get_texture().get_image().save_png("/tmp/cap/zb-1.png")
	await _attendre(25)
	root.get_texture().get_image().save_png("/tmp/cap/zb-2.png")
	var t := 0
	while not jeu.port.quai_couche.accoste and t < 1200:
		await process_frame
		t += 1
	await _attendre(60)
	print("à terre : ", s.get_node_or_null("Expedition") != null, " ", s.get_node("Expedition").position if s.get_node_or_null("Expedition") else "")
	root.get_texture().get_image().save_png("/tmp/cap/zb-3.png")
	quit()
