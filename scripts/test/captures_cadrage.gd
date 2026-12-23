extends SceneTree
## Les conversations de chaque port, vues par le joueur : une image avant et une image après le
## placement de la caméra (cadrage.gd). MOMENT=lettre QUI=rimbaud, plusieurs séparés par des virgules.
const MenuEssai := preload("res://scripts/menu_essai.gd")


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap/cadrage")
	var moment := OS.get_environment("MOMENT") if OS.get_environment("MOMENT") != "" else "lettre"
	MenuEssai.choisi = moment
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.quai_couche == null or jeu.port.quai_couche.scene == null or jeu.voile.color.a > 0.05:
		await process_frame
	var v = jeu.port.quai_couche
	var s = v.scene
	if "attente_rade" in s:
		s.attente_rade = false
	while s.arrive == false:
		await process_frame
	for i in 10: await process_frame
	for qui in OS.get_environment("QUI").split(",", false):
		for c in jeu.get_children():
			if c is CanvasLayer and c.layer == 12: c.queue_free()
		await process_frame
		var but: Vector2 = v._point(qui)
		var chemin: Array = v.plan_ciel.chemin(s.position_sol, but, v.portee(qui) - 0.15)
		if chemin.is_empty():
			print("ÉCHEC pas de chemin vers ", qui); continue
		# On arrive par le bout du chemin, en marchant un peu, comme le joueur
		if chemin.size() > 1: s.position_sol = chemin[-2].move_toward(chemin[-1], maxf(chemin[-2].distance_to(chemin[-1]) - 1.0, 0.0))
		v._avec = ""
		v.marcher_vers([chemin[-1]])
		for i in 60:
			await process_frame
			if v._bandeau_ouvert(): break
		root.get_texture().get_image().save_jpg("/tmp/cap/cadrage/%s-%s-1.jpg" % [moment, qui], 0.9)
		await create_timer(float(OS.get_environment("ATTENTE")) if OS.has_environment("ATTENTE") else 2.5).timeout
		root.get_texture().get_image().save_jpg("/tmp/cap/cadrage/%s-%s-2.jpg" % [moment, qui], 0.9)
		print("OK ", moment, " ", qui, " bandeau ", v._bandeau_ouvert(), " avec ", v._avec, " caméra placée ", v.cadrage.actif, " à ", s.position_sol)
		if OS.get_environment("CHOIX") != "":
			for c in jeu.get_children():
				if c is CanvasLayer and c.layer == 12 and c.get_child_count() > 0 and "choix" in c.get_child(0):
					var k := int(OS.get_environment("CHOIX"))
					print("choix : ", c.get_child(0).choix[k][0])
					if OS.has_environment("SUITE"):   # une image par image dessinée, en rendant la main au joueur
						c.get_child(0)._boutons[k].pressed.emit()
						for n in int(OS.get_environment("SUITE")):
							await RenderingServer.frame_post_draw
							root.get_texture().get_image().save_jpg("/tmp/cap/cadrage/%s-%s-s%02d.jpg" % [moment, qui, n], 0.85)
					else:
						c.get_child(0).choix[k][1].call()
					break
			await create_timer(3.0).timeout
			root.get_texture().get_image().save_jpg("/tmp/cap/cadrage/%s-%s-3.jpg" % [moment, qui], 0.9)
	quit()
