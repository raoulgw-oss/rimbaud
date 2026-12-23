extends Node2D
## Le port : un tableau vu depuis la mer. Le boutre arrive tout seul au quai.

signal depart

const Oiseaux := preload("res://scripts/oiseaux.gd")
const NavirePort := preload("res://scripts/navire_port.gd")
const Passagers := preload("res://scripts/passagers.gd")
const Sons := preload("res://scripts/sons.gd")
const Quete := preload("res://scripts/quete_bardey.gd")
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
var ombre_barque: Sprite2D
var clapot := 3.0


func construire(id: String) -> void:
	if a_terre():
		remonter_a_bord()
	_retablir_rade()
	port_id = id
	barque = null
	note_zeila = null
	ombre_barque = null
	plans.clear()
	_peints.clear()
	trafic.clear()
	for c in get_children():
		c.queue_free()
	if id == "aden":
		_aden()
	elif id == "tadjourah":
		_tadjourah()
	elif id == "berbera":
		_berbera()
	else:
		_zeila()
	_interface()
	var amb := "%s_ambiance" % id
	if not ResourceLoader.exists("res://art/sons/%s.ogg" % amb):
		amb = "zeila_ambiance"   # Berbera : en attendant ses propres bruits (#53)
	ambiance_2d = Sons.ambiance(self, amb)
	arriver()


func _img(chemin: String, pos: Vector2, profondeur := 0.0) -> Sprite2D:
	## Un plan du décor. Profondeur 0 = fixe (ciel), 1 = premier plan (glisse le plus).
	if not ResourceLoader.exists(chemin):
		return null
	var s := Sprite2D.new()
	s.texture = load(chemin)
	s.centered = false
	s.position = pos
	add_child(s)
	_peints.append([s, chemin])
	if profondeur > 0.0:
		plans.append([s, profondeur, pos.x])
	return s


var _peints: Array = []    # [image, fichier] : le tableau peint de ce port


func _ranger_tableau(ranger: bool) -> void:
	## Derrière la vue 3D, le tableau peint ne se voit pas : ses images rendent leur place dans la
	## carte graphique (512 Mo sur le PC de Gwendal) et reviennent si l'on repasse au tableau.
	for p in _peints:
		if not is_instance_valid(p[0]):
			continue
		if ranger and p[0].texture:
			p[1] = p[0].texture.resource_path   # la barque de Zeila change d'image en route
			p[0].texture = null
		elif not ranger and p[0].texture == null:
			p[0].texture = load(p[1])
	for n in get_children():
		if n is NavirePort:
			n.ranger(ranger)


var plans: Array = []      # [nœud, profondeur, x de base] : la parallaxe
var decalage := 0.0        # décalage du premier plan, en pixels
var souris_x := 640.0


func _brume(chemin: String) -> void:
	# Brume légère étirée sur toute la largeur, entre les montagnes et la ville
	var b := _img(chemin, Vector2(0, 210))
	if b:
		b.scale = Vector2(1280.0 / b.texture.get_width(), 1.0)


