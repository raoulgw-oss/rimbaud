extends SceneTree
## Essai du branchement du jeu sur une scène 3D de port (règle 14), avec la scène factice :
## godot --path . -s res://scripts/test/essai_port3d.gd

const Port3D := preload("res://scripts/port3d.gd")


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _cap(nom: String) -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	root.get_texture().get_image().save_png("/tmp/cap/p3d-%s.png" % nom)


func _go() -> void:
	# --factice : la scène d'essai ; sinon la vraie scène d'Aden de Codex
	if "--factice" in OS.get_cmdline_user_args():
		Port3D.scene_forcee = "res://scripts/test/port3d_factice.tscn"
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	var port: Node2D = jeu.port
	port.descendre_a_terre()
	await _attendre(20)
	var v = port.quai_couche
	var ok: bool = v is Port3D and not port.visible and port.a_terre()
	print("À terre en 3D : ", ok)
	_cap("1-a-terre")
	var s = v.scene
	print("Rue au jour %.1f : %s · marques %s" % [jeu.jour(), s.get("pnj"), s.get("marques")])
	# Au 10 novembre : l'offre de Bardey, Rimbaud et Righas attendent devant l'agence
	jeu.temps_jeu = 9.2 * Reglages.SECONDES_PAR_JOUR
	jeu.quete.etat = "offre"
	await _attendre(40)
	print("Rue à l'offre : ", s.get("pnj"), " · marques ", s.get("marques"))
	s.repere_atteint.emit("zone_pnj_rimbaud")
	await _attendre(20)
	print("Parler à Rimbaud : ", jeu._dialogue_ouvert())
	_cap("1b-rimbaud")
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	await _attendre(10)
	s.repere_atteint.emit("porte_said")
	await _attendre(5)
	print("Porte de Saïd, pas encore de vente : ", not port.etal.visible)
	s.repere_atteint.emit("comptoir_said")
	await _attendre(20)
	print("Échoppe ouverte : ", port.etal.visible, " · marche bloquée : ", v.bloque, " · 2D cachée : ", not port.visible)
	_cap("2-echoppe")
	for i in 400:
		if not port.etal.visible:
			break
		if i % 60 == 0:
			port.etal.fermer()
		await process_frame
	await _attendre(5)
	print("Échoppe fermée, marche libre : ", not v.bloque, " · 2D toujours cachée : ", not port.visible)
	s.repere_atteint.emit("comptoir_bardey")
	await _attendre(20)
	print("Agence Bardey (dialogue) : ", jeu._dialogue_ouvert(), " · marche bloquée : ", v.bloque)
	_cap("3-bardey")
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	await _attendre(10)
	print("Bouton Départ visible à terre : ", v.bouton_depart.visible)
	s.repere_atteint.emit("embarquer")
	await _attendre(10)
	print("Près du sambouk, question posée : ", v.question.visible, " · toujours à terre : ", port.a_terre())
	_cap("4a-question")
	v._rester()
	await _attendre(5)
	print("Rester à quai : question fermée ", not v.question.visible, " · à terre ", port.a_terre())
	s.repere_atteint.emit("embarquer")
	await _attendre(5)
	v._partir()
	await _attendre(60)
	print("Embarqué : à terre ", port.a_terre(), " · carte ", jeu.carte.visible, " · appels ", "scène libérée" if not is_instance_valid(s) else "scène encore là")
	_cap("4-carte")
	quit()
