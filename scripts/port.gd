extends Node2D
## Le port : un tableau vu depuis la mer. Le boutre arrive tout seul au quai.

signal depart

const Oiseaux := preload("res://scripts/oiseaux.gd")

var port_id := "aden"
var boutre: Sprite2D
var boutre_cible := Vector2(503, 576)
var t := 0.0
var etat := "arrive"   # arrive, a_quai, part
var anim := 0.0
var bouton_mer: Button
var lueur_quai: Sprite2D
var titre: Label
var jeu: Node


func construire(id: String) -> void:
	port_id = id
	for c in get_children():
		c.queue_free()
	if id == "aden":
		_aden()
	else:
		_zeila()
	_interface()
	arriver()


func _img(chemin: String, pos: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(chemin)
	s.centered = false
	s.position = pos
	add_child(s)
	return s


func _aden() -> void:
	# Ordre et positions donnés par Codex (COORDINATION.md)
	_img("res://art/ciel.png", Vector2(0, 0))
	_img("res://art/eau.png", Vector2(0, 292))
	var reflets := ColorRect.new()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/scintillement.gdshader")
	reflets.material = m
	reflets.position = Vector2(60, 294)
	reflets.size = Vector2(250, 330)
	reflets.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(reflets)
	var o := Oiseaux.new()
	add_child(o)
	_img("res://art/cote.png", Vector2(245, 49))
	_img("res://art/ville.png", Vector2(540, 146))
	_img("res://art/quai.png", Vector2(656, 318))
	boutre_cible = Vector2(503, 576)
	_boutre()


func _zeila() -> void:
	# Esquisse en attendant le décor peint de Zeila : midi, ville basse et blanche, bancs de sable.
	var ciel := TextureRect.new()
	var g := Gradient.new()
	g.set_color(0, Color(0.48, 0.70, 0.90))
	g.set_color(1, Color(0.93, 0.93, 0.88))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 8
	gt.height = 128
	ciel.texture = gt
	ciel.size = Vector2(1280, 300)
	ciel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ciel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ciel)
	var mer := TextureRect.new()
	var g2 := Gradient.new()
	g2.set_color(0, Color(0.42, 0.80, 0.78))
	g2.add_point(0.35, Color(0.22, 0.58, 0.68))
	g2.set_color(g2.get_point_count() - 1, Color(0.07, 0.30, 0.48))
	var gt2 := GradientTexture2D.new()
	gt2.gradient = g2
	gt2.fill_to = Vector2(0, 1)
	gt2.width = 8
	gt2.height = 128
	mer.texture = gt2
	mer.position = Vector2(0, 300)
	mer.size = Vector2(1280, 420)
	mer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(mer)
	var reflets := ColorRect.new()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/scintillement.gdshader")
	m.set_shader_parameter("teinte", Color(1, 1, 0.95))
	reflets.material = m
	reflets.position = Vector2(300, 300)
	reflets.size = Vector2(700, 300)
	reflets.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(reflets)
	var o := Oiseaux.new()
	o.couleur = Color(0.25, 0.25, 0.28, 0.7)
	add_child(o)
	var dessin := Node2D.new()
	dessin.draw.connect(_dessiner_zeila.bind(dessin))
	add_child(dessin)
	var beden := _img("res://art/navires/beden.png", Vector2(0, 0))
	beden.centered = true
	beden.scale = Vector2(0.55, 0.55)
	beden.position = Vector2(1010, 352)
	beden.flip_h = true
	var note := Style.label("Zeila : esquisse, en attendant le décor peint", 15, false, Color(Style.ENCRE, 0.7))
	note.position = Vector2(20, 690)
	add_child(note)
	boutre_cible = Vector2(470, 560)
	_boutre()


