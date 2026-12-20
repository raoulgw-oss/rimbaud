extends Node2D
## La carte marine : on tient la barre d'Aden à Zeila, vue de dessus.

signal arrivee(port_id: String)

const VOILE_GAUCHE := preload("res://art/carte/sambouk_gauche.png")
const VOILE_DROITE := preload("res://art/carte/sambouk_droite.png")
const VOILE_AFFALEE := preload("res://art/carte/sambouk_affalee.png")
const Boussole := preload("res://scripts/boussole.gd")

var jeu: Node   # le jeu, qui tient le temps et le vent
var boutre: Sprite2D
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
var lueurs: Array[Sprite2D] = []
var temps_lueur := 0.0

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
var vignette_label: Label
var vignette_panel: PanelContainer
var mode_auto := ""       # "direct" ou "bords"
var en_vue := false
var port_survole := ""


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
	boutre = Sprite2D.new()
	boutre.texture = VOILE_DROITE
	boutre.offset = Vector2.ZERO
	add_child(boutre)
	_creer_interface()


# ---------- Le dessin de la carte (fait une seule fois) ----------

func _dessiner_carte() -> void:
	# La carte peinte par Codex et ses noms de lieux, réunis une fois en une seule image
	var fond: Image = (load("res://art/carte/fond.png") as Texture2D).get_image()
	var noms: Image = (load("res://art/carte/noms.png") as Texture2D).get_image()
	for im in [fond, noms]:
		if im.is_compressed():
			im.decompress()
	fond.convert(Image.FORMAT_RGBA8)
	noms.convert(Image.FORMAT_RGBA8)
	fond.blend_rect(noms, Rect2i(Vector2i.ZERO, noms.get_size()), Vector2i.ZERO)
	var sp := Sprite2D.new()
	sp.texture = ImageTexture.create_from_image(fond)
	sp.centered = false
	add_child(sp)
	# Les ports : une lueur dorée qui montre qu'on peut viser
	for id in Geo.PORTS:
		var glow := Sprite2D.new()
		glow.texture = lueur_tex
		glow.position = Geo.PORTS[id].repere
		glow.scale = Vector2(1.5, 1.5)
		glow.modulate = Color(Style.OR, 0.55)
		lueurs.append(glow)
		add_child(glow)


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
	boussole.position = Vector2(14, 250)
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
	vignette_label = Style.label("", 19, false)
	vignette_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vignette_label.custom_minimum_size = Vector2(500, 0)
	vignette_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vignette_panel = PanelContainer.new()
	vignette_panel.add_theme_stylebox_override("panel", Style.parchemin(10))
	vignette_panel.add_child(vignette_label)
	vignette_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette_panel.visible = false
	hud.add_child(vignette_panel)
	bouton_rapide = Style.bouton("Temps rapide", 20)
	bouton_rapide.toggle_mode = true
	bouton_rapide.toggled.connect(func(on): jeu.temps_rapide = on)
	bouton_rapide.position = Vector2(1280 - 200, 720 - 120)
	bouton_rapide.custom_minimum_size = Vector2(180, 48)
	hud.add_child(bouton_rapide)
	var aide := Style.label("Cliquez sur un port pour y aller, ou sur la mer pour donner un cap.", 15, false, Color(1, 0.96, 0.88))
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
	mp.position = Vector2(640 - mp.size.x * 0.5, 150)


# ---------- Départ, barre et arrivée ----------

func partir_de(port_id: String) -> void:
	var pinfo: Dictionary = Geo.PORTS[port_id]
	pos = pinfo.sortie
	var autre := "zeila" if port_id == "aden" else "aden"
	var dest: Dictionary = Geo.PORTS[autre]
	cap = rad_to_deg(Vector2.UP.angle_to(dest.mouillage - pos))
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
	autopilote_dest = ""
	mode_auto = ""
	_vignette("Nous quittons %s. Cliquez sur %s : l'équipage y mènera le boutre." % [pinfo.nom, dest.nom])
	_maj_boutre(0.0)


func _input_carte(p: Vector2) -> void:
	# Un clic sur un port : le boutre s'y rend tout seul, en tirant des bords s'il le faut
	for id in Geo.PORTS:
		var pinfo: Dictionary = Geo.PORTS[id]
		if p.distance_to(pinfo.repere) < 50.0 or p.distance_to(pinfo.mouillage) < 50.0:
			if id == port_quitte and not a_quitte_port:
				_vignette("Nous venons de quitter %s. Cliquez sur l'autre port." % pinfo.nom)
				return
			aller_vers(id)
			return
	# Ailleurs sur la mer : on donne un cap à la main
	autopilote_dest = ""
	mode_auto = ""
	donner_cap_vers(p)
	_vignette("Cap donné à la main. Cliquez sur un port pour que l'équipage y mène le boutre.")


