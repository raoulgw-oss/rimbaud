extends SceneTree
## Essai de « La caravane retenue » : godot --path . -s res://scripts/test/essai_quete2.gd

const Quete := preload("res://scripts/quete_bardey.gd")


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _bouton(debut: String) -> Button:
	for i in 900:
		for b in root.find_children("*", "Button", true, false):
			if (b as Button).text.begins_with(debut) and (b as Button).is_visible_in_tree():
				return b
		await process_frame
	print("BOUTON INTROUVABLE : ", debut)
	return null


func _cliquer(debut: String) -> void:
	var b: Button = await _bouton(debut)
	if b:
		b.pressed.emit()
	await _attendre(5)


func _traverser(jeu: Node, vers: String) -> void:
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.port.prendre_la_mer()
	while jeu.ecran != jeu.carte:
		await process_frame
	await _attendre(30)
	jeu.carte.aller_vers(vers)
	while jeu.lieu != vers:
		await process_frame


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	await _attendre(400)
	jeu.temps_jeu = 10.0 * Reglages.SECONDES_PAR_JOUR
	jeu._maj_date()
	Quete.ouvrir_agence(jeu)
	await _cliquer("Les embarquer")
	await _traverser(jeu, "zeila")
	await _cliquer("Bonne route")
	await _bouton("Rapporter")
	await _attendre(20)
	root.get_texture().get_image().save_png("/tmp/cap/c1-retenue.png")
	print("caravane ", jeu.quete.caravane, " thalers ", jeu.thalers, " jour ", jeu.jour())
	await _cliquer("Rapporter")
	await _attendre(60)
	root.get_texture().get_image().save_png("/tmp/cap/c2-plage.png")
	await _traverser(jeu, "aden")
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.port.acheter(8)
	print("à Aden : cale ", jeu.cale, " thalers ", jeu.thalers, " bourse ", jeu.bourse_cale.text.replace("\n", " | "))
	await _traverser(jeu, "zeila")
	await _cliquer("Lui donner")
	await _attendre(30)
	root.get_texture().get_image().save_png("/tmp/cap/c3-partie.png")
	print("caravane ", jeu.quete.caravane, " thalers ", jeu.thalers, " cale ", jeu.cale, " jour ", jeu.jour())
	# Chemin du pacha, sur une copie de l'état
	jeu.quete.caravane = "retenue"
	Quete.voir_pacha(jeu)
	await _attendre(40)
	root.get_texture().get_image().save_png("/tmp/cap/c4-pacha.png")
	await _cliquer("Payer 25")
	print("pacha : thalers ", jeu.thalers, " prix café Zeila ", jeu.commerce.prix_vente("zeila", jeu.jour()), " majoration ", jeu.commerce.majoration)
	quit()
