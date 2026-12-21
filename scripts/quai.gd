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
var premier_plan: Sprite2D
var foule: Node2D
var entree := 0.0          # 0 → 1 : le capitaine passe la porte
var porte_entree := ""
var poussiere_pas: Array = []   # petits nuages de poussière soulevés par les pas : [position, âge]
var pas_avant := 0
var vise_x := 0.0
var lanterne: Sprite2D
var flaque: Sprite2D
var poussieres: Node2D


func _ready() -> void:
	size = Vector2(1280, 720)   # écran du jeu : pas d'ancres, le parent est un CanvasLayer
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
	# Le capitaine est dessiné dans la foule, à sa place selon la profondeur (devant ou derrière les passants)
	foule.acteur = func(): _dessiner_capitaine(foule)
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
	var b := Style.bouton("⚓  Remonter à bord", 21, "retour")
	b.reset_size()
	b.position = Vector2(1280 - 290, 20)
	b.pressed.connect(func(): remonter.emit())
	add_child(b)
	aide = Style.label("Flèches pour marcher · Entrée pour entrer · Échap pour remonter", 17, false, Color(1, 0.95, 0.85))
	aide.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	aide.add_theme_constant_override("outline_size", 3)
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aide.position = Vector2(0, 690)
	aide.size = Vector2(1280, 26)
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
			premier_plan = pp   # les pieux glissent un peu plus vite : relief
		_lumieres()
		_linge(d + "vie_linge.png")
		# Les portes et la bande de sol, d'après les repères de Codex (#38)
		portes = {
			"echoppe": [Rect2(332, 381, 110, 173), "⚖  L'échoppe de Saïd"],
			"bardey": [Rect2(1185, 386, 114, 168), "✉  La maison Bardey"],
		}
		sol_haut = 554.0
		sol_bas = 674.0
		capitaine = Vector2(760, 640)
		_lire_calage(d + "calage.json")
	else:
		_decor_provisoire()
	# Les gens du quai, à hauteur d'homme
	foule = Passants.new()
	foule.ombre_longue = 1.15 if ResourceLoader.exists("res://art/aden/quai/facades.png") else 0.0   # soleil couchant à gauche
	foule.chemins = [[Vector2(40, sol_haut + 8), Vector2(largeur - 40, sol_haut + 8)], [Vector2(120, sol_haut + 40), Vector2(largeur - 120, sol_haut + 50)]]
	foule.nombre = [5, 3]
	# Échelle de la charte de Codex (#45) : 72 px/m au seuil (y 554) → 88 px/m devant (y 674), comme le capitaine
	foule.taille = 124.2
	foule.y0 = 562.0
	foule.perspective = 0.001825
	foule.z_index = 3
	monde.add_child(foule)


func _lire_calage(chemin: String) -> void:
	## Fiche de calage livrée par Codex avec ses images : le jeu la lit, sans retouche à la main.
	## { "sol": [haut, bas], "depart": [x, y], "portes": { "echoppe": [x, y, l, h], "bardey": [...] },
	##   "lanterne": [x, y], "flaque": [x, y] }
	if not FileAccess.file_exists(chemin):
		return
	var donnees = JSON.parse_string(FileAccess.get_file_as_string(chemin))
	if not (donnees is Dictionary):
		push_warning("calage illisible : " + chemin)
		return
	if donnees.has("sol"):
		sol_haut = float(donnees.sol[0])
		sol_bas = float(donnees.sol[1])
	if donnees.has("depart"):
		capitaine = Vector2(donnees.depart[0], donnees.depart[1])
	for id in donnees.get("portes", {}):
		var r: Array = donnees.portes[id]
		var nom: String = portes[id][1] if portes.has(id) else id
		portes[id] = [Rect2(r[0], r[1], r[2], r[3]), nom]
	calage = donnees


var calage := {}


var linge: Sprite2D

func _linge(chemin: String) -> void:
	# Le linge qui sèche au vent devant l'échoppe (#41), 8 poses à 5 images par seconde
	var tx := _charger(chemin)
	if tx == null:
		return
	linge = Sprite2D.new()
	linge.texture = tx
	linge.hframes = 8
	linge.centered = false
	linge.position = _point_calage("linge", Vector2(47, 433))
	linge.z_index = 1
	monde.add_child(linge)


func _lumieres() -> void:
	# La lanterne de la maison Bardey, sa lueur sur le mur et au sol, et la poussière dorée du soir
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	lanterne = Sprite2D.new()
	lanterne.texture = Style.lueur()
	lanterne.material = add
	lanterne.position = _point_calage("lanterne", Vector2(1090, 384))
	lanterne.modulate = Color(1.0, 0.62, 0.25, 0.55)
	lanterne.scale = Vector2(1.6, 1.6)
	lanterne.z_index = 2
	monde.add_child(lanterne)
	flaque = Sprite2D.new()
	flaque.texture = Style.lueur()
	flaque.material = add
	flaque.position = _point_calage("flaque", Vector2(1242, 566))
	flaque.modulate = Color(1.0, 0.70, 0.35, 0.22)
	flaque.scale = Vector2(3.4, 0.7)
	flaque.z_index = 2
	monde.add_child(flaque)
	poussieres = Node2D.new()
	poussieres.material = add
	poussieres.z_index = 9
	poussieres.draw.connect(_dessiner_poussieres)
	monde.add_child(poussieres)


