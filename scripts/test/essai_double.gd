extends SceneTree
## Deux dénouements à Aden puis la victoire (#61) : godot --path . -s res://scripts/test/essai_double.gd

const Fugitif := preload("res://scripts/quete_fugitif.gd")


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


func _fin_visible(jeu: Node) -> bool:
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 15:
			return true
	return false


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	await _attendre(60)
	jeu.temps_jeu = 10.0 * Reglages.SECONDES_PAR_JOUR
	jeu.thalers = 400
	jeu.quete.fugitif = "affranchi"
	jeu.quete.foire = "a_bord"
	jeu.quete.moutons = 10
	jeu.quete.fourrage = true
	jeu.quete.embarque = 8.0
	Fugitif.residence(jeu)
	await _attendre(30)
	print("après Résidence : ", jeu.thalers, " fin visible ", _fin_visible(jeu))
	_bouton("Adieu, Tolosa").pressed.emit()
	await _attendre(30)
	print("foire : ", jeu.quete.foire, " thalers ", jeu.thalers, " fin visible ", _fin_visible(jeu))
	root.get_texture().get_image().save_png("/tmp/cap/double1.png")
	_bouton("Débarquer les moutons").pressed.emit()
	await _attendre(120)
	print("après les moutons : fin visible ", _fin_visible(jeu))
	root.get_texture().get_image().save_png("/tmp/cap/double2.png")
	quit()
