extends SceneTree
## Clic sur chaque port de la carte au départ d'Aden (retour de Gwendal 0.14.4 : Berbera
## n'est plus cliquable ; le temps ne doit pas passer avant le choix).
## godot --path . --resolution 1600x900 -s res://scripts/test/essai_clic_ports.gd

const Geo := preload("res://scripts/geo.gd")
var echecs: Array[String] = []


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _clic(ecran: Vector2) -> void:
	var f := Vector2(root.size) / Vector2(1280, 720)
	var m := InputEventMouseMotion.new()
	m.position = ecran * f
	m.global_position = m.position
	root.push_input(m)
	await process_frame
	for appui in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = appui
		e.position = ecran * f
		e.global_position = e.position
		root.push_input(e)
		await process_frame


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	jeu.essai_sans_3d = true
	root.add_child(jeu)
	await _attendre(200)
	for id in ["berbera", "zeila", "tadjourah"]:
		if jeu.ecran != jeu.port:
			jeu.carte.arrive = true
		while jeu.port.etat != "a_quai":
			await process_frame
		jeu.port.prendre_la_mer()
		while jeu.ecran != jeu.carte:
			await process_frame
		await _attendre(120)
		var t0: float = jeu.temps_jeu
		await _attendre(60)
		print("temps avant choix : ", "gelé" if jeu.temps_jeu == t0 else "COULE")
		var c: Node2D = jeu.carte
		var ecran: Vector2 = c.position + Geo.PORTS[id].repere * c.zoom
		print(id, " à l'écran ", ecran, " zoom ", c.zoom)
		var f := Vector2(root.size) / Vector2(1280, 720)
		var m := InputEventMouseMotion.new()
		m.position = ecran * f
		root.push_input(m)
		await _attendre(2)
		print("souris carte ", c.get_local_mouse_position(), " touche ", c._touche_port(id, c.get_local_mouse_position()), " attente ", c.en_attente)
		c._input_carte(Vector2(812, 1022))   # milieu du nom « Berbera », là où Gwendal clique
		await _attendre(5)
		var ok: bool = c.autopilote_dest == id
		print(("ok   " if ok else "ÉCHEC ") + id + " (dest=" + c.autopilote_dest + ")")
		if not ok:
			echecs.append(id)
		break
	print("RÉSULTAT : ", "OK" if echecs.is_empty() else "ÉCHEC " + str(echecs))
	root.get_texture().get_image().save_png("/tmp/cap/clic-ports.png")
	quit()
