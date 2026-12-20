extends Control
## « Descendre à terre » (demande de Gwendal, 0.8) : la rue du quai d'Aden à hauteur d'homme.
## Le capitaine marche aux flèches du clavier, ou là où l'on clique (pavé tactile du Latitude).
## Les portes de l'échoppe de Saïd et de la maison Bardey s'éclairent ; on y entre.
## Images de Codex (ticket #38) prises toutes seules si elles existent :
##   art/aden/quai/fond.png, facades.png, sol.png, premier_plan.png (hauteur 720)
##   art/personnages/capitaine_profil.png, _dos.png, _face.png (8 images), _repos.png
## Sinon, une rue provisoire tirée des calques d'Aden.

signal remonter

const Passants := preload("res://scripts/passants.gd")
const Quete := preload("res://scripts/quete_bardey.gd")

var port: Node          # la vue du port (pour ouvrir l'étal)
var jeu: Node

var largeur := 2200.0   # largeur du monde (défilement)
var sol_haut := 560.0   # bande de sol où l'on marche
var sol_bas := 690.0
var portes := {}        # id -> [Rect2 dans le monde, libellé]

var monde: Node2D
var plans: Array = []   # [nœud, profondeur]
var camera_x := 0.0
var capitaine := Vector2(260, 640)
var cible := Vector2.INF
var regard := 1.0       # 1 vers la droite, -1 vers la gauche
var direction := "profil"   # profil, dos, face
var pas := 0.0
var marche := false
var porte_survol := ""
var porte_proche := ""
var t := 0.0

var tex_capitaine := {}
var tex_marcheur: Texture2D
var etiquette: PanelContainer
var etiquette_label: Label
var lueur: Sprite2D
var aide: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	monde = Node2D.new()
	add_child(monde)
	_decor()
	for n in ["profil", "dos", "face", "repos"]:
		var c := "res://art/personnages/capitaine_%s.png" % n
		if ResourceLoader.exists(c):
			tex_capitaine[n] = load(c)
	if ResourceLoader.exists("res://art/personnages/marcheur.png"):
		tex_marcheur = load("res://art/personnages/marcheur.png")
	var dessin := Node2D.new()
	dessin.z_index = 5
	dessin.draw.connect(_dessiner_capitaine.bind(dessin))
	monde.add_child(dessin)
	dessin.set_meta("capitaine", true)
	# Interface : lueur des portes, étiquette, bouton pour remonter à bord, aide
	lueur = Sprite2D.new()
	lueur.texture = Style.lueur()
	lueur.modulate = Color(Style.OR, 0.0)
	lueur.z_index = 4
	monde.add_child(lueur)
	etiquette = PanelContainer.new()
	etiquette.add_theme_stylebox_override("panel", Style.parchemin(8, 0.94))
	etiquette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	etiquette_label = Style.label("", 19, true)
	etiquette.add_child(etiquette_label)
	etiquette.visible = false
	add_child(etiquette)
	var b := Style.bouton("⚓  Remonter à bord", 20)
	b.reset_size()
	b.position = Vector2(1280 - 290, 20)
	b.pressed.connect(func(): remonter.emit())
	add_child(b)
	aide = Style.label("Flèches ou clic pour marcher · Entrée ou clic sur une porte pour entrer · Échap pour remonter à bord", 15, false, Color(1, 0.95, 0.85))
	aide.position = Vector2(24, 688)
	aide.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	aide.add_theme_constant_override("outline_size", 5)
	add_child(aide)


func _charger(c: String) -> Texture2D:
	return load(c) if ResourceLoader.exists(c) else null


func _plan(tex: Texture2D, pos: Vector2, profondeur: float, echelle := 1.0, region := Rect2()) -> Sprite2D:
	if tex == null:
		return null
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.position = pos
	s.scale = Vector2(echelle, echelle)
	if region.has_area():
		s.region_enabled = true
		s.region_rect = region
	if profondeur < 1.0:
		add_child(s)
		move_child(s, 0)
	else:
		monde.add_child(s)
	plans.append([s, profondeur, pos.x])
	return s


