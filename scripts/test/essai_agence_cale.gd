extends SceneTree
## Cale pleine de sel à Aden (Gwendal 0.14.9) : l'agence dit où vendre le sel, sans faux bouton.
func _initialize() -> void:
	_go.call_deferred()
func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.quete.etat = "offre"
	jeu.cale["sel"] = jeu.cale_max()
	preload("res://scripts/quete_bardey.gd").ouvrir_agence(jeu)
	for i in 10: await process_frame
	var ok := false
	for c in jeu.find_children("*", "Control", true, false):
		if c.get_script() == preload("res://scripts/rencontre.gd"):
			var l: Array = c.choix.map(func(x): return x[0])
			print(c.texte.get_slice("\n\n", 2), " | ", l)
			ok = "Zeila" in c.texte and not ("Vendre d'abord au marché" in l)
	print("RÉSULTAT : ", "OK" if ok else "ÉCHEC")
	quit()
