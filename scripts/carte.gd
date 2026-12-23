extends Node2D
## La carte marine : on tient la barre d'Aden à Zeila, vue de dessus.

signal arrivee(port_id: String)
signal intercepte   # le boutre de Tadjourah nous a rattrapés (quête du fugitif)

const VOILE_GAUCHE := preload("res://art/carte/sambouk_gauche.png")
const VOILE_DROITE := preload("res://art/carte/sambouk_droite.png")
const VOILE_AFFALEE := preload("res://art/carte/sambouk_affalee.png")
var voile_faseye: Texture2D = load("res://art/carte/sambouk_faseye.png") if ResourceLoader.exists("res://art/carte/sambouk_faseye.png") else null
const Boussole := preload("res://scripts/boussole.gd")
const Sons := preload("res://scripts/sons.gd")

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
var vignette_label: RichTextLabel
var vignette_panel: PanelContainer
var mode_auto := ""       # "direct" ou "bords"
var en_vue := false
var port_survole := ""
var en_attente := true
var bouton_marches: Button
var fenetre_marches: Control
var bouton_carnet: Button
var boutons_zoom: HBoxContainer
var ecume: Node2D                 # écume d'étrave du boutre et des voisins
var gouttes: Array = []           # [position, vitesse, âge]
var bloque := 0.0                 # secondes de jeu passées contre la côte en pilote automatique
const VAPEUR := preload("res://art/ui/carte/vapeur.png")
const BAGLAH_D := preload("res://art/ui/carte/baghlah_droite.png")
const BAGLAH_G := preload("res://art/ui/carte/baghlah_gauche.png")
var voisins: Array = []           # autres voiliers qui naviguent sur la carte
var cote_voile := 1.0             # côté de la voile, pour le virement
var bascule := 0.0                # 0..1 : la voile passe d'un bord à l'autre
var en_pause := false             # une scène s'ouvre en mer : le temps s'arrête
var poursuivant: Sprite2D
var poursuite := {}               # {pos, cap, delai (jours), fin}
var defilement := 0.0             # (ancien défilement : la carte entière tient maintenant à l'écran)
# Gwendal (21 déc.) : la carte doit apparaître entière. Elle est réduite pour tenir dans la hauteur
# de l'écran et posée à droite ; la colonne de gauche porte la bourse, les départs et la boussole.
const ECHELLE := 720.0 / 1040.0
const DECALAGE_X := 1280.0 - 1280.0 * ECHELLE
const COLONNE := DECALAGE_X       # largeur de la colonne de gauche (≈ 394)
# Carte élargie en 16:9 (ticket 67 de Codex) : si elle existe, elle remplit tout l'écran
const LARGE := "res://art/carte/fond_large.png"
const MARGE_LARGE := 400.0        # la carte actuelle commence à x = 400 dans l'image élargie
var large := false
var zoom := ECHELLE              # Gwendal : zoom et dézoom, bords fixes (molette, + et −)
const ZOOM_MAX := 1.4
var pan_manuel := 99.0             # secondes depuis le dernier glissement à la main
var glisse := false
var _trajet_droit := 0.0
const SYMBOLE := 1.3              # les bateaux grossissent un peu pour rester lisibles sur la carte réduite


func _ready() -> void:
	lueur_tex = Style.lueur()
	large = ResourceLoader.exists(LARGE)
	# Au départ, la carte remplit tout l'écran en largeur ; on dézoome pour la voir entière
	zoom = _zoom_couvre()
	scale = Vector2.ONE * zoom
	position = Vector2(-_bornes().position.x * zoom, 0)
	_borner_vue()
	_colonne()
	_dessiner_carte()
	_creer_vie()
	route = Node2D.new()
	route.draw.connect(_dessiner_route)
	add_child(route)
	sillage = Line2D.new()
	sillage.width = 7.0 * SYMBOLE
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
	ecume = Node2D.new()
	ecume.draw.connect(_dessiner_ecume)
	add_child(ecume)
	_creer_voisins()
	boutre = Sprite2D.new()
	boutre.texture = VOILE_DROITE
	boutre.offset = Vector2.ZERO
	add_child(boutre)
	_creer_interface()



# ---------- Le dessin de la carte (fait une seule fois) ----------

var couche_arriere: CanvasLayer


# Le même repère géographique au nord du golfe, en pixels de jeu.
const ATLAS_ORIGINE := Vector2((28.0 - 42.2) * 1280 / 3.74, (13.11 - 32.25) * 720 / 2.06)
const ATLAS_TAILLE := Vector2(44.0 * 1280 / 3.74, 24.25 * 720 / 2.06)
var atlas: Node2D
var region: Node2D
var rose: Sprite2D
var aide_atlas: Label
const Legende := preload("res://art/ui/carte/legende.gd")
var tableau: Legende
# Rectangles des cartouches en coordonnées du jeu. Rester synchronisé avec le tirage des noms.
const ETIQUETTES := {
	"aden": Rect2(971.5, 27, 193, 66),
	"tadjourah": Rect2(187, 387, 282, 66),
	"zeila": Rect2(180, 633, 210, 66),
	"berbera": Rect2(694, 946, 258, 100)   # Gwendal (0.14.4) : le bas du cartouche ne répondait plus
}


func _process(_delta: float) -> void:
	if tableau:
		tableau.actualiser()


func _placer_commandes() -> void:
	if not tableau or not bouton_marches:
		return
	bouton_marches.position = Vector2(10, tableau.position.y + tableau.size.y)
	bouton_carnet.position = bouton_marches.position   # palier 1 : plus de fenêtre des marchés, le carnet prend sa place
	if bouton_carnet.visible:
		boutons_zoom.position = bouton_marches.position + Vector2(206, 0)


func _minimum_atlas() -> float:
	return maxf(1280.0 / ATLAS_TAILLE.x, 720.0 / ATLAS_TAILLE.y) if atlas else _zoom_min()

# Les originaux restent séparés. Un seul plan à afficher par échelle, même en logiciel.
func _plan_marin(suffixe: String) -> Sprite2D:
	var chemin := "res://art/carte/noms_%s.png" % suffixe
	var fond: Texture2D = load("res://art/carte/fond_%s.png" % suffixe)
	var plan := Sprite2D.new()
	plan.centered = false
	if not ResourceLoader.exists(chemin):
		plan.texture = fond
		return plan
	var papier := fond.get_image()
	var noms := (load(chemin) as Texture2D).get_image()
	for im in [papier, noms]:
		if im.is_compressed():
			im.decompress()
		im.convert(Image.FORMAT_RGBA8)
	if noms.get_size() != papier.get_size():
		noms.resize(papier.get_width(), papier.get_height(), Image.INTERPOLATE_LANCZOS)
	papier.blend_rect(noms, Rect2i(Vector2i.ZERO, noms.get_size()), Vector2i.ZERO)
	# Une image plus fine que la carte (ex. 3700 × 2080 pour 1850 × 1040) est réduite
	# proprement : mipmaps et filtrage lissé, à la taille de la carte du jeu.
	if suffixe == "large" and papier.get_width() > 1850:
		papier.generate_mipmaps()
		plan.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		plan.scale = Vector2.ONE * (1850.0 / papier.get_width())
	plan.texture = ImageTexture.create_from_image(papier)
	return plan


func _centre_cadran() -> Vector2:
	return boussole.position + Vector2(82, 82)


func _placer_cadran() -> void:
	# La boussole reste à droite et glisse juste sous Aden quand son nom approche.
	var aden: Rect2 = ETIQUETTES.aden
	var gauche := position.x + aden.position.x * zoom
	var droite := position.x + aden.end.x * zoom
	var part := smoothstep(1080.0, 1104.0, droite) * (1.0 - smoothstep(1272.0, 1300.0, gauche))
	var bas := position.y + 110.0 * zoom
	boussole.position.y = 8.0 + part * maxf(0.0, bas) if zoom >= _zoom_min() else 8.0


