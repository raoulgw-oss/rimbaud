extends SceneTree
## Menu de test (F2) : chaque moment place bien la partie, et rien ne reste du moment d'avant.
## Lancer avec RIMBAUD_JOURNAL=1 et HOME=/tmp/jm pour contrôler aussi le journal.
var Menu = load("res://scripts/menu_essai.gd")
var rates := 0

func _initialize() -> void:
	load("res://scripts/port3d.gd").essai_auto = false
	change_scene_to_file("res://scenes/jeu.tscn")
	_go.call_deferred()

func _dire(ok: bool, quoi: String) -> void:
	print(("OK     " if ok else "ÉCHEC  ") + quoi)
	if not ok: rates += 1

func _touche(k: int) -> void:
	var e := InputEventKey.new()
	e.keycode = k; e.physical_keycode = k; e.pressed = true
	Input.parse_input_event(e)
	e = e.duplicate(); e.pressed = false
	Input.parse_input_event(e)

func _au_quai() -> Node:
	for i in 6: await process_frame
	while current_scene == null or current_scene.port == null or current_scene.port.quai_couche == null or current_scene.port.quai_couche.scene == null or current_scene.voile.color.a > 0.05:
		await process_frame
	return current_scene

func _go() -> void:
	var jeu: Node = await _au_quai()
	var noeuds := {}
	var video := {}
	var tour := []
	for m in Menu.MOMENTS: tour.append(m)
	tour.append(Menu.MOMENTS[1]); tour.append(Menu.MOMENTS[4])   # deux moments refaits : rien ne s'accumule
	var photos := OS.get_environment("PHOTOS")
	for m in tour:
		var avant := jeu.get_instance_id()
		jeu.thalers = 777; jeu.quete["reste"] = true; jeu.cale["sel"] = 3
		_touche(KEY_F2)
		for i in 4: await process_frame
		if photos != "" and m == tour[0]:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(photos + "/menu.png")
		_touche(KEY_1 + Menu.MOMENTS.find(m))
		for i in 4: await process_frame
		jeu = await _au_quai()
		_dire(jeu.get_instance_id() != avant and not is_instance_id_valid(avant), "%s : nouvelle partie, l'ancienne est effacée" % m.nom)
		var bon: bool = jeu.lieu == m.get("port", "aden") and absf(jeu.jour() - m.get("jour", 0.0)) < 0.01 and jeu.thalers == m.get("thalers", Reglages.THALERS_DEPART) \
			and not jeu.quete.has("reste") and jeu.cale.get("sel", 0) == 0 and jeu.cale.get("dattes", 0) == m.get("cale", {}).get("dattes", 0)
		for k in m.get("quete", {}):
			if str(jeu.quete.get(k)) != str(m.quete[k]):
				bon = false; print("       ", k, " = ", jeu.quete.get(k), " au lieu de ", m.quete[k])
		_dire(bon, "    %s, %s, %d thalers, port %s" % [m.cle, jeu.date_texte(), jeu.thalers, jeu.lieu])
		var s = jeu.port.quai_couche.scene
		if "attente_rade" in s: s.attente_rade = false
		while s.get("arrive") == false: await process_frame
		var t := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t < 3000: await process_frame
		print("       À faire : ", jeu.Carnet.consigne(jeu), " | nœuds ", Performance.get_monitor(Performance.OBJECT_NODE_COUNT), ", vidéo ", int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576), " Mo")
		if photos != "":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(photos + "/moment-%s.png" % m.cle)
		if noeuds.has(m.cle):
			var n: float = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
			var v: float = Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576
			_dire(absf(n - noeuds[m.cle]) < 60 and v < video[m.cle] + 15, "    refait : nœuds %d puis %d, vidéo %d puis %d Mo" % [noeuds[m.cle], n, video[m.cle], v])
		noeuds[m.cle] = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
		video[m.cle] = Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576
	print("RÉSULTAT : ", "tout est OK" if rates == 0 else "%d échec(s)" % rates)
	quit(rates)
