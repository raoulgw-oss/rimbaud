extends SceneTree
## Plan M : à pied, tout seul, d'une personne ou d'une porte à l'autre, sans jamais s'arrêter en
## route. Aux deux ports, à trois vitesses d'image (le coin d'un mur arrêtait le capitaine).
var fautes := 0


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var P3 = load("res://scripts/port3d.gd")
	var jeu = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	P3.essai_auto = false
	for port in ["aden", "zeila"]:
		if port != "aden":
			jeu._on_arrivee(port)
		while jeu.port.quai_couche == null or jeu.port.port_id != port:
			await process_frame
		var v = jeu.port.quai_couche
		var s = v.scene
		if "attente_rade" in s:
			s.attente_rade = false
		while not v.accoste:
			await process_frame
		for i in 30:
			await process_frame
		var lieux := []
		for n in s.get_node("Reperes").get_children():
			var nom := str(n.name)
			if nom.begins_with("porte_") or nom.begins_with("pnj_") or nom.begins_with("comptoir_") or nom == "marchand_abdi":
				lieux.append(nom)
		var finis := 0
		var essais := 0
		for vitesse in [2.0, 5.0, 12.0]:
			Engine.time_scale = vitesse
			for nom in lieux:
				var but: Vector2 = v.plan_ciel._rep(nom)
				var trajet: Array = v.plan_ciel.itineraire(s.position_sol, but, 1.6)
				if trajet.is_empty():
					continue
				essais += 1
				v.marcher_vers(trajet)
				var limite := Time.get_ticks_msec() + 40000
				while not v.bloque and (not v._chemin.is_empty() or s.cible != Vector2.INF) and Time.get_ticks_msec() < limite:
					await process_frame
				var parle: bool = v.bloque   # quelqu'un nous parle : on est arrivé près de lui
				for r in v._rencontres():
					r.get_parent().queue_free()
				while v.bloque and Time.get_ticks_msec() < limite:
					await process_frame
				if parle or s.position_sol.distance_to(trajet[-1]) < 0.4:
					finis += 1
				else:
					fautes += 1
					print("ÉCHEC ", port, " vers ", nom, " (×", vitesse, ") : arrêté à ", s.position_sol, ", il restait ", s.position_sol.distance_to(trajet[-1]), " m")
		Engine.time_scale = 1.0
		print("OK " if finis == essais else "ÉCHEC ", port, " : ", finis, " marches finies sur ", essais, " (", lieux.size(), " lieux)")
	print("RÉSULTAT : ", "OK" if fautes == 0 else "ÉCHEC")
	quit()