func _habillage() -> void:
	if not atlas:
		return
	var recul := 1.0 - smoothstep(0.48, _zoom_min(), zoom)
	atlas.visible = zoom < _zoom_min()
	if atlas.visible and atlas.get_child_count() == 0:
		atlas.add_child(_plan_marin("region"))
	_placer_cadran()
	region.modulate.a = 1.0 - recul
	region.visible = recul < 1.0
	# Le regard reste sur le bateau. Une rose gravée ne passe jamais sous le cadran.
	var centre := position + rose.position * zoom
	var ecart_cadran := centre.distance_to(_centre_cadran()) - 115.0 * zoom
	var marge := minf(minf(centre.x, 1280.0 - centre.x), minf(centre.y, 720.0 - centre.y))
	rose.modulate.a = smoothstep(90.0, 134.0, ecart_cadran) * smoothstep(72.0 * zoom, 116.0 * zoom, marge)
	if vignette_panel:
		vignette_panel.modulate.a = (1.0 - recul) * (1.0 - smoothstep(0.75, 0.96, zoom) if en_attente else 1.0)
		var monde := zoom < 0.53
		if zoom < _zoom_min() - 0.001 and port_survole != "":
			port_survole = ""
			_dire("")
			Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		tableau.visible = not monde
		bouton_marches.visible = false   # palier 1 (22 déc.) : les rumeurs remplacent les marchés
		bouton_carnet.visible = not monde
		if monde:
			boutons_zoom.position = Vector2(1140, 638)
		else:
			_placer_commandes()
		if aide_atlas:
			aide_atlas.text = "Clic pour retrouver votre boutre · clic droit pour zoomer" if zoom < _zoom_min() - 0.001 else "Clic sur un port pour y aller, sur la mer pour barrer · clic droit pour zoomer"

func _colonne() -> void:
	# Derrière la carte, un fond de bois sombre (visible seulement quand on dézoome à fond)
	var arriere := CanvasLayer.new()
	arriere.layer = -1
	var fond_bois := ColorRect.new()
	fond_bois.color = Color(0.12, 0.08, 0.05)
	fond_bois.size = Vector2(1280, 720)
	fond_bois.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arriere.add_child(fond_bois)
	add_child(arriere)
	couche_arriere = arriere
	if ResourceLoader.exists(LARGE):
		# La carte élargie (ticket 67) : posée à gauche de la carte actuelle
		region = Node2D.new()
		if ResourceLoader.exists("res://art/carte/fond_region.png") and ResourceLoader.exists("res://art/carte/noms_region.png") and ResourceLoader.exists("res://art/carte/rose.png"):
			atlas = Node2D.new()
			atlas.position = ATLAS_ORIGINE
			atlas.scale = ATLAS_TAILLE / Vector2(2560, 1440)
			atlas.visible = false
			add_child(atlas)
		add_child(region)
		var sl := _plan_marin("large")
		sl.position = Vector2(-MARGE_LARGE, 0)
		region.add_child(sl)
		if atlas:
			rose = Sprite2D.new()
			rose.texture = load("res://art/carte/rose.png")
			rose.position = Vector2(1152, 596)
			region.add_child(rose)


# Les cartouches des ports peints par Codex (zones larges, dans l'image des noms)
const CARTOUCHES := [Rect2i(980, 35, 170, 65), Rect2i(10, 420, 200, 75), Rect2i(250, 610, 160, 70)]
const CARTOUCHES_SUD := [Rect2i(980, 215, 180, 60)]
const BLEU_NOM := Color(0.06, 0.13, 0.32)


func _bleuir_nom(im: Image, zone: Rect2i) -> void:
	# Le nom du port passe en bleu foncé (Gwendal) ; le cadre brun du cartouche reste
	zone = zone.intersection(Rect2i(Vector2i.ZERO, im.get_size()))
	var mini := Vector2i(1 << 20, 1 << 20)
	var maxi := Vector2i(-1, -1)
	for y in range(zone.position.y, zone.end.y):
		for x in range(zone.position.x, zone.end.x):
			var c := im.get_pixel(x, y)
			if c.a > 0.9 and (c.r + c.g + c.b) / 3.0 > 0.85:
				mini = Vector2i(mini.x if mini.x < x else x, mini.y if mini.y < y else y)
				maxi = Vector2i(maxi.x if maxi.x > x else x, maxi.y if maxi.y > y else y)
	if maxi.x < 0:
		return
	# L'intérieur clair du cartouche, sans son bord
	for y in range(mini.y + 5, maxi.y - 4):
		for x in range(mini.x + 5, maxi.x - 4):
			var c := im.get_pixel(x, y)
			var d := clampf((0.88 - (c.r + c.g + c.b) / 3.0) / 0.64, 0.0, 1.0)
			if d > 0.0:
				im.set_pixel(x, y, Color(lerpf(c.r, BLEU_NOM.r, d), lerpf(c.g, BLEU_NOM.g, d), lerpf(c.b, BLEU_NOM.b, d), c.a))


func _dessiner_carte() -> void:
	if not large:
		_ancienne_carte()
	# Les ports : une lueur dorée qui montre qu'on peut viser
	for id in Geo.PORTS:
		var glow := Sprite2D.new()
		glow.texture = lueur_tex
		glow.position = Geo.PORTS[id].repere
		glow.scale = Vector2(1.5, 1.5)
		glow.modulate = Color(Style.OR, 0.55)
		lueurs.append(glow)
		add_child(glow)


func _ancienne_carte() -> void:
	# La carte peinte par Codex et ses noms de lieux, réunis une fois en une seule image
	var fond: Image = (load("res://art/carte/fond.png") as Texture2D).get_image()
	var noms: Image = (load("res://art/carte/noms.png") as Texture2D).get_image()
	for im in [fond, noms]:
		if im.is_compressed():
			im.decompress()
	fond.convert(Image.FORMAT_RGBA8)
	noms.convert(Image.FORMAT_RGBA8)
	for r: Rect2i in CARTOUCHES:
		_bleuir_nom(noms, r)
	fond.blend_rect(noms, Rect2i(Vector2i.ZERO, noms.get_size()), Vector2i.ZERO)
	# Le bas de la carte peinte a un filet sombre : on l'efface, la carte continue vers le sud
	if fond.get_height() >= 720:
		for x in fond.get_width():
			fond.set_pixel(x, 719, fond.get_pixel(x, 718))
	var sp := Sprite2D.new()
	sp.texture = ImageTexture.create_from_image(fond)
	sp.centered = false
	if not large:   # la carte élargie est déjà posée (_colonne)
		add_child(sp)
	# Le golfe vers le sud (Berbera), peint par Codex
	var sud: Texture2D = null
	if ResourceLoader.exists("res://art/carte/fond_sud.png"):
		var fs: Image = (load("res://art/carte/fond_sud.png") as Texture2D).get_image()
		if fs.is_compressed():
			fs.decompress()
		fs.convert(Image.FORMAT_RGBA8)
		if ResourceLoader.exists("res://art/carte/noms_sud.png"):
			var ns: Image = (load("res://art/carte/noms_sud.png") as Texture2D).get_image()
			if ns.is_compressed():
				ns.decompress()
			ns.convert(Image.FORMAT_RGBA8)
			for r: Rect2i in CARTOUCHES_SUD:
				_bleuir_nom(ns, r)
			fs.blend_rect(ns, Rect2i(Vector2i.ZERO, ns.get_size()), Vector2i.ZERO)
		sud = ImageTexture.create_from_image(fs)
	var sps := Sprite2D.new()
	sps.texture = sud
	sps.centered = false
	sps.position = Vector2(0, 720)
	if not large:
		add_child(sps)


# ---------- La poursuite (quête du fugitif de Tadjourah) ----------

func lancer_poursuite() -> void:
	var t: Dictionary = Geo.PORTS["tadjourah"]
	poursuite = {"pos": t.sortie, "cap": 90.0, "delai": 0.4, "fin": false}
	if poursuivant == null:
		poursuivant = Sprite2D.new()
		var tex := "res://art/carte/poursuivant_droite.png"
		poursuivant.texture = load(tex) if ResourceLoader.exists(tex) else VOILE_DROITE
		poursuivant.modulate = Color(1, 0.92, 0.88) if ResourceLoader.exists(tex) else Color(0.55, 0.32, 0.25)
		# Un halo rouge qui bat et son nom : on ne le confond pas avec les autres voiliers
		var halo := Sprite2D.new()
		halo.texture = lueur_tex
		halo.modulate = Color(0.85, 0.12, 0.08, 0.55)
		halo.scale = Vector2(1.6, 1.6)
		halo.name = "halo"
		poursuivant.scale = Vector2.ONE * SYMBOLE
		halo.show_behind_parent = true
		poursuivant.add_child(halo)
		var nom := Style.label("Poursuite", 17, true, Color(1, 0.88, 0.82))
		nom.add_theme_color_override("font_outline_color", Color(0.35, 0.05, 0.02, 0.9))
		nom.add_theme_constant_override("outline_size", 5)
		nom.name = "nom"
		add_child(nom)
		add_child(poursuivant)
	poursuivant.visible = false; _cacher_nom()
	poursuivant.position = t.sortie


