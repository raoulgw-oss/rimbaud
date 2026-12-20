extends Node2D
## Scène de test « Le bateau ivre » : mer de nuit, lune, aurore, lucioles.
## Sert à mesurer la fluidité sur le PC et le téléphone.

const MAX_MOTES := 12000
# Paliers du test : [qualité, lucioles]  (0 Haute, 1 Moyenne, 2 Légère, 3 Minimale, 4 Économe)
const TEST_LEVELS := [[4, 300], [3, 300], [2, 300], [1, 300], [0, 300], [4, 3000], [3, 3000], [2, 3000]]
const TEST_STEP_TIME := 5.0
const BEAUTY := [0, 1, 2, 4, 3]
const TEST_WARMUP := 1.5

var screen := Vector2(1280, 720)
var horizon := 450.0

var sky: ColorRect
var moon: ColorRect
var sea: ColorRect
var mist: ColorRect
var mountain_layers: Array = []
var boat: Node2D
var boat_reflection: Node2D
var lantern: Sprite2D
var motes: MultiMeshInstance2D
var mote_mm: MultiMesh
var mote_count := 300
var shooting_star: Line2D
var star_timer := 3.0
var star_life := -1.0
var star_from := Vector2.ZERO
var star_dir := Vector2.ZERO
var glow_tex: GradientTexture2D
var t := 0.0

# Qualité : le décor est dessiné dans une image plus petite puis agrandi
const QUALITIES := [
	{"name": "Haute", "scale": 1.0, "detail": 2},
	{"name": "Moyenne", "scale": 0.75, "detail": 1},
	{"name": "Légère", "scale": 0.5, "detail": 0},
	{"name": "Minimale", "scale": 0.35, "detail": 0},
	# Économe : le ciel et la lune sont peints une seule fois en image fixe
	{"name": "Économe", "scale": 0.5, "detail": 0, "baked": true},
]
var sky_bake: SubViewport
var sky_bake_rect: ColorRect
var sky_bake_moon: ColorRect
var sky_static: TextureRect
var quality := 2
var sv: SubViewport
var world: Node2D
var view: TextureRect

# Mesure
var frame_times: Array[float] = []
var fps_label: Label
var info_label: Label
var status_label: Label
var result_panel: PanelContainer
var result_label: Label
var hud_timer := 0.0

# Test automatique
var testing := false
var test_index := 0
var test_time := 0.0
var test_frames := 0
var test_sum := 0.0
var test_worst := 0.0
var test_results: Array = []
var saved_count := 0
var saved_quality := 1


func _ready() -> void:
	randomize()
	glow_tex = _make_glow_texture()
	_build_world()
	_build_hud()
	get_viewport().size_changed.connect(_layout)
	_layout()
	_set_mote_count(mote_count)
	_handle_cmdline()


## Options pour les essais automatiques : -- --capture=fichier.png  ou  -- --autotest
func _handle_cmdline() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--quality="):
			_set_quality(int(a.substr(10)))
		elif a.begins_with("--capture="):
			var path := a.substr(10)
			await get_tree().create_timer(3.0).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(path)
			get_tree().quit()
		elif a == "--autotest":
			await get_tree().create_timer(1.0).timeout
			_start_test()
			while testing:
				await get_tree().process_frame
			await get_tree().create_timer(1.0).timeout
			get_tree().quit()


# ---------- Construction du décor ----------

func _make_glow_texture() -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.25, Color(1, 1, 1, 0.55))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64
	return tex


func _shader_rect(path: String) -> ColorRect:
	var r := ColorRect.new()
	var m := ShaderMaterial.new()
	m.shader = load(path)
	r.material = m
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.add_child(r)
	return r