func _parallaxe(delta: float) -> void:
	# Le décor se met en place quand le sambouk arrive, puis suit doucement la souris
	var cible := 0.0
	match etat:
		"arrive":
			cible = 52.0 * (1.0 - (1.0 - pow(1.0 - anim, 2.4)))
		"part":
			cible = 52.0 * anim * anim
		_:
			cible = 10.0 * clampf((640.0 - souris_x) / 640.0, -1.0, 1.0)
	decalage = lerpf(decalage, cible, 1.0 - exp(-4.0 * delta)) if etat == "a_quai" else cible
	for p in plans:
		var n: Node2D = p[0]
		if is_instance_valid(n):
			n.position.x = p[2] + decalage * p[1]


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
	_img("res://art/cote.png", Vector2(245, 49), 0.10)
	_brume("res://art/relief/aden_brume.png")
	# Au loin : un baghlah au mouillage et un beden qui rentre de la pêche
	_navire_lointain("baghlah", Vector2(395, 318), 0.16, 0.0, 0.8)
	_navire_lointain("beden", Vector2(-60, 332), 0.22, 9.0, 0.6)
	_img("res://art/ville.png", Vector2(540, 146), 0.30)
	_img("res://art/aden/agence_bardey.png", Vector2(0, 0), 0.30)  # ticket Codex #26
	_img("res://art/relief/aden_ombre_quai.png", Vector2(668, 346), 0.54)
	_img("res://art/quai.png", Vector2(656, 318), 0.54)
	# La foule du port : sur le front de mer et sur la jetée
	var foule := Passants.new()
	foule.chemins = [
		[Vector2(565, 343), Vector2(1270, 343)],
		[Vector2(600, 337), Vector2(1180, 337)],
		[Vector2(730, 452), Vector2(1140, 350)],
	]
	foule.nombre = [7, 5, 4]
	plans.append([foule, 0.40, 0.0])
	foule.taille = 15.0
	foule.y0 = 343.0
	foule.perspective = 0.006
	add_child(foule)
	boutre_cible = Vector2(503, 576)
	_boutre()
	_img("res://art/relief/aden_basalte.png", Vector2(940, 596), 1.0)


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
	_img("res://art/zeila/ville.png", Vector2(306, 177), 0.16)
	_brume("res://art/relief/zeila_brume.png")
	_img("res://art/zeila/banc.png", Vector2(0, 266))
	# Les porteurs vont et viennent entre la ville et le bord de l'eau
	var foule := Passants.new()
	foule.chemins = [
		[Vector2(330, 304), Vector2(1240, 306)],
		[Vector2(560, 302), Vector2(700, 340)],
		[Vector2(900, 302), Vector2(980, 342)],
	]
	foule.nombre = [6, 2, 2]
	plans.append([foule, 0.16, 0.0])
	foule.taille = 14.0
	foule.y0 = 300.0
	foule.perspective = 0.04
	foule.pieds_dans_l_eau = true
	add_child(foule)
	ombre_barque = _img("res://art/relief/ombre_barque.png", Vector2(782, 456))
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
	_img("res://art/relief/zeila_corail.png", Vector2(925, 610), 1.0)


func _berbera() -> void:
	# Berbera et sa foire d'hiver (#53) : calques de Codex dans art/berbera/, placés par calage.json
	var d := "res://art/berbera/"
	var cal = null
	if FileAccess.file_exists(d + "calage.json"):
		cal = JSON.parse_string(FileAccess.get_file_as_string(d + "calage.json"))
	if cal is Dictionary and cal.has("plans"):
		for pl in cal.plans:
			var coin: Array = pl.get("coin", [0, 0])
			_img(d + str(pl.fichier), Vector2(coin[0], coin[1]), float(pl.get("profondeur", 0.0)))
	var foule := Passants.new()
	foule.chemins = [[Vector2(200, 304), Vector2(1200, 306)], [Vector2(560, 302), Vector2(700, 300)], [Vector2(900, 303), Vector2(1000, 338)]]
	if cal is Dictionary and cal.has("chemins"):
		foule.chemins = []
		for ch in cal.chemins:
			foule.chemins.append([Vector2(ch[0][0], ch[0][1]), Vector2(ch[1][0], ch[1][1])])
	foule.nombre = []
	for i in foule.chemins.size():
		foule.nombre.append(6 if i == 0 else 2)
	plans.append([foule, 0.16, 0.0])
	foule.taille = 14.0
	foule.y0 = 300.0
	foule.perspective = 0.04
	foule.pieds_dans_l_eau = true
	foule.lumiere = Color(1.0, 0.80, 0.55)
	add_child(foule)
	add_child(Oiseaux.new())
	boutre_cible = Vector2(420, 579)
	if cal is Dictionary and cal.has("mouillage"):
		boutre_cible = Vector2(cal.mouillage[0], cal.mouillage[1])
	_boutre()


