extends Node2D
## La carte marine : on tient la barre d'Aden à Zeila, vue de dessus.

signal arrivee(port_id: String)

const BoutreCarte := preload("res://scripts/boutre_carte.gd")
const Boussole := preload("res://scripts/boussole.gd")

var jeu: Node   # le jeu, qui tient le temps et le vent
var boutre: Node2D
var sillage: Line2D
var route: Node2D
var route_label: Label
var message: Label
var message_panel: PanelContainer
var boussole: Control
var bouton_rapide: Button
var risees: Array[Sprite2D] = []
var nuages: Array[Sprite2D] = []
var lueur_tex: GradientTexture2D

var pos := Vector2.ZERO
var cap := 225.0
var cap_vise := 225.0
var cible := Vector2.INF
var vitesse := 0.0
var reprise := 1.0
var cote_vent := 0.0
var port_quitte := ""
var a_quitte_port := false
var arrive := false
var sillage_timer := 0.0
var autopilote_dest := ""
var bord := 1.0
var bord_timer := 0.0


func _ready() -> void:
	lueur_tex = Style.lueur()
	_dessiner_carte()
	_creer_vie()
	route = Node2D.new()
	route.draw.connect(_dessiner_route)
	add_child(route)
	sillage = Line2D.new()
	sillage.width = 7.0
	var wc := Curve.new()
	wc.add_point(Vector2(0, 0.1))
	wc.add_point(Vector2(1, 1))
	sillage.width_curve = wc
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0))
	g.set_color(1, Color(1, 1, 1, 0.55))
	sillage.gradient = g
	sillage.joint_mode = Line2D.LINE_JOINT_ROUND
	add_child(sillage)
	boutre = BoutreCarte.new()
	add_child(boutre)
	_creer_interface()


# ---------- Le dessin de la carte (fait une seule fois) ----------

func _bruit(couleurs: Array, freq: float, taille: int = 256) -> NoiseTexture2D:
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = freq
	n.fractal_octaves = 4
	var t := NoiseTexture2D.new()
	t.width = taille
	t.height = taille
	t.seamless = true
	t.noise = n
	var g := Gradient.new()
	g.set_color(0, couleurs[0])
	g.set_color(1, couleurs[1])
	t.color_ramp = g
	return t