func _build_world() -> void:
	sv = SubViewport.new()
	sv.disable_3d = true
	sv.transparent_bg = false
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
	add_child(sv)
	world = Node2D.new()
	sv.add_child(world)
	view = TextureRect.new()
	view.texture = sv.get_texture()
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_SCALE
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(view)
	sky = _shader_rect("res://shaders/sky.gdshader")
	moon = _shader_rect("res://shaders/moon.gdshader")
	# Version « peinte une fois » du ciel, utilisée en qualité Économe
	sky_bake = SubViewport.new()
	sky_bake.disable_3d = true
	sky_bake.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(sky_bake)
	sky_bake_rect = ColorRect.new()
	sky_bake_rect.material = sky.material
	sky_bake.add_child(sky_bake_rect)
	sky_bake_moon = ColorRect.new()
	sky_bake_moon.material = moon.material
	sky_bake.add_child(sky_bake_moon)
	sky_static = TextureRect.new()
	sky_static.texture = sky_bake.get_texture()
	sky_static.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sky_static.stretch_mode = TextureRect.STRETCH_SCALE
	sky_static.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky_static.visible = false
	world.add_child(sky_static)
	world.move_child(sky_static, 0)
	for i in 3:
		var layer := Node2D.new()
		world.add_child(layer)
		mountain_layers.append({"node": layer, "speed": [6.0, 14.0, 26.0][i], "width": 0.0, "index": i})
	mist = _shader_rect("res://shaders/mist.gdshader")
	sea = _shader_rect("res://shaders/sea.gdshader")

	boat_reflection = _make_boat(true)
	world.add_child(boat_reflection)
	boat = _make_boat(false)
	world.add_child(boat)

	# Lucioles : beaucoup de petites lumières, réglables
	mote_mm = MultiMesh.new()
	mote_mm.transform_format = MultiMesh.TRANSFORM_2D
	mote_mm.use_custom_data = true
	var quad := QuadMesh.new()
	quad.size = Vector2(1, 1)
	mote_mm.mesh = quad
	mote_mm.instance_count = MAX_MOTES
	motes = MultiMeshInstance2D.new()
	motes.multimesh = mote_mm
	motes.texture = glow_tex
	var mm := ShaderMaterial.new()
	mm.shader = load("res://shaders/motes.gdshader")
	motes.material = mm
	world.add_child(motes)

	shooting_star = Line2D.new()
	shooting_star.width = 2.5
	var sg := Gradient.new()
	sg.set_color(0, Color(1, 1, 1, 0))
	sg.set_color(1, Color(1, 0.95, 0.85, 1))
	shooting_star.gradient = sg
	shooting_star.begin_cap_mode = Line2D.LINE_CAP_ROUND
	shooting_star.end_cap_mode = Line2D.LINE_CAP_ROUND
	shooting_star.visible = false
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	shooting_star.material = add_mat
	world.add_child(shooting_star)
	world.move_child(shooting_star, 2)