func _decor() -> void:
	var d := "res://art/aden/quai/"
	if ResourceLoader.exists(d + "facades.png"):
		var f := _charger(d + "facades.png")
		largeur = f.get_width()
		_plan(_charger(d + "fond.png"), Vector2.ZERO, 0.3)
		monde.add_child(_sprite(f, Vector2.ZERO))
		monde.add_child(_sprite(_charger(d + "sol.png"), Vector2.ZERO))
		var pp := _sprite(_charger(d + "premier_plan.png"), Vector2.ZERO)
		if pp:
			pp.z_index = 10
			monde.add_child(pp)
		# Les portes et la bande de sol : à recaler sur les chiffres de Codex (#38)
		portes = {
			"bardey": [Rect2(largeur * 0.22, 330, 150, 230), "✉  La maison Bardey"],
			"echoppe": [Rect2(largeur * 0.62, 330, 170, 230), "⚖  L'échoppe de Saïd"],
		}
	else:
		_decor_provisoire()
	# Les gens du quai, à hauteur d'homme
	var foule := Passants.new()
	foule.chemins = [[Vector2(40, sol_haut + 8), Vector2(largeur - 40, sol_haut + 8)], [Vector2(120, sol_haut + 40), Vector2(largeur - 120, sol_haut + 50)]]
	foule.nombre = [5, 3]
	foule.taille = 118.0
	foule.y0 = sol_haut + 8
	foule.perspective = 0.004
	foule.z_index = 3
	monde.add_child(foule)


func _sprite(tex: Texture2D, pos: Vector2) -> Sprite2D:
	if tex == null:
		return null
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.position = pos
	return s


func _decor_provisoire() -> void:
	# Ciel et montagnes d'Aden, la ville en grand, la maison Bardey et l'échoppe de Saïd
	var ciel := _charger("res://art/ciel.png")
	if ciel:
		var s := _plan(ciel, Vector2.ZERO, 0.0)
		s.scale = Vector2(1280.0 / ciel.get_width(), 560.0 / ciel.get_height())
	_plan(_charger("res://art/cote.png"), Vector2(-200, 40), 0.15, 1.6)
	var ville := _charger("res://art/ville.png")
	if ville:
		# La ville d'Aden, vue de près : trois fois plus grande, au fond de la rue
		var v := _sprite(ville, Vector2(-160, -40))
		v.scale = Vector2(3.0, 3.0)
		v.modulate = Color(0.92, 0.86, 0.82)
		monde.add_child(v)
	var rue := Node2D.new()
	rue.draw.connect(_dessiner_rue.bind(rue))
	monde.add_child(rue)
	var agence := _charger("res://art/aden/agence_bardey.png")
	if agence:
		var a := _sprite(agence, Vector2(240, 300))
		a.region_enabled = true
		a.region_rect = Rect2(556, 262, 210, 88)
		a.scale = Vector2(3.0, 3.0)
		monde.add_child(a)
	portes = {
		"bardey": [Rect2(480, 400, 210, 165), "✉  La maison Bardey"],
		"echoppe": [Rect2(1380, 400, 220, 170), "⚖  L'échoppe de Saïd"],
	}


