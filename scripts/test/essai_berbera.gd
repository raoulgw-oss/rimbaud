extends SceneTree
## Essai du triangle Aden → Berbera → Aden : godot --path . -s res://scripts/test/essai_berbera.gd

func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _traverser(jeu: Node, vers: String) -> void:
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.port.prendre_la_mer()
	while jeu.ecran != jeu.carte:
		await process_frame
	await _attendre(30)
	var j0: float = jeu.jour()
	jeu.carte.aller_vers(vers)
	var k := 0
	while jeu.lieu != vers:
		await process_frame
		k += 1
		if k == 240 or (jeu.carte.pos.y > 820 and not has_meta("sud")):
			if k != 240:
				set_meta("sud", true)
			root.get_texture().get_image().save_png("/tmp/cap/b0-carte-%d.png" % k)
		if k % 600 == 0:
			print("  en mer : pos ", jeu.carte.pos, " jour ", snappedf(jeu.jour(), 0.1), " route ", jeu.carte.route_points, " écran carte ", jeu.ecran == jeu.carte)
		if k > 6000:
			print("BLOQUÉ")
			quit()
			return
	print("traversée vers ", vers, " : ", snappedf(jeu.jour() - j0, 0.1), " jours")
	while jeu.port.etat != "a_quai":
		await process_frame


func _vendre_tout(jeu: Node) -> void:
	jeu.port.ouvrir_marche()
	await _attendre(5)
	print("  ", jeu.lieu, " prend : ", jeu.port.etal.m.achete, " à ", jeu.port.etal.prix_nous())
	var r: Array = jeu.port.vendre(99)
	print("  vendu ", r, " thalers ", jeu.thalers)


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	await _attendre(400)
	jeu.port.acheter(20)
	print("Aden : cale ", jeu.cale, " thalers ", jeu.thalers)
	await _traverser(jeu, "berbera")
	await _attendre(60)
	root.get_texture().get_image().save_png("/tmp/cap/b1-berbera.png")
	await _vendre_tout(jeu)
	jeu.port.etal.fermer()
	await _attendre(5)
	jeu.port.etal.fermer()
	await _attendre(120)
	jeu.port.acheter(20)
	print("Berbera : cale ", jeu.cale, " thalers ", jeu.thalers)
	jeu.port.ouvrir_marche()
	await _attendre(40)
	root.get_texture().get_image().save_png("/tmp/cap/b2-etal-jama.png")
	jeu.port.etal.visible = false
	await _traverser(jeu, "aden")
	jeu.port.ouvrir_marche()
	await _attendre(5)
	var r: Array = jeu.port.vendre(99)
	print("  Aden achète ", jeu.port.etal.m.achete, " : ", r, " thalers ", jeu.thalers)
	quit()
