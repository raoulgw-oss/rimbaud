extends SceneTree
## Essai de la quête « Le commis de Bardey » : godot --path . -s res://scripts/test/essai_quete.gd

const Quete := preload("res://scripts/quete_bardey.gd")


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _bouton(texte: String) -> Button:
	for b in root.find_children("*", "Button", true, false):
		if (b as Button).text == texte and (b as Button).is_visible_in_tree():
			return b
	return null


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	await _attendre(400)
	jeu.temps_jeu = 10.0 * Reglages.SECONDES_PAR_JOUR
	jeu._maj_date()
	print("jour ", jeu.jour(), " quête ", jeu.quete.etat, " date ", jeu.date_texte())
	Quete.ouvrir_agence(jeu)
	await _attendre(60)
	root.get_texture().get_image().save_png("/tmp/cap/q1-agence.png")
	var b := _bouton("Les embarquer pour Zeila")
	b.pressed.emit()
	await _attendre(10)
	print("quête ", jeu.quete.etat, " cale max ", jeu.cale_max(), " thalers ", jeu.thalers)
	await _attendre(90)
	root.get_texture().get_image().save_png("/tmp/cap/q1b-pont-aden.png")
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.port.prendre_la_mer()
	while jeu.ecran != jeu.carte:
		await process_frame
	await _attendre(60)
	root.get_texture().get_image().save_png("/tmp/cap/q2-depart.png")
	jeu.carte.aller_vers("zeila")
	while jeu.lieu != "zeila":
		await process_frame
	await _attendre(150)
	root.get_texture().get_image().save_png("/tmp/cap/q3a-arrivee-zeila.png")
	while jeu.port.etat != "a_quai":
		await process_frame
	await _attendre(40)
	root.get_texture().get_image().save_png("/tmp/cap/q3-zeila.png")
	print("quête ", jeu.quete.etat, " thalers ", jeu.thalers, " jour ", jeu.jour())
	_bouton("Bonne route, Monsieur Rimbaud").pressed.emit()
	while jeu.port.debarquement != "retour":
		await process_frame
	await _attendre(30)
	root.get_texture().get_image().save_png("/tmp/cap/q4-barque.png")
	while jeu.port.debarquement != "":
		await process_frame
	print("débarquement fini")
	quit()
