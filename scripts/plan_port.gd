extends Control
## Le plan M « Vue du ciel » (Gwendal, 21 déc., 19 h 30, choix A).
## Le vrai port de Codex vu d'en haut (une caméra du jeu, posée au-dessus, sans toucher au décor),
## les lieux en touches violettes, les personnes de quête en rouge, notre flèche,
## et une légende « Aller à pied » : une touche ou un clic, et l'on y marche tout seul.
## Le plan de Codex (art/ports/aden/plan.gd) reste ouvert et fermé par sa touche M ; on le rend
## seulement invisible et l'on dessine celui-ci à sa place.

var hauteur_vue := 62.0           # la caméra voit 62 m de haut (Aden)
var K := 720.0 / 62.0             # pixels par mètre
var CENTRE := Vector2(0, 2)       # le point du sol au milieu de l'écran
var titre_plan := "ADEN   ·   Steamer Point   ·   1880"
var port_id := "aden"

## Zeila (Gwendal, 22 déc. : « plan M à Zeila ») : la plage, la rue et les trois lieux
const ZEILA := {"hauteur": 118.0, "centre": Vector2(-12, -30), "titre": "ZEILA   ·   1880"}


func regler(id: String) -> void:
	port_id = id
	if id == "zeila":
		hauteur_vue = ZEILA.hauteur
		CENTRE = ZEILA.centre
		titre_plan = ZEILA.titre
	K = 720.0 / hauteur_vue
const PAS := 0.4                 # maille de la recherche de chemin
const VIOLET := Color("9664dc")
const ROUGE := Color("ff6a4d")
const CREME := Color("fff0d3")

var p3d: Node      # scripts/port3d.gd
var scene: Node    # la scène de Codex
var sub: SubViewport
var cam: Camera3D
var fond: TextureRect
var calque: Control
var lieux: Array = []      # chaque lieu : {nom, texte, marque (sol), but (sol), tol, quete}
var _chemins := {}         # nom → points du sol (calculés à l'ouverture, pour l'aperçu)
var _survol := -1
var _lignes: Array = []    # rectangles des lignes de la légende


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	size = Vector2(1280, 720)
	sub = SubViewport.new()
	sub.world_3d = get_viewport().world_3d
	sub.size = Vector2i(2, 2)
	sub.render_target_update_mode = SubViewport.UPDATE_DISABLED
	sub.msaa_3d = Viewport.MSAA_4X
	add_child(sub)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.size = hauteur_vue
	cam.near = 1.0
	cam.far = 200.0
	cam.position = Vector3(CENTRE.x, 80, CENTRE.y)
	cam.rotation = Vector3(-PI / 2, 0, 0)
	sub.add_child(cam)
	var cote := ColorRect.new()   # les côtés, dans une fenêtre plus large que 16:9
	cote.color = Color("172528")
	cote.size = size
	cote.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cote)
	fond = TextureRect.new()
	fond.texture = sub.get_texture()
	fond.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fond.stretch_mode = TextureRect.STRETCH_SCALE
	fond.size = size
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fond)
	calque = Control.new()
	calque.size = size
	calque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	calque.draw.connect(_dessiner)
	add_child(calque)
	hide()


func ecran(sol: Vector2) -> Vector2:
	return Vector2(640, 360) + (sol - CENTRE) * K


func sol(pixel: Vector2) -> Vector2:
	return CENTRE + (pixel - Vector2(640, 360)) / K


func _rep(nom: String) -> Vector2:
	var n: Node = scene.get_node_or_null("Reperes/" + nom)
	return Vector2(n.global_position.x, n.global_position.z) if n is Node3D else Vector2.INF


