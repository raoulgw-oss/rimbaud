extends SceneTree
## Mission Bardey dans Aden en 3D : Rimbaud part à pied vers le sambouk, une seule fois,
## puis s'assoit à bord et se lève quand on s'approche.
## godot --path . -s res://scripts/test/essai_bardey3d.gd

const Quete := preload("res://scripts/quete_bardey.gd")


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _cap(nom: String) -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	root.get_texture().get_image().save_png("/tmp/cap/bardey3d-%s.png" % nom)


func _rimbauds(s) -> String:
	return "dans la rue %s · à bord %s · en marche %s" % [s.personnages["rimbaud"].visible, s.cargaison.passagers["rimbaud"].visible, s.trajet != null]


var echecs: Array[String] = []


func _verifier(ok: bool, quoi: String) -> void:
	if not ok:
		echecs.append(quoi)
		push_error("ÉCHEC : " + quoi)


func _fin() -> void:
	print("RÉSULTAT : ", "OK" if echecs.is_empty() else "ÉCHEC (%s)" % ", ".join(echecs))
	quit(0 if echecs.is_empty() else 1)


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	var attente := 0
	while jeu.port.etat != "a_quai" and attente < 1800:
		await process_frame
		attente += 1
	_verifier(jeu.port.etat == "a_quai", "arrivée au quai en moins de 1800 images")
	if not echecs.is_empty():
		_fin()
		return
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
	print("Avant : ", _rimbauds(s))
	s.aller_a("vue_rade")
	await _attendre(5)
	Quete.accepter(jeu)
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	await _attendre(30)
	print("Mission acceptée : ", _rimbauds(s))
	_cap("1-depart")
	var n := 0
	var vu_double := false
	while s.trajet != null and n < 2000:
		await process_frame
		n += 1
		if s.personnages["rimbaud"].visible and s.cargaison.passagers["rimbaud"].visible:
			vu_double = true
		if n == 60:
			_cap("2-en-marche")
	print("Arrivé à bord après %d images : %s · deux Rimbaud à la fois : %s" % [n, _rimbauds(s), vu_double])
	_verifier(s.trajet == null, "Rimbaud arrive au bateau en moins de 2000 images")
	_verifier(not vu_double, "jamais deux Rimbaud visibles à la fois")
	_verifier(s.cargaison.passagers["rimbaud"].visible and not s.personnages["rimbaud"].visible, "Rimbaud assis à bord et plus dans la rue")
	# On monte à bord et on s'approche de lui
	s.aller_a("arrivee_bateau")
	await _attendre(20)
	var p: Vector3 = s.cargaison.passagers["rimbaud"].global_position
	# Se mettre à 3 m de lui, du côté où l'on arrive à bord
	var d: Vector2 = s.position_sol - Vector2(p.x, p.z)
	s.position_sol = Vector2(p.x, p.z) + (d.normalized() if d.length() > 0.01 else Vector2(0, 1)) * 3.0
	await _attendre(60)
	print("Loin de lui (%.1f m) : debout %s" % [s.position_sol.distance_to(Vector2(p.x, p.z)), s.cargaison.proche_joueur])
	_verifier(not s.cargaison.proche_joueur, "Rimbaud reste assis quand on est loin")
	_cap("3-assis")
	s.position_sol = Vector2(p.x, p.z) + Vector2(0.4, -1.1)
	await _attendre(60)
	print("Près de lui (%.1f m) : debout %s" % [s.position_sol.distance_to(Vector2(p.x, p.z)), s.cargaison.proche_joueur])
	_verifier(s.cargaison.proche_joueur, "Rimbaud se lève quand on s'approche")
	_cap("4-debout")
	_fin()