func _cacher_nom() -> void:
	var nom: Label = get_node_or_null("nom")
	if nom:
		nom.visible = false


func fin_poursuite() -> void:
	## Après la rencontre : le boutre de Tadjourah s'en retourne
	poursuite.fin = true
	en_pause = false


func _maj_poursuite(delta_jeu: float, vent: float) -> void:
	if poursuite.is_empty() or poursuivant == null:
		return
	if poursuite.fin:
		# Il rentre à Tadjourah et s'efface
		poursuivant.modulate.a = move_toward(poursuivant.modulate.a, 0.0, delta_jeu * 0.1)
		if poursuivant.modulate.a <= 0.0:
			poursuivant.visible = false; _cacher_nom()
			poursuite = {}
		return
	poursuite.delai -= delta_jeu / Reglages.SECONDES_PAR_JOUR
	if poursuite.delai > 0.0:
		return
	poursuivant.visible = true
	# Il file droit sur nous ; contre le vent il tire des bords comme nous (un peu plus vite : il est léger)
	var p: Vector2 = poursuite.pos
	var voulu := fposmod(rad_to_deg(Vector2.UP.angle_to(pos - p)), 360.0)
	var cv := ecart(voulu, vent)
	if absf(cv) < 50.0:
		voulu = fposmod(vent + 50.0 * (1.0 if cv >= 0.0 else -1.0), 360.0)
	var v := Reglages.VITESSE_MAX * Reglages.vitesse_relative(ecart(voulu, vent)) * 1.12
	var suivant := p + Boussole.dir(voulu) * v * delta_jeu
	if Geo.est_sur_terre(suivant):
		voulu = fposmod(voulu + 40.0, 360.0)
		suivant = p + Boussole.dir(voulu) * v * delta_jeu
	if not Geo.est_sur_terre(suivant):
		poursuite.pos = suivant
	poursuite.cap = voulu
	poursuivant.position = poursuite.pos
	poursuivant.rotation = deg_to_rad(voulu)
	var halo: Sprite2D = poursuivant.get_node_or_null("halo")
	if halo:
		halo.scale = Vector2.ONE * (1.5 + 0.25 * sin(temps_lueur * 5.0))
	var nom: Label = get_node_or_null("nom")
	if nom:
		nom.visible = true
		# Plus bas près du nom peint « Golfe de Tadjourah » (proposition de Codex, #61)
		var p_nav: Vector2 = poursuite.pos
		var zone := (1.0 - smoothstep(350.0, 400.0, p_nav.x)) * smoothstep(415.0, 445.0, p_nav.y) * (1.0 - smoothstep(460.0, 490.0, p_nav.y))
		nom.scale = Vector2.ONE / zoom   # garde sa taille de lecture, quel que soit le zoom
		var t_nom := nom.size / zoom
		nom.position = p_nav + Vector2(-t_nom.x * 0.5, 40.0 + 32.0 * zone - t_nom.y * 0.5)
	if pos.distance_to(poursuite.pos) < 22.0:
		en_pause = true
		intercepte.emit()


func _suivre(dv: float) -> void:
	## L'écran glisse doucement vers le sud quand le boutre descend vers Berbera
	# Zoomé, la vue suit doucement le boutre, sauf si on vient de la faire glisser à la main
	pan_manuel += maxf(dv, 0.0)
	if pan_manuel > 4.0 and not glisse:   # la carte dépasse l'écran : la vue suit le boutre
		var vue := _vue()
		var centre := Vector2(844, 360) if large else vue.get_center()
		var voulu := centre - pos * zoom
		position = position.lerp(voulu, minf(1.0, maxf(dv, 0.016) * 2.0))
		_borner_vue()


# ---------- La vie sur l'eau (petites zones) ----------

func _creer_vie() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 3:
		var n := Sprite2D.new()
		n.texture = lueur_tex
		n.scale = Vector2(rng.randf_range(4.0, 6.0), rng.randf_range(2.5, 3.5))
		n.modulate = Color(0.05, 0.08, 0.15, 0.16)
		n.position = Vector2(rng.randf_range(0, 1280), rng.randf_range(100, Geo.TAILLE.y - 100))
		add_child(n)
		nuages.append(n)
	for i in 40:
		var r := Sprite2D.new()
		r.texture = lueur_tex
		r.scale = Vector2(0.55, 0.06)
		r.modulate = Color(1, 1, 1, 0)
		r.set_meta("vie", rng.randf())
		r.position = Vector2(rng.randf_range(0, 1280), rng.randf_range(0, Geo.TAILLE.y))
		add_child(r)
		risees.append(r)


func _animer_vie(dt: float, vent: float) -> void:
	var d := Boussole.dir(vent + 180.0)
	for n in nuages:
		n.position += d * dt * 4.0
		n.position.x = fposmod(n.position.x + 200, 1680) - 200
		n.position.y = fposmod(n.position.y + 200, Geo.TAILLE.y + 400) - 200
	for r in risees:
		var v: float = r.get_meta("vie") + dt * 0.25
		if v >= 1.0:
			v = 0.0
			for essai in 6:
				r.position = Vector2(randf_range(20, 1260), randf_range(20, Geo.TAILLE.y - 20))
				if not Geo.est_sur_terre(r.position):
					break
		r.set_meta("vie", v)
		r.position += d * dt * 14.0
		r.rotation = d.angle()
		r.modulate.a = sin(v * PI) * 0.45 * (0.0 if Geo.est_sur_terre(r.position) else 1.0)


# ---------- Interface ----------

var hud_carte: CanvasLayer
var avis_panel: Control

func avis(titre: String, texte: String, portrait: String, port_id := "") -> void:
	## Un message sur la carte (Gwendal) : une nouvelle quête est disponible.
	## Il reste jusqu'à ce qu'on clique dessus, et le port concerné brille plus fort.
	if is_instance_valid(avis_panel):
		avis_panel.queue_free()
	var p := PanelContainer.new()
	# Le parchemin et l'encre de la carte (revue, 95), en bas à gauche, sur la terre : aucun nom de
	# port n'est couvert (revue, 52)
	p.add_theme_stylebox_override("panel", Legende.cadre(preload("res://art/ui/carte/bandeau.png"), 24, 19))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	p.add_child(h)
	if ResourceLoader.exists(portrait):
		var tr := TextureRect.new()
		tr.texture = load(portrait)
		tr.custom_minimum_size = Vector2(84, 96)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		h.add_child(tr)
	var l := RichTextLabel.new()
	l.bbcode_enabled = true
	l.fit_content = true
	l.scroll_active = false
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(400, 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("normal_font", Legende.PLUME)
	l.add_theme_font_override("bold_font", Legende.TITRE)
	l.add_theme_font_size_override("normal_font_size", 19)
	l.add_theme_font_size_override("bold_font_size", 21)
	l.add_theme_color_override("default_color", Legende.ENCRE)
	l.text = "[b]%s[/b]\n%s\n[color=#1d274d99]Cliquez pour fermer[/color]" % [titre, _noms_en_gras(texte)]
	h.add_child(l)
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	p.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed:
			p.queue_free())
	hud_carte.add_child(p)
	p.reset_size()
	p.position = Vector2(20, 668 - p.size.y)
	p.modulate.a = 0.0
	create_tween().tween_property(p, "modulate:a", 1.0, 0.4)
	avis_panel = p
	if port_id != "":
		port_signale = port_id


var port_signale := ""   # le port où une quête attend : sa lueur bat plus fort

