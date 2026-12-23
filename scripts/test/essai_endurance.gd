extends SceneTree
## Le jeu ralentit-il avec le temps ? (Gwendal, 0.14.11 : deuxième F10 de 10,5 à 5,4 images/s.)
## Va-et-vient Aden → Zeila → Aden pendant MINUTES, même place et même regard à chaque passage à
## Aden : images par seconde, objets, nœuds, mémoire, tweens et minuteries.
const MINUTES := 20.0
var jeu: Node


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _mesurer(tour: int, t0: int) -> void:
	var s = jeu.port.quai_couche.scene
	s.position_sol = Vector2(-1.2, 8.5) if jeu.port.port_id == "aden" else Vector2(0, -6)
	s.angle = 0.0
	await _attendre(20)
	var t := Time.get_ticks_msec()
	await _attendre(40)
	var ips := 40000.0 / (Time.get_ticks_msec() - t)
	print("ENDURANCE %5.1f min | tour %2d | %-5s | %5.2f i/s | objets %6d | nœuds %5d | orphelins %4d | ressources %5d | mémoire %4d Mo | vidéo %4d Mo" % [
		(Time.get_ticks_msec() - t0) / 60000.0, tour, jeu.port.port_id, ips,
		Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),
		OS.get_static_memory_usage() / 1048576, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576])


func _go() -> void:
	jeu = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	if jeu.port.quai_couche == null:
		jeu.port.descendre_a_terre()
	await _attendre(40)
	var t0 := Time.get_ticks_msec()
	var tour := 0
	while Time.get_ticks_msec() - t0 < MINUTES * 60000.0:
		await _mesurer(tour, t0)
		# Rester à quai comme un joueur : marcher, ouvrir et fermer le plan
		if tour % 2 == 0:
			var v = jeu.port.quai_couche
			for k in 3:
				v.plan_ciel.ouvrir()
				await _attendre(10)
				v.plan_ciel.fermer()
				await _attendre(40)
		tour += 1
		var id := "zeila" if jeu.port.port_id == "aden" else "aden"
		jeu.port.prendre_la_mer()
		while jeu.ecran != jeu.carte:
			await process_frame
		await _attendre(20)
		jeu._on_arrivee(id)
		while jeu.port.port_id != id or jeu.port.quai_couche == null:
			await process_frame
		var s = jeu.port.quai_couche.scene
		if "attente_rade" in s:
			s.attente_rade = false
		while s.get("arrive") == false:
			await process_frame
		await _attendre(40)
		jeu.port.etat = "a_quai"
	quit()
