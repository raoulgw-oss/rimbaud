extends CanvasLayer
## La fenêtre du jeu : plein écran, image sans bandes noires, et la porte de sortie.
## Gwendal (23 déc., 0.14.15) : « 2 bandes noires sur les côtés de l'image ». Depuis la 0.4 le jeu
## s'ouvrait dans une fenêtre agrandie : le bandeau du bureau prenait 69 points de haut, et l'image
## 16:9 laissait 61 points noirs de chaque côté. Il s'ouvre maintenant en plein écran. F11 (ou F)
## passe en fenêtre, et le jeu s'en souvient. Dans une fenêtre d'une autre forme, la 3D des ports
## remplit toute la place ; les textes restent au milieu, à leur taille.
## Sans la croix de la fenêtre, il faut pouvoir quitter : Échap, quand rien d'autre n'est ouvert.

const Style := preload("res://scripts/style.gd")
const REGLAGES := "user://reglages.cfg"
const VUE := Vector2(1280, 720)

static var actif: Node = null
var large := false             # la 3D remplit la fenêtre
var _panneau: PanelContainer
var _pause_avant := false


## À appeler une fois, au démarrage : reste au-dessus du jeu quand on change de scène.
static func installer(arbre: SceneTree) -> void:
	if is_instance_valid(actif):
		return
	actif = new()
	actif.name = "Ecran"
	arbre.root.add_child.call_deferred(actif)


## Les ports en 3D remplissent la fenêtre ; la carte et les ports peints gardent leur cadre 16:9.
static func remplir(oui: bool) -> void:
	if is_instance_valid(actif) and actif.large != oui:
		actif.large = oui
		if actif.is_inside_tree():
			actif._poser_tout()


## Ce qui dépasse du cadre 1280×720, de chaque côté.
static func marge(vue: Viewport) -> Vector2:
	return ((vue.get_visible_rect().size - VUE) * 0.5).floor()


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_parent().move_child.call_deferred(self, 0)   # Échap passe d'abord par tout le reste du jeu
	var c := ConfigFile.new()
	c.load(REGLAGES)
	if c.get_value("image", "fenetre", false):
		get_window().mode = Window.MODE_MAXIMIZED
	_poser_tout()
	get_tree().root.size_changed.connect(_poser_tout)
	get_tree().node_added.connect(func(n: Node):
		if n is CanvasLayer or n is ColorRect:
			_poser.call_deferred(n))


func _poser_tout() -> void:
	var forme := Window.CONTENT_SCALE_ASPECT_EXPAND if large else Window.CONTENT_SCALE_ASPECT_KEEP
	if get_tree().root.content_scale_aspect != forme:
		get_tree().root.content_scale_aspect = forme
	for n in get_tree().root.find_children("*", "CanvasLayer", true, false):
		_poser(n)


func _poser(n) -> void:
	if not is_instance_valid(n) or not n.is_inside_tree():
		return
	if n is ColorRect:
		# Un voile de tout l'écran couvre aussi les côtés
		if n.size == VUE and n.get_canvas_layer_node() != null and not n.has_meta("etendu"):
			n.set_meta("etendu", true)
			n.draw.connect(_etendre.bind(n))
			n.queue_redraw()
		return
	var p: Node = n.get_parent()
	while p:
		if p is Node3D:
			return     # le port pose lui-même ses textes d'après la taille de la vue
		p = p.get_parent()
	n.offset = marge(get_tree().root) if large else Vector2.ZERO


func _etendre(c: ColorRect) -> void:
	if not large:
		return
	var m := marge(get_tree().root) + Vector2.ONE
	if m.x > 1.0:
		c.draw_rect(Rect2(-m.x, 0, m.x, VUE.y), c.color)
		c.draw_rect(Rect2(VUE.x, 0, m.x, VUE.y), c.color)
	if m.y > 1.0:
		c.draw_rect(Rect2(-m.x, -m.y, VUE.x + 2 * m.x, m.y), c.color)
		c.draw_rect(Rect2(-m.x, VUE.y, VUE.x + 2 * m.x, m.y), c.color)


static func plein() -> bool:
	return is_instance_valid(actif) and actif.get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]


static func basculer() -> void:
	if not is_instance_valid(actif):
		return
	var fenetre := plein()
	# Sous Windows, le plein écran simple garde un filet noir d'un point : l'exclusif non
	var ecran := Window.MODE_EXCLUSIVE_FULLSCREEN if OS.get_name() == "Windows" else Window.MODE_FULLSCREEN
	actif.get_window().mode = Window.MODE_MAXIMIZED if fenetre else ecran
	var c := ConfigFile.new()
	c.load(REGLAGES)
	c.set_value("image", "fenetre", fenetre)
	c.save(REGLAGES)


## Dernier servi : ni une fenêtre ouverte, ni la scène du port n'a voulu de la touche.
func _unhandled_input(e: InputEvent) -> void:
	if not (e is InputEventKey) or not e.pressed or e.echo:
		return
	match e.keycode:
		KEY_F11, KEY_F:
			basculer()
		KEY_ESCAPE:
			ouvrir()
		_:
			return
	get_viewport().set_input_as_handled()


## Le panneau ouvert retient tout le clavier, avant le jeu.
func _input(e: InputEvent) -> void:
	if not is_instance_valid(_panneau) or not (e is InputEventKey):
		return
	get_viewport().set_input_as_handled()
	if not e.pressed or e.echo:
		return
	match e.keycode:
		KEY_ESCAPE, KEY_1, KEY_KP_1:
			fermer()
		KEY_2, KEY_KP_2, KEY_F11, KEY_F:
			fermer()
			basculer()
		KEY_3, KEY_KP_3:
			get_tree().quit()


static func ouvrir() -> void:
	if is_instance_valid(actif) and not is_instance_valid(actif._panneau) and not actif.get_tree().root.has_node("EssaiAuto"):
		actif._ouvrir()


func fermer() -> void:
	for c in get_children():
		c.queue_free()
	_panneau = null
	get_tree().paused = _pause_avant


func _ouvrir() -> void:
	_pause_avant = get_tree().paused
	get_tree().paused = true
	var voile := ColorRect.new()
	voile.color = Color(0.05, 0.03, 0.02, 0.45)
	voile.size = VUE
	voile.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(voile)
	_panneau = PanelContainer.new()
	_panneau.add_theme_stylebox_override("panel", Style.bandeau_bleu(9, 0.97))
	add_child(_panneau)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_panneau.add_child(vb)
	var titre := Style.label("Le jeu est en pause", 24, true, Style.OR)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(titre)
	for l in [["Continuer", fermer], ["Passer en fenêtre" if plein() else "Passer en plein écran", func(): fermer(); basculer()], ["Quitter le jeu", func(): get_tree().quit()]]:
		var b := Style.bouton_bandeau(l[0], vb.get_child_count() == 1, 19, vb.get_child_count())
		b.custom_minimum_size.x = 340
		b.pressed.connect(l[1])
		vb.add_child(b)
	vb.add_child(Style.label("La partie n'est pas gardée si vous quittez.", 16, false, Color("d8e2ea")))
	_panneau.reset_size()
	_panneau.position = ((VUE - _panneau.size) * 0.5).round()