func ouvrir() -> void:
	# La vue d'en haut, rendue une seule fois à chaque ouverture (rien ne bouge pendant le plan).
	var fenetre := get_window().size
	var h := clampi(fenetre.y, 720, 1440)
	sub.size = Vector2i(roundi(h * 16.0 / 9.0), h)
	# Codex cache ce qu'on ne voit pas depuis le quai ou l'intérieur : vu du ciel, on montre tout.
	var arriere = scene.get("arriere_rue")
	if arriere is Node3D:
		arriere.visible = true
	var lots = scene.get("derriere_mur")
	if lots is Array:
		for lot in lots:
			if lot is Array and not lot.is_empty() and lot[0] is Node3D:
				lot[0].visible = true
	# Même ciel et même brume que la caméra du port, sinon la carte graphique fabrique d'autres
	# programmes pour chaque matière à la première ouverture (0,7 s ici, bien plus sur un vieux PC)
	var oeil := get_viewport().get_camera_3d()
	if oeil and oeil.environment and cam.environment == null:
		cam.environment = oeil.environment.duplicate()
		cam.environment.fog_density = 0.000001     # vu de 80 m de haut, pas de voile de brume
	sub.render_target_update_mode = SubViewport.UPDATE_ONCE
	get_viewport().disable_3d = true    # le port reste figé derrière : inutile de le rendre
	_lister()
	_survol = -1
	show()
	calque.queue_redraw()
	_tour += 1
	_preparer_chemins()


func fermer() -> void:
	_tour += 1
	hide()
	get_viewport().disable_3d = false
	# L'image du plan rend sa place (une cinquantaine de Mo avec son lissage) : elle est redessinée
	# à chaque ouverture.
	sub.size = Vector2i(2, 2)


func _lister() -> void:
	lieux.clear()
	_chemins.clear()
	var marques: Dictionary = scene.get("marques") if scene.get("marques") is Dictionary else {}
	if port_id != "aden" and p3d.has_method("_rue") and p3d._rue() != null:
		marques = p3d._rue().marques(p3d.jeu)
	if port_id == "zeila":
		_ajouter("abdi", "Échoppe d'Abdi · café", _rep("porte_abdi"), p3d._point("abdi"), 0.3, false)
		_ajouter("caravanserail", "Caravansérail", _rep("porte_caravanserail"), _rep("porte_caravanserail") + DANS_LA_COUR, 0.5, false)
		_ajouter("gouverneur", "Maison du gouverneur", _rep("porte_gouverneur"), _rep("porte_gouverneur"), 1.0, false)
		_ajouter("sambouk", "La barque", _rep("arrivee_bateau"), _rep("arrivee_bateau"), 1.0, false)
		for r in marques:
			if str(r).begins_with("pnj_") and marques[r][0] == "quete":
				_ajouter(str(r).trim_prefix("pnj_"), marques[r][1], _rep(r), p3d._point(str(r).trim_prefix("pnj_")), maxf(1.1, p3d.portee(str(r).trim_prefix("pnj_")) - 0.5), true)
		return
	var bardey_quete: bool = marques.get("porte_bardey", [""])[0] == "quete"
	_ajouter("said", "Saïd · dattes", _rep("porte_said"), p3d._point("said"), 0.3, false)
	_ajouter("bardey", "Maison Bardey", _rep("porte_bardey"), p3d._point("bardey"), 0.3, bardey_quete)
	_ajouter("sambouk", "Votre sambouk", _rep("embarquer"), _rep("embarquer"), 0.3, false)
	_ajouter("douane", "Douane", Vector2(23, -0.5), Vector2(23, 1.6), 1.2, false)
	_ajouter("marche", "Marché", Vector2(0, -14), Vector2(0, -11), 1.2, false)
	for r in marques:
		if str(r).begins_with("pnj_") and marques[r][0] == "quete":
			var nom := str(r).trim_prefix("pnj_")
			_ajouter(nom, marques[r][1], _rep(r), _rep(r), 1.1, true)


func _ajouter(nom: String, texte: String, marque: Vector2, but: Vector2, tol: float, quete: bool) -> void:
	if marque == Vector2.INF or but == Vector2.INF:
		return
	lieux.append({nom = nom, texte = texte, marque = marque, but = but, tol = tol, quete = quete})


func choisir(i: int) -> bool:
	## On part à pied vers le lieu i : le plan se ferme, et l'on voit sa marche dans le port.
	if i < 0 or i >= lieux.size():
		return false
	var l: Dictionary = lieux[i]
	return await _aller(l.but, l.tol, l.nom)