func _dessiner_carte() -> void:
	var mer := TextureRect.new()
	mer.texture = _bruit([Color(0.09, 0.25, 0.40), Color(0.16, 0.36, 0.50)], 0.012, 512)
	mer.stretch_mode = TextureRect.STRETCH_TILE
	mer.size = Geo.TAILLE
	mer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(mer)
	# Hauts-fonds et bords de côte, en turquoise
	for hf in Geo.HAUTS_FONDS:
		var sp := Sprite2D.new()
		sp.texture = lueur_tex
		sp.position = Geo.px(hf.lat, hf.lon)
		sp.scale = Vector2.ONE * hf.r / 22.0
		sp.modulate = Color(0.35, 0.80, 0.78, 0.85)
		add_child(sp)
	for cote in [Geo.COTE_ARABIE, Geo.COTE_AFRIQUE]:
		for w in [[34.0, 0.30], [16.0, 0.45]]:
			var l := Line2D.new()
			l.points = Geo.ligne(cote)
			l.width = w[0]
			l.default_color = Color(0.36, 0.78, 0.76, w[1])
			l.joint_mode = Line2D.LINE_JOINT_ROUND
			add_child(l)
	# Grille des latitudes et longitudes
	var grille := Node2D.new()
	grille.draw.connect(func():
		var c := Color(Style.ENCRE, 0.16)
		for lon in [43, 44, 45, 46]:
			var x := Geo.px(12, lon).x
			grille.draw_dashed_line(Vector2(x, 0), Vector2(x, 720), c, 1.0, 6.0)
		for lat in [11, 12, 13]:
			var y := Geo.px(lat, 44).y
			grille.draw_dashed_line(Vector2(0, y), Vector2(1280, y), c, 1.0, 6.0))
	add_child(grille)
	# Les terres
	var sable := _bruit([Color(0.74, 0.60, 0.40), Color(0.88, 0.76, 0.55)], 0.02, 256)
	for poly in Geo.terres():
		var p := Polygon2D.new()
		p.polygon = poly
		p.texture = sable
		p.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		add_child(p)
		var l := Line2D.new()
		l.points = poly
		l.width = 2.5
		l.default_color = Color(0.36, 0.22, 0.10, 0.9)
		add_child(l)
	for ile in Geo.ILES:
		var c := Node2D.new()
		c.position = Geo.px(ile.lat, ile.lon)
		var r: float = ile.r
		c.draw.connect(func():
			c.draw_circle(Vector2.ZERO, r + 5, Color(0.36, 0.78, 0.76, 0.45))
			c.draw_circle(Vector2.ZERO, r, Color(0.84, 0.72, 0.50))
			c.draw_arc(Vector2.ZERO, r, 0, TAU, 20, Color(0.36, 0.22, 0.10, 0.9), 1.5))
		add_child(c)
	# Montagnes du Yémen et de Harar, en hachures légères
	var relief := Node2D.new()
	relief.draw.connect(_dessiner_relief.bind(relief))
	add_child(relief)
	# Noms des lieux
	for e in Geo.ETIQUETTES:
		var l := Style.label(e.texte, e.taille, true, Color(0.14, 0.24, 0.36, 0.75) if e.get("eau", false) else Color(Style.ENCRE, 0.8))
		l.position = Geo.px(e.lat, e.lon)
		add_child(l)
		l.reset_size()
		l.position -= l.size * 0.5
	for id in Geo.PORTS:
		var pinfo: Dictionary = Geo.PORTS[id]
		var p := Geo.px(pinfo.lat, pinfo.lon)
		var glow := Sprite2D.new()
		glow.texture = lueur_tex
		glow.position = p
		glow.scale = Vector2(1.6, 1.6)
		glow.modulate = Color(Style.OR, 0.9)
		glow.name = "lueur_" + id
		add_child(glow)
		var ancre := Node2D.new()
		ancre.position = p
		ancre.draw.connect(func():
			ancre.draw_circle(Vector2.ZERO, 7, Style.PARCHEMIN)
			ancre.draw_arc(Vector2.ZERO, 7, 0, TAU, 20, Style.ENCRE, 2.0)
			ancre.draw_line(Vector2(0, -4), Vector2(0, 4), Style.ENCRE, 2.0)
			ancre.draw_arc(Vector2(0, 0), 4, 0.3, PI - 0.3, 8, Style.ENCRE, 1.5))
		add_child(ancre)
		var l := Style.label(pinfo.nom, 26, true)
		var panneau := PanelContainer.new()
		var st := Style.parchemin(6, 0.9)
		st.content_margin_top = 2
		st.content_margin_bottom = 2
		st.content_margin_left = 8
		st.content_margin_right = 8
		panneau.add_theme_stylebox_override("panel", st)
		panneau.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panneau.add_child(l)
		panneau.position = p + pinfo.etiquette
		add_child(panneau)
	# Cartouche
	var cart := PanelContainer.new()
	cart.add_theme_stylebox_override("panel", Style.parchemin(8, 0.9))
	cart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vb := VBoxContainer.new()
	vb.add_child(Style.label("Carte du golfe d'Aden", 20, true))
	vb.add_child(Style.label("relevée en 1880", 14, false, Style.ENCRE_DOUCE))
	cart.add_child(vb)
	add_child(cart)
	cart.reset_size()
	cart.position = Vector2(1280 - cart.size.x - 14, 14)
	# Cadre
	var cadre := Node2D.new()
	cadre.draw.connect(func():
		cadre.draw_rect(Rect2(4, 4, 1272, 712), Style.ENCRE_DOUCE, false, 3.0)
		cadre.draw_rect(Rect2(10, 10, 1260, 700), Color(Style.ENCRE_DOUCE, 0.6), false, 1.0))
	add_child(cadre)