func _tadjourah() -> void:
	# Tadjourah à l'aube (ticket Codex #36). Les calques de Codex font 1280 × 720, placés en (0, 0).
	var d := "res://art/tadjourah/"
	_img(d + "ciel.png", Vector2.ZERO)
	_img(d + "montagnes.png", Vector2.ZERO, 0.06)
	_img(d + "eau.png", Vector2.ZERO)
	_img(d + "ville.png", Vector2.ZERO, 0.16)
	_img(d + "plage.png", Vector2.ZERO, 0.30)
	var foule := Passants.new()
	foule.chemins = [[Vector2(330, 304), Vector2(1100, 306)], [Vector2(600, 302), Vector2(680, 340)]]
	foule.nombre = [4, 2]
	plans.append([foule, 0.16, 0.0])
	foule.taille = 14.0
	foule.y0 = 300.0
	foule.perspective = 0.04
	foule.pieds_dans_l_eau = true
	add_child(foule)
	var o := Oiseaux.new()
	o.couleur = Color(0.30, 0.22, 0.25, 0.7)
	add_child(o)
	boutre_cible = Vector2(420, 579)
	_boutre()


func _boutre() -> void:
	boutre = NavirePort.new()
	boutre.modele = "sambouk"
	boutre.position = Vector2(-220, boutre_cible.y)
	add_child(boutre)
	passagers = null
	passagers_barque = null


# ---------- Rimbaud à bord (quête « Le commis de Bardey ») ----------

var passagers: Node2D
var passagers_barque: Node2D
var debarquement := ""      # "" ; "appel" : la barque vient les chercher ; "retour" : elle les mène à la plage


var moutons_pont: Sprite2D


func _maj_moutons(delta: float) -> void:
	## Les moutons de la foire de Berbera, serrés sur le pont (image de Codex, #54)
	if jeu == null or boutre == null or boutre.corps == null:
		return
	var a_bord: bool = jeu.quete.get("foire", "") == "a_bord"
	if moutons_pont == null:
		if not a_bord or not ResourceLoader.exists("res://art/navires/moutons_pont.png"):
			return
		moutons_pont = Sprite2D.new()
		moutons_pont.texture = load("res://art/navires/moutons_pont.png")
		moutons_pont.centered = false
		moutons_pont.position = Vector2(-78, -61)
		moutons_pont.modulate.a = 0.0
		boutre.corps.add_child(moutons_pont)
	var envers: bool = (boutre.corps as Sprite2D).flip_h
	moutons_pont.scale.x = -1.0 if envers else 1.0
	moutons_pont.position.x = 78.0 if envers else -78.0
	moutons_pont.modulate.a = move_toward(moutons_pont.modulate.a, 1.0 if a_bord else 0.0, delta * 1.5)


func _creer_passagers() -> void:
	# Rimbaud et Righas sur le pont quand ils sont à bord (la coque existe une fois le port affiché)
	if passagers or boutre == null or boutre.corps == null:
		return
	passagers = Passagers.new()
	boutre.corps.add_child(passagers)
	var a_bord: bool = jeu != null and jeu.quete.etat == "a_bord"
	passagers.alpha = 1.0 if a_bord else 0.0
	passagers.cible_alpha = passagers.alpha
	if barque:
		passagers_barque = Passagers.new()
		passagers_barque.en_barque = true
		passagers_barque.alpha = 0.0
		passagers_barque.cible_alpha = 0.0
		barque.add_child(passagers_barque)


var rimbaud_plage: Sprite2D
var caravane_plage: Sprite2D
var rimbaud_marche_x := -1.0
var MARCHE_RIMBAUD: Texture2D = load("res://art/rimbaud/marche.png") if ResourceLoader.exists("res://art/rimbaud/marche.png") else null


