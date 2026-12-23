extends SceneTree
## Portrait de dialogue pris dans le jeu : le vrai personnage, dans le vrai port, sous la vraie lumière.
## Il se refait en une commande dès que sa tête ou sa tenue change. Rien n'est peint ni retouché.
## Deux prises : le personnage seul, puis le port sans lui, un peu flou comme derrière un objectif.
## xvfb-run godot --rendering-method gl_compatibility -s docs/atelier/tetes/portrait_jeu.gd -- aden rimbaud sortie.png
## Réglages : OU="x,z" sa place, CAP=degrés où il regarde, TOUR=degrés dont on tourne autour de lui, SERRE=hauteur vue en mètres
const SORTIE := Vector2i(384, 480)
const FIN := 3                    # prise trois fois plus grande, puis réduite : bords nets sans escalier
const SEUL := 1 << 18             # couche d'image réservée au personnage
const RECUL := 3.2                # un portrait se prend de loin, sinon le nez grossit


func _initialize() -> void:
	_faire.call_deferred()


func _reglage(nom: String, defaut: float) -> float:
	var v := OS.get_environment(nom)
	return float(v) if v != "" else defaut


func _faire() -> void:
	var a := OS.get_cmdline_user_args()
	var vue := SubViewport.new()
	vue.size = SORTIE * FIN
	vue.own_world_3d = true
	vue.msaa_3d = Viewport.MSAA_4X
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
	var port: Node3D = load("res://art/ports/%s/%s.tscn" % [a[0], a[0]]).instantiate()
	vue.add_child(port)
	for i in 4:
		await process_frame
	port.set_process(false)
	port.set_physics_process(false)
	for c in port.find_children("*", "CanvasLayer", true, false):
		c.hide()
	if not port.personnages.has(a[1]):
		print("PORTRAIT : ", a[1], " n'est pas dans ce port. Il y a ", ", ".join(port.personnages.keys()))
		quit()
		return
	var qui: Node3D = port.personnages[a[1]]
	var ou := OS.get_environment("OU").split_floats(",")
	if ou.size() == 2:
		qui.global_position = Vector3(ou[0], qui.global_position.y, ou[1])
	if OS.get_environment("CAP") != "":
		qui.global_rotation.y = deg_to_rad(_reglage("CAP", 0.0))
	qui.show()
	for m in qui.get_children():            # le modèle de près, jamais la silhouette lointaine
		if m is Node3D:
			m.visible = m.name != "Lointain"
	var tete: Node3D = qui.find_child("Tete", true, false)
	var mailles: Array = qui.find_children("*", "VisualInstance3D", true, false) + ([qui] if qui is VisualInstance3D else [])
	var haut := -INF
	for m: VisualInstance3D in mailles:
		if m.is_visible_in_tree():
			haut = maxf(haut, (m.global_transform * m.get_aabb()).end.y)
		m.layers = SEUL
		if m is GeometryInstance3D:
			m.visibility_range_end = 0.0
	for p in port.personnages.values():
		if p is Node3D and p != qui:
			p.hide()                      # personne d'autre dans le cadre
	var serre := _reglage("SERRE", 0.62)
	var vise := Vector3(qui.global_position.x, haut - serre * 0.44, qui.global_position.z)
	if tete:
		vise.x = tete.global_position.x
		vise.z = tete.global_position.z
	var face := qui.global_basis.z.normalized().rotated(Vector3.UP, deg_to_rad(_reglage("TOUR", 24.0)))
	var oeil := Camera3D.new()
	vue.add_child(oeil)
	oeil.near = 0.3
	oeil.far = 400.0
	oeil.fov = rad_to_deg(2.0 * atan(serre * 0.5 / RECUL))
	oeil.look_at_from_position(vise + face * RECUL, vise)
	oeil.make_current()
	# Le ciel, la brume et la lumière d'ambiance du port sont rangés dans sa caméra ou dans la scène
	var airs: Array = port.find_children("*", "WorldEnvironment", true, false) + port.find_children("*", "Camera3D", true, false)
	for x in airs:
		if x.environment:
			oeil.environment = x.environment.duplicate()
			break
	oeil.cull_mask = ~SEUL & 0xFFFFF
	var fond := await _prise(vue)
	oeil.cull_mask = SEUL
	vue.transparent_bg = true
	if oeil.environment:                  # la même lumière, sans le ciel ni la brume
		oeil.environment.background_mode = Environment.BG_CLEAR_COLOR
		oeil.environment.fog_enabled = false
		oeil.environment.glow_enabled = false
	var sujet := await _prise(vue)
	# Le port flou : réduit puis agrandi, sans halo autour de lui puisqu'il n'y est pas
	fond.convert(Image.FORMAT_RGB8)
	fond.resize(SORTIE.x / 6, SORTIE.y / 6, Image.INTERPOLATE_LANCZOS)
	fond.resize(SORTIE.x, SORTIE.y, Image.INTERPOLATE_CUBIC)
	sujet.resize(SORTIE.x, SORTIE.y, Image.INTERPOLATE_LANCZOS)
	# Au bord des cheveux, sa couleur est déjà mêlée au vide : on ajoute seulement ce qui manque du port
	for y in SORTIE.y:
		for x in SORTIE.x:
			var c := sujet.get_pixel(x, y)
			fond.set_pixel(x, y, Color(c.r, c.g, c.b) + fond.get_pixel(x, y) * (1.0 - c.a))
	print("PORTRAIT ", a[1], " ", a[2], " ", fond.save_png(a[2]), " haut ", haut)
	quit()


func _prise(vue: SubViewport) -> Image:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	return vue.get_texture().get_image()
