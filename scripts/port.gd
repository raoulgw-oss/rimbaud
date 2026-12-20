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
var bouton_mer: Button
var lueur_quai: Sprite2D
var titre: Label
var jeu: Node
var barque: Sprite2D
var note_zeila: Control


func construire(id: String) -> void:
	port_id = id
	boutons_achat.clear()
	boutons_vente.clear()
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
		note_zeila = note


# ---------- Le marché ----------

var marche_panel: PanelContainer
var marche_info: Label
var marche_retour: Label
var boutons_achat: Array[Button] = []
var boutons_vente: Array[Button] = []
var barque_cible := Vector2(790, 412)


const Icone := preload("res://scripts/icone.gd")

var lignes := {}   # marchandise -> {"cale": Label, "ailleurs": Label}


func _autre_port() -> String:
	return "zeila" if port_id == "aden" else "aden"


func _creer_marche(hud: CanvasLayer) -> void:
	var m: Dictionary = Reglages.MARCHES[port_id]
	lignes = {}
	marche_panel = PanelContainer.new()
	marche_panel.add_theme_stylebox_override("panel", Style.parchemin(12, 0.97))
	marche_panel.visible = false
	hud.add_child(marche_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	marche_panel.add_child(vb)
	# En tête : le portrait du marchand (s'il est peint), son nom et un mot d'accueil
	var tete := HBoxContainer.new()
	tete.add_theme_constant_override("separation", 14)
	vb.add_child(tete)
	var chemin := "res://art/portraits/%s.png" % m.get("portrait", "")
	if ResourceLoader.exists(chemin):
		var cadre_p := PanelContainer.new()
		var sp := Style.parchemin(4, 1.0)
		sp.shadow_size = 3
		cadre_p.add_theme_stylebox_override("panel", sp)
		var portrait := TextureRect.new()
		portrait.texture = load(chemin)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		portrait.custom_minimum_size = Vector2(96, 120)
		cadre_p.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		cadre_p.add_child(portrait)
		tete.add_child(cadre_p)
	var noms := VBoxContainer.new()
	noms.alignment = BoxContainer.ALIGNMENT_CENTER
	noms.add_child(Style.label(m.marchand, 26, true))
	var mot := Style.label(m.get("mot", ""), 17, false, Style.ENCRE_DOUCE)
	noms.add_child(mot)
	tete.add_child(noms)
	# Une ligne par marchandise : icône, prix ici, prix connu à l'autre port, cale, boutons
	for sorte in [m.vend, m.achete]:
		var vend_ici: bool = sorte == m.vend
		var cadre := PanelContainer.new()
		var st := Style.parchemin(8, 0.6)
		st.shadow_size = 0
		cadre.add_theme_stylebox_override("panel", st)
		vb.add_child(cadre)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		cadre.add_child(h)
		h.add_child(Icone.creer(sorte, 64))
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 2)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(col)
		var titre_l := Style.label(Reglages.MARCHANDISES[sorte].capitalize(), 22, true)
		col.add_child(titre_l)
		var prix: int = m.prix_vente if vend_ici else m.prix_achat
		col.add_child(Style.label(("Il en vend : %d thalers le sac" if vend_ici else "Il en achète : %d thalers le sac") % prix, 18, false, Style.ENCRE))
		var ailleurs := Style.label("", 16, false, Style.ENCRE_DOUCE)
		col.add_child(ailleurs)
		var cale_l := Style.label("", 16, true, Style.ENCRE_DOUCE)
		col.add_child(cale_l)
		lignes[sorte] = {"ailleurs": ailleurs, "cale": cale_l}
		var bv := VBoxContainer.new()
		bv.add_theme_constant_override("separation", 6)
		bv.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_child(bv)
		if vend_ici:
			for q in [1, 5, 99]:
				var b := Style.bouton("Acheter %s" % ("le plein" if q == 99 else str(q)), 17)
				b.pressed.connect(acheter.bind(q))
				bv.add_child(b)
				boutons_achat.append(b)
		else:
			for q in [1, 99]:
				var b := Style.bouton("Vendre %s" % ("tout" if q == 99 else "1"), 17)
				b.pressed.connect(vendre.bind(q))
				bv.add_child(b)
				boutons_vente.append(b)
	# Bourse et cale
	var bas := HBoxContainer.new()
	bas.add_theme_constant_override("separation", 10)
	bas.add_child(Icone.creer("thaler", 36))
	marche_info = Style.label("", 19, true)
	marche_info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bas.add_child(marche_info)
	vb.add_child(bas)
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
	marche_panel.position = Vector2(1280 - marche_panel.size.x - 24, 96)
	if port_id == "zeila":
		barque_cible = boutre_cible + Vector2(150, -10)