func _dessiner_relief(n: Node2D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := Color(0.45, 0.32, 0.18, 0.45)
	var zones := [[Vector2(560, 20), Vector2(760, 90)], [Vector2(780, 10), Vector2(1270, 60)], [Vector2(20, 640), Vector2(380, 710)], [Vector2(20, 560), Vector2(160, 640)]]
	for z in zones:
		for i in 26:
			var p := Vector2(rng.randf_range(z[0].x, z[1].x), rng.randf_range(z[0].y, z[1].y))
			if not Geo.est_sur_terre(p) or not Geo.est_sur_terre(p + Vector2(0, 22)):
				continue
			var w := rng.randf_range(10, 18)
			n.draw_polyline(PackedVector2Array([p + Vector2(-w, 6), p + Vector2(0, -6), p + Vector2(w, 6)]), c, 1.6)


# ---------- La vie sur l'eau (petites zones) ----------

func _creer_vie() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 3:
		var n := Sprite2D.new()
		n.texture = lueur_tex
		n.scale = Vector2(rng.randf_range(4.0, 6.0), rng.randf_range(2.5, 3.5))
		n.modulate = Color(0.05, 0.08, 0.15, 0.16)
		n.position = Vector2(rng.randf_range(0, 1280), rng.randf_range(100, 620))
		add_child(n)
		nuages.append(n)
	for i in 40:
		var r := Sprite2D.new()
		r.texture = lueur_tex
		r.scale = Vector2(0.55, 0.06)
		r.modulate = Color(1, 1, 1, 0)
		r.set_meta("vie", rng.randf())
		r.position = Vector2(rng.randf_range(0, 1280), rng.randf_range(0, 720))
		add_child(r)
		risees.append(r)


func _animer_vie(dt: float, vent: float) -> void:
	var d := Boussole.dir(vent + 180.0)
	for n in nuages:
		n.position += d * dt * 4.0
		n.position.x = fposmod(n.position.x + 200, 1680) - 200
		n.position.y = fposmod(n.position.y + 200, 1120) - 200
	for r in risees:
		var v: float = r.get_meta("vie") + dt * 0.25
		if v >= 1.0:
			v = 0.0
			for essai in 6:
				r.position = Vector2(randf_range(20, 1260), randf_range(20, 700))
				if not Geo.est_sur_terre(r.position):
					break
		r.set_meta("vie", v)
		r.position += d * dt * 14.0
		r.rotation = d.angle()
		r.modulate.a = sin(v * PI) * 0.45 * (0.0 if Geo.est_sur_terre(r.position) else 1.0)


# ---------- Interface ----------

func _creer_interface() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 5
	add_child(hud)
	boussole = Boussole.new()
	boussole.position = Vector2(14, 720 - 202)
	hud.add_child(boussole)
	message = Style.label("", 20, true)
	var mp := PanelContainer.new()
	mp.add_theme_stylebox_override("panel", Style.parchemin(8))
	mp.add_child(message)
	message_panel = mp
	mp.visible = false
	mp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(mp)
	route_label = Style.label("", 17, true)
	var rp := PanelContainer.new()
	var st := Style.parchemin(6, 0.92)
	st.content_margin_top = 3
	st.content_margin_bottom = 3
	rp.add_theme_stylebox_override("panel", st)
	rp.add_child(route_label)
	rp.name = "route"
	rp.visible = false
	rp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rp)
	bouton_rapide = Style.bouton("Temps rapide", 20)
	bouton_rapide.toggle_mode = true
	bouton_rapide.toggled.connect(func(on): jeu.temps_rapide = on)
	bouton_rapide.position = Vector2(1280 - 200, 720 - 120)
	bouton_rapide.custom_minimum_size = Vector2(180, 48)
	hud.add_child(bouton_rapide)
	var aide := Style.label("Cliquez sur la mer pour donner un cap.", 15, false, Color(1, 0.96, 0.88))
	aide.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	aide.add_theme_constant_override("outline_size", 4)
	aide.position = Vector2(200, 690)
	hud.add_child(aide)


