extends SceneTree
## Échap au quai (revue, 9 et 40) : la vue 3D reste, les bandeaux se ferment, le plan aussi.
## Départ (78) : la fiche du marché n'est plus à l'écran quand le bateau s'en va.
## godot --path . -s res://scripts/test/essai_echap.gd

var echecs: Array[String] = []


func _initialize() -> void:
	_go.call_deferred()


func _verifier(ok: bool, quoi: String) -> void:
	print("OK     " if ok else "ÉCHEC  ", quoi)
	if not ok:
		echecs.append(quoi)


func _touche(code: Key) -> void:
	for appui in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = appui
		root.push_input(e)
		await process_frame
	await create_timer(0.5).timeout


func _go() -> void:
	var Ecran = load("res://scripts/ecran.gd")
	Ecran.installer(self)
	await process_frame
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	var p: Node = null
	for tour in 900:
		await create_timer(0.1).timeout
		p = jeu.port.quai_couche
		if jeu.port.etat == "a_quai" and p and p.scene and p.scene.get("arrive") != false and p.visible:
			break
	await create_timer(3.0).timeout
	_verifier(p != null and p.visible, "vue 3D d'Aden ouverte")
	if p == null:
		_fin()
		return
	for n in 2:
		await _touche(KEY_ESCAPE)
		_verifier(paused and is_instance_valid(Ecran.actif._panneau), "Échap n° %d : la pause s'ouvre" % (n * 2 + 1))
		await _touche(KEY_ESCAPE)
		_verifier(not paused and not is_instance_valid(Ecran.actif._panneau) and p.visible and jeu.port.etat == "a_quai", "Échap n° %d : on reste au quai, en 3D" % (n * 2 + 2))
	await _touche(KEY_M)
	_verifier(p.plan_ciel != null and p.plan_ciel.visible, "M ouvre le plan")
	await _touche(KEY_ESCAPE)
	_verifier(p.visible and not p.plan_ciel.visible, "Échap ferme le plan, la vue 3D reste")
	jeu.port.ouvrir_marche()
	await create_timer(1.0).timeout
	_verifier(jeu.port.etal.visible, "marché ouvert")
	await _touche(KEY_ESCAPE)
	await create_timer(2.0).timeout
	_verifier(not jeu.port.etal.visible and p.visible, "Échap ferme le marché, la vue 3D reste")
	jeu.port.ouvrir_marche()
	await create_timer(0.8).timeout
	jeu.port.prendre_la_mer()
	var vu := false
	for tour in 300:
		await create_timer(0.1).timeout
		if tour > 25 and jeu.port.etal.visible and jeu.port.etal.modulate.a > 0.05 and jeu.ecran != jeu.carte:
			vu = true
		if jeu.ecran == jeu.carte:
			break
	_verifier(jeu.ecran == jeu.carte, "le bateau est parti")
	_verifier(not vu, "le marché n'est plus à l'écran pendant le départ")
	_fin()


func _fin() -> void:
	print("RÉSULTAT : ", "OK" if echecs.is_empty() else "ÉCHEC (%s)" % ", ".join(echecs))
	quit()
