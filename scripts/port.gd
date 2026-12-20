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
var barque: Sprite2D


func construire(id: String) -> void:
	port_id = id
	boutons_achat.clear()
	boutons_vente.clear()
	barque = null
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
	_img("res://art/zeila/ville.png", Vector2(306, 177))
	_img("res://art/zeila/banc.png", Vector2(0, 266))
	barque = _img("res://art/zeila/barque.png", Vector2(790, 412))
	var o := Oiseaux.new()
	o.couleur = Color(0.25, 0.25, 0.28, 0.7)
	add_child(o)
	boutre_cible = Vector2(358, 579)
	_boutre()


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
	titre = Style.label(Geo.PORTS[port_id].nom.to_upper() + ("" if port_id == "aden" else " · le mouillage"), 34, true)
	p.add_child(titre)
	p.position = Vector2(470, 16) if port_id == "zeila" else Vector2(1020, 16)
	hud.add_child(p)
	# Les lieux où l'on peut cliquer : étiquette à l'encre et lueur dorée
	lueur_quai = Sprite2D.new()
	lueur_quai.texture = Style.lueur()
	lueur_quai.modulate = Color(Style.OR, 0.0)
	lueur_quai.scale = Vector2(5.5, 2.0)
	hud.add_child(lueur_quai)
	bouton_mer = Style.bouton("⚓  Le quai : prendre la mer" if port_id == "aden" else "⚓  Le mouillage : reprendre la mer", 22)
	bouton_mer.pressed.connect(prendre_la_mer)
	bouton_mer.visible = false
	hud.add_child(bouton_mer)
	var m: Dictionary = Reglages.MARCHES[port_id]
	var marche := Style.bouton("⚖  Le marché : " + m.marchand.split(",")[0], 20)
	marche.pressed.connect(ouvrir_marche)
	hud.add_child(marche)
	_creer_marche(hud)
	if port_id == "aden":
		bouton_mer.position = Vector2(760, 418)
		lueur_quai.position = Vector2(900, 440)
		marche.position = Vector2(930, 270)
	else:
		bouton_mer.position = Vector2(560, 610)
		lueur_quai.position = Vector2(700, 630)
		marche.position = Vector2(300, 162)
		var note := PanelContainer.new()
		note.add_theme_stylebox_override("panel", Style.parchemin(8, 0.9))
		note.mouse_filter = Control.MOUSE_FILTER_IGNORE
		note.add_child(Style.label("Pas de quai à Zeila : les navires mouillent au large,\net les barques font la navette avec la plage.", 16, false, Style.ENCRE_DOUCE))
		note.position = Vector2(480, 86)
		hud.add_child(note)


# ---------- Le marché ----------

var marche_panel: PanelContainer
var marche_info: Label
var marche_retour: Label
var boutons_achat: Array[Button] = []
var boutons_vente: Array[Button] = []
var barque_cible := Vector2(790, 412)