func _dire(texte: String) -> void:
	var mp := message_panel
	if message.text == texte and mp.visible == (texte != ""):
		return
	mp.visible = texte != ""
	message.text = texte
	mp.reset_size()
	mp.position = Vector2(640 - mp.size.x * 0.5, 20)


# ---------- Départ, barre et arrivée ----------

func partir_de(port_id: String) -> void:
	var pinfo: Dictionary = Geo.PORTS[port_id]
	pos = Geo.px(pinfo.sortie[0], pinfo.sortie[1])
	var autre := "zeila" if port_id == "aden" else "aden"
	var dest: Dictionary = Geo.PORTS[autre]
	cap = rad_to_deg(Vector2.UP.angle_to(Geo.px(dest.lat, dest.lon) - pos))
	cap = fposmod(cap, 360.0)
	cap_vise = cap
	cible = Vector2.INF
	vitesse = 0.0
	reprise = 1.0
	cote_vent = 0.0
	port_quitte = port_id
	a_quitte_port = false
	arrive = false
	sillage.clear_points()
	_dire("")
	_maj_boutre(0.0)


func _input_carte(p: Vector2) -> void:
	# Un clic près d'un port vise le port lui-même
	for id in Geo.PORTS:
		var pp := Geo.px(Geo.PORTS[id].lat, Geo.PORTS[id].lon)
		if p.distance_to(pp) < 45.0:
			p = pp
	donner_cap_vers(p)


func donner_cap_vers(p: Vector2) -> void:
	cible = p
	cap_vise = fposmod(rad_to_deg(Vector2.UP.angle_to(p - pos)), 360.0)
	route.queue_redraw()


func _unhandled_input(e: InputEvent) -> void:
	if not visible or arrive:
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_input_carte(get_global_mouse_position())
	elif e is InputEventScreenTouch and e.pressed:
		_input_carte(e.position)


static func ecart(a: float, b: float) -> float:
	return wrapf(a - b, -180.0, 180.0)


func avancer(delta_jeu: float, vent: float) -> void:
	if arrive:
		return
	if autopilote_dest != "":
		_autopilote(delta_jeu, vent)
	# La barre tourne le boutre vers le cap voulu
	var d := ecart(cap_vise, cap)
	var pas := Reglages.VIRAGE_DEGRES_SECONDE * delta_jeu
	cap = fposmod(cap + clampf(d, -pas, pas), 360.0)
	# Changement de bord : le vent passe de l'autre côté de la voile
	var cv := ecart(cap, vent)
	var cote := signf(cv)
	if cote_vent != 0.0 and cote != cote_vent and absf(cv) < 170.0:
		reprise = Reglages.PERTE_CHANGEMENT_BORD
	cote_vent = cote
	reprise = minf(1.0, reprise + Reglages.REPRISE_PAR_SECONDE * delta_jeu)
	var rel := Reglages.vitesse_relative(cv)
	var voulu := Reglages.VITESSE_MAX * rel * reprise
	vitesse = move_toward(vitesse, voulu, 6.0 * delta_jeu)
	var suivant := pos + Boussole.dir(cap) * vitesse * delta_jeu
	if Geo.est_sur_terre(suivant):
		vitesse = 0.0
		_dire("La côte ! Changez de cap.")
	else:
		pos = suivant
		if Reglages.zone(cv) == 0:
			_dire("Face au vent : le boutre n'avance plus.")
		elif message.text != "":
			_dire("")
	# Cible atteinte : on garde le cap
	if cible != Vector2.INF and pos.distance_to(cible) < 8.0:
		cible = Vector2.INF
	# Arrivée au port
	for id in Geo.PORTS:
		var pp := Geo.px(Geo.PORTS[id].lat, Geo.PORTS[id].lon)
		var dist := pos.distance_to(pp)
		if id == port_quitte and not a_quitte_port:
			if dist > Reglages.RAYON_ARRIVEE * 2.5:
				a_quitte_port = true
			continue
		if dist < Reglages.RAYON_ARRIVEE:
			arrive = true
			autopilote_dest = ""
			_dire("")
			arrivee.emit(id)
			return
	_maj_boutre(delta_jeu)
	_animer_vie(delta_jeu, vent)
	boussole.vent_de = vent
	boussole.cap = cap
	boussole.cap_vise = cap_vise
	boussole.queue_redraw()
	route.queue_redraw()