func _dessiner_zeila(n: Node2D) -> void:
	# Bancs de sable
	n.draw_colored_polygon(PackedVector2Array([Vector2(380, 302), Vector2(1280, 296), Vector2(1280, 345), Vector2(900, 352), Vector2(520, 330)]), Color(0.93, 0.86, 0.68))
	n.draw_colored_polygon(PackedVector2Array([Vector2(120, 330), Vector2(330, 324), Vector2(380, 334), Vector2(160, 340)]), Color(0.90, 0.84, 0.68, 0.9))
	# Maisons basses et blanches
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var x := 560.0
	while x < 1260.0:
		var w := rng.randf_range(34, 70)
		var h := rng.randf_range(18, 40)
		var base := 312.0 + rng.randf_range(-3, 3)
		n.draw_rect(Rect2(x, base - h, w, h), Color(0.97, 0.96, 0.92))
		n.draw_rect(Rect2(x + w * 0.72, base - h, w * 0.28, h), Color(0.82, 0.80, 0.74))
		for k in int(w / 16):
			n.draw_rect(Rect2(x + 6 + k * 14, base - h * 0.6, 4, 7), Color(0.35, 0.28, 0.22))
		x += w + rng.randf_range(2, 14)
	# Minaret et mosquée
	n.draw_rect(Rect2(820, 238, 18, 74), Color(0.97, 0.96, 0.92))
	n.draw_rect(Rect2(832, 238, 6, 74), Color(0.82, 0.80, 0.74))
	n.draw_colored_polygon(PackedVector2Array([Vector2(816, 240), Vector2(842, 240), Vector2(829, 222)]), Color(0.90, 0.88, 0.82))
	n.draw_circle(Vector2(890, 284), 22, Color(0.95, 0.94, 0.90))
	n.draw_rect(Rect2(860, 284, 60, 28), Color(0.97, 0.96, 0.92))
	# Palmiers
	for px in [600.0, 760.0, 1120.0, 1200.0]:
		var base := Vector2(px, 312)
		var top := base + Vector2(8, -58)
		n.draw_polyline(PackedVector2Array([base, base.lerp(top, 0.5) + Vector2(-3, 0), top]), Color(0.45, 0.33, 0.20), 4.0)
		for a in [-150.0, -110.0, -70.0, -30.0, 10.0, 170.0]:
			var d := Vector2.from_angle(deg_to_rad(a))
			n.draw_polyline(PackedVector2Array([top, top + d * 18 + Vector2(0, -4), top + d * 32 + Vector2(0, 6)]), Color(0.22, 0.42, 0.20), 4.0)


func _boutre() -> void:
	boutre = Sprite2D.new()
	boutre.texture = load("res://art/navires/sambouk.png")
	boutre.position = Vector2(-220, boutre_cible.y)
	add_child(boutre)


func _interface() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 5
	add_child(hud)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Style.parchemin(8))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	titre = Style.label(Geo.PORTS[port_id].nom.to_upper(), 34, true)
	p.add_child(titre)
	p.position = Vector2(560, 16) if port_id == "zeila" else Vector2(1020, 16)
	hud.add_child(p)
	# Les lieux où l'on peut cliquer : étiquette à l'encre et lueur dorée
	lueur_quai = Sprite2D.new()
	lueur_quai.texture = Style.lueur()
	lueur_quai.modulate = Color(Style.OR, 0.0)
	lueur_quai.scale = Vector2(5.5, 2.0)
	hud.add_child(lueur_quai)
	bouton_mer = Style.bouton("⚓  Le quai : prendre la mer", 22)
	bouton_mer.pressed.connect(prendre_la_mer)
	bouton_mer.visible = false
	hud.add_child(bouton_mer)
	var marche := Style.bouton("Le marché (version 1.0)", 18)
	marche.disabled = true
	hud.add_child(marche)
	if port_id == "aden":
		bouton_mer.position = Vector2(760, 418)
		lueur_quai.position = Vector2(900, 440)
		marche.position = Vector2(930, 270)
	else:
		bouton_mer.position = Vector2(700, 378)
		lueur_quai.position = Vector2(840, 400)
		marche.position = Vector2(620, 200)


func arriver() -> void:
	etat = "arrive"
	anim = 0.0
	boutre.flip_h = false
	boutre.position.x = -220


func prendre_la_mer() -> void:
	if etat != "a_quai":
		return
	etat = "part"
	anim = 0.0
	boutre.flip_h = true
	bouton_mer.visible = false


func _process(delta: float) -> void:
	t += delta
	if boutre == null:
		return
	var y := boutre_cible.y + sin(t * 1.4) * 3.0
	boutre.rotation = sin(t * 1.1) * 0.02
	match etat:
		"arrive":
			anim = minf(1.0, anim + delta / 4.0)
			var k := 1.0 - pow(1.0 - anim, 3.0)
			boutre.position = Vector2(lerpf(-220, boutre_cible.x, k), y)
			if anim >= 1.0:
				etat = "a_quai"
				bouton_mer.visible = true
		"a_quai":
			boutre.position = Vector2(boutre_cible.x, y)
			lueur_quai.modulate.a = 0.35 + 0.15 * sin(t * 2.5)
		"part":
			anim = minf(1.0, anim + delta / 2.5)
			var k := anim * anim
			boutre.position = Vector2(lerpf(boutre_cible.x, -260, k), y)
			lueur_quai.modulate.a = 0.0
			if anim >= 1.0:
				etat = "parti"
				depart.emit()