func _point_calage(cle: String, defaut: Vector2) -> Vector2:
	if calage.has(cle):
		return Vector2(calage[cle][0], calage[cle][1])
	return defaut


func _dessiner_poussieres() -> void:
	for i in 28:
		var graine := float(i) * 12.9898
		var x := fposmod(fract_hash(graine) * largeur + t * (8.0 + 6.0 * fract_hash(graine + 1.0)), largeur)
		var y := 260.0 + fract_hash(graine + 2.0) * 300.0 + sin(t * 0.7 + graine) * 14.0
		var a := 0.10 + 0.10 * sin(t * 1.3 + graine * 3.0)
		poussieres.draw_circle(Vector2(x, y), 1.4 + fract_hash(graine + 3.0) * 1.4, Color(1.0, 0.80, 0.45, maxf(a, 0.0)))


static func fract_hash(x: float) -> float:
	var v := sin(x) * 43758.5453
	return v - floorf(v)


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
	if porte_entree != "":
		v = Vector2.ZERO
		cible = Vector2.INF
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
	# La caméra regarde un peu devant lui, dans le sens de la marche
	vise_x = lerpf(vise_x, regard * 140.0 if marche and direction == "profil" else 0.0, 1.0 - exp(-1.5 * delta))
	var voulu := clampf(capitaine.x - 640.0 + vise_x, 0.0, maxf(0.0, largeur - 1280.0))
	camera_x = lerpf(camera_x, voulu, 1.0 - exp(-5.0 * delta))
	monde.position.x = -camera_x
	for p in plans:
		var s: Node2D = p[0]
		s.position.x = p[2] - camera_x * p[1]
	if premier_plan:
		premier_plan.position.x = -camera_x * 0.08
	if linge:
		linge.frame = int(t * 5.0) % 8
	if lanterne:
		var f := 0.85 + 0.10 * sin(t * 7.3) + 0.05 * sin(t * 13.1)
		lanterne.modulate.a = 0.55 * f
		flaque.modulate.a = 0.22 * f
		poussieres.queue_redraw()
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
	foule.acteur_y = capitaine.y
	# Il passe la porte : il s'efface dans l'ombre, puis la scène s'ouvre
	if porte_entree != "":
		entree = minf(1.0, entree + delta * 2.4)
		if entree >= 1.0:
			var id := porte_entree
			porte_entree = ""
			_entrer_vraiment(id)
	elif entree > 0.0:
		entree = maxf(0.0, entree - delta * 2.0)   # il ressort
	# La poussière des pas, à chaque pied posé
	if marche and int(pas) != pas_avant:
		pas_avant = int(pas)
		poussiere_pas.append([capitaine + Vector2(-regard * 10.0, 0), 0.0])
	var restes: Array = []
	for d in poussiere_pas:
		d[1] += delta
		if d[1] < 0.9:
			restes.append(d)
	poussiere_pas = restes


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
	if porte_entree != "":
		return
	# Il se tourne vers la porte et y entre
	porte_entree = id
	direction = "dos"
	marche = false
	var r: Rect2 = portes[id][0]
	capitaine.x = clampf(capitaine.x, r.position.x + 20.0, r.end.x - 20.0)


func _entrer_vraiment(id: String) -> void:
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
	n.draw_arc(Vector2.ZERO, 34.0 * k, 0.0, TAU, 40, Color(Style.OR, (0.55 + 0.15 * sin(t * 3.0)) * (1.0 - entree)), 3.0, true)
	n.draw_set_transform(Vector2.ZERO)
	# Poussière des pas
	for d in poussiere_pas:
		var u: float = d[1] / 0.9
		n.draw_set_transform(d[0] + Vector2(0, -2), 0.0, Vector2(1.0, 0.45))
		n.draw_circle(Vector2.ZERO, (6.0 + 14.0 * u) * k, Color(0.78, 0.62, 0.42, 0.22 * (1.0 - u)))
		n.draw_set_transform(Vector2.ZERO)
	var nom := direction if marche else ("dos" if porte_entree != "" else "repos")
	var tex: Texture2D = tex_capitaine.get(nom, tex_capitaine.get("profil"))
	var h := 150.0 * k * (1.0 - 0.12 * entree)
	var voile_entree := Color(1, 1, 1, 1.0 - entree)
	if tex:
		var images := 8 if nom != "repos" else 1
		var w := tex.get_width() / images
		var i := int(pas) % images if marche else 0
		var taille := Vector2(w, tex.get_height()) * (h / tex.get_height())
		var r := Rect2(pos - Vector2(taille.x * 0.5, taille.y), taille)
		if regard < 0 and direction == "profil":
			r = Rect2(r.position + Vector2(r.size.x, 0), Vector2(-r.size.x, r.size.y))
		if foule.ombre_longue > 0.0:
			Passants.ombre_portee(n, tex, r, Rect2(i * w, 0, w, tex.get_height()), pos, h, foule.ombre_longue * (1.0 - entree))
		n.draw_texture_rect_region(tex, r, Rect2(i * w, 0, w, tex.get_height()), voile_entree)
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
