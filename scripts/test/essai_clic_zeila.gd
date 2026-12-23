extends SceneTree
## Zeila à la souris (revue, 76) : un clic accoste, un double-clic fait marcher le capitaine
## godot --path . -s res://scripts/test/essai_clic_zeila.gd
const MenuEssai := preload("res://scripts/menu_essai.gd")
var echecs: Array[String] = []


func _initialize() -> void:
	_go.call_deferred()


func _verifier(ok: bool, quoi: String) -> void:
	print("OK     " if ok else "ÉCHEC  ", quoi)
	if not ok:
		echecs.append(quoi)


func _clic(ou: Vector2, double := false) -> void:
	for appui in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = ou
		e.global_position = ou
		e.pressed = appui
		e.double_click = double and appui
		root.push_input(e)
		await process_frame


func _go() -> void:
	MenuEssai.choisi = "abban"
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.quai_couche == null or jeu.port.quai_couche.scene == null or jeu.voile.color.a > 0.05:
		await process_frame
	var s = jeu.port.quai_couche.scene
	if "attente_rade" in s:
		s.attente_rade = false
	await process_frame
	if s.arrive == false:
		await _clic(Vector2(640, 300))
		_verifier(s.arrive != false, "un clic accoste")
	await create_timer(1.5).timeout
	var avant: Vector2 = s.position_sol
	await _clic(Vector2(640, 470), true)
	await create_timer(2.5).timeout
	_verifier(avant.distance_to(s.position_sol) > 1.0, "le double-clic fait marcher (%.1f m)" % avant.distance_to(s.position_sol))
	_verifier(s.position_sol.distance_to(avant) < 60.0, "sans aller n'importe où")
	print("RÉSULTAT : ", "OK" if echecs.is_empty() else "ÉCHEC (%s)" % ", ".join(echecs))
	quit()
