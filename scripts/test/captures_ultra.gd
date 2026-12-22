extends SceneTree
## Vues fixes « ULTRA PC GAMER » du port d'Aden (demande de Gwendal) : grand écran, pleine qualité,
## anticrénelage 8×, rendu 3D sur-échantillonné, sans l'interface du jeu.
## xvfb-run -s "-screen 0 2560x1440x24" godot --path . --resolution 2560x1440 -s res://scripts/test/captures_ultra.gd

const VUES := ["arrivee_bateau", "vue_boutre", "pied_passerelle", "porte_said", "comptoir_said", "porte_bardey", "comptoir_bardey", "vue_marche", "vue_bout_du_quai", "vue_rade"]

func _initialize() -> void:
	_go.call_deferred()

func _attendre(n: int) -> void:
	for i in n:
		await process_frame

func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap/ultra")
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	# L'arrivée en panorama, au soleil couchant
	await _attendre(150)
	_masquer_interface(jeu)
	_ultra(jeu)
	await _attendre(20)
	root.get_texture().get_image().save_png("/tmp/cap/ultra/00-arrivee-panorama.png")
	while jeu.port.etat != "a_quai":
		await process_frame
	if OS.get_environment("PORT") == "zeila":
		# Zeila : on y arrive avec Rimbaud et Righas à bord (ils attendent au caravansérail)
		jeu.quete.foire = "refusee"
		jeu.quete.etat = "a_bord"
		jeu.lieu = "zeila"
		jeu._on_arrivee("zeila")
		while jeu.port.quai_couche == null or jeu.port.port_id != "zeila":
			await process_frame
		await _attendre(60)
	else:
		jeu.port.descendre_a_terre()
		await process_frame
		jeu.quete.foire = "refusee"
		jeu.quete.etat = "offre"   # Rimbaud et Righas attendent devant Bardey
	var s: Node = jeu.port.quai_couche.scene
	var k := 1
	var vues: Array = VUES
	if OS.get_environment("VUES") != "":   # ex. VUES=comptoir_said,comptoir_bardey
		vues = Array(OS.get_environment("VUES").split(","))
	for v in vues:
		for c in jeu.get_children():
			if c is CanvasLayer and c.layer == 12:
				c.queue_free()
		if jeu.port.etal.visible:
			jeu.port.etal.visible = false
		jeu.port.quai_couche._synchroniser()
		# « recul:pnj_x » ou « recul3:pnj_x » : même repère, 2,5 m (ou 3 m) en retrait, tourné vers lui
		var recul := 0.0
		var nom: String = v
		if v.begins_with("recul"):
			recul = 3.0 if v.begins_with("recul3") else 2.5
			nom = v.get_slice(":", 1)
		if not s.aller_a(nom):
			continue
		if recul > 0.0:
			var m: Marker3D = s.get_node("Reperes").get_node(NodePath(nom))
			var c := Vector2(m.position.x, m.position.z)
			var d: Vector2 = s.position_sol - c
			if d.length() < 0.01:
				d = Vector2(0, 1)
			s.position_sol = c + d.normalized() * recul
			s.angle = -Vector2.UP.angle_to(c - s.position_sol)
		_ultra(jeu)
		await _attendre(int(OS.get_environment("ATTENTE")) if OS.get_environment("ATTENTE") != "" else 40)
		_masquer_interface(jeu)
		await _attendre(3)
		root.get_texture().get_image().save_png("/tmp/cap/ultra/%02d-%s.png" % [k, v.replace(":", "-")])
		print("vue ", v)
		k += 1
	quit()

func _ultra(jeu: Node) -> void:
	var vp := root
	vp.msaa_3d = Viewport.MSAA_8X
	vp.scaling_3d_scale = 2.0
	var s = jeu.port.quai_couche.scene if jeu.port.quai_couche else null
	if s and "qualite" in s:
		s.qualite = "detail"
		vp.scaling_3d_scale = 2.0

func _masquer_interface(jeu: Node) -> void:
	# Tout ce qui est 2D par-dessus la 3D : tableau, rubans d'aide, compteur
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer != 7:
			c.visible = false
	if jeu.port.quai_couche:
		for c in jeu.port.quai_couche.get_children():
			if c is Control:
				c.visible = false
		var s: Node = jeu.port.quai_couche.scene
		for c in s.find_children("*", "CanvasLayer", true, false):
			c.visible = false
		for c in s.find_children("*", "Control", true, false):
			if c.get_parent() == s or c.get_parent() is CanvasLayer:
				c.visible = false