func _creer_interface() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 5
	add_child(hud)
	hud_carte = hud
	tableau = Legende.new()
	tableau.jeu = jeu
	hud.add_child(tableau)
	tableau.resized.connect(_placer_commandes)
	boussole = Boussole.new()
	boussole.position = Vector2(1106, 8)
	boussole.scale = Vector2.ONE * 0.87
	hud.add_child(boussole)
	message = Style.label("", 20, true)
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var mp := PanelContainer.new()
	mp.add_theme_stylebox_override("panel", Legende.cadre(preload("res://art/ui/carte/ruban.png"), 24, 8))
	Legende.etiquette(message, 19)
	mp.add_child(message)
	message_panel = mp
	mp.visible = false
	mp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(mp)
	route_label = Style.label("", 17, true)
	var rp := PanelContainer.new()
	Legende.etiquette(route_label, 18)
	var st := Legende.cadre(preload("res://art/ui/carte/ruban.png"), 19, 6)
	st.content_margin_top = 3
	st.content_margin_bottom = 3
	rp.add_theme_stylebox_override("panel", st)
	rp.add_child(route_label)
	rp.name = "route"
	rp.visible = false
	rp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rp)
	# Texte riche : les noms des ports y sont en bleu foncé, comme sur la carte (Gwendal)
	vignette_label = RichTextLabel.new()
	vignette_label.bbcode_enabled = true
	vignette_label.fit_content = true
	vignette_label.scroll_active = false
	vignette_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vignette_label.custom_minimum_size = Vector2(423, 0)
	vignette_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette_label.add_theme_font_override("normal_font", Legende.PLUME)
	vignette_label.add_theme_font_override("bold_font", Legende.TITRE)
	vignette_label.add_theme_font_size_override("normal_font_size", 21)
	vignette_label.add_theme_font_size_override("bold_font_size", 21)
	vignette_label.add_theme_constant_override("line_separation", 2)
	vignette_label.add_theme_color_override("default_color", Legende.ENCRE)
	vignette_panel = PanelContainer.new()
	vignette_panel.add_theme_stylebox_override("panel", Legende.cadre(preload("res://art/ui/carte/bandeau.png"), 24, 19))
	vignette_panel.add_child(vignette_label)
	vignette_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette_panel.visible = false
	hud.add_child(vignette_panel)
	# Gwendal (21 déc.) : la vue des marchés, derrière un bouton discret de la colonne
	bouton_marches = Style.bouton("Les marchés", 18, "secondaire")
	bouton_marches.custom_minimum_size = Vector2(190, 42)
	bouton_marches.position = Vector2(16, 336)
	bouton_marches.tooltip_text = "Qui vend, qui achète, et à quel prix (touche M)"
	bouton_marches.pressed.connect(ouvrir_marches)
	hud.add_child(bouton_marches)
	bouton_marches.visible = false   # palier 1 (Gwendal, 22 déc.) : on apprend les prix par les rumeurs
	# Gwendal (21 déc.) : le carnet des missions, ce qu'il reste à faire
	bouton_carnet = Style.bouton("Le carnet", 18, "secondaire")
	bouton_carnet.custom_minimum_size = Vector2(190, 42)
	bouton_carnet.tooltip_text = "Vos missions : où vous en êtes, et quoi faire ensuite (touche J)"
	bouton_carnet.pressed.connect(ouvrir_carnet)
	hud.add_child(bouton_carnet)
	# Le zoom, aussi à la souris : molette pour zoomer, clic droit maintenu pour glisser
	boutons_zoom = HBoxContainer.new()
	boutons_zoom.add_theme_constant_override("separation", 10)
	for z: Array in [["−", 0.8, "Dézoomer (molette ou touche −)"], ["+", 1.25, "Zoomer (molette ou touche +)"]]:
		var bz := Style.bouton(z[0], 22, "secondaire")
		bz.custom_minimum_size = Vector2(54, 42)
		bz.tooltip_text = z[2]
		bz.pressed.connect(zoom_manuel.bind(z[1]))
		boutons_zoom.add_child(bz)
	hud.add_child(boutons_zoom)
	Legende.bouton(bouton_marches, false, preload("res://art/ui/carte/balance.png"))
	Legende.bouton(bouton_carnet, false, preload("res://art/ui/carte/plume.png"))
	for touche in boutons_zoom.get_children():
		Legende.bouton(touche, true)
	_placer_commandes()
	# Ruban translucide au bas de la carte.
	var aide := Style.label("Clic sur un port pour y aller, sur la mer pour barrer · clic droit pour zoomer", 17, false, Color(1, 0.95, 0.85))
	aide_atlas = aide
	var ruban := PanelContainer.new()
	Legende.etiquette(aide, 17)
	ruban.add_theme_stylebox_override("panel", Legende.cadre(preload("res://art/ui/carte/ruban.png"), 21, 8))
	ruban.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ruban.add_child(aide)
	hud.add_child(ruban)
	ruban.reset_size()
	ruban.position = Vector2(16, 712 - ruban.size.y)   # en bas à gauche


# ---------- Zoom et dézoom (bords fixes) ----------

func _vue() -> Rect2:
	# La partie de l'écran où l'on voit la carte
	return Rect2(0, 0, 1280, 720)   # Gwendal : la carte prend tout l'écran, le tableau de bord est posé dessus


func _bornes() -> Rect2:
	# La carte peinte, en coordonnées de carte
	return Rect2(-MARGE_LARGE, 0, Geo.TAILLE.x + MARGE_LARGE + 170.0, Geo.TAILLE.y) if large else Rect2(Vector2.ZERO, Geo.TAILLE)


func _zoom_min() -> float:
	var v := _vue()
	var b := _bornes()
	# Jamais de bande : la carte couvre toujours l'écran (Gwendal). Avec la grande carte 16:9 de Codex
	# (ticket 71), couvrir l'écran et la voir entière reviennent au même.
	return maxf(v.size.x / b.size.x, v.size.y / b.size.y)


func _zoom_couvre() -> float:
	## Le zoom où la carte couvre tout l'écran (pendant la traversée)
	var v := _vue()
	var b := _bornes()
	return maxf(v.size.x / b.size.x, v.size.y / b.size.y)


var _tw_zoom: Tween

var _objectif := 0.0

func zoom_manuel(facteur: float, autour := Vector2.INF) -> void:
	# + et − gardent le bateau sous les yeux, le pavé tactile garde son point.
	if autour == Vector2.INF:
		autour = position + pos * zoom
		if not _vue().has_point(autour):
			autour = Vector2(844, 360)
	var base := _objectif if _tw_zoom and _tw_zoom.is_running() and _objectif > 0.0 else zoom
	if _tw_zoom:
		_tw_zoom.kill()
	_objectif = clampf(base * facteur, _minimum_atlas(), ZOOM_MAX)
	pan_manuel = 0.0
	_tw_zoom = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tw_zoom.tween_method(func(v: float): zoomer(v / zoom, autour), zoom, _objectif, 0.23)

func zoom_doux(z: float) -> void:
	_objectif = 0.0
	## Change de zoom en douceur, autour du centre de l'écran
	if _tw_zoom:
		_tw_zoom.kill()
	_tw_zoom = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tw_zoom.tween_method(func(v: float): zoomer(v / zoom), zoom, z, 0.7)


func zoomer(facteur: float, autour: Vector2 = Vector2.INF) -> void:
	## Zoom autour d'un point de l'écran (la souris), sans jamais sortir des bords de la carte
	var v := _vue()
	if autour == Vector2.INF:
		autour = v.get_center()
	var avant := zoom
	zoom = clampf(zoom * facteur, _minimum_atlas(), ZOOM_MAX)
	if is_equal_approx(zoom, _zoom_min()):
		zoom = _zoom_min()
	if is_equal_approx(zoom, avant):
		return
	var point_carte := (autour - position) / avant
	scale = Vector2.ONE * zoom
	position = autour - point_carte * zoom
	if en_attente and zoom >= _zoom_min() and pos.y < 200.0 and autour.y < 210.0:
		position.y = 0.0
	if atlas and minf(avant, zoom) < _zoom_min():
		# Revenir au golfe sans perdre le bateau même après un glissement manuel.
		var part := smoothstep(_minimum_atlas(), _zoom_min(), zoom)
		var globale := -ATLAS_ORIGINE * _minimum_atlas()
		var locale := Vector2(844, 360) - pos * zoom
		var initiale := globale + pos * _minimum_atlas() - pos * zoom
		position = initiale.lerp(locale, part)
	_borner_vue()
	route.queue_redraw()