func _maj_rimbaud_plage(delta: float) -> void:
	# À Zeila, tant que la caravane est retenue, Rimbaud attend près des chameaux
	if port_id != "zeila" or jeu == null:
		return
	var attend: bool = jeu.quete.get("caravane", "") in ["retenue", "dattes"] and debarquement == ""
	if rimbaud_plage == null:
		if not ResourceLoader.exists("res://art/rimbaud/pont.png"):
			return
		rimbaud_plage = Sprite2D.new()
		rimbaud_plage.texture = load("res://art/rimbaud/pont.png")
		rimbaud_plage.centered = false
		rimbaud_plage.offset = Vector2(-15, -70)
		rimbaud_plage.scale = Vector2(0.3, 0.3)     # 21 px : à l'échelle des chameaux
		rimbaud_plage.position = Vector2(1062, 318)
		rimbaud_plage.modulate.a = 0.0
		add_child(rimbaud_plage)
		plans.append([rimbaud_plage, 0.16, 1062.0])
		# Les chameaux couchés de la caravane (Codex #52), visibles en même temps que Rimbaud
		if ResourceLoader.exists("res://art/zeila/caravane.png"):
			caravane_plage = Sprite2D.new()
			caravane_plage.texture = load("res://art/zeila/caravane.png")
			caravane_plage.centered = false
			caravane_plage.modulate.a = 0.0
			add_child(caravane_plage)
			move_child(caravane_plage, rimbaud_plage.get_index())
			plans.append([caravane_plage, 0.16, 0.0])
	if attend and rimbaud_plage.modulate.a <= 0.0 and ResourceLoader.exists("res://art/rimbaud/marche.png"):
		# Il descend de la barque et marche sur le sable jusqu'aux chameaux (marche de Codex, #24)
		rimbaud_marche_x = 830.0
	if rimbaud_marche_x >= 0.0:
		rimbaud_marche_x = move_toward(rimbaud_marche_x, 1062.0, delta * 26.0)
		if rimbaud_plage.texture != MARCHE_RIMBAUD:
			rimbaud_plage.texture = MARCHE_RIMBAUD
			rimbaud_plage.hframes = 8
			rimbaud_plage.offset = Vector2(-16, -64)
			rimbaud_plage.scale = Vector2(0.34, 0.34)
		rimbaud_plage.frame = int(t * 9.0) % 8
		rimbaud_plage.position.y = 318
		for pl in plans:
			if pl[0] == rimbaud_plage:
				pl[2] = rimbaud_marche_x
		if rimbaud_marche_x >= 1062.0:
			# Arrivé : il attend, immobile, près des chameaux
			rimbaud_marche_x = -1.0
			rimbaud_plage.texture = load("res://art/rimbaud/pont.png")
			rimbaud_plage.hframes = 1
			rimbaud_plage.frame = 0
			rimbaud_plage.offset = Vector2(-15, -70)
			rimbaud_plage.scale = Vector2(0.3, 0.3)
	rimbaud_plage.modulate.a = move_toward(rimbaud_plage.modulate.a, 1.0 if attend else 0.0, delta * 1.5)
	if caravane_plage:
		caravane_plage.modulate.a = rimbaud_plage.modulate.a


func embarquer_passagers() -> void:
	if passagers:
		passagers.cible_alpha = 1.0


func debarquer_passagers() -> void:
	if passagers == null:
		return
	if barque == null:
		passagers.cible_alpha = 0.0
		return
	debarquement = "appel"


