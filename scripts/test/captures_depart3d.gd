extends SceneTree
## Départ d'Aden en 3D (partir() de Codex) : captures pendant le départ, puis la carte.

func _initialize() -> void:
	_go.call_deferred()

func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap/depart")
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.port.descendre_a_terre()
	await process_frame
	jeu.quete.foire = "refusee"
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	for i in 10:
		await process_frame
	var p3: Node = jeu.port.quai_couche
	p3.essai_auto = false   # jouer le vrai départ
	p3._partir()
	var t0 := Time.get_ticks_msec()
	var k := 0
	while jeu.ecran != jeu.carte and Time.get_ticks_msec() - t0 < 20000:
		await process_frame
		if Engine.get_process_frames() % 25 == 0 and k < 6:
			root.get_texture().get_image().save_png("/tmp/cap/depart/%d.png" % k)
			k += 1
	var sc: Node = p3.scene if is_instance_valid(p3) else null
	if sc: print("en_depart ", sc.en_depart, " écoulé ", sc.depart_ecoule, " process ", sc.is_processing(), " plan ", sc.plan.visible, " bloque ", sc.bloque)
	print("départ joué en %.1f s · carte : %s" % [(Time.get_ticks_msec() - t0) / 1000.0, jeu.ecran == jeu.carte])
	for i in 60:
		await process_frame
	root.get_texture().get_image().save_png("/tmp/cap/depart/carte.png")
	quit()
