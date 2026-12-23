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
	# Donner le surplus, puis l'agent reprend
	var r = null
	for c in jeu.find_children("*", "Control", true, false):
		if c.get_script() == preload("res://scripts/rencontre.gd"):
			r = c
	r._boutons[r.choix.map(func(x): return x[0]).find("Donner ou jeter le surplus")].pressed.emit()
	for i in 10: await process_frame
	for c in jeu.find_children("*", "Control", true, false):
		if c.get_script() == preload("res://scripts/rencontre.gd") and not c.is_queued_for_deletion():
			r = c
	print(r.titre, " | ", r.choix.map(func(x): return x[0]))
	r._boutons[0].pressed.emit()
	for i in 90: await process_frame
	var reprise := false
	for c in jeu.find_children("*", "Control", true, false):
		if c.get_script() == preload("res://scripts/rencontre.gd") and not c.is_queued_for_deletion():
			print(c.titre, " | ", c.choix.map(func(x): return x[0]))
			reprise = reprise or c.choix.map(func(x): return x[0]).has("Les embarquer pour Zeila")
	print("sel restant : ", jeu.cale.get("sel", 0))
	ok = ok and reprise and int(jeu.cale.get("sel", 0)) == jeu.cale_max() - 5
	print("RÉSULTAT : ", "OK" if ok else "ÉCHEC")
	quit()