func _borner_vue() -> void:
	var v := _vue()
	var b := _bornes()
	if atlas and zoom < _zoom_min():
		b = Rect2(ATLAS_ORIGINE, ATLAS_TAILLE)
	var taille := b.size * zoom
	for axe in 2:
		var mini := v.position[axe] + v.size[axe] - (b.position[axe] + b.size[axe]) * zoom
		var maxi := v.position[axe] - b.position[axe] * zoom
		if taille[axe] <= v.size[axe]:
			# Plus petite que l'écran : calée à droite en largeur (le tableau de bord garde la gauche),
			# centrée en hauteur
			var reste: float = v.size[axe] - taille[axe]
			position[axe] = v.position[axe] + (reste if axe == 0 else reste * 0.5) - b.position[axe] * zoom
		else:
			position[axe] = clampf(position[axe], mini, maxi)
	_habillage()


func ouvrir_carnet() -> void:
	if is_instance_valid(fenetre_marches):
		fenetre_marches.queue_free()
		return
	var couche := CanvasLayer.new()
	couche.layer = 11
	add_child(couche)
	var f := preload("res://scripts/carnet.gd").new()
	f.jeu = jeu
	fenetre_marches = f   # une seule fenêtre à la fois
	var pause_avant := en_pause
	en_pause = true
	f.tree_exited.connect(func():
		en_pause = pause_avant
		couche.queue_free())
	couche.add_child(f)


func ouvrir_marches() -> void:
	if is_instance_valid(fenetre_marches):
		fenetre_marches.queue_free()
		return
	var couche := CanvasLayer.new()
	couche.layer = 11
	add_child(couche)
	var f := preload("res://scripts/marches.gd").new()
	f.jeu = jeu
	fenetre_marches = f
	var pause_avant := en_pause
	en_pause = true   # le temps s'arrête pendant la lecture
	f.tree_exited.connect(func():
		en_pause = pause_avant
		couche.queue_free())
	couche.add_child(f)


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
	if jeu and jeu.get("bourse_panel"):
		jeu.bourse_panel.visible = false
		tableau.actualiser()
	var pinfo: Dictionary = Geo.PORTS[port_id]
	pos = pinfo.sortie
	var autre := "zeila" if port_id == "aden" else "aden"
	var dest: Dictionary = Geo.PORTS[autre]
	cap = rad_to_deg(Vector2.UP.angle_to(dest.mouillage - pos))
	cap = fposmod(cap, 360.0)
	cap_affiche = cap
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
	en_attente = true
	route_points = []
	_vignette("Nous avons quitté %s. Où allons-nous ?\nCliquez sur un port de la carte." % pinfo.nom)
	# Pour choisir, on voit toute la carte et tous les ports
	zoom_doux(_zoom_min())
	_maj_boutre(0.0)


func _touche_port(id: String, p: Vector2) -> bool:
	var port: Dictionary = Geo.PORTS[id]
	if large and ETIQUETTES.has(id) and ETIQUETTES[id].grow(14.0).has_point(p):
		return true
	return p.distance_to(port.repere) < 50.0 or p.distance_to(port.mouillage) < 50.0


func _input_carte(p: Vector2) -> void:
	if atlas and zoom < _zoom_min() - 0.001:
		zoom_doux(_zoom_min())
		return
	if tableau.visible and tableau.get_rect().has_point(position + p * zoom):
		return
	if boussole.visible and (position + p * zoom).distance_to(_centre_cadran()) < 80.0:
		return
	# Un clic sur un port : le boutre s'y rend tout seul, en tirant des bords s'il le faut
	for id in Geo.PORTS:
		var pinfo: Dictionary = Geo.PORTS[id]
		if _touche_port(id, p):
			if id == port_quitte and not a_quitte_port:
				# Gwendal (0.14.8) : on peut rentrer dans le port qu'on vient de quitter, tant
				# qu'on est encore devant. Sans frais ni temps, et sans rejouer l'arrivée.
				if not poursuite.is_empty() and not poursuite.get("fin", false):
					_vignette("Le boutre du maître de Tolosa est derrière nous : impossible de rentrer à %s." % pinfo.nom)
					return
				if jeu and jeu.has_method("rentrer_au_port"):
					arrive = true
					autopilote_dest = ""
					jeu.rentrer_au_port(id)
				return
			aller_vers(id)
			return
	# Ailleurs sur la mer : on donne un cap à la main
	autopilote_dest = ""
	mode_auto = ""
	if en_attente:
		zoom_doux(maxf(zoom, 1.0) if large else _zoom_couvre())
	en_attente = false
	donner_cap_vers(p)
	_vignette("Cap donné à la main. Cliquez sur un port pour que l'équipage y mène le boutre.")


func aller_vers(id: String) -> void:
	autopilote_dest = id
	mode_auto = ""
	en_vue = false
	if en_attente:
		zoom_doux(maxf(zoom, 1.0) if large else _zoom_couvre())   # en route : la carte reprend tout l'écran et suit le boutre
	en_attente = false
	route_points = []


static func nom_direction(bearing: float) -> String:
	var noms := ["du nord", "du nord-est", "de l'est", "du sud-est", "du sud", "du sud-ouest", "de l'ouest", "du nord-ouest"]
	return noms[int(fposmod(bearing + 22.5, 360.0) / 45.0) % 8]


func _noms_en_gras(texte: String) -> String:
	var t := texte.replace("[", "[lb]")
	for id in Geo.PORTS:
		var nom: String = Geo.PORTS[id].nom
		t = t.replace(nom, "[b][color=#10213f]%s[/color][/b]" % nom)
	return t


func _vignette(texte: String) -> void:
	if vignette_label == null:
		return
	vignette_label.text = "[center]" + _noms_en_gras(texte) + "[/center]"
	vignette_panel.visible = texte != ""
	vignette_panel.reset_size()
	vignette_panel.position = Vector2(414, 5)   # à droite du tableau de bord, avant le nom d'Aden


func donner_cap_vers(p: Vector2) -> void:
	cible = p
	cap_vise = fposmod(rad_to_deg(Vector2.UP.angle_to(p - pos)), 360.0)
	route.queue_redraw()


func _survol(p: Vector2) -> void:
	if atlas and zoom < _zoom_min() - 0.001:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		return
	# Le curseur dit ce qu'on peut faire : une main sur un port, une croix sur la mer
	var port_vise := ""
	for id in Geo.PORTS:
		if _touche_port(id, p):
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
			var m: Dictionary = Reglages.MARCHES[port_vise]
			var achats: Array = Reglages.sortes_achetees(port_vise).map(func(x): return Reglages.MARCHANDISES[x])
			_dire("Cliquez pour aller à %s\n%s achète : %s · vend : %s" % [Geo.PORTS[port_vise].nom, m.marchand.split(",")[0], ", ".join(achats), Reglages.MARCHANDISES[m.vend]])
		else:
			_dire("")


func _exit_tree() -> void:
	if is_instance_valid(jeu) and is_instance_valid(jeu.get("bourse_panel")):
		jeu.bourse_panel.visible = true
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _unhandled_input(e: InputEvent) -> void:
	if not visible or arrive:
		return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_J, KEY_C]:
		ouvrir_carnet()
		get_viewport().set_input_as_handled()   # jeu.gd ne doit pas le rouvrir derrière
		return
	if is_instance_valid(fenetre_marches):
		return
	# Zoom : molette, touches + et − ; glisser avec le bouton droit (ou du milieu) pour se déplacer
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		if _vue().has_point(e.position):
			zoom_manuel(1.15 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.15, e.position)
		return
	if e is InputEventKey and e.pressed and e.keycode in [KEY_PLUS, KEY_KP_ADD, KEY_EQUAL, KEY_MINUS, KEY_KP_SUBTRACT]:
		zoom_manuel(1.25 if e.keycode in [KEY_PLUS, KEY_KP_ADD, KEY_EQUAL] else 0.8)
		return
	# Clic droit (Gwendal) : zoomer sur l'endroit visé, sans toucher au cap du boutre.
	# Au plus près, un clic droit recule. Glisser avec le bouton droit ou du milieu déplace la vue.
	if e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
		glisse = e.pressed
		pan_manuel = 0.0
		if e.button_index == MOUSE_BUTTON_RIGHT:
			if e.pressed:
				_trajet_droit = 0.0
			elif _trajet_droit < 8.0 and _vue().has_point(e.position):
				zoom_manuel(1.0 / 1.8 if zoom >= ZOOM_MAX - 0.01 else 1.8, e.position)
		return
	if e is InputEventMouseMotion and glisse:
		_trajet_droit += e.relative.length()
		position += e.relative
		_borner_vue()
		pan_manuel = 0.0
		return
	if e is InputEventMagnifyGesture:
		if _tw_zoom: _tw_zoom.kill()
		pan_manuel = 0.0
		zoomer(e.factor, e.position)
		return
	if e is InputEventMouseMotion:
		_survol(get_local_mouse_position())
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_input_carte(get_local_mouse_position())
	elif e is InputEventScreenTouch and e.pressed:
		_input_carte(get_global_transform_with_canvas().affine_inverse() * e.position)


