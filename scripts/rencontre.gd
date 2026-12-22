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
var bandeau := true      # Gwendal (18 h 02) : le bandeau bleu dans tout le jeu
var marche_libre := false  # à pied en 3D : on peut marcher pendant la rencontre
var de_proximite := false
var _boutons: Array = []


func _unhandled_key_input(e: InputEvent) -> void:
	# Les touches 1, 2, 3 choisissent (bandeau B)
	if bandeau and e is InputEventKey and e.pressed and not e.echo:
		var k: int = e.keycode - KEY_1
		if k >= 0 and k < _boutons.size():
			get_viewport().set_input_as_handled()
			_boutons[k].pressed.emit()


func _init() -> void:
	marche_libre = en_bandeau
	de_proximite = ouverte_en_approchant


static var derniere_ms := 0   # quand une rencontre s'est ouverte pour la dernière fois (rappel « À faire »)


func _ready() -> void:
	derniere_ms = Time.get_ticks_msec()
	Journal.rencontre(titre)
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
		var libelle: String = c[0]
		b.pressed.connect(func():
			Journal.choix(titre, libelle)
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
	# Ailleurs (carte, ports peints), la rencontre garde la main : on voile un peu l'écran
	mouse_filter = Control.MOUSE_FILTER_IGNORE if marche_libre else Control.MOUSE_FILTER_STOP
	if not marche_libre:
		var voile := ColorRect.new()
		voile.color = Color(0.05, 0.03, 0.02, 0.0)
		voile.size = size
		voile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(voile)
		create_tween().tween_property(voile, "color:a", 0.35, 0.3)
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
	var l := RichTextLabel.new()
	l.bbcode_enabled = true
	l.fit_content = true
	l.scroll_active = false
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.text = marquer(texte.replace("\n\n", "\n"))   # plus serré dans le bandeau
	l.add_theme_font_override("normal_font", Style.police_texte())
	l.add_theme_font_override("bold_font", Style.police_titre())
	l.add_theme_font_size_override("normal_font_size", 17)
	l.add_theme_font_size_override("bold_font_size", 17)
	l.add_theme_color_override("default_color", Color("fff0d3"))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(900 if portrait_chemin != "" else 1000, 0)
	vb.add_child(l)
	# Les choix : sous le texte au centre (A), en colonne à droite avec leur touche (B), à droite (C)
	var boite: BoxContainer
	if Style.modele_bandeau == "B":
		boite = VBoxContainer.new()
		boite.alignment = BoxContainer.ALIGNMENT_CENTER
		boite.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var filet := ColorRect.new()
		filet.color = Color(Style.OR, 0.22)
		filet.custom_minimum_size = Vector2(1, 0)
		h.add_child(filet)
		h.add_child(boite)
		l.custom_minimum_size.x -= 230
	else:
		boite = HBoxContainer.new()
		boite.alignment = BoxContainer.ALIGNMENT_CENTER if Style.modele_bandeau == "A" else BoxContainer.ALIGNMENT_END
		vb.add_child(boite)
	boite.add_theme_constant_override("separation", 6 if Style.modele_bandeau == "B" else 14)
	var i := 0
	for c in choix:
		i += 1
		var b := Style.bouton_bandeau(c[0], i == 1, 17, i if Style.modele_bandeau == "B" else 0)
		var action: Callable = c[1]
		var libelle: String = c[0]
		b.pressed.connect(func():
			Journal.choix(titre, libelle)
			queue_free()
			action.call())
		boite.add_child(b)
		_boutons.append(b)
	p.modulate.a = 0.0
	await get_tree().process_frame
	p.reset_size()
	p.position = Vector2(roundf((size.x - p.size.x) * 0.5), size.y - p.size.y - 22)
	create_tween().tween_property(p, "modulate:a", 1.0, 0.25)


## Gwendal (21 déc., 17 h 52) : dans le bandeau, ce qui compte pour la quête ressort en rouge :
## les lieux où aller, les quantités, les primes et les dates. [[…]] marque un mot à la main.
const ROUGE_BANDEAU := "#ff7a5c"
const NOMBRES := "\\d+|un|une|deux|trois|quatre|cinq|six|sept|huit|neuf|dix|douze|quinze|vingt|trente|cinquante|cent"
const CHOSES := "thalers?|ballots?|sacs?|moutons?|jours?|chameaux|peaux|balles|caisses"
static var _motifs: Array = []


static func marquer(t: String) -> String:
	t = t.replace("[", "[lb]").replace("[lb][lb]", "\u0001").replace("]]", "\u0002")
	if _motifs.is_empty():
		for m in ["\\b(?:%s)\\s+(?:%s)\\b" % [NOMBRES, CHOSES],
				"\\b\\d{1,2}(?:er)?\\s+(?:novembre|décembre)\\b",
				"\\b(?:Zeila|Tadjourah|Berbera|Harar|Résidence)\\b"]:
			var r := RegEx.new()
			r.compile(m)
			_motifs.append(r)
	for r in _motifs:
		t = r.sub(t, "\u0001$0\u0002", true)
	# Pas de rouge dans le rouge (un nombre dans un passage déjà marqué)
	var sortie := ""
	var niveau := 0
	for c in t:
		if c == "\u0001":
			if niveau == 0:
				sortie += "[b][color=%s]" % ROUGE_BANDEAU
			niveau += 1
		elif c == "\u0002":
			niveau = maxi(niveau - 1, 0)
			if niveau == 0:
				sortie += "[/color][/b]"
		else:
			sortie += c
	return sortie