func aller_vers(id: String) -> void:
	autopilote_dest = id
	mode_auto = ""
	en_vue = false
	bord_timer = 0.0


static func nom_direction(bearing: float) -> String:
	var noms := ["du nord", "du nord-est", "de l'est", "du sud-est", "du sud", "du sud-ouest", "de l'ouest", "du nord-ouest"]
	return noms[int(fposmod(bearing + 22.5, 360.0) / 45.0) % 8]


func _vignette(texte: String) -> void:
	if vignette_label == null:
		return
	vignette_label.text = texte
	vignette_panel.visible = texte != ""
	vignette_panel.reset_size()
	vignette_panel.position = Vector2(682 - vignette_panel.size.x * 0.5, 14)


func donner_cap_vers(p: Vector2) -> void:
	cible = p
	cap_vise = fposmod(rad_to_deg(Vector2.UP.angle_to(p - pos)), 360.0)
	route.queue_redraw()


func _survol(p: Vector2) -> void:
	# Le curseur dit ce qu'on peut faire : une main sur un port, une croix sur la mer
	var port_vise := ""
	for id in Geo.PORTS:
		var pinfo: Dictionary = Geo.PORTS[id]
		if p.distance_to(pinfo.repere) < 50.0 or p.distance_to(pinfo.mouillage) < 50.0:
			port_vise = id
	var forme := Input.CURSOR_ARROW
	if port_vise != "":
		forme = Input.CURSOR_POINTING_HAND
	elif not Geo.est_sur_terre(p):
		forme = Input.CURSOR_CROSS
	Input.set_default_cursor_shape(forme)
	for i in lueurs.size():
		var id: String = Geo.PORTS.keys()[i]
		lueurs[i].scale = Vector2.ONE * (2.3 if id == port_vise else 1.5)
	if port_vise != port_survole:
		port_survole = port_vise
		if port_vise != "" and not (port_vise == port_quitte and not a_quitte_port):
			_dire("Cliquez pour aller à %s" % Geo.PORTS[port_vise].nom)
		else:
			_dire("")


func _exit_tree() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _unhandled_input(e: InputEvent) -> void:
	if not visible or arrive:
		return
	if e is InputEventMouseMotion:
		_survol(get_global_mouse_position())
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
	var manuel := autopilote_dest == ""
	if Geo.est_sur_terre(suivant):
		vitesse = 0.0
		if manuel:
			_dire("La côte ! Changez de cap.")
	else:
		pos = suivant
		if manuel and Reglages.zone(cv) == 0:
			_dire("Face au vent : le boutre n'avance plus.")
		elif message.text != "":
			_dire("")
	# Cible atteinte : on garde le cap
	if cible != Vector2.INF and pos.distance_to(cible) < 8.0:
		cible = Vector2.INF
	# Arrivée au port
	for id in Geo.PORTS:
		var pp: Vector2 = Geo.PORTS[id].mouillage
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
	boutre.rotation = deg_to_rad(cap)
	var cv := ecart(cap, jeu.vent() if jeu else 80.0)
	if Reglages.zone(cv) == 0 or vitesse < 0.3:
		boutre.texture = VOILE_AFFALEE
	else:
		boutre.texture = VOILE_DROITE if cv > 0 else VOILE_GAUCHE
	temps_lueur += delta_jeu
	for g in lueurs:
		g.modulate.a = 0.45 + 0.15 * sin(temps_lueur * 2.0)
	sillage_timer -= delta_jeu
	if sillage_timer <= 0.0 and vitesse > 0.5:
		sillage_timer = 0.35
		sillage.add_point(pos - Boussole.dir(cap) * 28.0)
		if sillage.get_point_count() > 26:
			sillage.remove_point(0)


