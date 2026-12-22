extends SceneTree
## Cowasjee (#78) au quai d'Aden : de près, à 3 m, depuis l'arrivée, vu du pont. Compatibilité.
func _initialize() -> void:
	_go.call_deferred()
func _attendre(n: int) -> void:
	for i in n:
		await process_frame
func _photo(nom: String) -> void:
	await _attendre(40)
	root.get_texture().get_image().save_png("/tmp/cap/cw-%s.png" % nom)
func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	if jeu.port.quai_couche == null:
		jeu.port.descendre_a_terre()
	await _attendre(90)
	var s = jeu.port.quai_couche.scene
	var c = s.get_meta("acteurs_du_jeu", {}).get("cowasjee")
	print("Cowasjee posé : ", c != null, " visible : ", c != null and c.visible, " repère : ", s.get_node_or_null("Reperes/pnj_cowasjee") != null)
	for rep in ["arrivee_bateau", "vue_boutre"]:
		s.aller_a(rep)
		await _photo(rep)
	var base: Vector3 = s.get_node("Reperes/pnj_cowasjee").position
	var k := 0
	for off in [Vector3(2.6, 0, 2.6), Vector3(3.2, 0, 1.6), Vector3(1.8, 0, 3.2)]:
		var m := Marker3D.new()
		k += 1
		m.name = "essai_face_%d" % k
		s.get_node("Reperes").add_child(m)
		m.position = base + off
		m.rotation.y = atan2(off.x, off.z) + 0.3
		s.aller_a("arrivee_bateau")
		await _attendre(20)
		if s.aller_a(m.name):
			print("face ", off)
			await _photo("face%d" % k)
	s.aller_a("arrivee_bateau")
	await _attendre(30)
	s.aller_a("pnj_cowasjee")
	await _photo("pres")
	await _attendre(60)
	var c2: Node3D = s.get_meta("acteurs_du_jeu", {}).get("cowasjee")
	print("Cowasjee tourné de ", snappedf(rad_to_deg(c2.rotation.y), 1), "°")
	for r in jeu.get_children():
		if r is CanvasLayer and r.layer == 12:
			r.visible = false
	await _photo("pres_sans_bandeau")
	# Vue d'appareil, à 2,2 m puis 1,5 m, à hauteur d'yeux (ce que voit le capitaine qui s'avance)
	var cam := Camera3D.new()
	s.add_child(cam)
	var g: Vector3 = c2.global_position
	for d in [2.2, 1.5]:
		cam.global_position = g + Vector3(0.5, 1.62, d)
		cam.look_at(g + Vector3(0, 1.35 if d < 2.0 else 1.05, 0))
		cam.fov = 50.0
		cam.make_current()
		await _photo("appareil%d" % int(d * 10))
	for r in jeu.get_children():
		if r is CanvasLayer and r.layer == 12:
			for x in r.get_children():
				print("rencontre : ", x.get("titre"))
	# Remise des moutons : on revient de Berbera, Cowasjee (et non le commis) reçoit les bêtes
	for r in jeu.get_children():
		if r is CanvasLayer and r.layer == 12:
			r.visible = true
			for x in r.get_children():
				x.queue_free()
	s.get_viewport().get_camera_3d().clear_current()
	s.aller_a("arrivee_bateau")
	jeu.quete.foire = "a_bord"
	jeu.quete.moutons = 10
	jeu.temps_jeu = 7.0 * Reglages.SECONDES_PAR_JOUR
	await _attendre(90)
	s.aller_a("pnj_cowasjee")
	await _attendre(60)
	var titres := []
	for r in jeu.get_children():
		if r is CanvasLayer and r.layer == 12:
			for x in r.get_children():
				if not x.is_queued_for_deletion():
					titres.append(x.get("titre"))
	print("remise des moutons : ", titres)
	print("RÉSULTAT : ", "OK" if titres.size() == 1 and str(titres[0]).contains("Cowasjee") or str(titres).contains("mouton") else "ÉCHEC")
	quit()