func _make_boat(reflection: bool) -> Node2D:
	var b := Node2D.new()
	var hull := Polygon2D.new()
	hull.polygon = PackedVector2Array([
		Vector2(-78, -6), Vector2(-60, 0), Vector2(70, 0), Vector2(86, -10),
		Vector2(62, 24), Vector2(-52, 24)])
	hull.vertex_colors = PackedColorArray([
		Color(0.30, 0.17, 0.12), Color(0.24, 0.13, 0.10), Color(0.24, 0.13, 0.10),
		Color(0.32, 0.18, 0.12), Color(0.08, 0.04, 0.05), Color(0.08, 0.04, 0.05)])
	b.add_child(hull)
	var stripe := Line2D.new()
	stripe.points = PackedVector2Array([Vector2(-66, 6), Vector2(76, 6)])
	stripe.width = 3
	stripe.default_color = Color(0.75, 0.45, 0.25)
	b.add_child(stripe)
	var mast := Line2D.new()
	mast.points = PackedVector2Array([Vector2(0, 0), Vector2(0, -150)])
	mast.width = 4
	mast.default_color = Color(0.18, 0.10, 0.08)
	b.add_child(mast)
	var sail := Polygon2D.new()
	sail.polygon = PackedVector2Array([Vector2(5, -144), Vector2(5, -14), Vector2(72, -18), Vector2(40, -80)])
	sail.vertex_colors = PackedColorArray([
		Color(1.0, 0.95, 0.85), Color(0.70, 0.58, 0.55), Color(0.85, 0.66, 0.55), Color(0.95, 0.85, 0.75)])
	b.add_child(sail)
	var jib := Polygon2D.new()
	jib.polygon = PackedVector2Array([Vector2(-5, -128), Vector2(-5, -16), Vector2(-60, -16)])
	jib.vertex_colors = PackedColorArray([
		Color(0.92, 0.84, 0.76), Color(0.55, 0.45, 0.48), Color(0.70, 0.55, 0.52)])
	b.add_child(jib)
	var flag := Polygon2D.new()
	flag.polygon = PackedVector2Array([Vector2(0, -150), Vector2(26, -144), Vector2(0, -138)])
	flag.color = Color(0.85, 0.25, 0.25)
	b.add_child(flag)
	var light := Sprite2D.new()
	light.texture = glow_tex
	light.position = Vector2(-66, -14)
	light.scale = Vector2(1.6, 1.6)
	light.modulate = Color(1.0, 0.65, 0.30)
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	light.material = add_mat
	b.add_child(light)
	if reflection:
		b.modulate = Color(0.5, 0.5, 0.75, 0.13)
	else:
		lantern = light
	return b


func _mountain_polygon(width: float, base_h: float, amp: float, seed_v: int, color: Color, haze: Color) -> Polygon2D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var waves := []
	for k in [2, 3, 5, 8, 13, 21]:
		waves.append([k, rng.randf_range(0.0, TAU), amp / sqrt(float(k)) * rng.randf_range(0.5, 1.0)])
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	var step := 8.0
	var x := 0.0
	while x <= width + 0.1:
		var h := base_h
		for w in waves:
			h += w[2] * sin(TAU * w[0] * x / width + w[1])
		pts.append(Vector2(x, -max(h, 4.0)))
		cols.append(color)
		x += step
	pts.append(Vector2(width, 2))
	cols.append(haze)
	pts.append(Vector2(0, 2))
	cols.append(haze)
	var poly := Polygon2D.new()
	poly.polygon = pts
	poly.vertex_colors = cols
	return poly


func _layout() -> void:
	screen = get_viewport_rect().size
	horizon = round(screen.y * 0.62)
	sky.position = Vector2.ZERO
	sky.size = Vector2(screen.x, horizon)
	var moon_uv := Vector2(0.72, 0.30)
	var moon_size := screen.y * 0.42
	moon.size = Vector2(moon_size, moon_size)
	moon.position = Vector2(screen.x * moon_uv.x, horizon * moon_uv.y) - moon.size * 0.5
	sky.material.set_shader_parameter("rect_size", sky.size)
	sky.material.set_shader_parameter("moon_uv", moon_uv)
	sea.position = Vector2(0, horizon)
	sea.size = Vector2(screen.x, screen.y - horizon)
	sea.material.set_shader_parameter("rect_size", sea.size)
	sea.material.set_shader_parameter("moon_x", moon_uv.x)
	mist.position = Vector2(0, horizon - screen.y * 0.10)
	mist.size = Vector2(screen.x, screen.y * 0.14)

	var specs := [
		[Color(0.36, 0.20, 0.36), Color(0.62, 0.34, 0.40), 0.11, 0.06, 11],
		[Color(0.19, 0.10, 0.24), Color(0.42, 0.22, 0.32), 0.06, 0.05, 23],
		[Color(0.07, 0.04, 0.12), Color(0.20, 0.10, 0.20), 0.025, 0.035, 37],
	]
	for layer in mountain_layers:
		var node: Node2D = layer.node
		for c in node.get_children():
			c.queue_free()
		var s = specs[layer.index]
		var w := screen.x * 1.5
		layer.width = w
		for copy in 2:
			var poly := _mountain_polygon(w, screen.y * s[2], screen.y * s[3], s[4], s[0], s[1])
			poly.position.x = copy * w
			node.add_child(poly)
		node.position.y = horizon
	view.position = Vector2.ZERO
	view.size = screen
	_place_motes()
	_apply_quality()
	_layout_hud()


