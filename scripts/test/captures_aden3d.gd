extends SceneTree
## Captures et fluidité de la rue d'Aden en 3D (scène de Codex), à chaque point de vue :
## godot --path . -s res://scripts/test/captures_aden3d.gd -- [--detail]

const POINTS := ["arrivee_bateau", "pied_passerelle", "porte_said", "comptoir_said", "porte_bardey", "comptoir_bardey", "vue_marche", "vue_bout_du_quai", "vue_rade"]


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap/aden3d")
	var detail := "--detail" in OS.get_cmdline_user_args()
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	# L'arrivée de la mer (panorama puis accostage), jouée à l'ouverture
	for k in [40, 120, 200]:
		while Engine.get_process_frames() < k:
			await process_frame
		root.get_texture().get_image().save_png("/tmp/cap/aden3d/arrivee-%d.png" % k)
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.port.descendre_a_terre()
	await process_frame
	var s: Node = jeu.port.quai_couche.scene
	s.qualite = "detail" if detail else "leger"
	for p in POINTS:
		if not s.aller_a(p):
			print(p, " : repère absent ou bloqué")
			continue
		# Ne pas ouvrir de fenêtre : on regarde seulement
		for c in jeu.get_children():
			if c is CanvasLayer and c.layer == 12:
				c.queue_free()
		if jeu.port.etal.visible:
			jeu.port.etal.visible = false
		for i in 30:
			await process_frame
		var t0 := Time.get_ticks_usec()
		for i in 60:
			await process_frame
		var ips := 60.0 / ((Time.get_ticks_usec() - t0) / 1e6)
		print("%s : %.0f i/s" % [p, ips])
		root.get_texture().get_image().save_png("/tmp/cap/aden3d/%s-%s.png" % ["detail" if detail else "leger", p])
	quit()
