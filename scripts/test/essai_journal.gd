extends SceneTree
## Journal de partie : une rencontre, un choix, F5 (photo), puis lecture du fichier.
## Lancer avec HOME=/tmp/jt RIMBAUD_JOURNAL=1
func _initialize() -> void:
	_go.call_deferred()
func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	for i in 60: await process_frame
	var r = load("res://scripts/rencontre.gd").new()
	r.titre = "Essai"
	r.texte = "Bonjour."
	r.choix = [["Accepter", func(): jeu.thalers += 5]]
	jeu.add_child(r)
	for i in 20: await process_frame
	r._boutons[0].pressed.emit()
	var e := InputEventKey.new(); e.keycode = KEY_F5; e.pressed = true
	Journal.actif._unhandled_key_input(e)
	for i in 40: await process_frame
	var j: Journal = Journal.actif
	var t := FileAccess.get_file_as_string(j.chemin)
	var ok := "Rencontre : Essai" in t and "Choix « Accepter »" in t and "SIGNALÉ ICI n° 1" in t and "(+5)" in t and FileAccess.file_exists(j.dossier_photos.path_join("signalement-1.jpg"))
	print(t)
	print("RÉSULTAT : ", "OK" if ok else "ÉCHEC")
	quit()
