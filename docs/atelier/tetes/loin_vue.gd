extends SceneTree
## Contrôle des versions lointaines : la tête complète à gauche, la tête allégée à droite, aux distances du jeu.
## xvfb-run godot --rendering-method gl_compatibility -s docs/atelier/tetes/loin_vue.gd -- avant.res apres.res planche.png
const DISTANCES := [1.2, 2.0, 3.5, 6.0, 10.0]
const ANGLES := [0.0, 140.0]
const SOLEIL := {"soleil_vers": Vector3(.7698, .3890, .5049), "soleil": Vector3(1.14, 1.02, .83), "ciel": Vector3(.205, .222, .255), "sol": Vector3(.150, .125, .098), "contre": Vector3.ZERO, "regard": Vector2(0, .15)}
const CASE := 300


func _initialize() -> void:
	_faire.call_deferred()


func _faire() -> void:
	var a := OS.get_cmdline_user_args()
	var planche := Image.create(CASE * 4, CASE * DISTANCES.size(), false, Image.FORMAT_RGB8)
	var vue := SubViewport.new()
	vue.size = Vector2i(1600, 900)
	vue.own_world_3d = true
	vue.msaa_3d = Viewport.MSAA_2X
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
	var fond := WorldEnvironment.new()
	fond.environment = Environment.new()
	fond.environment.background_mode = Environment.BG_COLOR
	fond.environment.background_color = Color(.74, .66, .52)
	vue.add_child(fond)
	var oeil := Camera3D.new()
	oeil.fov = 62.0
	oeil.near = 0.05
	vue.add_child(oeil)
	oeil.make_current()
	for d in DISTANCES.size():
		for g in ANGLES.size():
			var images: Array[Image] = []
			var poids: PackedStringArray = []
			for k in 2:
				var tete := MeshInstance3D.new()
				tete.mesh = load(a[k])
				for s in tete.mesh.get_surface_count():
					var m: ShaderMaterial = tete.mesh.surface_get_material(s)
					while m:
						for u in SOLEIL:
							m.set_shader_parameter(u, SOLEIL[u])
						m = m.next_pass as ShaderMaterial
				tete.rotation.y = deg_to_rad(ANGLES[g])
				vue.add_child(tete)
				oeil.look_at_from_position(Vector3(0, 1.62, DISTANCES[d]), Vector3(0, 1.56, 0))
				for i in 3:
					await process_frame
				await RenderingServer.frame_post_draw
				poids.append(str(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)))
				var image := vue.get_texture().get_image()
				image.convert(Image.FORMAT_RGB8)
				var cote := int(0.42 / (2.0 * DISTANCES[d] * tan(deg_to_rad(31.0))) * 900.0)
				image = image.get_region(Rect2i(800 - cote / 2, 450 - cote / 2, cote, cote))
				images.append(image)
				tete.free()
			var ecart: Dictionary = images[0].compute_image_metrics(images[1], false)
			print("LOIN %.1f m, %d° : %s puis %s triangles, écart moyen %.1f sur 255" % [DISTANCES[d], ANGLES[g], poids[0], poids[1], ecart.mean])
			for k in 2:
				images[k].resize(CASE, CASE, Image.INTERPOLATE_NEAREST if DISTANCES[d] > 3.0 else Image.INTERPOLATE_CUBIC)
				planche.blit_rect(images[k], Rect2i(0, 0, CASE, CASE), Vector2i((g * 2 + k) * CASE, d * CASE))
	planche.save_png(a[2])
	quit()
