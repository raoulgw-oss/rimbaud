extends Node2D
## Le port : un tableau vu depuis la mer. Le boutre arrive tout seul au quai.

signal depart

const Oiseaux := preload("res://scripts/oiseaux.gd")
const NavirePort := preload("res://scripts/navire_port.gd")
const Sons := preload("res://scripts/sons.gd")
const Passants := preload("res://scripts/passants.gd")

var port_id := "aden"
var boutre: Node2D
var trafic: Array = []   # navires qui passent au loin : [nœud, vitesse, x départ, x fin]
var boutre_cible := Vector2(503, 576)
var t := 0.0
var etat := "arrive"   # arrive, a_quai, part
var anim := 0.0
var lueur_quai: Sprite2D
var titre: Label
var jeu: Node
var barque: Sprite2D
var note_zeila: Control


func construire(id: String) -> void:
	port_id = id
	barque = null
	note_zeila = null
	trafic.clear()
	for c in get_children():
		c.queue_free()
	if id == "aden":
		_aden()
	else:
		_zeila()
	_interface()
	Sons.ambiance(self, "%s_ambiance" % id)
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
	# Au loin : un baghlah au mouillage et un beden qui rentre de la pêche
	_navire_lointain("baghlah", Vector2(395, 318), 0.16, 0.0, 0.8)
	_navire_lointain("beden", Vector2(-60, 332), 0.22, 9.0, 0.6)
	_img("res://art/ville.png", Vector2(540, 146))
	_img("res://art/quai.png", Vector2(656, 318))
	# La foule du port : sur le front de mer et sur la jetée
	var foule := Passants.new()
	foule.chemins = [
		[Vector2(565, 343), Vector2(1270, 343)],
		[Vector2(600, 337), Vector2(1180, 337)],
		[Vector2(730, 452), Vector2(1140, 350)],
	]
	foule.nombre = [7, 5, 4]
	foule.taille = 15.0
	foule.y0 = 343.0
	foule.perspective = 0.006
	add_child(foule)
	boutre_cible = Vector2(503, 576)
	_boutre()


func _zeila() -> void:
	# Ordre et positions donnés par Codex : mouillage au large, aucun quai
	_img("res://art/zeila/ciel.png", Vector2(0, 0))
	_img("res://art/zeila/eau.png", Vector2(0, 287))
	var reflets := ColorRect.new()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/scintillement.gdshader")
	m.set_shader_parameter("teinte", Color(1, 1, 0.95))
	reflets.material = m
	reflets.position = Vector2(500, 370)
	reflets.size = Vector2(600, 330)
	reflets.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(reflets)
	_navire_lointain("beden", Vector2(1340, 296), 0.15, -6.0, 0.7)
	_img("res://art/zeila/ville.png", Vector2(306, 177))
	_img("res://art/zeila/banc.png", Vector2(0, 266))
	# Les porteurs vont et viennent entre la ville et le bord de l'eau
	var foule := Passants.new()
	foule.chemins = [
		[Vector2(330, 304), Vector2(1240, 306)],
		[Vector2(560, 302), Vector2(700, 340)],
		[Vector2(900, 302), Vector2(980, 342)],
	]
	foule.nombre = [6, 2, 2]
	foule.taille = 14.0
	foule.y0 = 300.0
	foule.perspective = 0.04
	foule.pieds_dans_l_eau = true
	add_child(foule)
	barque = _img("res://art/zeila/barque.png", Vector2(790, 412))
	if ResourceLoader.exists("res://art/zeila/barque_rames.png"):
		# Bande de 4 images peinte par Codex : les rames bougent
		barque.texture = load("res://art/zeila/barque_rames.png")
		barque.region_enabled = true
		barque.region_rect = Rect2(0, 0, 154, 52)
	var o := Oiseaux.new()
	o.couleur = Color(0.25, 0.25, 0.28, 0.7)
	add_child(o)
	boutre_cible = Vector2(358, 579)
	_boutre()


func _boutre() -> void:
	boutre = NavirePort.new()
	boutre.modele = "sambouk"
	boutre.position = Vector2(-220, boutre_cible.y)
	add_child(boutre)


func _navire_lointain(modele: String, pos: Vector2, echelle: float, vitesse: float, brume: float) -> void:
	# Un voilier au loin : il croise lentement, ou reste au mouillage si vitesse = 0
	var n := NavirePort.new()
	n.modele = modele
	n.position = pos
	n.scale = Vector2(echelle, echelle)
	n.houle = 0.6
	n.phase = randf() * 10.0
	n.teinte = Color(1.0 - brume * 0.25, 1.0 - brume * 0.2, 1.0 - brume * 0.1, 1.0)
	n.flip = vitesse < 0.0
	add_child(n)
	trafic.append([n, vitesse])


var hud_port: CanvasLayer