func _dessiner_route() -> void:
	var rp: PanelContainer = get_node("route")
	if arrive:
		rp.visible = false
		return
	if autopilote_dest != "":
		var p: Vector2 = Geo.PORTS[autopilote_dest].mouillage
		route.draw_dashed_line(pos, p, Color(Style.ENCRE, 0.7), 2.5, 9.0)
		rp.visible = true
		route_label.text = "≈ %s" % texte_jours(jours_estimes())
		route_label.add_theme_color_override("font_color", Style.ENCRE)
		rp.reset_size()
		rp.position = p + Vector2(14, -rp.size.y - 10)
		rp.position.x = clampf(rp.position.x, 10, 1270 - rp.size.x)
		rp.position.y = clampf(rp.position.y, 10, 710 - rp.size.y)
		return
	if cible == Vector2.INF:
		rp.visible = false
		return
	var c := Color(Style.ENCRE, 0.85)
	route.draw_dashed_line(pos, cible, c, 2.5, 9.0)
	route.draw_circle(cible, 5, c)
	var vent: float = jeu.vent() if jeu else 80.0
	var rel := Reglages.vitesse_relative(ecart(cap_vise, vent))
	rp.visible = true
	if rel <= 0.0:
		route_label.text = "Face au vent : impossible"
		route_label.add_theme_color_override("font_color", Style.ROUGE)
	else:
		var jours := pos.distance_to(cible) / (Reglages.VITESSE_MAX * rel) / Reglages.SECONDES_PAR_JOUR
		route_label.text = "≈ %s" % texte_jours(jours)
		route_label.add_theme_color_override("font_color", Style.ENCRE)
	rp.reset_size()
	rp.position = cible + Vector2(12, -rp.size.y - 6)
	rp.position.x = clampf(rp.position.x, 10, 1270 - rp.size.x)
	rp.position.y = clampf(rp.position.y, 10, 710 - rp.size.y)


# ---------- Pilote automatique (pour l'essai automatique) ----------

static func texte_jours(j: float) -> String:
	if j < 0.75:
		return "moins d'un jour"
	var r := snappedf(j, 0.5)
	return "%s jour%s" % [String.num(r).replace(".", ","), "s" if r >= 2.0 else ""]


func jours_estimes() -> float:
	if autopilote_dest == "":
		return 0.0
	var p: Vector2 = Geo.PORTS[autopilote_dest].mouillage
	var vent: float = jeu.vent() if jeu else 80.0
	var direct := fposmod(rad_to_deg(Vector2.UP.angle_to(p - pos)), 360.0)
	var rel := Reglages.vitesse_relative(ecart(direct, vent))
	var efficace := maxf(rel, 0.42)
	return pos.distance_to(p) / (Reglages.VITESSE_MAX * efficace) / Reglages.SECONDES_PAR_JOUR


func _autopilote(delta_jeu: float, vent: float) -> void:
	# Cherche le cap qui rapproche le plus vite du port, en évitant la côte.
	var nom: String = Geo.PORTS[autopilote_dest].nom
	var p: Vector2 = Geo.PORTS[autopilote_dest].mouillage
	var direct := fposmod(rad_to_deg(Vector2.UP.angle_to(p - pos)), 360.0)
	if not en_vue and pos.distance_to(p) < 90.0:
		en_vue = true
		_vignette("%s en vue ! L'équipage prépare l'arrivée." % nom)
	if Reglages.vitesse_relative(ecart(direct, vent)) >= Reglages.VITESSE_LENTE * 0.9 and not Geo.est_sur_terre(pos + Boussole.dir(direct) * 30.0):
		if cible != p:
			donner_cap_vers(p)
		if mode_auto != "direct" and not en_vue:
			mode_auto = "direct"
			_vignette("Cap sur %s. Le vent vient %s et nous prend par le côté ou l'arrière : le boutre file droit vers le port." % [nom, nom_direction(vent)])
		return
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
	var ancien_bord := bord
	if meilleur_meme_bord >= meilleur * 0.65 and meilleur_meme_bord > 0.0:
		cap_vise = cap_meme_bord
	else:
		cap_vise = meilleur_cap
		bord = signf(ecart(meilleur_cap, vent))
	cible = Vector2.INF
	if en_vue:
		return
	var cote_voile := "gauche" if ecart(cap_vise, vent) < 0 else "droite"
	if mode_auto != "bords":
		mode_auto = "bords"
		_vignette("%s est face au vent, qui vient %s. Impossible d'y aller tout droit : on tire des bords, en zigzag, le vent d'un côté puis de l'autre." % [nom, nom_direction(vent)])
	elif bord != ancien_bord:
		var cote_proche := Geo.est_sur_terre(pos + Boussole.dir(cap) * 130.0)
		if cote_proche:
			_vignette("La côte approche : on vire de bord. La voile passe à %s, le boutre ralentit un moment." % cote_voile)
		else:
			_vignette("On change de bord pour se rapprocher de %s. La voile passe à %s, le boutre ralentit un moment." % [nom, cote_voile])