func _apply_quality() -> void:
	var q: Dictionary = QUALITIES[quality]
	# Taille réelle en pixels de l'écran, puis réduite selon la qualité
	var px := Vector2(get_window().size)
	if px.x <= 0 or px.y <= 0:
		px = screen
	var size := Vector2i(max(64, int(px.x * q.scale)), max(64, int(px.y * q.scale)))
	sv.size = size
	world.scale = Vector2(size) / screen
	var baked: bool = q.get("baked", false)
	sky.material.set_shader_parameter("detail", 2 if baked else q.detail)
	sea.material.set_shader_parameter("detail", q.detail)
	mist.visible = q.detail >= 1
	sky.visible = not baked
	moon.visible = not baked
	sky_static.visible = baked
	if baked:
		# On peint le ciel et la lune une fois, à la taille réelle de l'écran
		var k := Vector2(size) / screen
		sky_bake.size = Vector2i(max(16, int(sky.size.x * k.x)), max(16, int(sky.size.y * k.y)))
		sky_bake_rect.position = Vector2.ZERO
		sky_bake_rect.size = Vector2(sky_bake.size)
		sky_bake_moon.size = moon.size * k
		sky_bake_moon.position = moon.position * k
		sky_static.position = sky.position
		sky_static.size = sky.size
		sky_bake.render_target_update_mode = SubViewport.UPDATE_ONCE


func _set_quality(i: int) -> void:
	quality = posmod(i, QUALITIES.size())
	_apply_quality()
	if quality_button:
		quality_button.text = "Qualité : " + QUALITIES[quality].name
		_layout_hud()


func _place_motes() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in MAX_MOTES:
		var pos := Vector2(rng.randf_range(-20, screen.x + 20), rng.randf_range(screen.y * 0.12, screen.y * 0.97))
		var sz := rng.randf_range(6.0, 22.0) * (screen.y / 720.0)
		mote_mm.set_instance_transform_2d(i, Transform2D(0.0, Vector2(sz, sz), 0.0, pos))
		mote_mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), 0))


func _set_mote_count(n: int) -> void:
	mote_count = clampi(n, 0, MAX_MOTES)
	mote_mm.visible_instance_count = mote_count


# ---------- Interface ----------

func _style(bg: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(14)
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	s.border_color = Color(1, 1, 1, 0.18)
	s.set_border_width_all(2)
	return s


func _label(size: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", max(4, size / 6))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


var hud: CanvasLayer
var buttons: HBoxContainer
var info_box: VBoxContainer

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	info_box = VBoxContainer.new()
	info_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(info_box)
	fps_label = _label(44)
	info_box.add_child(fps_label)
	info_label = _label(20)
	info_label.add_theme_color_override("font_color", Color(0.92, 0.92, 1.0, 0.95))
	info_box.add_child(info_label)
	status_label = _label(24)
	status_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5))
	info_box.add_child(status_label)

	buttons = HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 14)
	hud.add_child(buttons)
	quality_button = _add_button("Qualité : " + QUALITIES[quality].name, func(): _set_quality(quality + 1))
	_add_button("− Lucioles", func(): _set_mote_count(mote_count - 500))
	_add_button("+ Lucioles", func(): _set_mote_count(mote_count + 500))
	_add_button("▶ Test", _start_test)

	result_panel = PanelContainer.new()
	result_panel.add_theme_stylebox_override("panel", _style(Color(0.05, 0.05, 0.12, 0.88)))
	result_panel.visible = false
	result_panel.gui_input.connect(func(e):
		if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed:
			result_panel.visible = false)
	hud.add_child(result_panel)
	result_label = _label(21)
	result_panel.add_child(result_label)


