extends SceneTree
const MenuEssai := preload("res://scripts/menu_essai.gd")
func _initialize() -> void: _go.call_deferred()
func _go() -> void:
	MenuEssai.choisi = OS.get_environment("MOMENT")
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.quai_couche == null or jeu.port.quai_couche.scene == null or jeu.voile.color.a > 0.05: await process_frame
	var s = jeu.port.quai_couche.scene
	if "attente_rade" in s: s.attente_rade = false
	while s.arrive == false: await process_frame
	for i in 12: await process_frame
	print("OK place ", s.position_sol, " angle ", s.angle, " épaule ", s.get("epaule"))
	root.get_texture().get_image().save_jpg("/tmp/cap/depart0.jpg", 0.9)
	var p0: Vector2 = s.position_sol
	for d in OS.get_environment("DECALS").split(";", false):
		var v := d.split(",")
		s.position_sol = p0 + Vector2(float(v[0]), float(v[1]))
		for i in 8: await process_frame
		root.get_texture().get_image().save_jpg("/tmp/cap/depart_%s.jpg" % d.replace(",", "_"), 0.9)
		print("OK ", d, " libre ", s.libre(s.position_sol, true))
	quit()