func _interface() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 5
	add_child(hud)
	hud_port = hud
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Style.parchemin(8))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	titre = Style.label(Geo.PORTS[port_id].nom.to_upper() + ("" if port_id == "aden" else " · le mouillage"), 34, true)
	p.add_child(titre)
	p.position = Vector2(470, 16) if port_id == "zeila" else Vector2(1020, 16)
	hud.add_child(p)
	# Les lieux où l'on peut cliquer : pas de bouton, ils s'éclairent au survol
	lueur_quai = Sprite2D.new()
	lueur_quai.texture = Style.lueur()
	lueur_quai.modulate = Color(Style.OR, 0.0)
	hud.add_child(lueur_quai)
	etiquette = PanelContainer.new()
	etiquette.add_theme_stylebox_override("panel", Style.parchemin(8, 0.94))
	etiquette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	etiquette_label = Style.label("", 19, true)
	etiquette.add_child(etiquette_label)
	etiquette.visible = false
	hud.add_child(etiquette)
	var m: Dictionary = Reglages.MARCHES[port_id]
	var nom_marchand: String = m.marchand.split(",")[0]
	if port_id == "aden":
		zones = {
			"marche": [Rect2(560, 150, 720, 195), "⚖  Le marché : %s, marchand de dattes" % nom_marchand],
			"mer": [Rect2(boutre_cible.x - 170, boutre_cible.y - 230, 340, 250), "⚓  Prendre la mer"],
			"quai": [Rect2(665, 345, 500, 130), "⚓  Prendre la mer"],
		}
	else:
		zones = {
			"marche": [Rect2(310, 180, 920, 125), "⚖  Le marché : %s, marchand de café" % nom_marchand],
			"mer": [Rect2(boutre_cible.x - 170, boutre_cible.y - 230, 340, 250), "⚓  Reprendre la mer"],
		}
		var note := PanelContainer.new()
		note.add_theme_stylebox_override("panel", Style.parchemin(8, 0.9))
		note.mouse_filter = Control.MOUSE_FILTER_IGNORE
		note.add_child(Style.label("Pas de quai à Zeila : les navires mouillent au large,\net les barques font la navette avec la plage.", 16, false, Style.ENCRE_DOUCE))
		note.position = Vector2(480, 86)
		hud.add_child(note)
		note_zeila = note
		# La note s'efface d'elle-même
		var tw := create_tween()
		tw.tween_interval(7.0)
		tw.tween_property(note, "modulate:a", 0.0, 1.5)
	# L'étal du marchand, en vue directe, au-dessus de tout
	var couche := CanvasLayer.new()
	couche.layer = 8
	add_child(couche)
	etal = Etal.new()
	etal.port = self
	etal.jeu = jeu
	etal.port_id = port_id
	etal.visible = false
	couche.add_child(etal)


var zones := {}
var zone_survol := ""
var etiquette: PanelContainer
var etiquette_label: Label
var etal: Control
const Etal := preload("res://scripts/etal.gd")


func _zone_sous(p: Vector2) -> String:
	if etal and etal.visible:
		return ""
	for id in zones:
		if id != "marche" and etat != "a_quai":
			continue
		if (zones[id][0] as Rect2).has_point(p):
			return id
	return ""


func _unhandled_input(e: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if e is InputEventMouseMotion:
		var p: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * e.position
		zone_survol = _zone_sous(p)
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if zone_survol != "" else Input.CURSOR_ARROW)
		etiquette.visible = zone_survol != ""
		if zone_survol != "":
			etiquette_label.text = zones[zone_survol][1]
			etiquette.reset_size()
			etiquette.position = (p + Vector2(22, 18)).clamp(Vector2(8, 8), Vector2(1272, 712) - etiquette.size)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and zone_survol != "":
		var z := zone_survol
		zone_survol = ""
		etiquette.visible = false
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		if z == "marche":
			ouvrir_marche()
		else:
			prendre_la_mer()
		get_viewport().set_input_as_handled()


# ---------- Le marché ----------

var barque_cible := Vector2(790, 412)


const Icone := preload("res://scripts/icone.gd")



func _autre_port() -> String:
	return "zeila" if port_id == "aden" else "aden"


func ouvrir_marche() -> void:
	etal.ouvrir()
	if port_id == "zeila":
		barque_cible = boutre_cible + Vector2(150, -10)


func acheter(q: int) -> int:
	## Acheter q sacs au marchand (au prix du jour). Rend le nombre de sacs achetés.
	var m: Dictionary = Reglages.MARCHES[port_id]
	var prix: int = jeu.commerce.prix_vente(port_id, jeu.jour())
	var n := mini(q, mini(Reglages.CALE - jeu.sacs(), int(jeu.thalers / prix)))
	if n <= 0:
		return 0
	jeu.thalers -= n * prix
	Sons.jouer(self, "pieces", -6.0)
	jeu.cale[m.vend] = jeu.cale.get(m.vend, 0) + n
	jeu.cout_achat[m.vend] = jeu.cout_achat.get(m.vend, 0) + n * prix
	jeu.noter_prix(port_id)
	jeu.maj_bourse()
	return n


