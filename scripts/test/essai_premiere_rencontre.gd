extends SceneTree
## Partie neuve : on rejoint le quai puis on ne touche plus à rien. Cowasjee vient à nous et parle.


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	load("res://scripts/port3d.gd").essai_auto = false
	while jeu.port.etat != "a_quai" or jeu.port.quai_couche == null:
		if jeu.port.etat == "a_quai" and jeu.port.quai_couche == null:
			jeu.port.descendre_a_terre()
		await process_frame
	var v = jeu.port.quai_couche
	var s = v.scene
	s.attente_rade = false
	while not s.arrive:
		await process_frame
	for i in 10:
		await process_frame
	# À 3,5 m de lui, du côté du ponton : assez près pour qu'il s'avance, trop loin pour parler
	var lui: Vector2 = v._point("cowasjee")
	s.position_sol = lui + (Vector2(4.6, 13.0) - lui).normalized() * 3.5
	print("Cowasjee à ", lui, ", nous à ", s.position_sol)
	var ok := false
	for i in 400:
		await process_frame
		if v._avec == "cowasjee":
			ok = true
			break
	print("à ", s.position_sol.distance_to(v._point("cowasjee")), " m ; il parle : ", ok)
	print("RÉSULTAT : ", "OK" if ok else "ÉCHEC")
	quit()