func _maj_boutre(delta_jeu: float) -> void:
	boutre.position = pos
	boutre.rotation = deg_to_rad(cap - 90.0)
	var cv := ecart(cap, jeu.vent() if jeu else 70.0)
	boutre.voile_cote = 1.0 if cv > 0 else -1.0
	boutre.voile_molle = Reglages.zone(cv) == 0 or vitesse < 0.3
	boutre.queue_redraw()
	sillage_timer -= delta_jeu
	if sillage_timer <= 0.0 and vitesse > 0.5:
		sillage_timer = 0.35
		sillage.add_point(pos - Boussole.dir(cap) * 26.0)
		if sillage.get_point_count() > 26:
			sillage.remove_point(0)


func _dessiner_route() -> void:
	var rp: PanelContainer = get_node("route")
	if cible == Vector2.INF or arrive:
		rp.visible = false
		return
	var c := Color(Style.ENCRE, 0.85)
	route.draw_dashed_line(pos, cible, c, 2.5, 9.0)
	route.draw_circle(cible, 5, c)
	var vent: float = jeu.vent() if jeu else 70.0
	var rel := Reglages.vitesse_relative(ecart(cap_vise, vent))
	rp.visible = true
	if rel <= 0.0:
		route_label.text = "Face au vent : impossible"
		route_label.add_theme_color_override("font_color", Style.ROUGE)
	else:
		var jours := pos.distance_to(cible) / (Reglages.VITESSE_MAX * rel) / Reglages.SECONDES_PAR_JOUR
		route_label.text = "≈ %s jour%s" % [String.num(snappedf(jours, 0.5)).replace(".", ","), "s" if jours >= 1.5 else ""]
		route_label.add_theme_color_override("font_color", Style.ENCRE)
	rp.reset_size()
	rp.position = cible + Vector2(12, -rp.size.y - 6)
	rp.position.x = clampf(rp.position.x, 10, 1270 - rp.size.x)
	rp.position.y = clampf(rp.position.y, 10, 710 - rp.size.y)


# ---------- Pilote automatique (pour l'essai automatique) ----------

func _autopilote(delta_jeu: float, vent: float) -> void:
	# Cherche le cap qui rapproche le plus vite du port, en évitant la côte.
	var dest: Dictionary = Geo.PORTS[autopilote_dest]
	var p := Geo.px(dest.lat, dest.lon)
	var direct := fposmod(rad_to_deg(Vector2.UP.angle_to(p - pos)), 360.0)
	var meilleur_cap := direct
	var meilleur := -1.0
	var meilleur_meme_bord := -1.0
	var cap_meme_bord := direct
	for i in 72:
		var c := i * 5.0
		var rel := Reglages.vitesse_relative(ecart(c, vent))
		if rel <= 0.0:
			continue
		var devant := pos + Boussole.dir(c) * 45.0
		if Geo.est_sur_terre(devant) or Geo.est_sur_terre(pos + Boussole.dir(c) * 20.0):
			continue
		var vmg := rel * cos(deg_to_rad(ecart(c, direct)))
		# On évite de s'enfermer contre la côte : un bord qui la touche bientôt vaut moins
		if pos.distance_to(p) > 140.0 and Geo.est_sur_terre(pos + Boussole.dir(c) * 130.0):
			vmg *= 0.6
		if vmg > meilleur:
			meilleur = vmg
			meilleur_cap = c
		if signf(ecart(c, vent)) == bord and vmg > meilleur_meme_bord:
			meilleur_meme_bord = vmg
			cap_meme_bord = c
	# On garde le même bord tant qu'il reste presque aussi bon : chaque changement coûte de la vitesse
	if meilleur_meme_bord >= meilleur * 0.8 and meilleur_meme_bord > 0.0:
		cap_vise = cap_meme_bord
	else:
		cap_vise = meilleur_cap
		bord = signf(ecart(meilleur_cap, vent))
	cible = Vector2.INF
