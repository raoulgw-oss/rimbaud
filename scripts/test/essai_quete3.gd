extends SceneTree
## Essai de « La commande de Harar » : godot --path . -s res://scripts/test/essai_quete3.gd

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


func _capture(nom: String) -> void:
	await _attendre(30)
	root.get_texture().get_image().save_png("/tmp/cap/%s.png" % nom)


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
	await _cliquer("Payer 50")
	await _cliquer("Bonne route")
	await _bouton("Porter la lettre")
	await _capture("r1-lettre")
	await _cliquer("Porter la lettre")
	print("lettre : commande ", jeu.quete.commande, " jour ", jeu.jour(), " bourse ", jeu.bourse_cale.text.replace("\n", " | "))
	await _traverser(jeu, "aden")
	await _bouton("Charger les ballots")
	await _capture("r2-agence")
	await _cliquer("Charger les ballots")
	print("ballots : cale max ", jeu.cale_max(), " jour ", jeu.jour(), " bourse ", jeu.bourse_cale.text.replace("\n", " | "))
	jeu.port.acheter(99)
	print("achat dattes : cale ", jeu.cale, " / ", jeu.cale_max())
	await _traverser(jeu, "zeila")
	await _bouton("Embarquer le café")
	await _capture("r3-banian")
	await _cliquer("Embarquer le café")
	print("café : commande ", jeu.quete.commande, " jour ", jeu.jour())
	await _traverser(jeu, "aden")
	await _bouton("Livrer")
	await _capture("r4-tentation")
	var avant: int = jeu.thalers
	await _cliquer("Livrer")
	print("livrée : +", jeu.thalers - avant, " jour ", jeu.jour(), " majoration ", jeu.commerce.majoration, " cale max ", jeu.cale_max())
	await _capture("r5-merci")
	await _cliquer("Merci")
	# L'autre fin, sur le même état
	jeu.quete["commande"] = "cafe"
	Quete.tentation(jeu)
	avant = jeu.thalers
	await _cliquer("Vendre")
	print("vendue : +", jeu.thalers - avant, " agence : ", Quete.agence_ouverte(jeu))
	await _capture("r6-vendue")
	quit()
