extends CanvasLayer
## La visite à pied d'un port en vraie 3D (règle 14).
## Codex livre la scène entière (art/ports/<port>/<port>.tscn) : décor, marche, plan M, repères.
## Ici, le jeu ne fait que se brancher sur ses repères nommés : il ne touche jamais au décor.
##   repere_atteint(nom)  → ouvrir l'échoppe, l'agence Bardey, reprendre la mer…
##   bloquer_marche(oui)  → pendant une vente ou un dialogue
##   Échap                → remonter à bord (le jeu le garde pour lui)

signal remonter

const Quete := preload("res://scripts/quete_bardey.gd")
const Rue := preload("res://scripts/rue_aden.gd")

## Pour les essais : une autre scène à la place de celle de Codex
static var scene_forcee := ""

var port: Node2D
var jeu: Node
var scene: Node
var bloque := false
var en_arrivant := false   # on arrive de la mer : panorama du port, puis accostage
var accoste := false
var _apres: Array[Callable] = []


## Les essais automatiques (lancés avec -s) n'attendent pas qu'on appuie sur Espace
static var essai_auto := "-s" in OS.get_cmdline_args()


func en_attente_accostage() -> bool:
	return en_arrivant and not accoste and not essai_auto and scene != null and scene.has_signal("accoste")


func apres_accostage(f: Callable) -> void:
	## Les scènes de quête de l'arrivée attendent la fin de l'accostage
	if en_attente_accostage():
		_apres.append(f)
	else:
		f.call()


func _accoste() -> void:
	accoste = true
	for f in _apres:
		f.call()
	_apres.clear()
var aide: Label
var _vu := ""          # ce qu'on a dit à la scène la dernière fois (présences et marques)
var _depuis := 0.0


static func chemin_scene(id: String) -> String:
	if scene_forcee != "":
		return scene_forcee
	return "res://art/ports/%s/%s.tscn" % [id, id]


static func existe(id: String) -> bool:
	return ResourceLoader.exists(chemin_scene(id))


func _ready() -> void:
	layer = 7     # sous l'échoppe (8) et les dialogues (12)
	var paquet: PackedScene = load(chemin_scene(port.port_id))
	scene = paquet.instantiate()
	add_child(scene)
	# Gwendal (21 déc., 14 h 41) : le rendu de Codex en pleine qualité par défaut, même sur
	# le Latitude ; F6 passe en léger, F7 revient au détaillé, et le choix est retenu.
	if "qualite" in scene:
		var c := ConfigFile.new()
		c.load("user://reglages.cfg")
		scene.qualite = "leger" if c.get_value("image", "port_leger", false) else "detail"
	if scene.has_signal("repere_atteint"):
		scene.repere_atteint.connect(_repere)
	if scene.has_signal("accoste"):
		scene.accoste.connect(_accoste)
	if scene.has_signal("sortie_demandee"):
		scene.sortie_demandee.connect(func(): if not bloque: remonter.emit())
	_synchroniser()
	_creer_boutons_depart()
	# L'arrivée de la mer (demande de Gwendal à Codex, 11 h 31) : la scène joue le panorama
	# du port et de notre boutre, puis l'accostage. Sans cela, on commence sur le pont, à quai.
	if en_arrivant and scene.has_method("arriver"):
		scene.arriver()
		# On s'arrête d'abord sur la rade, pour la découvrir ; Espace, Entrée ou un clic pour accoster
		if "attente_rade" in scene and not essai_auto:
			scene.attente_rade = true
	if scene.get("aide") != null:
		return     # la scène a ses propres indications
	# Une aide discrète, en bas à gauche, qui s'efface d'elle-même
	aide = Style.label("Approchez d'une porte pour entrer · Échap pour remonter à bord", 17, false, Color(1, 0.95, 0.85))
	aide.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.04, 0.9))
	aide.add_theme_constant_override("outline_size", 5)
	aide.position = Vector2(24, 682)
	add_child(aide)
	var tw := create_tween()
	tw.tween_interval(6.0)
	tw.tween_property(aide, "modulate:a", 0.0, 1.0)


func _process(delta: float) -> void:
	_maj_boutons_depart()
	# Qui attend dans la rue, et les marques du plan M, suivent les quêtes
	_depuis += delta
	if _depuis > 0.5:
		_depuis = 0.0
		_synchroniser()
	# La marche s'arrête dès qu'une fenêtre du jeu est ouverte
	var b: bool = (port.etal != null and port.etal.visible) or jeu._dialogue_ouvert()
	if b != bloque:
		bloque = b
		if scene.has_method("bloquer_marche"):
			scene.bloquer_marche(b)


