extends SceneTree
## Essai de la 5e quête « Le fugitif de Tadjourah » : godot --path . -s res://scripts/test/essai_fugitif.gd

const Fugitif := preload("res://scripts/quete_fugitif.gd")


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _fermer_scenes(jeu: Node) -> void:
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	await _attendre(3)


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	await _attendre(400)
	jeu.temps_jeu = 5.0 * Reglages.SECONDES_PAR_JOUR
	jeu.port.prendre_la_mer()
	while jeu.ecran != jeu.carte:
		await process_frame
	await _attendre(30)
	jeu.carte.aller_vers("tadjourah")
	while jeu.lieu != "tadjourah":
		await process_frame
	while jeu.port.etat != "a_quai":
		await process_frame
	await _attendre(260)
	root.get_texture().get_image().save_png("/tmp/cap/g1-nuit.png")
	print("nuit : ", jeu.quete.get("fugitif", ""))
	await _fermer_scenes(jeu)
	Fugitif.cacher(jeu)
	await _attendre(200)
	print("reste au port après cacher : ", jeu.ecran == jeu.port)
	if jeu.ecran != jeu.port:
		print("ÉCHEC : le port a été quitté tout seul")
	jeu.port.prendre_la_mer()
	while jeu.ecran != jeu.carte:
		await process_frame
	await _attendre(30)
	print("poursuite : ", jeu.carte.poursuite)
	jeu.carte.aller_vers("aden")
	var k := 0
	var vu := false
	while jeu.lieu != "aden" and not jeu.carte.en_pause:
		await process_frame
		k += 1
		if jeu.carte.poursuivant.visible and not vu and k > 60:
			vu = true
			root.get_texture().get_image().save_png("/tmp/cap/g2-poursuite.png")
		if k > 8000:
			print("BLOQUÉ")
			quit()
			return
	if jeu.carte.en_pause:
		await _attendre(20)
		root.get_texture().get_image().save_png("/tmp/cap/g3-intercepte.png")
		print("rattrapé jour ", snappedf(jeu.jour(), 0.1), " pos ", jeu.carte.pos)
		await _fermer_scenes(jeu)
		jeu.thalers += 0
		jeu.carte.fin_poursuite()
		while jeu.lieu != "aden":
			await process_frame
	print("à Aden jour ", snappedf(jeu.jour(), 0.1))
	while jeu.port.etat != "a_quai":
		await process_frame
	await _attendre(120)
	root.get_texture().get_image().save_png("/tmp/cap/g4-residence.png")
	print("fin : ", jeu.quete.fugitif, " thalers ", jeu.thalers, " majoration ", jeu.commerce.majoration)
	quit()
