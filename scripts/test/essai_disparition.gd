extends SceneTree
## Cowasjee ne disparaît pas sous les yeux du joueur après la remise des moutons
func _initialize() -> void:
	_go.call_deferred()
func _attendre(n: int) -> void:
	for i in n:
		await process_frame
func _go() -> void:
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
	jeu.quete.foire = "a_bord"
	jeu.quete.moutons = 10
	jeu.temps_jeu = 7.0 * Reglages.SECONDES_PAR_JOUR
	await _attendre(60)
	s.aller_a("pnj_cowasjee")
	await _attendre(60)
	print("vu du joueur : ", v._vu_du_joueur("cowasjee"), " cam ", get_root().get_viewport().get_camera_3d().global_position, " rep ", s.get_node("Reperes/pnj_cowasjee").global_position)
	var r: Control = null
	for l in jeu.get_children():
		if l is CanvasLayer and l.layer == 12:
			for x in l.get_children():
				r = x
	print("rencontre : ", r.titre if r else "aucune", " choix ", r.choix.map(func(x): return x[0]) if r else [])
	if r:
		r.choix[0][1].call()
		r.queue_free()
	for i in 12:
		await _attendre(15)
		print("t=", i, " foire=", jeu.quete.foire, " cowasjee visible=", c.visible, " vu=", v._vu_du_joueur("cowasjee"))
	quit()