func _aller(but: Vector2, tol: float, cle := "") -> bool:
	if cle != "" and _chemins.has(cle):
		return _partir_a_pied(_chemins[cle])
	# Pas encore prêt : on le cherche image par image, sans arrêter le jeu, puis on part
	var tour := _tour
	var c: Array = await _itineraire(p3d._position_joueur(), but, tol, 14.0)
	return tour == _tour and _partir_a_pied(c)


func _partir_a_pied(c: Array) -> bool:
	if c.is_empty():
		return false
	if scene.get("plan") is CanvasItem:
		scene.plan.visible = false
	fermer()
	p3d.marcher_vers(c)
	return true


var _tour := 0     # change à chaque ouverture ou fermeture : une recherche d'avant est oubliée


func _preparer_chemins() -> void:
	## À l'ouverture du plan, les chemins de tous les lieux, l'un après l'autre
	var tour := _tour
	var ici: Vector2 = p3d._position_joueur()
	while tour == _tour:
		var i := _survol if _survol >= 0 and _survol < lieux.size() and not _chemins.has(lieux[_survol].nom) else -1
		if i < 0:
			for k in lieux.size():
				if not _chemins.has(lieux[k].nom):
					i = k
					break
		if i < 0:
			return
		var l: Dictionary = lieux[i]
		var c: Array = await _itineraire(ici, l.but, l.tol, 9.0)
		if tour == _tour:
			_chemins[l.nom] = c
			calque.queue_redraw()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		var s := _sous(e.position)
		if s != _survol:
			_survol = s
			calque.queue_redraw()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		var s := _sous(e.position)
		if s >= 0:
			choisir(s)
		elif not Rect2(Vector2(990, 120), Vector2(270, 600)).has_point(e.position):
			_aller(sol(e.position), 1.0)   # un clic ailleurs sur le port : on y va


func _sous(pixel: Vector2) -> int:
	for i in _lignes.size():
		if _lignes[i].has_point(pixel):
			return i
	for i in lieux.size():
		if _place_repere(lieux[i]).distance_to(pixel) < 17:
			return i
	return -1


# --- Recherche de chemin : une grille de 40 cm sur le sol, où la scène dit qu'on peut marcher ---

## Gwendal (0.14.11) : « le chemin du caravansérail n'est pas direct ». Le plus court longeait le
## rempart ; depuis la plage, on entre maintenant par la grande porte et on traverse la ville.
## On s'arrête dans la cour, à côté du passage : arrêté dans la porte, le capitaine bloquait Rimbaud
const DANS_LA_COUR := Vector2(2.2, -3.0)
const GRANDE_PORTE := Vector2(0, -24)


func _place_repere(l: Dictionary) -> Vector2:
	## Tout près de nous, le repère s'écarte : la flèche et lui restent lisibles
	var p := ecran(l.marque)
	var ou := ecran(p3d._position_joueur())
	if p.distance_to(ou) >= 30.0:
		return p
	return ou + ((p - ou).normalized() if p.distance_to(ou) > 1.0 else Vector2.RIGHT) * 34.0


func itineraire(depart: Vector2, but: Vector2, tol: float) -> Array:
	return call("_itineraire", depart, but, tol, 0.0)   # tout de suite, sans rendre la main


func _itineraire(depart: Vector2, but: Vector2, tol: float, part_ms: float) -> Array:
	if port_id == "zeila" and depart.y > GRANDE_PORTE.y + 4.0 and but.x < -20.0 and but.y < -60.0:
		var entree: Array = await _chercher(depart, GRANDE_PORTE, 0.4, part_ms)
		if not entree.is_empty():
			var suite: Array = await _chercher(entree[-1], but, tol, part_ms)
			if not suite.is_empty():
				return entree + suite
	return await _chercher(depart, but, tol, part_ms)


static var ATTRAIT := 1.3


func chemin(depart: Vector2, but: Vector2, tol: float) -> Array:
	return call("_chercher", depart, but, tol, 0.0)


