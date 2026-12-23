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
	if voulu == "compatible" or (voulu == "auto" and logiciel):
		var args := ["--rendering-method", "gl_compatibility", "--rendering-driver", "opengl3"]
		for a in OS.get_cmdline_args():
			if not a in ["--rendering-method", "--rendering-driver", "forward_plus", "vulkan"]:
				args.append(a)
		OS.set_restart_on_exit(true, args)
		get_tree().quit()
		return true
	return false


func _ready() -> void:
	if _relancer_compatible():
		return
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
	get_tree().change_scene_to_file.call_deferred(JEU)