static func ecart(a: float, b: float) -> float:
	return wrapf(a - b, -180.0, 180.0)


func _dt_ecran(delta_jeu: float) -> float:
	## Le temps réel à l'écran, pour les animations (houle, écume, nuages) : elles ne doivent pas
	## s'affoler quand le temps du jeu file plus vite
	return delta_jeu / maxf(jeu.facteur_temps(), 0.001) if jeu else delta_jeu


var _arret := 0.0        # secondes d'écran passées à l'arrêt, barre à la main


func immobile() -> bool:
	return _arret > 1.5


func avancer(delta_jeu: float, vent: float) -> void:
	var dv := _dt_ecran(delta_jeu)
	if arrive or en_pause:
		return
	if en_attente:
		# Le boutre attend à la sortie du port que l'on choisisse la destination
		vitesse = 0.0
		_maj_boutre(delta_jeu, dv)
		_animer_vie(dv, vent)
		_animer_voisins(delta_jeu, vent)
		boussole.vent_de = vent
		boussole.queue_redraw()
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
			# Le pilote s'est trompé : après un moment contre la côte, il refait sa route d'ici
			bloque += delta_jeu
			if bloque > 1.5:
				bloque = 0.0
				route_points = []
	else:
		pos = suivant
		if manuel and Reglages.zone(cv) == 0:
			_dire("Face au vent, le boutre n'avance plus : les jours attendent. Tournez la barre, ou cliquez un port.")
		elif message.text != "":
			_dire("")
	# Revue, défaut 10 : dix jours et 24 thalers perdus en une minute, à l'arrêt. Le temps s'arrête aussi.
	_arret = _arret + dv if manuel and vitesse < 0.4 else 0.0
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
			poursuite = {}
			if poursuivant:
				poursuivant.visible = false; _cacher_nom()
			arrivee.emit(id)
			return
	_maj_boutre(delta_jeu, dv)
	_animer_vie(dv, vent)
	_animer_voisins(delta_jeu, vent)
	_maj_poursuite(delta_jeu, vent)
	boussole.vent_de = vent
	boussole.cap = cap
	boussole.cap_vise = cap_vise
	boussole.queue_redraw()
	route.queue_redraw()


var cap_affiche := 0.0


func _maj_boutre(delta_jeu: float, dv: float = -1.0) -> void:
	if dv < 0.0:
		dv = delta_jeu
	boutre.position = pos
	_suivre(dv)
	var cv := ecart(cap, jeu.vent() if jeu else 80.0)
	var allure := clampf(vitesse / Reglages.VITESSE_MAX, 0.0, 1.0)
	temps_lueur += dv
	var t := temps_lueur
	# Le boutre tourne en douceur à l'écran, même quand le temps du jeu file
	cap_affiche = fposmod(cap_affiche + ecart(cap, cap_affiche) * minf(1.0, dv * 6.0), 360.0)
	# Le boutre roule sur la houle et gîte sous le vent : on le montre en l'amincissant
	# d'un côté et en le balançant un peu. Au mouillage il se balance à peine.
	var roulis := sin(t * 1.7) * (0.6 + allure) * 0.035
	boutre.rotation = deg_to_rad(cap_affiche) + sin(t * 1.1 + 0.4) * deg_to_rad(1.5 + allure * 1.5)
	boutre.scale = Vector2(1.0 - allure * 0.07 + roulis, 1.0 + sin(t * 2.3) * 0.012) * SYMBOLE * maxf(1.0, 0.50 / zoom)
	# La voile : quand on vire de bord, elle faseye un instant puis passe de l'autre côté
	var cote := 1.0 if cv > 0 else -1.0
	if cote != cote_voile and vitesse > 0.3:
		cote_voile = cote
		bascule = 1.0
		Sons.jouer(self, "voile", -18.0)   # virement de bord, discret (Gwendal, 0.7)
	bascule = maxf(0.0, bascule - dv * 1.6)
	if Reglages.zone(cv) == 0 or vitesse < 0.3:
		boutre.texture = VOILE_AFFALEE
	elif bascule > 0.0:
		# Elle claque : on alterne vite entre la voile molle et le nouveau bord
		if voile_faseye and bascule > 0.4:
			boutre.texture = voile_faseye
		else:
			boutre.texture = VOILE_AFFALEE if int(bascule * 10.0) % 2 == 0 else (VOILE_DROITE if cv > 0 else VOILE_GAUCHE)
	else:
		boutre.texture = VOILE_DROITE if cv > 0 else VOILE_GAUCHE
	var ids: Array = Geo.PORTS.keys()
	for i in lueurs.size():
		var g := lueurs[i]
		if ids[i] == port_signale:
			# Une quête attend dans ce port : la lueur bat fort
			g.modulate.a = 0.75 + 0.25 * sin(t * 5.0)
			g.scale = Vector2.ONE * (2.0 + 0.4 * sin(t * 5.0))
		else:
			g.modulate.a = 0.45 + 0.15 * sin(t * 2.0)
	# Sillage : des points plus serrés, qui s'effacent derrière
	sillage_timer -= delta_jeu
	if sillage_timer <= 0.0 and vitesse > 0.5:
		sillage_timer = 0.12
		sillage.add_point(pos - Boussole.dir(cap) * 26.0)
		if sillage.get_point_count() > 60:
			sillage.remove_point(0)
	elif sillage_timer <= -0.6 and sillage.get_point_count() > 0:
		sillage_timer = 0.0
		sillage.remove_point(0)
	sillage.width = 4.0 + allure * 6.0
	# Écume d'étrave : des gouttes qui s'écartent de part et d'autre
	if vitesse > 1.0 and randf() < allure * 1.2:
		_goutte(pos + Boussole.dir(cap) * 22.0, cap, allure)
	_maj_ecume(dv)


func _goutte(p: Vector2, c: float, allure: float) -> void:
	var cote := 1.0 if randf() < 0.5 else -1.0
	var d := Boussole.dir(c + cote * randf_range(110.0, 150.0))
	gouttes.append([p, d * randf_range(6.0, 14.0) * (0.5 + allure), 0.0])


func _maj_ecume(dt: float) -> void:
	var vivantes: Array = []
	for g in gouttes:
		g[2] += dt * 0.8
		g[0] += g[1] * dt
		if g[2] < 1.0:
			vivantes.append(g)
	gouttes = vivantes
	ecume.queue_redraw()


func _dessiner_ecume() -> void:
	for g in gouttes:
		var age: float = g[2]
		ecume.draw_circle(g[0], 1.0 + age * 2.2, Color(1, 1, 1, (1.0 - age) * 0.55))
	for v in voisins:
		var n: Sprite2D = v.sprite
		if v.type == "vapeur":
			# Les bouffées se dissipent sous le vent, sur quelques dizaines de pixels.
			for i in 7:
				var age := fposmod(temps_lueur * 0.42 + i / 7.0, 1.0)
				var p := n.position + Boussole.dir(boussole.vent_de + 180.0) * age * 54.0
				p.y += sin(age * 8.0 + temps_lueur) * age * 4.0
				ecume.draw_circle(p, 2.4 + age * 5, Color(0.2, 0.17, 0.14, 0.46 * (1 - age)), true, -1, true)
		if v.vitesse > 1.0:
			var etrave := n.position + Boussole.dir(v.cap) * 16.0
			var g1 := Boussole.dir(v.cap + 145.0)
			var g2 := Boussole.dir(v.cap - 145.0)
			ecume.draw_line(etrave, etrave + g1 * 12.0, Color(1, 1, 1, 0.35), 1.5, true)
			ecume.draw_line(etrave, etrave + g2 * 12.0, Color(1, 1, 1, 0.35), 1.5, true)