func _chercher(depart: Vector2, but: Vector2, tol: float, part_ms: float) -> Array:
	## part_ms : ce que la recherche peut prendre dans une image avant de laisser le jeu dessiner
	## (0 : tout d'un coup)
	var repris := Time.get_ticks_usec()
	if depart == Vector2.INF or not scene.has_method("libre"):
		return []
	var libres := {}
	var a_libre := func(c: Vector2i) -> bool:
		if not libres.has(c):
			libres[c] = scene.libre(depart + Vector2(c) * PAS)
		return libres[c]
	# A* avec un tas binaire ; si le but est hors d'atteinte, on va au plus près
	# Le but attire un peu plus fort que la vraie distance : on explore bien moins de sol pour le
	# même chemin à quelques pas près (avant : le jeu s'arrêtait jusqu'à 0,9 s au survol du plan)
	var tas: Array = [[depart.distance_to(but) * ATTRAIT, Vector2i.ZERO]]
	var cout := {Vector2i.ZERO: 0.0}
	var venu := {}
	var vus := {}      # déjà explorés : sans cela, la recherche s'épuisait avant le caravansérail de Zeila
	var fin := Vector2i(999999, 0)
	var proche := Vector2i.ZERO
	var d_proche := depart.distance_to(but)
	var n := 0
	while not tas.is_empty() and n < 16000:
		var ici: Vector2i = _tirer(tas)[1]
		if vus.has(ici):
			continue
		vus[ici] = true
		n += 1
		if part_ms > 0.0 and n % 16 == 0 and Time.get_ticks_usec() - repris > part_ms * 1000.0:
			await get_tree().process_frame
			if not is_instance_valid(scene):
				return []
			repris = Time.get_ticks_usec()
		var d_but := (depart + Vector2(ici) * PAS).distance_to(but)
		if d_but < d_proche:
			d_proche = d_but
			proche = ici
		if d_but <= maxf(tol, PAS * 0.75):
			fin = ici
			break
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]:
			var v: Vector2i = ici + d
			if vus.has(v) or not a_libre.call(v):
				continue
			if d.x != 0 and d.y != 0 and not (a_libre.call(ici + Vector2i(d.x, 0)) and a_libre.call(ici + Vector2i(0, d.y))):
				continue
			var nc: float = cout[ici] + (1.4142 if d.x != 0 and d.y != 0 else 1.0) * PAS
			if nc < cout.get(v, INF):
				cout[v] = nc
				venu[v] = ici
				_pousser(tas, [nc + (depart + Vector2(v) * PAS).distance_to(but) * ATTRAIT, v])
	if fin.x == 999999 and d_proche < 2.5:
		fin = proche
	if fin.x == 999999:
		return []
	var pts: Array = []
	var c2 := fin
	while c2 != Vector2i.ZERO:
		pts.push_front(depart + Vector2(c2) * PAS)
		c2 = venu[c2]
	if pts.is_empty():
		return []
	# Au plus près du but, s'il est libre ; puis on tend le fil (lignes droites quand c'est possible)
	if scene.libre(but) and _droit(pts[-1], but):
		pts.append(but)
	if part_ms > 0.0:
		await get_tree().process_frame
		if not is_instance_valid(scene):
			return []
	return _tendre(depart, pts)


func _tendre(depart: Vector2, pts: Array) -> Array:
	## Les plus longues lignes droites : on double la portée tant que ça passe, puis on cherche par
	## moitiés (essayer tous les points un par un prenait l'essentiel du temps)
	var tendu: Array = []
	var de := depart
	var i := 0
	while i < pts.size():
		var bon := i
		var pas := 1
		while bon + pas < pts.size() and _droit(de, pts[bon + pas]):
			bon += pas
			pas *= 2
		var mauvais := mini(bon + pas, pts.size())
		while mauvais - bon > 1:
			var milieu := (bon + mauvais) / 2
			if _droit(de, pts[milieu]):
				bon = milieu
			else:
				mauvais = milieu
		tendu.append(pts[bon])
		de = pts[bon]
		i = bon + 1
	# Un coude inutile qui reste : on le saute
	var k := 0
	while k < tendu.size() - 1:
		if _droit(depart if k == 0 else tendu[k - 1], tendu[k + 1]):
			tendu.remove_at(k)
		else:
			k += 1
	return tendu


static func _pousser(tas: Array, e: Array) -> void:
	tas.append(e)
	var i := tas.size() - 1
	while i > 0:
		var p := (i - 1) / 2
		if tas[p][0] <= tas[i][0]:
			break
		var t = tas[p]
		tas[p] = tas[i]
		tas[i] = t
		i = p


