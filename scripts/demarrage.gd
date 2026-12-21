extends Node
## Le démarrage : on charge d'abord le paquet des décors (art/, livré à part et seulement quand
## Codex livre), puis le jeu. Sans lui, on dit comment le récupérer.
## Gwendal (21 déc., 18 h 55) : le jeu en deux paquets, pour rester sous 100 Mo et télécharger moins.

const JEU := "res://scenes/jeu.tscn"
const TEMOIN := "res://art/polices/titre.ttf"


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
	var paquet := OS.get_executable_path().get_base_dir().path_join("decors.pck")
	if FileAccess.file_exists(paquet):
		ProjectSettings.load_resource_pack(paquet)
	if not ResourceLoader.exists(TEMOIN):
		var l := Label.new()
		l.text = "Les décors du jeu manquent (decors.pck).\nRelancez l'installation :\nwget -qO- https://raw.githubusercontent.com/raoulgw-oss/rimbaud/livraisons/installer.sh | bash"
		l.position = Vector2(40, 40)
		add_child(l)
		return
	get_tree().change_scene_to_file.call_deferred(JEU)