func _maj_marche() -> void:
	var m: Dictionary = Reglages.MARCHES[port_id]
	var c: Dictionary = jeu.cale
	var autre := _autre_port()
	var nom_autre: String = Geo.PORTS[autre].nom
	var ma: Dictionary = Reglages.MARCHES[autre]
	for sorte in lignes:
		var l: Dictionary = lignes[sorte]
		var n: int = c.get(sorte, 0)
		l.cale.text = "Dans votre cale : %d sac%s" % [n, "s" if n > 1 else ""]
		if not jeu.visites.has(autre):
			l.ailleurs.text = "À %s : prix inconnu, vous n'y êtes jamais allé" % nom_autre
		else:
			var age := int(jeu.jour()) - int(jeu.visites[autre])
			var quand := "aujourd'hui" if age <= 0 else ("hier" if age == 1 else "il y a %d jours" % age)
			var prix_autre: int = ma.prix_achat if ma.achete == sorte else ma.prix_vente
			var verbe := "on vous l'achète" if ma.achete == sorte else "on le vend"
			l.ailleurs.text = "À %s : %s %d thalers (vu %s)" % [nom_autre, verbe, prix_autre, quand]
	marche_info.text = "%d thalers · cale %d / %d sacs" % [jeu.thalers, jeu.sacs(), Reglages.CALE]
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
	Sons.jouer(self, "pieces", -6.0)
	jeu.cale[m.vend] = jeu.cale.get(m.vend, 0) + n
	jeu.cout_achat[m.vend] = jeu.cout_achat.get(m.vend, 0) + n * m.prix_vente
	marche_retour.text = "Vous chargez %d sac%s de %s : −%d thalers." % [n, "s" if n > 1 else "", Reglages.MARCHANDISES[m.vend], n * m.prix_vente]
	_maj_marche()
	jeu.maj_bourse()


func vendre(q: int) -> void:
	var m: Dictionary = Reglages.MARCHES[port_id]
	var avant: int = jeu.cale.get(m.achete, 0)
	var n := mini(q, avant)
	if n <= 0:
		return
	var gain: int = n * m.prix_achat
	# Bénéfice : ce que la marchandise vendue avait coûté
	var cout_total: int = jeu.cout_achat.get(m.achete, 0)
	var cout := int(round(float(cout_total) * n / avant))
	jeu.cout_achat[m.achete] = cout_total - cout
	jeu.thalers += gain
	Sons.jouer(self, "pieces", -4.0)
	jeu.cale[m.achete] -= n
	marche_retour.text = "Vous vendez %d sac%s de %s : +%d thalers.\nBénéfice : %+d thalers sur ce que vous aviez payé." % [n, "s" if n > 1 else "", Reglages.MARCHANDISES[m.achete], gain, gain - cout]
	_maj_marche()
	jeu.maj_bourse()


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
	if marche_panel:
		marche_panel.visible = false
	boutre.flip = true
	bouton_mer.visible = false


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
		note_zeila.visible = not (marche_panel and marche_panel.visible)
	if barque:
		# La barque fait la navette entre la plage et le sambouk quand le marché est ouvert.
		# Elle avance par à-coups, au rythme des coups de rame.
		var vers := barque_cible if (marche_panel and marche_panel.visible) else Vector2(790, 412)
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
				bouton_mer.visible = true
		"a_quai":
			boutre.position = Vector2(boutre_cible.x, y)
			lueur_quai.modulate.a = 0.35 + 0.15 * sin(t * 2.5)
		"part":
			anim = minf(1.0, anim + delta / 3.5)
			var k := anim * anim * (1.6 - 0.6 * anim)
			boutre.position = Vector2(lerpf(boutre_cible.x, -260, k), y)
			lueur_quai.modulate.a = 0.0
			if anim >= 1.0:
				etat = "parti"
				depart.emit()