func _synchroniser() -> void:
	if port.port_id != "aden":
		return
	var p: Dictionary = Rue.presents(jeu)
	var m: Dictionary = Rue.marques(jeu)
	var b: Dictionary = Rue.a_bord(jeu)
	var cle := str(p) + str(m) + str(b)
	if cle == _vu:
		return
	_vu = cle
	if scene.has_method("montrer_pnj"):
		for nom in p:
			scene.montrer_pnj(nom, p[nom])
	if scene.has_method("montrer_a_bord"):
		for quoi in b:
			scene.montrer_a_bord(quoi, b[quoi])
	if scene.has_method("marquer"):
		if scene.has_method("effacer_marques"):
			scene.effacer_marques()
		for r in m:
			scene.marquer(r, m[r][0], m[r][1])


func _repere(nom: String) -> void:
	nom = nom.trim_prefix("zone_")
	if bloque:
		return
	if nom.begins_with("pnj_"):
		Rue.parler(jeu, nom.trim_prefix("pnj_"))
		return
	# On ouvre la vente au comptoir, pas dès la porte : le joueur voit d'abord la boutique
	# (Codex, point de 11 h). Une scène sans comptoir ouvre la vente à la porte.
	if nom.begins_with("porte_") and scene.find_child("zone_comptoir_" + nom.trim_prefix("porte_"), true, false):
		return
	var lieu := nom.trim_prefix("porte_").trim_prefix("comptoir_")
	match lieu:
		"said":
			port.ouvrir_marche()
		"bardey":
			if Quete.agence_ouverte(jeu):
				Quete.ouvrir_agence(jeu)
			else:
				Quete.agence_fermee(jeu)
		"embarquer":
			# Gwendal (21 déc., 16 h 59) : près du sambouk, on demande avant de partir.
			_demander_depart()


func _unhandled_key_input(e: InputEvent) -> void:
	if question != null and question.visible and e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_ENTER, KEY_KP_ENTER]:
			get_viewport().set_input_as_handled()
			_partir()
			return
		if e.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_rester()
			return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE and not bloque:
		get_viewport().set_input_as_handled()
		remonter.emit()


## Partir : une question près du sambouk, et un bouton « Départ » toujours visible à terre
## (Gwendal, 21 déc., 16 h 59). Avant, toucher le bateau faisait partir tout de suite.
var question: PanelContainer
var bouton_depart: Button
var _ou_question := Vector2.INF


func _creer_boutons_depart() -> void:
	bouton_depart = Style.bouton("Départ", 20, "action")
	bouton_depart.tooltip_text = "Prendre la mer tout de suite"
	bouton_depart.pressed.connect(_partir)
	add_child(bouton_depart)
	bouton_depart.reset_size()
	bouton_depart.position = Vector2(1280 - bouton_depart.size.x - 20, 720 - bouton_depart.size.y - 18)
	question = PanelContainer.new()
	var st := Style.parchemin(12, 0.97)
	st.content_margin_left = 24
	st.content_margin_right = 24
	st.content_margin_top = 14
	st.content_margin_bottom = 14
	question.add_theme_stylebox_override("panel", st)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	question.add_child(v)
	var l := Style.label("Votre sambouk est prêt. Prendre la mer ?", 22, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 16)
	v.add_child(h)
	var oui := Style.bouton("Partir  (Entrée)", 20, "action")
	oui.pressed.connect(_partir)
	h.add_child(oui)
	var non := Style.bouton("Rester à quai  (Échap)", 20, "secondaire")
	non.pressed.connect(_rester)
	h.add_child(non)
	question.visible = false
	add_child(question)


func _demander_depart() -> void:
	if _part or question == null:
		return
	question.visible = true
	question.reset_size()
	question.position = Vector2((1280 - question.size.x) * 0.5, 720 - question.size.y - 90)
	_ou_question = _position_joueur()


func _rester() -> void:
	question.visible = false


func _position_joueur() -> Vector2:
	var p = scene.get("position_sol") if scene else null
	return p if p is Vector2 else Vector2.INF


func _maj_boutons_depart() -> void:
	if bouton_depart == null:
		return
	var libre := not bloque and not _part and accoste_ou_a_quai()
	bouton_depart.visible = libre
	if question.visible:
		# On s'éloigne du bateau sans répondre : la question s'efface
		var p := _position_joueur()
		if not libre or (p != Vector2.INF and _ou_question != Vector2.INF and p.distance_to(_ou_question) > 1.5):
			question.visible = false


func accoste_ou_a_quai() -> bool:
	return accoste or not en_arrivant or essai_auto


var _part := false

func _partir() -> void:
	if _part:
		return
	if question:
		question.visible = false
	if bouton_depart:
		bouton_depart.visible = false
	_part = true
	bloque = true
	if scene and scene.has_method("partir") and scene.has_signal("parti") and not essai_auto:
		scene.partir()
		await scene.parti
	port.prendre_la_mer()


func _input(e: InputEvent) -> void:
	# Retenir le choix léger / détaillé du port (touches de Codex F6 et F7)
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_F6, KEY_F7]:
		var c := ConfigFile.new()
		c.load("user://reglages.cfg")
		c.set_value("image", "port_leger", e.keycode == KEY_F6)
		c.save("user://reglages.cfg")
