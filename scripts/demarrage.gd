extends Node
## Le démarrage : on charge d'abord le paquet des décors (art/, livré à part et seulement quand
## Codex livre), puis le jeu. Sans lui, on dit comment le récupérer.
## Gwendal (21 déc., 18 h 55) : le jeu en deux paquets, pour rester sous 100 Mo et télécharger moins.

const JEU := "res://scenes/jeu.tscn"
const TEMOIN := "res://art/polices/titre.ttf"


func _ready() -> void:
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
