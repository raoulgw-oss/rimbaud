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
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			print("Déjà ouvert : ", c.get_child(0).get("titre"))
			c.queue_free()
	await _attendre(5)
	# Gwendal (17 h 42) : le bandeau s'ouvre à 1,5 m ou moins d'une personne, se ferme quand on s'éloigne
	s.aller_a("pnj_rimbaud")
	await _attendre(20)
	print("Près de Rimbaud (%.2f m) : bandeau %s · marche bloquée %s" % [s.position_sol.distance_to(v._point("rimbaud")), v._bandeau_ouvert(), v.bloque])
	_cap("1b-rimbaud")
	# « Entrer chez Bardey » : on marche jusqu'au bureau, l'agent parle en arrivant
	for r in v._rencontres():
		if r.get("_boutons"):
			r._boutons[0].pressed.emit()
			break
	for i in 600:
		await process_frame
		if v._chemin.is_empty() and v._avec == "bardey":
			break
	print("Entrer chez Bardey : position %s · avec %s · bandeau %s" % [s.position_sol, v._avec, v._bandeau_ouvert()])
	_cap("1c-entree-bardey")
	print("Nom du port : ", v.nom_port.get_child(0).text, " · visible ", v.nom_port.visible)
	s.aller_a("vue_rade")
	await _attendre(10)
	print("Loin de Rimbaud : bandeau ", v._bandeau_ouvert(), " · position ", s.position_sol, " · avec ", v._avec, " · ", v._rencontres().map(func(r): return [r.get_script() == v.Rencontre, r.get("bandeau"), r.get("de_proximite")]))
	s.aller_a("porte_said")
	await _attendre(10)
	print("Porte de Saïd (%.2f m), pas encore de vente : %s" % [s.position_sol.distance_to(v._point("said")), not port.etal.visible])
	s.aller_a("comptoir_said")
	await _attendre(20)
	print("Comptoir de Saïd (%.2f m) : échoppe %s · marche bloquée %s · 2D cachée %s" % [s.position_sol.distance_to(v._point("said")), port.etal.visible, v.bloque, not port.visible])
	_cap("2-echoppe")
	s.aller_a("vue_rade")
	await _attendre(120)
	print("Loin du comptoir : échoppe ", port.etal.visible, " · marche libre ", not v.bloque)
	s.aller_a("comptoir_bardey")
	await _attendre(20)
	print("Agence Bardey (%.2f m) : bandeau %s · marche bloquée %s" % [s.position_sol.distance_to(v._point("bardey")), v._bandeau_ouvert(), v.bloque])
	_cap("3-bardey")
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	root.push_input(esc)
	await _attendre(10)
	print("Échap : bandeau ", v._bandeau_ouvert(), " · toujours à terre ", port.a_terre())
	s.aller_a("vue_rade")
	await _attendre(10)
	await _attendre(3)
	print("Bandeau à terre : ", s.message.text, " · bouton Départ ", v.bouton_depart.visible)
	s.repere_atteint.emit("embarquer")
	await _attendre(10)
	print("Près du sambouk : ", s.message.text, " · toujours à terre : ", port.a_terre())
	_cap("4a-question")
	var ev := InputEventKey.new()
	ev.keycode = KEY_B
	ev.pressed = true
	root.push_input(ev)
	await _attendre(60)
	print("Embarqué : à terre ", port.a_terre(), " · carte ", jeu.carte.visible, " · appels ", "scène libérée" if not is_instance_valid(s) else "scène encore là")
	_cap("4-carte")
	quit()