static func _tirer(tas: Array) -> Array:
	var haut: Array = tas[0]
	var dernier: Array = tas.pop_back()
	if not tas.is_empty():
		tas[0] = dernier
		var i := 0
		while true:
			var g := 2 * i + 1
			if g >= tas.size():
				break
			if g + 1 < tas.size() and tas[g + 1][0] < tas[g][0]:
				g += 1
			if tas[i][0] <= tas[g][0]:
				break
			var t = tas[g]
			tas[g] = tas[i]
			tas[i] = t
			i = g
	return haut


func _droit(a: Vector2, b: Vector2) -> bool:
	var n := ceili(a.distance_to(b) / 0.1)
	# Une petite marge de chaque côté : en frôlant quelqu'un, la marche s'arrêtait net
	var cote := (b - a).orthogonal().normalized() * 0.08
	for k in range(1, n + 1):
		var p := a.lerp(b, float(k) / n)
		if not (scene.libre(p) and scene.libre(p + cote) and scene.libre(p - cote)):
			return false
	return true


# --- Dessin ---

func _cle(c: Control, centre: Vector2, n: int, survol: bool) -> void:
	## La touche violette des bandeaux, posée sur le plan
	var r := Rect2(centre - Vector2(13, 13), Vector2(26, 26))
	var ombre := StyleBoxFlat.new()
	ombre.bg_color = Color(0, 0, 0, 0.35)
	ombre.set_corner_radius_all(6)
	c.draw_style_box(ombre, r.grow(2).grow_individual(0, 0, 1, 2))
	var f := StyleBoxFlat.new()
	f.bg_color = Color("3a2458") if survol else Color("2c1c42")
	f.border_color = Color("c4a0ff") if survol else VIOLET
	f.set_border_width_all(2)
	f.set_corner_radius_all(5)
	f.anti_aliasing = true
	c.draw_style_box(f, r)
	var filet := StyleBoxFlat.new()
	filet.draw_center = false
	filet.border_color = Color("d6b26e")
	filet.set_border_width_all(1)
	filet.set_corner_radius_all(2)
	c.draw_style_box(filet, r.grow(-4))
	var police := Style.police_titre()
	var t := str(n)
	var w := police.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 15)
	c.draw_string(police, centre + Vector2(-w.x * 0.5, police.get_ascent(15) * 0.5 - 3), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("d6baff"))


func _losange(c: Control, p: Vector2, r: float, survol: bool) -> void:
	var pts := PackedVector2Array([p + Vector2(0, -r), p + Vector2(r * 0.72, 0), p + Vector2(0, r), p + Vector2(-r * 0.72, 0)])
	var ombre := PackedVector2Array()
	for q in pts:
		ombre.append(q + Vector2(1.5, 2.5))
	c.draw_colored_polygon(ombre, Color(0, 0, 0, 0.35))
	c.draw_colored_polygon(pts, ROUGE.lightened(0.15) if survol else ROUGE)
	pts.append(pts[0])
	c.draw_polyline(pts, Color("5a1a10"), 1.5, true)


