extends CanvasLayer
## Menu de test (Gwendal, 23 déc., 13 h 19 : « je peux faire des tests de détail sans tout refaire »).
## F2 ouvre la liste ; un choix relance la partie à ce moment, avec la date, l'argent, la cale et
## les missions qui vont avec. La partie repart de zéro : rien ne reste de ce qui précède.

const TOUCHE := KEY_F2

## jour 0 = 1er novembre 1880. « quete » complète l'état de départ de jeu.gd.
const MOMENTS := [
	{"cle": "debut", "nom": "Début de partie", "detail": "Aden, 1er novembre"},
	{"cle": "moutons", "nom": "Retour de Berbera avec les moutons", "detail": "Aden, 8 novembre · les livrer au commis",
		"port": "aden", "jour": 7.0, "thalers": 20,
		"quete": {"foire": "a_bord", "moutons": 10, "fourrage": true, "embarque": 5.0}},
	{"cle": "lendemain", "nom": "Lendemain de la livraison", "detail": "Aden, 11 novembre · Bardey cherche un boutre",
		"port": "aden", "jour": 10.0, "thalers": 150,
		"quete": {"foire": "livree", "moutons_livres": 10, "moutons_jour": 7, "etat": "offre"}},
	{"cle": "rimbaud", "nom": "Zeila avec Rimbaud et Righas", "detail": "Zeila, 14 novembre · ils sont à bord",
		"port": "zeila", "jour": 13.0, "thalers": 150,
		"quete": {"foire": "livree", "moutons_livres": 10, "moutons_jour": 7, "etat": "a_bord"}},
	{"cle": "abban", "nom": "L'abban et la caravane", "detail": "Zeila, 15 novembre · 8 sacs de dattes en cale",
		"port": "zeila", "jour": 14.0, "thalers": 180, "cale": {"dattes": 8},
		"quete": {"foire": "livree", "moutons_livres": 10, "moutons_jour": 7, "etat": "faite", "caravane": "retenue"}},
	{"cle": "lettre", "nom": "La lettre de Rimbaud", "detail": "Zeila, 16 novembre · au caravansérail",
		"port": "zeila", "jour": 15.0, "thalers": 230,
		"quete": {"foire": "livree", "moutons_livres": 6, "moutons_jour": 7, "etat": "faite", "caravane": "partie",
			"caravane_comment": "dattes", "lettre_attend": "rimbaud"}},
	{"cle": "tolosa", "nom": "Tolosa au quai d'Aden", "detail": "Aden, 21 novembre · l'officier l'attend",
		"port": "aden", "jour": 20.0, "thalers": 180,
		"quete": {"foire": "livree", "moutons_livres": 6, "moutons_jour": 7, "etat": "faite", "caravane": "ratee", "fugitif": "cache"}},
	{"cle": "rachat", "nom": "Le rachat du sambouk", "detail": "Aden, 24 novembre · trois paroles tenues, 320 thalers",
		"port": "aden", "jour": 23.0, "thalers": 320,
		"quete": {"foire": "livree", "moutons_livres": 10, "moutons_jour": 7, "etat": "faite", "caravane": "partie",
			"caravane_comment": "dattes", "commande": "refusee"}},
]

static var choisi := ""   # moment à placer au prochain démarrage de la partie

var jeu: Node
var _panneau: PanelContainer


static func moment() -> Dictionary:
	for m in MOMENTS:
		if m.cle == choisi:
			return m
	return {}


static func port_de_depart() -> String:
	return moment().get("port", "aden")


