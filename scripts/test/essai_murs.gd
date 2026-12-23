extends SceneTree
## Zeila : une personne cachée par un mur ne compte plus comme vue. Compare la règle du jeu à une
## image : la personne peinte en magenta vif, on compte ses points visibles depuis chaque place.
const PLACES := [
	["plage, vers la ville", Vector2(0, -4), Vector2(-26, -68)],
	["plage est", Vector2(12, -9), Vector2(-26, -68)],
	["grande porte", Vector2(0, -25), Vector2(-26, -68)],
	["ruelle de l'ouest, loin", Vector2(-28.5, -35), Vector2(-26.5, -68)],
	["rue d'Abdi", Vector2(0, -45), Vector2(-26, -68)],
	["ruelle, plus près", Vector2(-28.5, -46), Vector2(-26.5, -68)],
]


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _go() -> void:
	load("res://scripts/port3d.gd").essai_auto = true
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.port.prendre_la_mer()
	while jeu.ecran != jeu.carte:
		await process_frame
	await _attendre(10)
	jeu._on_arrivee("zeila")
	while jeu.port.port_id != "zeila" or jeu.port.quai_couche == null:
		await process_frame
	await _attendre(40)
	var v = jeu.port.quai_couche
	var s = v.scene
	s.montrer_pnj("abban", true)
	var vif := StandardMaterial3D.new()
	vif.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vif.albedo_color = Color(1, 0, 1)
	var formes: Array = s.get_node("Abban").find_children("*", "MeshInstance3D", true, false)
	if s.get_node("Abban") is MeshInstance3D:
		formes.append(s.get_node("Abban"))
	for m in formes:
		m.material_override = vif
		m.visibility_range_end = 0.0
	v.visible = true
	var fautes := []
	var temoins := 0   # il faut au moins une place d'où on le voit vraiment
	for p in PLACES:
		s.position_sol = p[1]
		var d: Vector2 = p[2] - p[1]
		s.angle = atan2(-d.x, -d.y)
		s.inclinaison = 0.0
		await _attendre(12)
		s.get_node("Abban").visible = true
		await _attendre(2)
		var regle: bool = v._point_surveille(s.get_node("Reperes/pnj_abban").global_position)
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		var n := 0
		for y in range(0, img.get_height()):
			for x in range(0, img.get_width()):
				var c := img.get_pixel(x, y)
				if c.r > 0.75 and c.b > 0.75 and c.g < 0.35:
					n += 1
		img.save_png("/tmp/cap/murs-%d.png" % PLACES.find(p))
		print("  %-26s règle : %-8s image : %d points" % [p[0], "vu" if regle else "caché", n])
		if n > 3:
			temoins += 1
		if n > 3 and not regle:
			fautes.append(p[0])
	if temoins == 0:
		fautes.append("personne visible nulle part, essai sans valeur")
	print("RÉSULTAT : ", "OK" if fautes.is_empty() else "ÉCHEC : %s" % [fautes])
	quit()