func _etiquette(c: Control, texte: String, pos: Vector2, couleur: Color, taille := 18) -> void:
	var police := Style.police_texte()
	var w := police.get_string_size(texte, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x
	var r := Rect2(pos - Vector2(8, taille + 3), Vector2(w + 16, taille + 12))
	c.draw_style_box(Style.bandeau_bleu(6), r)
	c.draw_string(police, pos, texte, HORIZONTAL_ALIGNMENT_LEFT, -1, taille, couleur)


func _dessiner() -> void:
	var c := calque
	# Le chemin qu'on prendrait, en pointillés, quand on survole un lieu
	if _survol >= 0 and _chemins.has(lieux[_survol].nom):
		var pts: Array = [p3d._position_joueur()] + _chemins[lieux[_survol].nom]
		var reste := 0.0
		for i in range(1, pts.size()):
			var a := ecran(pts[i - 1])
			var b := ecran(pts[i])
			var d := a.distance_to(b)
			var t := reste
			while t < d:
				var q := a.lerp(b, t / d)
				c.draw_circle(q, 3.6, Color(0, 0, 0, 0.4))
				c.draw_circle(q, 2.6, CREME)
				t += 11.0
			reste = t - d
	# Nous : la flèche rouge, sur un disque crème, sous les repères et leurs noms
	var ou := ecran(p3d._position_joueur())
	var angle: float = scene.get("angle") if scene.get("angle") != null else 0.0
	c.draw_circle(ou + Vector2(1, 2), 17, Color(0, 0, 0, 0.35))
	c.draw_circle(ou, 16, Color("fff4db"))
	c.draw_arc(ou, 16, 0, TAU, 40, Color("8a6228"), 1.5, true)
	var fl := PackedVector2Array()
	for v in [Vector2(0, -12), Vector2(8, 8), Vector2(0, 4), Vector2(-8, 8)]:
		fl.append(ou + v.rotated(-angle))
	c.draw_colored_polygon(fl, Color("bd3d23"))
	# Les lieux et les personnes
	for i in lieux.size():
		var l: Dictionary = lieux[i]
		var p := _place_repere(l)
		if l.quete and str(l.nom) not in ["bardey"]:
			_losange(c, p, 13, i == _survol)
			# Rimbaud à droite, Righas à gauche : côte à côte, leurs noms ne se chevauchent pas
			var cote := 1.0 if l.nom == "rimbaud" else (-1.0 if l.nom == "righas" or p.x > 640 else 1.0)
			var police := Style.police_texte()
			var w := police.get_string_size(l.texte, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
			var pos := p + Vector2(20 if cote > 0 else -w - 20, 6)
			if l.nom in ["rimbaud", "righas"]:
				pos.y += 22
			_etiquette(c, l.texte, pos, ROUGE.lightened(0.25))
		else:
			_cle(c, p, i + 1, i == _survol)
			if l.quete:   # Bardey quand une quête y attend : un petit losange rouge au-dessus
				_losange(c, p + Vector2(0, -26), 8, i == _survol)
	# Le titre
	var titre := titre_plan
	var pt := Style.police_titre()
	var tw := pt.get_string_size(titre, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	var rt := Rect2(Vector2(640 - tw * 0.5 - 20, 14), Vector2(tw + 40, 44))
	c.draw_style_box(Style.bandeau_bleu(8), rt)
	c.draw_string(pt, Vector2(640 - tw * 0.5, 44), titre, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Style.OR)
	# La légende : « Aller à pied »
	var pl := Style.police_texte()
	var hauteur := 66 + lieux.size() * 38 + 58
	var rl := Rect2(Vector2(990, 120), Vector2(270, hauteur))
	c.draw_style_box(Style.bandeau_bleu(9), rl)
	c.draw_string(pt, Vector2(1008, 156), "Aller à pied", HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Style.OR)
	_lignes.clear()
	for i in lieux.size():
		var l: Dictionary = lieux[i]
		var y := 176 + i * 38
		var r := Rect2(Vector2(998, y), Vector2(254, 34))
		_lignes.append(r)
		if i == _survol:
			var s := StyleBoxFlat.new()
			s.bg_color = Color(1, 1, 1, 0.07)
			s.set_corner_radius_all(5)
			c.draw_style_box(s, r)
		var centre := Vector2(1022, y + 17)
		if l.quete and l.nom != "bardey":
			_cle(c, centre, i + 1, i == _survol)
			_losange(c, centre + Vector2(22, 0), 7, false)
		else:
			_cle(c, centre, i + 1, i == _survol)
		var x := 1068 if (l.quete and l.nom != "bardey") else 1046
		var coul: Color = ROUGE.lightened(0.25) if l.quete else CREME
		c.draw_string(pl, Vector2(x, y + 24), l.texte, HORIZONTAL_ALIGNMENT_LEFT, 1240 - x, 18, coul)
	var yb := 176 + lieux.size() * 38 + 22
	c.draw_string(pl, Vector2(1008, yb), "Touche ou clic : on y marche.", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("d9cfb8"))
	c.draw_string(pl, Vector2(1008, yb + 22), "M   Fermer le plan", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("d9cfb8"))