func _dessiner_rue(n: Node2D) -> void:
	# Le sol de planches du quai et l'échoppe de Saïd (en attendant la rue peinte par Codex)
	n.draw_rect(Rect2(-50, 560, largeur + 100, 170), Color(0.42, 0.30, 0.20))
	for i in 12:
		var y := 566.0 + i * 13.0
		n.draw_line(Vector2(-50, y), Vector2(largeur + 50, y), Color(0.30, 0.20, 0.13, 0.7), 2.0)
	n.draw_rect(Rect2(-50, 556, largeur + 100, 8), Color(0.62, 0.48, 0.32))
	# L'échoppe : un auvent rayé, un comptoir, des sacs de dattes
	var x := 1340.0
	n.draw_rect(Rect2(x, 380, 300, 180), Color(0.86, 0.76, 0.62))
	n.draw_rect(Rect2(x + 40, 420, 220, 150), Color(0.20, 0.13, 0.08))
	for i in 8:
		var c := Color(0.72, 0.18, 0.12) if i % 2 == 0 else Color(0.95, 0.88, 0.74)
		n.draw_colored_polygon(PackedVector2Array([Vector2(x - 20 + i * 42, 380), Vector2(x + 22 + i * 42, 380), Vector2(x + 30 + i * 42, 418), Vector2(x - 12 + i * 42, 418)]), c)
	n.draw_rect(Rect2(x + 20, 520, 260, 40), Color(0.48, 0.32, 0.18))
	for i in 5:
		n.draw_circle(Vector2(x + 50 + i * 50, 514), 18, Color(0.72, 0.58, 0.40))
		n.draw_circle(Vector2(x + 50 + i * 50, 506), 12, Color(0.45, 0.16, 0.10))


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	t += delta
	var v := Vector2.ZERO
	if Input.is_action_pressed("ui_right"):
		v.x += 1
	if Input.is_action_pressed("ui_left"):
		v.x -= 1
	if Input.is_action_pressed("ui_down"):
		v.y += 1
	if Input.is_action_pressed("ui_up"):
		v.y -= 1
	if v != Vector2.ZERO:
		cible = Vector2.INF
	elif cible != Vector2.INF:
		var d := cible - capitaine
		if d.length() < 4.0:
			cible = Vector2.INF
		else:
			v = d.normalized()
	marche = v != Vector2.ZERO
	if marche:
		var vitesse := 230.0 * _echelle()
		capitaine += Vector2(v.x, v.y * 0.55).normalized() * vitesse * delta
		capitaine.x = clampf(capitaine.x, 40.0, largeur - 40.0)
		capitaine.y = clampf(capitaine.y, sol_haut + 10.0, sol_bas)
		if absf(v.x) > absf(v.y) * 0.6:
			direction = "profil"
			regard = signf(v.x)
		else:
			direction = "dos" if v.y < 0 else "face"
		pas += delta * 9.0
		if cible != Vector2.INF and porte_visee != "" and _porte_atteinte(porte_visee):
			var p := porte_visee
			porte_visee = ""
			cible = Vector2.INF
			entrer(p)
	# La caméra suit le capitaine
	var voulu := clampf(capitaine.x - 640.0, 0.0, maxf(0.0, largeur - 1280.0))
	camera_x = lerpf(camera_x, voulu, 1.0 - exp(-5.0 * delta))
	monde.position.x = -camera_x
	for p in plans:
		var s: Node2D = p[0]
		s.position.x = p[2] - camera_x * p[1]
	# La porte la plus proche s'éclaire
	porte_proche = ""
	for id in portes:
		if _porte_atteinte(id):
			porte_proche = id
	var allumee := porte_survol if porte_survol != "" else porte_proche
	if allumee != "":
		var r: Rect2 = portes[allumee][0]
		lueur.position = r.get_center()
		lueur.scale = r.size / 110.0
		lueur.modulate.a = 0.30 + 0.10 * sin(t * 3.0)
		if porte_survol == "":
			_montrer_etiquette(allumee, r.position + Vector2(0, -40) - Vector2(camera_x, 0))
	else:
		lueur.modulate.a = 0.0
		if porte_survol == "":
			etiquette.visible = false
	for c in monde.get_children():
		if c.has_meta("capitaine"):
			c.queue_redraw()


var porte_visee := ""


func _porte_atteinte(id: String) -> bool:
	var r: Rect2 = portes[id][0]
	return absf(capitaine.x - r.get_center().x) < r.size.x * 0.5 + 10.0 and capitaine.y < sol_haut + 60.0


func _echelle() -> float:
	# Le capitaine rapetisse un peu quand il s'éloigne vers le fond du quai
	return lerpf(0.82, 1.0, (capitaine.y - sol_haut) / (sol_bas - sol_haut))