func _maj_debarquement() -> void:
	if debarquement == "" or barque == null or passagers == null:
		return
	var pres_du_boutre := boutre_cible + Vector2(150, -10)
	if debarquement == "appel" and barque.position.distance_to(pres_du_boutre) < 4.0:
		passagers.cible_alpha = 0.0
		passagers_barque.cible_alpha = 1.0
		if passagers.alpha <= 0.05:
			debarquement = "retour"
	elif debarquement == "retour" and barque.position.distance_to(Vector2(790, 412)) < 4.0:
		passagers_barque.cible_alpha = 0.0
		if passagers_barque.alpha <= 0.05:
			debarquement = ""
			# Tout le monde est sur la plage… mais l'abban refuse de partir
			if jeu and jeu.quete.get("caravane", "") == "retenue":
				get_tree().create_timer(1.5).timeout.connect(func(): Quete.caravane_retenue(jeu))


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
	titre = Style.label(Geo.PORTS[port_id].nom.to_upper() + ("" if port_id == "aden" else (" · la foire" if port_id == "berbera" else " · le mouillage")), 34, true)
	p.add_child(titre)
	hud.add_child(p)
	p.reset_size()
	# En haut à droite, dans le ciel libre : centré, le tableau de bord le recouvrait dès qu'une
	# mission y ajoutait des lignes (Berbera, moutons à bord)
	p.position = Vector2(1020 if port_id == "aden" else roundf(1264 - p.size.x), 16)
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
			"agence": [Rect2(560, 262, 200, 84), "✉  L'agence Bardey"],
			"marche": [Rect2(560, 150, 720, 195), "⚖  Le marché : %s" % m.marchand],
			"mer": [Rect2(boutre_cible.x - 170, boutre_cible.y - 230, 340, 250), "⚓  Prendre la mer"],
			"terre": [Rect2(665, 345, 500, 130), "⇣  Descendre à terre"],
		}
	else:
		zones = {
			"caravane": [Rect2(1060, 255, 190, 75), "⚑  La caravane Bardey"],
			"marche": [Rect2(310, 180, 920, 125), "⚖  Le marché : %s" % m.marchand],
			"mer": [Rect2(boutre_cible.x - 170, boutre_cible.y - 230, 340, 250), "⚓  Reprendre la mer"],
		}
		if port_id != "zeila":
			zones.erase("caravane")
		if port_id == "berbera":
			# La ville égyptienne et les huttes du marché au centre, les bêtes de la foire à droite
			zones["marche"][0] = Rect2(330, 200, 560, 110)
			zones["foire"] = [Rect2(890, 230, 360, 90), "♈  La foire aux moutons"]
		var note := PanelContainer.new()
		note.add_theme_stylebox_override("panel", Style.parchemin(8, 0.9))
		note.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var texte_note := "Pas de quai à Zeila : les navires mouillent au large,\net les barques font la navette avec la plage."
		if port_id == "tadjourah":
			texte_note = "Tadjourah, petit sultanat afar : le sel du lac Assal\npart d'ici vers le Choa, à dos de chameau."
		elif port_id == "berbera":
			texte_note = "Berbera, port égyptien : d'octobre à avril, la foire\nattire les caravanes de l'Ogaden et de Harar."
		note.add_child(Style.label(texte_note, 16, false, Style.ENCRE_DOUCE))
		hud.add_child(note)
		note.reset_size()
		note.position = Vector2(roundf(1264 - note.size.x), 98)   # sous le nom du port, sans le toucher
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
		if id != "marche" and id != "agence" and id != "terre" and etat != "a_quai":
			continue
		if id == "agence" and not Quete.agence_ouverte(jeu):
			continue
		if id == "caravane" and not Quete.caravane_ouverte(jeu):
			continue
		if id == "foire" and not Quete.Foire.foire_ouverte(jeu):
			continue
		if (zones[id][0] as Rect2).has_point(p):
			return id
	return ""