# ---------- Les autres voiliers : la mer n'est pas vide ----------

func _creer_voisins() -> void:
	# Des routes qui vont du nord au sud, en travers du vent d'est : elles se font sans tirer de bords
	var routes := [
		[Vector2(1000, 140), Vector2(1030, 420)],        # pêcheurs d'Aden
		[Vector2(450, 240), Vector2(510, 420)],          # du détroit de Bab-el-Mandeb vers le sud
		[Vector2(480, 585), Vector2(470, 470)],          # de Zeila vers Obock et Tadjourah
		[Vector2(700, 230), Vector2(760, 520)],          # au large, de la côte arabe à la côte somalie
		[Vector2(1000, 857), Vector2(1120, 600)],        # de Berbera vers Aden, à la foire
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for r in routes:
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		if not _passage_libre(a, b):
			push_warning("Route de voisin sur la terre : %s → %s" % [a, b])
			continue
		var n := Sprite2D.new()
		var type := "vapeur" if r == routes[3] else ("baghlah" if r == routes[4] else "sambouk")
		n.texture = VAPEUR if type == "vapeur" else (BAGLAH_D if type == "baghlah" else VOILE_DROITE)
		n.scale = Vector2.ONE * (0.62 if type == "sambouk" else 0.77) * SYMBOLE
		n.modulate = Color(0.92, 0.9, 0.86, 0.95)
		var trace := Line2D.new()
		trace.width = 4.0
		trace.gradient = sillage.gradient
		trace.width_curve = sillage.width_curve
		add_child(trace)
		add_child(n)
		var u := rng.randf()
		voisins.append({"type": type, "sprite": n, "trace": trace, "a": a, "b": b, "u": u,
			"sens": 1.0 if rng.randf() < 0.5 else -1.0, "cap": 0.0, "vitesse": 0.0,
			"pause": 0.0, "minuterie": 0.0, "phase": rng.randf() * 10.0})
		n.position = a.lerp(b, u)
		voisins[-1].cap = fposmod(rad_to_deg(Vector2.UP.angle_to(b - a)), 360.0) + (0.0 if voisins[-1].sens > 0 else 180.0)


func _animer_voisins(dt: float, vent: float) -> void:
	for v in voisins:
		var n: Sprite2D = v.sprite
		var trace: Line2D = v.trace
		var a: Vector2 = v.a
		var b: Vector2 = v.b
		if v.pause > 0.0:
			# À l'escale : la voile est affalée, il attend un peu
			v.pause -= dt
			v.vitesse = 0.0
			if v.type != "vapeur":
				n.texture = VOILE_AFFALEE
			n.modulate.a = move_toward(n.modulate.a, 0.95, dt)
			if trace.get_point_count() > 0:
				trace.remove_point(0)
			continue
		var depuis := a if v.sens > 0 else b
		var vers := b if v.sens > 0 else a
		var c := fposmod(rad_to_deg(Vector2.UP.angle_to(vers - depuis)), 360.0)
		v.cap = fposmod(v.cap + clampf(ecart(c, v.cap), -60.0 * dt, 60.0 * dt), 360.0)
		var cv := ecart(v.cap, vent)
		var rel := maxf(Reglages.vitesse_relative(cv), 0.3)
		v.vitesse = move_toward(v.vitesse, Reglages.VITESSE_MAX * 0.45 * rel, 3.0 * dt)
		v.u += v.sens * v.vitesse * dt / a.distance_to(b)
		if v.u > 1.0 or v.u < 0.0:
			v.u = clampf(v.u, 0.0, 1.0)
			v.sens = -v.sens
			v.pause = randf_range(1.5, 4.0)
		n.position = a.lerp(b, v.u)
		var t: float = temps_lueur + v.phase
		n.rotation = deg_to_rad(v.cap) + sin(t * 1.3) * 0.03
		if v.type == "baghlah":
			n.texture = BAGLAH_D if cv > 0 else BAGLAH_G
		elif v.type == "sambouk":
			n.texture = VOILE_DROITE if cv > 0 else VOILE_GAUCHE
		v.minuterie -= dt
		if v.minuterie <= 0.0:
			v.minuterie = 0.2
			trace.add_point(n.position - Boussole.dir(v.cap) * 16.0)
			if trace.get_point_count() > 25:
				trace.remove_point(0)


func _dessiner_route() -> void:
	var rp: PanelContainer = get_node("route")
	if arrive:
		rp.visible = false
		return
	if autopilote_dest != "":
		var p: Vector2 = Geo.PORTS[autopilote_dest].mouillage
		var prec := pos
		for i in range(route_index, route_points.size()):
			route.draw_dashed_line(prec, route_points[i], Color(Style.ENCRE, 0.7), 2.5, 9.0)
			if i < route_points.size() - 1:
				route.draw_circle(route_points[i], 4, Color(Style.ENCRE, 0.7))
			prec = route_points[i]
		rp.visible = true
		route_label.text = "≈ %s" % texte_jours(jours_estimes())
		route_label.add_theme_color_override("font_color", Legende.ENCRE)
		rp.reset_size()
		rp.position = p + Vector2(14, -rp.size.y / zoom - 10)
		if rp.position.y < 130:
			rp.position = p + Vector2(-rp.size.x / zoom - 16, 18)   # tout en haut : sous le port, à gauche (le nom d'Aden reste lisible)
		_borner(rp)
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
		route_label.add_theme_color_override("font_color", Legende.ENCRE)
	rp.reset_size()
	rp.position = cible + Vector2(12, -rp.size.y / zoom - 6)
	if rp.position.y < 130:
		rp.position = cible + Vector2(-rp.size.x / zoom - 16, 18)
	_borner(rp)


func _borner(rp: Control) -> void:
	# Garder la durée dans la partie visible, y compris quand la destination est hors champ.
	rp.scale = Vector2.ONE / zoom
	var p := position + rp.position * zoom
	p.x = clampf(p.x, 12.0, 1268.0 - rp.size.x)
	p.y = clampf(p.y, 100.0, 667.0 - rp.size.y)
	if p.x < 408 and p.y < tableau.size.y + 104:
		p.x = 409.0
	if p.x + rp.size.x > 1108 and p.y < _centre_cadran().y + 82.0:
		p.y = _centre_cadran().y + 85.0
	rp.position = (p - position) / zoom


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
	var longueur := 0.0
	var prec := pos
	for i in range(route_index, route_points.size()):
		longueur += prec.distance_to(route_points[i])
		prec = route_points[i]
	if route_points.is_empty():
		longueur = pos.distance_to(p)
	var direct := fposmod(rad_to_deg(Vector2.UP.angle_to(p - pos)), 360.0)
	var rel := Reglages.vitesse_relative(ecart(direct, vent)) if route_points.size() <= 1 else 0.85
	return longueur / (Reglages.VITESSE_MAX * maxf(rel, 0.5)) / Reglages.SECONDES_PAR_JOUR


# ---------- La route de l'équipage : un ou deux grands bords, pas de zigzag ----------

var route_points: Array[Vector2] = []
var route_index := 0


const CADRE := Rect2(20, 20, 1240, 1000)

func _passage_libre(a: Vector2, b: Vector2) -> bool:
	var n := int(a.distance_to(b) / 3.0) + 1   # pas fin : les îlots de Moucha font 8 px
	var normale := (b - a).normalized().orthogonal() * 7.0
	for i in n + 1:
		var q := a.lerp(b, float(i) / n)
		if not CADRE.has_point(q):
			return false   # on ne tire pas de bord hors de la carte : le joueur ne verrait plus son boutre
		if Geo.est_sur_terre(q) or Geo.est_sur_terre(q + normale) or Geo.est_sur_terre(q - normale):
			return false
	return true


func _chemin_libre(points: Array[Vector2]) -> bool:
	var prec := pos
	for q in points:
		if not _passage_libre(prec, q):
			return false
		prec = q
	return true


func _planifier(p: Vector2) -> void:
	var vent := Reglages.VENT_DIRECTION
	var direct := fposmod(rad_to_deg(Vector2.UP.angle_to(p - pos)), 360.0)
	route_points = []
	route_index = 0
	if Reglages.vitesse_relative(absf(ecart(direct, vent)) - Reglages.VENT_OSCILLATION) >= Reglages.VITESSE_LENTE and _passage_libre(pos, p):
		route_points = [p]
		return
	# Deux caps possibles, de part et d'autre du vent : on cherche l'ouverture
	# et le nombre de bords qui arrivent le plus vite sans toucher la côte.
	var meilleur: Array[Vector2] = []
	var meilleur_temps := INF
	var dv := p - pos
	for alpha in range(50, 100, 5):
		var d1 := Boussole.dir(vent + alpha)
		var d2 := Boussole.dir(vent - alpha)
		var det := d1.x * d2.y - d1.y * d2.x
		if absf(det) < 0.01:
			continue
		var a := (dv.x * d2.y - dv.y * d2.x) / det
		var b := (d1.x * dv.y - d1.y * dv.x) / det
		if a < 0 or b < 0:
			continue
		# Vitesse prudente : le vent peut tourner un peu contre nous
		var rel := Reglages.vitesse_relative(alpha - Reglages.VENT_OSCILLATION * 0.5)
		if rel < 0.25:
			continue
		for morceaux in range(1, 7):
			var temps := (a + b) / (Reglages.VITESSE_MAX * rel) + (morceaux * 2 - 1) * 6.0
			if temps >= meilleur_temps:
				break
			for premier in [0, 1]:
				var pts: Array[Vector2] = []
				var q := pos
				for k in morceaux * 2:
					var sur_d1: bool = (k % 2 == 0) == (premier == 0)
					q += (d1 * a if sur_d1 else d2 * b) / morceaux
					pts.append(q)
				pts[pts.size() - 1] = p
				if _chemin_libre(pts):
					meilleur = pts
					meilleur_temps = temps
					break
	# Contourner un cap ou sortir d'un golfe (Tadjourah) : plus court chemin sur une grille
	# de la mer, chaque pas faisable avec le vent, puis on ne garde que les virements utiles.
	if meilleur.is_empty():
		meilleur = _route_grille(pos, p, vent)
	if meilleur.is_empty():
		meilleur = [p]
	route_points = meilleur


func _temps_branche(a: Vector2, b: Vector2, vent: float) -> float:
	var h := fposmod(rad_to_deg(Vector2.UP.angle_to(b - a)), 360.0)
	var rel := Reglages.vitesse_relative(absf(ecart(h, vent)) - Reglages.VENT_OSCILLATION * 0.5)
	if rel < 0.25:
		return INF
	return a.distance_to(b) / (Reglages.VITESSE_MAX * rel)


func _route_grille(depart: Vector2, arrivee: Vector2, vent: float) -> Array[Vector2]:
	const PAS := 20.0
	var cols := int(Geo.TAILLE.x / PAS)
	var rangs := int(Geo.TAILLE.y / PAS)
	var cle := func(c: Vector2i) -> int: return c.y * cols + c.x
	var centre := func(c: Vector2i) -> Vector2: return (Vector2(c) + Vector2(0.5, 0.5)) * PAS
	var c0 := Vector2i(depart / PAS)
	var c1 := Vector2i(arrivee / PAS)
	var dirs: Array[Vector2i] = []
	for dx in range(-2, 3):
		for dy in range(-2, 3):
			if (dx != 0 or dy != 0) and (absi(dx) != 2 or absi(dy) != 2) and not (absi(dx) + absi(dy) == 2 and absi(dx) != 1):
				dirs.append(Vector2i(dx, dy))
	var dist := {cle.call(c0): 0.0}
	var avant := {}
	var ouverts: Array = [[0.0, c0]]
	var trouve := false
	var visites := 0
	while ouverts.size() > 0 and visites < 6000:
		# le plus proche d'abord (petite liste : un tri suffit)
		var mi := 0
		for k in ouverts.size():
			if ouverts[k][0] < ouverts[mi][0]:
				mi = k
		var e: Array = ouverts[mi]
		ouverts.remove_at(mi)
		var c: Vector2i = e[1]
		var dc: float = e[0]
		if dc > float(dist.get(cle.call(c), INF)) + 0.0001:
			continue
		visites += 1
		var pc: Vector2 = depart if c == c0 else centre.call(c)
		if c.distance_to(c1) <= 2.5 and _passage_libre(pc, arrivee) and _temps_branche(pc, arrivee, vent) < INF:
			avant[-1] = c
			dist[-1] = dc + _temps_branche(pc, arrivee, vent)
			trouve = true
			break
		for d in dirs:
			var n: Vector2i = c + d
			if n.x < 0 or n.y < 0 or n.x >= cols or n.y >= rangs:
				continue
			var pn: Vector2 = centre.call(n)
			var tb := _temps_branche(pc, pn, vent)
			if tb == INF:
				continue
			var nd := dc + tb
			if nd < float(dist.get(cle.call(n), INF)) and _passage_libre(pc, pn):
				dist[cle.call(n)] = nd
				avant[cle.call(n)] = c
				ouverts.append([nd, n])
	var chemin: Array[Vector2] = []
	if not trouve:
		return chemin
	chemin.append(arrivee)
	var c: Vector2i = avant[-1]
	while c != c0:
		chemin.push_front(centre.call(c))
		c = avant[cle.call(c)]
	# On ne garde que les points où il faut vraiment virer
	var simple: Array[Vector2] = []
	var depuis := depart
	var k := 0
	while k < chemin.size():
		var loin := k
		for m in range(chemin.size() - 1, k, -1):
			if _passage_libre(depuis, chemin[m]) and _temps_branche(depuis, chemin[m], vent) < INF:
				loin = m
				break
		simple.append(chemin[loin])
		depuis = chemin[loin]
		k = loin + 1
	return simple


func _autopilote(_delta_jeu: float, vent: float) -> void:
	var nom: String = Geo.PORTS[autopilote_dest].nom
	var p: Vector2 = Geo.PORTS[autopilote_dest].mouillage
	if route_points.is_empty():
		_planifier(p)
		if OS.get_environment("RIMBAUD_DEBUG") != "":
			print("ROUTE de ", pos, " : ", route_points)
		var bords := route_points.size() - 1
		if bords == 0:
			_vignette("Cap sur %s. Le vent vient %s et nous prend par le côté ou l'arrière : le boutre file droit vers le port." % [nom, nom_direction(vent)])
		elif bords == 1:
			_vignette("%s est face au vent, qui vient %s. On fait un grand bord au large, puis on vire une seule fois pour arriver au port." % [nom, nom_direction(vent)])
		else:
			_vignette("%s est face au vent, qui vient %s. La côte nous gêne : on fera %d grands bords pour y arriver." % [nom, nom_direction(vent), bords + 1])
	if not en_vue and pos.distance_to(p) < 90.0:
		en_vue = true
		_vignette("%s en vue ! L'équipage prépare l'arrivée." % nom)
	var wp: Vector2 = route_points[route_index]
	# Point de virement atteint (ou dépassé) : on passe au suivant
	if route_index < route_points.size() - 1:
		var vers := wp - pos
		var depuis: Vector2 = (route_points[route_index - 1] if route_index > 0 else wp - vers.normalized() * 100.0)
		if pos.distance_to(wp) < 12.0 or vers.dot(wp - depuis) < 0.0:
			route_index += 1
			wp = route_points[route_index]
			if not en_vue:
				var cv := ecart(fposmod(rad_to_deg(Vector2.UP.angle_to(wp - pos)), 360.0), vent)
				_vignette("On vire de bord : la voile passe à %s. Le boutre ralentit un moment, puis reprend le vent." % ("gauche" if cv < 0 else "droite"))
	cap_vise = fposmod(rad_to_deg(Vector2.UP.angle_to(wp - pos)), 360.0)
	cible = Vector2.INF
