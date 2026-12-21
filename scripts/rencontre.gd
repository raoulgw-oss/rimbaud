extends Control
## Une rencontre : un portrait, un récit court, et un ou deux choix.
## Sert à la quête « Le commis de Bardey » (Rimbaud, novembre 1880).

var portrait_chemin := ""
var titre := ""
var texte := ""
var choix: Array = []      # [[libellé, Callable], ...]

## À pied dans un port en 3D (Gwendal, 21 déc. 17 h 42) : la rencontre se dit dans un bandeau
## bleu en bas de l'écran, comme au comptoir. On peut toujours marcher.
static var en_bandeau := false
## Vrai pour les rencontres ouvertes parce qu'on s'est approché de quelqu'un :
## elles s'effacent quand on s'éloigne (scripts/port3d.gd).
static var ouverte_en_approchant := false
var bandeau := false
var de_proximite := false


func _init() -> void:
	bandeau = en_bandeau
	de_proximite = ouverte_en_approchant


func _ready() -> void:
	if bandeau:
		_en_bandeau()
		return
	size = Vector2(1280, 720)   # écran du jeu (parent : CanvasLayer, pas d'ancres)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var fond := ColorRect.new()
	fond.color = Color(0.08, 0.05, 0.02, 0.0)
	fond.size = size
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fond)
	create_tween().tween_property(fond, "color:a", 0.6, 0.6)
	var p := PanelContainer.new()
	var st := Style.parchemin(14, 0.98)
	st.content_margin_left = 28
	st.content_margin_right = 32
	st.content_margin_top = 24
	st.content_margin_bottom = 24
	p.add_theme_stylebox_override("panel", st)
	add_child(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 26)
	p.add_child(h)
	# Le portrait peint par Codex, ou une silhouette en attendant
	var cadre := PanelContainer.new()
	var sc := Style.parchemin_uni(4, 1.0)
	sc.bg_color = Color(0.30, 0.20, 0.12)
	cadre.add_theme_stylebox_override("panel", sc)
	cadre.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(cadre)
	if portrait_chemin != "" and ResourceLoader.exists(portrait_chemin):
		var tr := TextureRect.new()
		tr.texture = load(portrait_chemin)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.custom_minimum_size = Vector2(192, 240)
		cadre.add_child(tr)
	else:
		var sil := Control.new()
		sil.custom_minimum_size = Vector2(192, 240)
		sil.draw.connect(func():
			sil.draw_rect(Rect2(Vector2.ZERO, sil.custom_minimum_size), Color(0.78, 0.66, 0.46))
			var c := Color(0.25, 0.17, 0.10, 0.85)
			sil.draw_circle(Vector2(96, 92), 38, c)
			sil.draw_colored_polygon(PackedVector2Array([Vector2(30, 240), Vector2(50, 160), Vector2(96, 138), Vector2(142, 160), Vector2(162, 240)]), c))
		cadre.add_child(sil)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	vb.custom_minimum_size = Vector2(620, 0)
	h.add_child(vb)
	vb.add_child(Style.label(titre, 28, true))
	var l := Style.label(texte, 20, false, Style.ENCRE)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(620, 0)
	vb.add_child(l)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 16)
	vb.add_child(hb)
	for c in choix:
		var b := Style.bouton(c[0], 18 if choix.size() >= 3 else 20, "action" if c == choix[0] else "secondaire")
		var action: Callable = c[1]
		b.pressed.connect(func():
			queue_free()
			action.call())
		hb.add_child(b)
	p.modulate.a = 0.0
	await get_tree().process_frame
	p.reset_size()
	p.position = (size - p.size) * 0.5
	create_tween().tween_property(p, "modulate:a", 1.0, 0.5)


func _en_bandeau() -> void:
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var p := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color("172528ee")
	st.set_corner_radius_all(9)
	st.border_color = Color(Style.OR, 0.35)
	st.set_border_width_all(1)
	st.content_margin_left = 16
	st.content_margin_right = 22
	st.content_margin_top = 12
	st.content_margin_bottom = 12
	p.add_theme_stylebox_override("panel", st)
	add_child(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	p.add_child(h)
	# Le portrait en petit, dans un filet doré
	if portrait_chemin != "" and ResourceLoader.exists(portrait_chemin):
		var cadre := PanelContainer.new()
		var sc := StyleBoxFlat.new()
		sc.bg_color = Color(Style.OR, 0.55)
		sc.set_content_margin_all(2)
		sc.set_corner_radius_all(4)
		cadre.add_theme_stylebox_override("panel", sc)
		cadre.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		var tr := TextureRect.new()
		tr.texture = load(portrait_chemin)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.custom_minimum_size = Vector2(88, 110)
		cadre.add_child(tr)
		h.add_child(cadre)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	h.add_child(vb)
	var t := Label.new()
	t.text = titre
	t.add_theme_font_override("font", Style.police_titre())
	t.add_theme_font_size_override("font_size", 20)
	t.add_theme_color_override("font_color", Style.OR)
	vb.add_child(t)
	var l := Label.new()
	l.text = texte.replace("\n\n", "\n")   # plus serré dans le bandeau
	l.add_theme_font_override("font", Style.police_texte())
	l.add_theme_font_size_override("font_size", 17)
	l.add_theme_color_override("font_color", Color("fff0d3"))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(900 if portrait_chemin != "" else 1000, 0)
	vb.add_child(l)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	hb.alignment = BoxContainer.ALIGNMENT_END
	vb.add_child(hb)
	for c in choix:
		var b := Style.bouton(c[0], 16, "lot")
		b.custom_minimum_size = Vector2(96, 36)
		var action: Callable = c[1]
		b.pressed.connect(func():
			queue_free()
			action.call())
		hb.add_child(b)
	p.modulate.a = 0.0
	await get_tree().process_frame
	p.reset_size()
	p.position = Vector2(roundf((size.x - p.size.x) * 0.5), size.y - p.size.y - 22)
	create_tween().tween_property(p, "modulate:a", 1.0, 0.25)