func _unhandled_input(e: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if e is InputEventMouseMotion:
		var p: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * e.position
		souris_x = p.x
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
		if z == "agence":
			Quete.ouvrir_agence(jeu)
		elif z == "caravane":
			Quete.ouvrir_caravane(jeu)
		elif z == "foire":
			Quete.Foire.foire(jeu)
		elif z == "terre":
			descendre_a_terre()
		elif z == "marche":
			ouvrir_marche()
		else:
			prendre_la_mer()
		get_viewport().set_input_as_handled()


# ---------- Le marché ----------

var barque_cible := Vector2(790, 412)


const Icone := preload("res://scripts/icone.gd")



# ---------- À terre : la rue du quai (Aden) ----------

const Port3D := preload("res://scripts/port3d.gd")
var ambiance_2d: AudioStreamPlayer   # l'ambiance du tableau peint, coupée à terre en 3D
var sans_scenes_d_arrivee := false   # on rentre au port qu'on vient de quitter
var quai_couche: Port3D   # la visite à pied, quand on est à terre


func descendre_a_terre(en_arrivant := false) -> void:
	## Règle 14 : le port se visite en vraie 3D, dans la scène livrée par Codex
	if quai_couche or not Port3D.existe(port_id):
		return
	var t0 := Time.get_ticks_msec()
	var v := Port3D.new()
	v.port = self
	v.jeu = jeu
	v.en_arrivant = en_arrivant
	quai_couche = v
	add_child(v)
	# Temps d'ouverture de la vue 3D, noté dans le journal de partie (mesure du gain)
	var duree := (Time.get_ticks_msec() - t0) / 1000.0
	_mesurer_ouverture(v, duree)
	v.remonter.connect(remonter_a_bord)
	visible = false        # le tableau 2D du port se cache derrière
	_ranger_tableau(true)
	# Gwendal (0.14.8) : « on entend des dromadaires sur la plage sans en voir aucun ». La vue 3D a
	# ses propres bruits ; celle du tableau peint ne doit pas jouer par-dessus.
	if is_instance_valid(ambiance_2d):
		ambiance_2d.stream_paused = true
	if hud_port:
		hud_port.visible = false


func _mesurer_ouverture(v: Node, duree: float) -> void:
	## Les premières images d'une vue 3D coûtent cher (la carte graphique prépare ses matières) :
	## on compte jusqu'à la 5e image, et on le note dans le journal de partie.
	var t0 := Time.get_ticks_msec()
	for i in 5:
		await RenderingServer.frame_post_draw
	if not is_instance_valid(v):
		return
	var premieres := (Time.get_ticks_msec() - t0) / 1000.0
	print("Vue 3D %s : ouverte en %.2f s (attente du chargement %.2f s), 5 premières images %.2f s" % [port_id, duree, v.attente_chargement, premieres])
	Journal.noter("Vue 3D (%s) : %.1f s pour l'ouvrir (dont %.1f s à attendre le chargement), %.1f s pour les premières images." % [port_id.capitalize(), duree, v.attente_chargement, premieres])


func remonter_a_bord() -> void:
	if quai_couche == null:
		return
	quai_couche.queue_free()
	quai_couche = null
	if is_instance_valid(ambiance_2d):
		ambiance_2d.stream_paused = false
	_ranger_tableau(false)
	visible = true
	if hud_port:
		hud_port.visible = true


func montrer_sans_attendre() -> void:
	if quai_couche:
		quai_couche.synchroniser_dans_le_noir()


func a_terre() -> bool:
	return quai_couche != null


# L’étal vit dans son propre CanvasLayer. La rade reste active, son compris.
var _rade_masquee := false
var _hud_masque: CanvasLayer

func _retablir_rade() -> void:
	if not _rade_masquee:
		return
	visible = true
	if is_instance_valid(_hud_masque):
		_hud_masque.visible = true
	_hud_masque = null
	_rade_masquee = false


func ouvrir_marche() -> void:
	# Bourse vide, ou sacs confiés à livrer : le marchand parle d'abord (depannage.gd), puis on commerce
	if jeu and preload("res://scripts/depannage.gd").au_comptoir(jeu, port_id):
		return
	# À terre dans le port en 3D, on commerce dans la vraie échoppe (pas de fenêtre peinte)
	# Le marchand en volume : Saïd à Aden, Abdi à Zeila (repères marchand_/marchandise_<nom>)
	var qui: String = {"aden": "said", "zeila": "abdi"}.get(port_id, "") if a_terre() else ""
	etal.entrer_en_scene(quai_couche.scene if a_terre() else null, qui)
	etal.ouvrir()
	if visible and etal.tex_fond != null and etal.plans_etal.is_empty():
		_rade_masquee = true
		visible = false
		if hud_port and hud_port.visible:
			_hud_masque = hud_port
			hud_port.visible = false
	if port_id == "zeila":
		barque_cible = boutre_cible + Vector2(150, -10)


var _pieces_avant := -10.0

func _pieces() -> void:
	# Le bruit des pièces, discret (Gwendal, 0.7) et pas plus de 3 fois par seconde
	if t - _pieces_avant < 0.33:
		return
	_pieces_avant = t
	Sons.jouer(self, "pieces", -17.0, randf_range(0.95, 1.05))


func acheter(q: int) -> int:
	## Acheter q sacs au marchand (au prix du jour). Rend le nombre de sacs achetés.
	var m: Dictionary = Reglages.MARCHES[port_id]
	var prix: int = jeu.commerce.prix_vente(port_id, jeu.jour())
	var n := mini(q, mini(jeu.cale_max() - jeu.sacs(), int(jeu.thalers / prix)))
	if n <= 0:
		return 0
	jeu.thalers -= n * prix
	_pieces()
	jeu.cale[m.vend] = jeu.cale.get(m.vend, 0) + n
	jeu.cout_achat[m.vend] = jeu.cout_achat.get(m.vend, 0) + n * prix
	jeu.noter_prix(port_id)
	jeu.maj_bourse()
	return n


func vendre(q: int) -> Array:
	## Vendre q sacs, un par un : chaque sac fait baisser le prix du suivant.
	## Rend [sacs vendus, recette, bénéfice sur le prix payé].
	var m: Dictionary = etal.m   # la sorte qu'il nous prend en ce moment (Zeila prend dattes ou sel)
	var avant: int = jeu.cale.get(m.achete, 0)
	var n := mini(q, avant)
	if n <= 0:
		return [0, 0, 0]
	var recette := 0
	for i in n:
		recette += jeu.commerce.prix_achat(port_id, jeu.jour(), m.achete)
		jeu.commerce.vendu(port_id, jeu.jour(), 1)
	# Bénéfice : ce que la marchandise vendue avait coûté
	var cout_total: int = jeu.cout_achat.get(m.achete, 0)
	var cout := int(round(float(cout_total) * n / avant))
	jeu.cout_achat[m.achete] = cout_total - cout
	jeu.thalers += recette
	_pieces()
	jeu.cale[m.achete] -= n
	# Le voyage en cours, pour le bilan
	jeu.voyage.recette += recette
	jeu.voyage.sacs += n
	jeu.voyage.cout += cout
	jeu.voyage.sorte = m.achete
	jeu.noter_prix(port_id)
	jeu.maj_bourse()
	return [n, recette, recette - cout]


var _notes: Array = []        # les notes encore affichées, de haut en bas
const GAUCHE_NOTE := 624.0    # à droite du tableau (date, À faire, bourse)
const LARGEUR_NOTE := 620.0


func annoncer(texte: String, haut := -1.0, taille := 18) -> void:
	## Une note qui s'efface toute seule. `haut` : hauteur dans la fenêtre (sinon la place habituelle)
	if not texte.begins_with("Essai") and not texte.begins_with("Signalé n°"):
		Journal.noter("Annonce : " + texte.replace("\n", " "))
	var note := PanelContainer.new()
	note.add_theme_stylebox_override("panel", Style.parchemin(8, 0.94))
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.add_child(Style.label(texte, taille, false, Style.ENCRE))
	# Dans la rue en 3D, la note passe par-dessus la scène (le tableau du port est caché)
	(quai_couche if quai_couche else hud_port).add_child(note)
	note.reset_size()
	# À pied en 3D, en haut sous le nom du port : le bas de l'écran est au bandeau de la scène (Gwendal, 19 h 08)
	note.position = Vector2(640 - note.size.x * 0.5, haut if haut >= 0.0 else (70.0 if quai_couche else 650.0))
	if quai_couche and haut < 0.0:
		# Gwendal (0.14.11) : la note recouvrait la ligne « À faire ». Elle se range à droite du
		# tableau, sur deux lignes s'il le faut.
		var l: Label = note.get_child(0)
		if note.size.x > LARGEUR_NOTE:
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size.x = LARGEUR_NOTE - 40.0
			note.reset_size()
		note.position.x = clampf(640 - note.size.x * 0.5, GAUCHE_NOTE, 1270.0 - note.size.x)
		# Deux notes à la suite se rangent l'une sous l'autre, jamais l'une sur l'autre
		_notes = _notes.filter(func(n): return is_instance_valid(n) and not n.is_queued_for_deletion())
		if _notes.size() >= 3:
			_notes.pop_front().queue_free()
			for i in _notes.size():
				_notes[i].position.y = 70.0 if i == 0 else _notes[i - 1].position.y + _notes[i - 1].size.y + 6.0
		if not _notes.is_empty():
			note.position.y = _notes[-1].position.y + _notes[-1].size.y + 6.0
		_notes.append(note)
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
	if a_terre():
		# Départ depuis le port en 3D : la scène reste à l'écran pendant le fondu,
		# puis le jeu la ferme en ouvrant la carte (plus de départ en 2D).
		etat = "parti"
		if etal:
			etal.visible = false
		depart.emit()
		return
	etat = "part"
	anim = 0.0
	if etal:
		etal.visible = false
	boutre.flip = true


func _process(delta: float) -> void:
	if _rade_masquee and (not etal.visible or etal.en_partance):
		_retablir_rade()
	t += delta
	if boutre == null:
		return
	_creer_passagers()
	_maj_rimbaud_plage(delta)
	_maj_moutons(delta)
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
		_maj_debarquement()
		var vers := barque_cible if (etal and etal.visible) else Vector2(790, 412)
		if debarquement == "appel":
			vers = boutre_cible + Vector2(150, -10)
		var bp := barque.position
		var loin := bp.distance_to(vers) > 3.0
		var rame := maxf(0.0, sin(t * 3.2))
		if loin and sin(t * 3.2) > 0.0 and sin((t - delta) * 3.2) <= 0.0:
			Sons.jouer(self, "rames", -8.0, randf_range(0.95, 1.05))
		var pousse := (0.35 + 1.4 * rame) if loin else 0.0
		if debarquement != "":
			pousse *= 1.7   # les rameurs forcent : on attend Rimbaud sur la plage
		bp.x = move_toward(bp.x, vers.x, delta * 55.0 * pousse)
		bp.y = move_toward(bp.y, vers.y, delta * 25.0 * pousse) if absf(bp.y - vers.y) > 3.0 else vers.y + sin(t * 1.7 + 1.0) * 2.0
		barque.position = bp
		if ombre_barque:
			ombre_barque.position = bp + Vector2(-8, 44)
		if barque.region_enabled:
			var image := int(fposmod(t * 3.2 - PI * 0.5, TAU) / TAU * 4.0) % 4 if loin else 0
			barque.region_rect = Rect2(image * 154, 0, 154, 52)
		if loin:
			barque.flip_h = vers.x < bp.x - 1.0
		barque.rotation = sin(t * 1.3) * 0.015 - (rame * 0.02 if loin else 0.0) * (-1.0 if barque.flip_h else 1.0)
	_parallaxe(delta)
	if boutre:
		var au_mouillage := etat == "a_quai"
		if boutre.mouille != au_mouillage:
			boutre.mouille = au_mouillage
	# Le clapot contre la coque, de temps en temps, quand on est au mouillage
	if etat == "a_quai" and not (etal and etal.visible):
		clapot -= delta
		if clapot <= 0.0:
			clapot = randf_range(3.5, 7.0)
			Sons.jouer(self, "vagues_coque", -12.0, randf_range(0.92, 1.06))
	match etat:
		"arrive":
			# Le sambouk entre lancé, puis ralentit doucement jusqu'à son mouillage
			anim = minf(1.0, anim + delta / 3.6)   # moins d'attente à chaque escale
			var k := 1.0 - pow(1.0 - anim, 2.4)
			boutre.position = Vector2(lerpf(-260, boutre_cible.x, k) + decalage * 0.8, y)
			if anim >= 1.0:
				etat = "a_quai"
				# Arrivés à Zeila avec Rimbaud : la scène du départ pour Harar
				if jeu and sans_scenes_d_arrivee:
					sans_scenes_d_arrivee = false
				elif jeu:
					var scenes_d_arrivee := func():
						Quete.a_l_arrivee(jeu, port_id)
						# De retour à Zeila pendant que la caravane attend : l'abban vous fait signe
						if Quete.caravane_ouverte(jeu) and not Quete.a_pied(jeu, port_id):
							get_tree().create_timer(1.2).timeout.connect(func(): Quete.ouvrir_caravane(jeu))
					# En 3D, on laisse d'abord le joueur découvrir la rade et accoster
					if quai_couche and quai_couche.en_attente_accostage():
						quai_couche.apres_accostage(scenes_d_arrivee)
					else:
						scenes_d_arrivee.call()
		"a_quai":
			boutre.position = Vector2(boutre_cible.x + decalage * 0.8, y)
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
			boutre.position = Vector2(lerpf(boutre_cible.x, -260, k) + decalage * 0.8, y)
			lueur_quai.modulate.a = 0.0
			if anim >= 1.0:
				etat = "parti"
				depart.emit()
