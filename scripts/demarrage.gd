extends Node
## Le démarrage : on charge d'abord le paquet des décors (art/, livré à part et seulement quand
## Codex livre), puis le jeu. Sans lui, on dit comment le récupérer.
## Gwendal (21 déc., 18 h 55) : le jeu en deux paquets, pour rester sous 100 Mo et télécharger moins.

const JEU := "res://scenes/jeu.tscn"
const TEMOIN := "res://art/polices/titre.ttf"
## Le port 3D (art/ports/) est dans un 2e paquet depuis la 0.12.12 : un seul dépasserait 100 Mo.
const TEMOIN_3D := "res://art/ports/aden/aden.tscn"
const PAQUETS := ["decors.pck", "decors3d.pck", "bibliotheque.pck", "zeila.pck"]   # bibliotheque : personnages et objets communs aux ports 3D ; zeila : sans lui, Zeila reste peinte


## Le moteur de rendu (Gwendal, 21 déc., 19 h 56) : Forward+ (le rendu « Ultra » de Codex) quand
## le PC a une vraie carte Vulkan ; sinon le mode compatible, celui du Latitude. Godot retombe seul
## sur le mode compatible quand Vulkan manque ; mais un Vulkan « logiciel » (sans carte graphique)
## serait bien trop lent : on relance alors le jeu en mode compatible.
## Réglage dans user://reglages.cfg, [image] moteur = "auto", "ultra" ou "compatible" (F8 au port).
static func moteur_voulu() -> String:
	var c := ConfigFile.new()
	c.load("user://reglages.cfg")
	return str(c.get_value("image", "moteur", "auto"))


func _relancer_compatible() -> bool:
	if RenderingServer.get_current_rendering_method() != "forward_plus" or "--essai-ultra" in OS.get_cmdline_user_args():
		return false
	var voulu := moteur_voulu()
	var logiciel := RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_CPU
	if logiciel:
		# F8 pressé par erreur (Gwendal, 0.14.14) : sans vraie carte Vulkan, l'Ultra figerait le PC.
		# On revient au réglage automatique, et F8 saura que cette machine n'en a pas.
		var c := ConfigFile.new()
		c.load("user://reglages.cfg")
		if voulu == "ultra" or not c.get_value("image", "sans_ultra", false):
			c.set_value("image", "moteur", "auto" if voulu == "ultra" else voulu)
			c.set_value("image", "sans_ultra", true)
			c.save("user://reglages.cfg")
	if voulu == "compatible" or logiciel:
		var args := ["--rendering-method", "gl_compatibility", "--rendering-driver", "opengl3"]
		for a in OS.get_cmdline_args():
			if not a in ["--rendering-method", "--rendering-driver", "forward_plus", "vulkan"]:
				args.append(a)
		# Ce qui suit « -- » est rangé à part par Godot : sans cette ligne, l'icône « essai automatique »
		# rouvrait le jeu normal sur le Latitude (Gwendal, 0.14.14)
		if not OS.get_cmdline_user_args().is_empty():
			args.append("--")
			args.append_array(OS.get_cmdline_user_args())
		OS.set_restart_on_exit(true, args)
		get_tree().quit()
		return true
	return false


func _ready() -> void:
	if _relancer_compatible():
		return
	preload("res://scripts/ecran.gd").installer(get_tree())
	# Ce qui est chargé, noté dans le journal du jeu (godot.log) pour comprendre un souci à distance
	print("Rimbaud · ", OS.get_name(), " · rendu ", RenderingServer.get_current_rendering_method(), " · ", RenderingServer.get_video_adapter_name())
	for nom in PAQUETS:
		var paquet := OS.get_executable_path().get_base_dir().path_join(nom)
		if FileAccess.file_exists(paquet):
			print("paquet ", nom, " : ", "chargé" if ProjectSettings.load_resource_pack(paquet) else "REFUSÉ")
		else:
			print("paquet ", nom, " : absent (", paquet, ")")
	print("Aden 3D : ", ResourceLoader.exists(TEMOIN_3D), " · Zeila 3D : ", ResourceLoader.exists("res://art/ports/zeila/zeila.tscn"))
	if not ResourceLoader.exists(TEMOIN) or not ResourceLoader.exists(TEMOIN_3D):
		var l := Label.new()
		l.text = "Les décors du jeu manquent (decors.pck ou decors3d.pck).\nFermez cette fenêtre et relancez le jeu une fois : le lanceur les télécharge.\nSinon, relancez l'installation :\nwget -qO- https://raw.githubusercontent.com/raoulgw-oss/rimbaud/livraisons/installer.sh | bash"
		l.position = Vector2(40, 40)
		add_child(l)
		return
	# L'icône « Rimbaud – essai automatique » : le jeu se joue seul, écrit son fichier et se ferme
	var essai := load("res://scripts/essai_auto.gd")
	if essai.demande():
		essai.lancer(get_tree())
		return
	await _annoncer()
	get_tree().change_scene_to_file(JEU)


func _annoncer() -> void:
	## Le jeu met plusieurs secondes à se lire, et l'écran restait vide (revue, 82 : 18 secondes) :
	## son titre d'abord, dessiné avant de commencer, dans le même noir que le voile des ports
	var police := FontVariation.new()
	police.base_font = load(TEMOIN)
	police.variation_opentype = {"wght": 700}
	var fond := ColorRect.new()
	fond.color = Color.BLACK
	fond.size = Vector2(1280, 720)
	add_child(fond)
	for ligne in [["ADEN", 84, 250.0, 1.0], ["Je est un autre", 30, 362.0, 0.85], ["Le jeu se prépare…", 18, 600.0, 0.5], ["Échap : pause et quitter   ·   F11 : plein écran ou fenêtre", 16, 640.0, 0.5]]:
		var l := Label.new()
		l.text = ligne[0]
		l.add_theme_font_override("font", police)
		l.add_theme_font_size_override("font_size", ligne[1])
		l.add_theme_color_override("font_color", Color(0.86, 0.78, 0.62, ligne[3]))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector2(0, ligne[2])
		l.size = Vector2(1280, 100)
		fond.add_child(l)
	for i in 3:
		await RenderingServer.frame_post_draw
