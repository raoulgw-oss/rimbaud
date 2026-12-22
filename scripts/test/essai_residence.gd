extends SceneTree
## Tolosa à Aden : rien à l'arrivée, la Résidence parle à la sortie du ponton (1,5 m).
func _initialize() -> void:
	_go.call_deferred()
func _attendre(n: int) -> void:
	for i in n: await process_frame
func _rencontre(n: Node) -> String:
	for c in n.find_children("*", "Control", true, false):
		if c.get_script() == preload("res://scripts/rencontre.gd"):
			return c.titre
	return ""
func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.quete.fugitif = "cache"
	jeu.port.prendre_la_mer()
	while jeu.ecran != jeu.carte:
		await process_frame
	await _attendre(30)
	jeu._on_arrivee("aden")
	while jeu.port.quai_couche == null or jeu.port.etat != "a_quai":
		await process_frame
	var q = jeu.port.quai_couche
	while q.scene.get("arrive") == false:
		if q.has_method("_partir_accostage"): pass
		await process_frame
	await _attendre(240)
	var a_l_arrivee := _rencontre(jeu)
	print("à l'arrivée : '%s', fugitif %s" % [a_l_arrivee, jeu.quete.fugitif])
	var ok_place: bool = q.scene.aller_a("pnj_residence")
	print("on peut aller à la Résidence : ", ok_place)
	for i in 600:
		await process_frame
		if _rencontre(jeu) != "":
			break
	var t := _rencontre(jeu)
	print("près de la Résidence : '%s'" % t)
	root.get_texture().get_image().save_png("/tmp/cap/residence.png")
	print("RÉSULTAT : ", "OK" if a_l_arrivee == "" and ok_place and "Résidence" in t else "ÉCHEC")
	quit()