func vendre(q: int) -> Array:
	## Vendre q sacs, un par un : chaque sac fait baisser le prix du suivant.
	## Rend [sacs vendus, recette, bénéfice sur le prix payé].
	var m: Dictionary = Reglages.MARCHES[port_id]
	var avant: int = jeu.cale.get(m.achete, 0)
	var n := mini(q, avant)
	if n <= 0:
		return [0, 0, 0]
	var recette := 0
	for i in n:
		recette += jeu.commerce.prix_achat(port_id, jeu.jour())
		jeu.commerce.vendu(port_id, jeu.jour(), 1)
	# Bénéfice : ce que la marchandise vendue avait coûté
	var cout_total: int = jeu.cout_achat.get(m.achete, 0)
	var cout := int(round(float(cout_total) * n / avant))
	jeu.cout_achat[m.achete] = cout_total - cout
	jeu.thalers += recette
	Sons.jouer(self, "pieces", -4.0)
	jeu.cale[m.achete] -= n
	# Le voyage en cours, pour le bilan
	jeu.voyage.recette += recette
	jeu.voyage.sacs += n
	jeu.voyage.cout += cout
	jeu.voyage.sorte = m.achete
	jeu.noter_prix(port_id)
	jeu.maj_bourse()
	return [n, recette, recette - cout]


func annoncer(texte: String) -> void:
	## Une note de parchemin qui s'efface toute seule, en haut de l'écran
	var note := PanelContainer.new()
	note.add_theme_stylebox_override("panel", Style.parchemin(8, 0.94))
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.add_child(Style.label(texte, 18, false, Style.ENCRE))
	hud_port.add_child(note)
	note.reset_size()
	note.position = Vector2(640 - note.size.x * 0.5, 650)
	var tw := create_tween()
	tw.tween_interval(5.0)
	tw.tween_property(note, "modulate:a", 0.0, 1.5)
	tw.tween_callback(note.queue_free)


func arriver() -> void:
	etat = "arrive"
	anim = 0.0
	boutre.flip = false
	boutre.position.x = -260


func prendre_la_mer() -> void:
	if etat != "a_quai":
		return
	etat = "part"
	anim = 0.0
	if etal:
		etal.visible = false
	boutre.flip = true


func _process(delta: float) -> void:
	t += delta
	if boutre == null:
		return
	var y := boutre_cible.y
	for tr in trafic:
		var n: Node2D = tr[0]
		var v: float = tr[1]
		n.position.x += v * delta
		if v > 0.0 and n.position.x > 1340.0:
			n.position.x = -60.0
		elif v < 0.0 and n.position.x < -60.0:
			n.position.x = 1340.0
	if note_zeila:
		note_zeila.visible = not (etal and etal.visible)
	if barque:
		# La barque fait la navette entre la plage et le sambouk quand le marché est ouvert.
		# Elle avance par à-coups, au rythme des coups de rame.
		var vers := barque_cible if (etal and etal.visible) else Vector2(790, 412)
		var bp := barque.position
		var loin := bp.distance_to(vers) > 3.0
		var rame := maxf(0.0, sin(t * 3.2))
		if loin and sin(t * 3.2) > 0.0 and sin((t - delta) * 3.2) <= 0.0:
			Sons.jouer(self, "rames", -8.0, randf_range(0.95, 1.05))
		var pousse := (0.35 + 1.4 * rame) if loin else 0.0
		bp.x = move_toward(bp.x, vers.x, delta * 55.0 * pousse)
		bp.y = move_toward(bp.y, vers.y, delta * 25.0 * pousse) if absf(bp.y - vers.y) > 3.0 else vers.y + sin(t * 1.7 + 1.0) * 2.0
		barque.position = bp
		if barque.region_enabled:
			var image := int(fposmod(t * 3.2 - PI * 0.5, TAU) / TAU * 4.0) % 4 if loin else 0
			barque.region_rect = Rect2(image * 154, 0, 154, 52)
		if loin:
			barque.flip_h = vers.x < bp.x - 1.0
		barque.rotation = sin(t * 1.3) * 0.015 - (rame * 0.02 if loin else 0.0) * (-1.0 if barque.flip_h else 1.0)
	match etat:
		"arrive":
			# Le sambouk entre lancé, puis ralentit doucement jusqu'à son mouillage
			anim = minf(1.0, anim + delta / 5.5)
			var k := 1.0 - pow(1.0 - anim, 2.4)
			boutre.position = Vector2(lerpf(-260, boutre_cible.x, k), y)
			if anim >= 1.0:
				etat = "a_quai"
		"a_quai":
			boutre.position = Vector2(boutre_cible.x, y)
			# Lueur dorée sur le lieu survolé
			if zone_survol != "":
				var r: Rect2 = zones[zone_survol][0]
				lueur_quai.position = r.get_center()
				lueur_quai.scale = r.size / 110.0
				lueur_quai.modulate.a = 0.30 + 0.10 * sin(t * 3.0)
			else:
				lueur_quai.modulate.a = 0.0
		"part":
			anim = minf(1.0, anim + delta / 3.5)
			var k := anim * anim * (1.6 - 0.6 * anim)
			boutre.position = Vector2(lerpf(boutre_cible.x, -260, k), y)
			lueur_quai.modulate.a = 0.0
			if anim >= 1.0:
				etat = "parti"
				depart.emit()