var quality_button: Button

func _add_button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 24)
	b.add_theme_stylebox_override("normal", _style(Color(0.08, 0.08, 0.18, 0.70)))
	b.add_theme_stylebox_override("hover", _style(Color(0.16, 0.14, 0.30, 0.80)))
	b.add_theme_stylebox_override("pressed", _style(Color(0.35, 0.22, 0.45, 0.90)))
	b.custom_minimum_size = Vector2(0, 64)
	b.pressed.connect(cb)
	buttons.add_child(b)
	return b


func _layout_hud() -> void:
	if info_box == null:
		return
	var margin := 24.0
	info_box.position = Vector2(margin, margin * 0.6)
	buttons.reset_size()
	buttons.position = Vector2(screen.x - buttons.size.x - margin, screen.y - buttons.size.y - margin)
	_center_result()


func _center_result() -> void:
	result_panel.reset_size()
	result_panel.position = (screen - result_panel.size) * 0.5


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_SPACE, KEY_T: _start_test()
			KEY_Q: _set_quality(quality + 1)
			KEY_V:
				var on := DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED if on else DisplayServer.VSYNC_ENABLED)
			KEY_UP, KEY_KP_ADD, KEY_EQUAL: _set_mote_count(mote_count + 500)
			KEY_DOWN, KEY_KP_SUBTRACT, KEY_MINUS: _set_mote_count(mote_count - 500)
			KEY_F, KEY_F11:
				var w := get_window()
				w.mode = Window.MODE_WINDOWED if w.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
			KEY_ESCAPE: get_tree().quit()


# ---------- Test automatique ----------

func _start_test() -> void:
	if testing:
		return
	result_panel.visible = false
	saved_count = mote_count
	saved_quality = quality
	testing = true
	test_results.clear()
	test_index = -1
	_next_level()


func _next_level() -> void:
	test_index += 1
	if test_index >= TEST_LEVELS.size():
		_finish_test()
		return
	_set_quality(TEST_LEVELS[test_index][0])
	_set_mote_count(TEST_LEVELS[test_index][1])
	test_time = 0.0
	test_frames = 0
	test_sum = 0.0
	test_worst = 0.0


func _test_step(delta: float) -> void:
	test_time += delta
	if test_time > TEST_WARMUP:
		test_frames += 1
		test_sum += delta
		test_worst = max(test_worst, delta)
	status_label.text = "Test en cours : palier %d sur %d  (qualité %s, %d lucioles)" % [test_index + 1, TEST_LEVELS.size(), QUALITIES[quality].name, mote_count]
	if test_time >= TEST_STEP_TIME:
		var avg: float = test_frames / max(test_sum, 0.0001)
		var low: float = 1.0 / max(test_worst, 0.0001)
		test_results.append([TEST_LEVELS[test_index][0], TEST_LEVELS[test_index][1], avg, low])
		_next_level()


func _verdict(avg: float, low: float) -> String:
	if avg >= 55.0 and low >= 40.0:
		return "fluide"
	if avg >= 40.0:
		return "correct"
	return "saccadé"


func _finish_test() -> void:
	testing = false
	status_label.text = ""
	_set_mote_count(saved_count)
	var lines := ["RÉSULTAT DU TEST", ""]
	var best := -1
	for r in test_results:
		var v := _verdict(r[2], r[3])
		lines.append("%-8s %5d lucioles :  %3d images/s  (pire %3d)  →  %s" % [QUALITIES[r[0]].name, r[1], round(r[2]), round(r[3]), v])
		# Ordre de beauté : Haute, Moyenne, Légère, Économe, Minimale
		if v == "fluide" and r[1] == 300 and (best == -1 or BEAUTY.find(r[0]) < BEAUTY.find(best)):
			best = r[0]
	lines.append("")
	if best >= 0:
		lines.append("Meilleure qualité fluide : %s." % QUALITIES[best].name)
		_set_quality(best)
	else:
		lines.append("Aucune qualité n'est fluide.")
		_set_quality(saved_quality)
	lines.append(RenderingServer.get_video_adapter_name())
	lines.append("")
	lines.append("Touchez ce panneau pour le fermer.")
	result_label.text = "\n".join(lines)
	print("\n".join(lines))
	result_panel.visible = true
	_center_result()