func _montrer_etiquette(id: String, p: Vector2) -> void:
	etiquette_label.text = portes[id][1] + ("  (Entrée)" if porte_survol == "" else "")
	etiquette.visible = true
	etiquette.reset_size()
	etiquette.position = p.clamp(Vector2(8, 8), Vector2(1272, 712) - etiquette.size)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion or e is InputEventMouseButton:
		var p: Vector2 = e.position + Vector2(camera_x, 0)
		var sous := ""
		for id in portes:
			if (portes[id][0] as Rect2).has_point(p):
				sous = id
		if sous != porte_survol:
			porte_survol = sous
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if sous != "" else Control.CURSOR_ARROW
			if sous != "":
				_montrer_etiquette(sous, e.position + Vector2(22, 18))
		# Clic, ou glisser au pavé tactile : le capitaine marche vers ce point
		var appui: bool = (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) \
			or (e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0)
		if appui:
			if sous != "":
				porte_visee = sous
				var r: Rect2 = portes[sous][0]
				cible = Vector2(r.get_center().x, sol_haut + 20.0)
				if _porte_atteinte(sous):
					porte_visee = ""
					cible = Vector2.INF
					entrer(sous)
			else:
				porte_visee = ""
				cible = Vector2(p.x, clampf(p.y, sol_haut + 10.0, sol_bas))
			accept_event()


func _unhandled_key_input(e: InputEvent) -> void:
	if not is_visible_in_tree() or not (e is InputEventKey) or not e.pressed:
		return
	if port and port.etal and port.etal.visible:
		return
	if e.keycode == KEY_ESCAPE:
		remonter.emit()
		get_viewport().set_input_as_handled()
	elif e.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and porte_proche != "":
		entrer(porte_proche)
		get_viewport().set_input_as_handled()


func entrer(id: String) -> void:
	if id == "echoppe":
		port.ouvrir_marche()
	elif id == "bardey":
		if Quete.agence_ouverte(jeu):
			Quete.ouvrir_agence(jeu)
		else:
			Quete.agence_fermee(jeu)


func _dessiner_capitaine(n: Node2D) -> void:
	var k := _echelle()
	var pos := capitaine
	# Ombre au sol, et un cercle doré discret : c'est nous
	n.draw_set_transform(pos, 0.0, Vector2(1.0, 0.28))
	n.draw_circle(Vector2.ZERO, 26.0 * k, Color(0.05, 0.03, 0.02, 0.35))
	n.draw_arc(Vector2.ZERO, 34.0 * k, 0.0, TAU, 40, Color(Style.OR, 0.55 + 0.15 * sin(t * 3.0)), 3.0, true)
	n.draw_set_transform(Vector2.ZERO)
	var nom := direction if marche else "repos"
	var tex: Texture2D = tex_capitaine.get(nom, tex_capitaine.get("profil"))
	var h := 150.0 * k
	if tex:
		var images := 8 if nom != "repos" else 1
		var w := tex.get_width() / images
		var i := int(pas) % images if marche else 0
		var taille := Vector2(w, tex.get_height()) * (h / tex.get_height())
		var r := Rect2(pos - Vector2(taille.x * 0.5, taille.y), taille)
		if regard < 0 and direction == "profil":
			r = Rect2(r.position + Vector2(r.size.x, 0), Vector2(-r.size.x, r.size.y))
		n.draw_texture_rect_region(tex, r, Rect2(i * w, 0, w, tex.get_height()))
	elif tex_marcheur:
		# En attendant le capitaine de Codex : un marcheur de ses passants, en grand
		var w2 := tex_marcheur.get_width() / 8
		var i2 := int(pas) % 8 if marche else 0
		var taille2 := Vector2(w2, tex_marcheur.get_height()) * (h / tex_marcheur.get_height())
		var r2 := Rect2(pos - Vector2(taille2.x * 0.5, taille2.y), taille2)
		if regard < 0:
			r2 = Rect2(r2.position + Vector2(r2.size.x, 0), Vector2(-r2.size.x, r2.size.y))
		n.draw_texture_rect_region(tex_marcheur, r2, Rect2(i2 * w2, 0, w2, tex_marcheur.get_height()))
	else:
		n.draw_rect(Rect2(pos - Vector2(14, h), Vector2(28, h)), Color(0.9, 0.86, 0.76))