static func placer(j: Node) -> void:
	## Appelé par jeu.gd avant de construire le port : la partie est encore vierge
	var m := moment()
	if not m.has("port"):
		return
	j.temps_jeu = float(m.jour) * Reglages.SECONDES_PAR_JOUR
	j.jour_depart = j.jour()
	j.thalers = int(m.thalers)
	j.lieu = m.port
	j.visites = {"aden": 0, m.port: j.jour()}
	for sorte in m.get("cale", {}):
		j.cale[sorte] = m.cale[sorte]
		j.cout_achat[sorte] = int(m.cale[sorte]) * int(Reglages.MARCHES.aden.prix_vente)
	for k in m.quete:
		j.quete[k] = m.quete[k]
	# Ce qui a déjà été dit au joueur à cette date ne lui est pas redit
	for k in ["but_propose", "offre_annoncee", "foire_annoncee", "fugitif_annonce", "rumeur_dattes"]:
		j.quete[k] = true
	j.quete["paroles_vues"] = j.Palier.nombre(j)


func _ready() -> void:
	layer = 13   # au-dessus des rencontres (12)
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	if e.keycode == TOUCHE:
		get_viewport().set_input_as_handled()
		if is_instance_valid(_panneau):
			_fermer()
		else:
			_ouvrir()
		return
	if not is_instance_valid(_panneau):
		return
	get_viewport().set_input_as_handled()   # la liste est ouverte : le jeu n'entend pas le clavier
	if e.keycode == KEY_ESCAPE:
		_fermer()
	else:
		var n: int = (e.keycode - KEY_1) if e.keycode >= KEY_1 and e.keycode <= KEY_9 else (e.physical_keycode - KEY_1)
		if n >= 0 and n < MOMENTS.size():
			aller(MOMENTS[n].cle)
		elif n == MOMENTS.size():
			_essai_auto()


func _essai_auto() -> void:
	_fermer()
	load("res://scripts/essai_auto.gd").lancer(get_tree())


func _fermer() -> void:
	for c in get_children():
		c.queue_free()
	_panneau = null


func _ouvrir() -> void:
	var fond := Control.new()
	fond.size = Vector2(1280, 720)
	fond.mouse_filter = Control.MOUSE_FILTER_STOP
	fond.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed:
			_fermer())
	add_child(fond)
	_panneau = PanelContainer.new()
	_panneau.add_theme_stylebox_override("panel", Style.bandeau_bleu(9, 0.97))
	_panneau.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_panneau)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	_panneau.add_child(vb)
	vb.add_child(Style.label("Menu de test : aller à…", 24, true, Style.OR))
	for i in MOMENTS.size():
		var m: Dictionary = MOMENTS[i]
		var ligne := HBoxContainer.new()
		ligne.add_theme_constant_override("separation", 14)
		var b := Style.bouton_bandeau(m.nom, false, 18, i + 1)
		b.custom_minimum_size.x = 400
		b.pressed.connect(aller.bind(m.cle))
		ligne.add_child(b)
		var d := Style.label(m.detail, 17, false, Color("d8e2ea"))
		d.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		d.custom_minimum_size.x = 430
		ligne.add_child(d)
		vb.add_child(ligne)
	var auto := Style.bouton_bandeau("Essai automatique, cinq minutes", false, 18, MOMENTS.size() + 1)
	auto.pressed.connect(_essai_auto)
	var ligne_auto := HBoxContainer.new()
	ligne_auto.add_theme_constant_override("separation", 14)
	auto.custom_minimum_size.x = 400
	ligne_auto.add_child(auto)
	var dit := Style.label("Le jeu se joue seul, écrit un fichier et se ferme", 17, false, Color("d8e2ea"))
	dit.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ligne_auto.add_child(dit)
	vb.add_child(ligne_auto)
	vb.add_child(Style.label("La partie en cours est abandonnée. F2 ou Échap : fermer sans rien changer.", 16, false, Color("d8e2ea")))
	_panneau.reset_size()
	_panneau.position = ((Vector2(1280, 720) - _panneau.size) * 0.5).round()


func aller(cle: String) -> void:
	choisi = cle
	Journal.noter("MENU DE TEST : « %s ». La partie repart à ce moment." % moment().nom)
	if Journal.actif:
		Journal.actif.passer_la_main()
	_fermer()
	Engine.time_scale = 1.0
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/jeu.tscn")