# ---------- Animation ----------

func _process(delta: float) -> void:
	t += delta
	frame_times.append(delta)
	if frame_times.size() > 300:
		frame_times.pop_front()

	for layer in mountain_layers:
		var node: Node2D = layer.node
		node.position.x = -fmod(t * layer.speed * (screen.y / 720.0), layer.width)

	var bscale := screen.y / 720.0
	var bx := screen.x * 0.34 + sin(t * 0.12) * screen.x * 0.04
	var by := horizon + (screen.y - horizon) * 0.52 + sin(t * 1.3) * 4.0 * bscale
	boat.position = Vector2(bx, by)
	boat.rotation = sin(t * 1.05) * 0.055 + sin(t * 2.7) * 0.015
	boat.scale = Vector2(bscale, bscale)
	boat_reflection.position = Vector2(bx, by + 46.0 * bscale)
	boat_reflection.rotation = -boat.rotation
	boat_reflection.scale = Vector2(bscale, -bscale * 0.75)
	lantern.modulate.a = 0.75 + 0.25 * sin(t * 9.0) * sin(t * 3.3)

	_shooting_star(delta)

	if testing:
		_test_step(delta)

	hud_timer -= delta
	if hud_timer <= 0.0:
		hud_timer = 0.25
		_update_hud()


func _shooting_star(delta: float) -> void:
	if star_life < 0.0:
		star_timer -= delta
		if star_timer <= 0.0:
			star_life = 0.0
			star_from = Vector2(randf_range(0.1, 0.8) * screen.x, randf_range(0.05, 0.3) * horizon)
			star_dir = Vector2(randf_range(0.6, 1.0), randf_range(0.25, 0.45)).normalized() * screen.x * 0.5
			shooting_star.visible = true
		return
	star_life += delta / 0.9
	if star_life >= 1.0:
		star_life = -1.0
		star_timer = randf_range(3.0, 8.0)
		shooting_star.visible = false
		return
	var head := star_from + star_dir * star_life
	var tail: Vector2 = star_from + star_dir * max(star_life - 0.25, 0.0)
	shooting_star.points = PackedVector2Array([tail, head])
	shooting_star.modulate.a = sin(star_life * PI)


func _update_hud() -> void:
	var n := frame_times.size()
	if n == 0:
		return
	var sum := 0.0
	var worst := 0.0
	var recent := 0.0
	var rn := 0
	for i in n:
		sum += frame_times[i]
		worst = max(worst, frame_times[i])
		if i >= n - 30:
			recent += frame_times[i]
			rn += 1
	var fps: float = rn / max(recent, 0.0001)
	var avg: float = n / max(sum, 0.0001)
	var low: float = 1.0 / max(worst, 0.0001)
	fps_label.text = "%d images/s" % round(fps)
	var c := Color(0.45, 1.0, 0.55)
	if fps < 30.0:
		c = Color(1.0, 0.40, 0.35)
	elif fps < 55.0:
		c = Color(1.0, 0.85, 0.35)
	fps_label.add_theme_color_override("font_color", c)
	var vs := get_viewport().get_visible_rect().size
	var ws := DisplayServer.window_get_size()
	info_label.text = "Moyenne : %d · Pire image : %d\nLucioles : %d · Qualité : %s (%d×%d)\nÉcran : %d×%d · OpenGL (mode compatible)\n%s" % [
		round(avg), round(low), mote_count, QUALITIES[quality].name, sv.size.x, sv.size.y, ws.x, ws.y, RenderingServer.get_video_adapter_name()]
