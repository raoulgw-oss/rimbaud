extends SceneTree
## La phrase d'ouverture : lisible, sans couvrir le bandeau du haut, le capitaine ni les touches
func _initialize() -> void:
	_go.call_deferred()
func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	load("res://scripts/port3d.gd").essai_auto = false
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	var note: Control = null
	var t := Time.get_ticks_msec()
	while note == null and Time.get_ticks_msec() - t < 120000:
		await process_frame
		for l in jeu.find_children("*", "Label", true, false):
			if l.text.begins_with("Vous êtes capitaine"):
				note = l.get_parent()
	if note == null:
		print("RÉSULTAT : ÉCHEC, phrase absente")
		quit()
		return
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	print("fenêtre ", root.size, " note ", note.get_global_rect(), " bandeau ", jeu.bourse_panel.get_global_rect())
	root.get_texture().get_image().save_png("/tmp/cap/ouverture-%d.png" % root.size.x)
	print("RÉSULTAT : ", "OK" if not note.get_global_rect().intersects(jeu.bourse_panel.get_global_rect()) else "ÉCHEC")
	quit()