func _creer_marche(hud: CanvasLayer) -> void:
	var m: Dictionary = Reglages.MARCHES[port_id]
	marche_panel = PanelContainer.new()
	marche_panel.add_theme_stylebox_override("panel", Style.parchemin(12, 0.97))
	marche_panel.visible = false
	hud.add_child(marche_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	marche_panel.add_child(vb)
	vb.add_child(Style.label(m.marchand, 26, true))
	vb.add_child(Style.label("Il vend %s : %d thalers le sac." % [Reglages.ARTICLES[m.vend][0], m.prix_vente], 19))
	var h1 := HBoxContainer.new()
	h1.add_theme_constant_override("separation", 8)
	for q in [1, 5, 99]:
		var b := Style.bouton("Acheter %s" % ("tout ce qui tient" if q == 99 else str(q)), 17)
		b.pressed.connect(acheter.bind(q))
		h1.add_child(b)
		boutons_achat.append(b)
	vb.add_child(h1)
	vb.add_child(Style.label("Il achète %s : %d thalers le sac." % [Reglages.ARTICLES[m.achete][1], m.prix_achat], 19))
	var h2 := HBoxContainer.new()
	h2.add_theme_constant_override("separation", 8)
	for q in [1, 99]:
		var b := Style.bouton("Vendre %s" % ("tout" if q == 99 else "1"), 17)
		b.pressed.connect(vendre.bind(q))
		h2.add_child(b)
		boutons_vente.append(b)
	vb.add_child(h2)
	marche_info = Style.label("", 18, true)
	vb.add_child(marche_info)
	marche_retour = Style.label("", 18, false, Style.ROUGE.darkened(0.2))
	vb.add_child(marche_retour)
	var fermer := Style.bouton("Fermer", 18)
	fermer.pressed.connect(func(): marche_panel.visible = false)
	vb.add_child(fermer)


func ouvrir_marche() -> void:
	marche_retour.text = ""
	_maj_marche()
	marche_panel.visible = true
	marche_panel.reset_size()
	marche_panel.position = Vector2(1280 - marche_panel.size.x - 24, 110)
	if port_id == "zeila":
		barque_cible = boutre_cible + Vector2(150, -10)


func _maj_marche() -> void:
	var m: Dictionary = Reglages.MARCHES[port_id]
	var c: Dictionary = jeu.cale
	marche_info.text = "Bourse : %d thalers · Cale : %d / %d sacs" % [jeu.thalers, jeu.sacs(), Reglages.CALE]
	if jeu.sacs() > 0:
		var parts := []
		for k in c:
			if c[k] > 0:
				parts.append("%d %s" % [c[k], Reglages.MARCHANDISES[k]])
		marche_info.text += "\nDans la cale : " + ", ".join(parts)
	for b in boutons_achat:
		b.disabled = jeu.thalers < m.prix_vente or jeu.sacs() >= Reglages.CALE
	for b in boutons_vente:
		b.disabled = c.get(m.achete, 0) <= 0


func acheter(q: int) -> void:
	var m: Dictionary = Reglages.MARCHES[port_id]
	var n := mini(q, mini(Reglages.CALE - jeu.sacs(), int(jeu.thalers / m.prix_vente)))
	if n <= 0:
		return
	jeu.thalers -= n * m.prix_vente
	jeu.cale[m.vend] = jeu.cale.get(m.vend, 0) + n
	marche_retour.text = "Vous chargez %d sac%s de %s : −%d thalers." % [n, "s" if n > 1 else "", Reglages.MARCHANDISES[m.vend], n * m.prix_vente]
	_maj_marche()
	jeu.maj_bourse()


func vendre(q: int) -> void:
	var m: Dictionary = Reglages.MARCHES[port_id]
	var n := mini(q, jeu.cale.get(m.achete, 0))
	if n <= 0:
		return
	jeu.thalers += n * m.prix_achat
	jeu.cale[m.achete] -= n
	marche_retour.text = "Vous vendez %d sac%s de %s : +%d thalers." % [n, "s" if n > 1 else "", Reglages.MARCHANDISES[m.achete], n * m.prix_achat]
	_maj_marche()
	jeu.maj_bourse()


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
	if marche_panel:
		marche_panel.visible = false
	boutre.flip_h = true
	bouton_mer.visible = false


func _process(delta: float) -> void:
	t += delta
	if boutre == null:
		return
	var y := boutre_cible.y + sin(t * 1.4) * 3.0
	if barque:
		# La barque fait la navette entre la plage et le sambouk quand le marché est ouvert
		var vers := barque_cible if (marche_panel and marche_panel.visible) else Vector2(790, 412)
		var bp := barque.position
		bp.x = move_toward(bp.x, vers.x, delta * 60.0)
		bp.y = move_toward(bp.y, vers.y, delta * 30.0) if absf(bp.y - vers.y) > 3.0 else vers.y + sin(t * 1.7 + 1.0) * 2.0
		barque.position = bp
		barque.flip_h = vers.x < bp.x - 1.0
		barque.rotation = sin(t * 1.3) * 0.015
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
