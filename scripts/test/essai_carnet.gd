extends SceneTree
## Le carnet s'ouvre partout à terre avec C, minuscule ou majuscule (Gwendal, 23 déc., 17 h 35 :
## « le carnet ne s'ouvre plus à Aden ») : au quai, pendant un bandeau de conversation, après le
## rachat du sambouk, et à Zeila. Aller-retour au clavier, comme un joueur.

var rates := 0


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _touche(touche: int, maj := false) -> void:
	for appui in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = touche
		ev.physical_keycode = touche
		ev.unicode = touche if maj else touche + 32
		ev.shift_pressed = maj
		ev.pressed = appui
		Input.parse_input_event(ev)
		await _attendre(3)


func _ouvert(jeu: Node) -> bool:
	return is_instance_valid(jeu._carnet) and not jeu._carnet.is_queued_for_deletion()


func _verifier(quoi: String, juste: bool) -> void:
	print("  %s %s" % ["OK   " if juste else "ÉCHEC", quoi])
	if not juste:
		rates += 1


func _aller_retour(jeu: Node, ou: String) -> void:
	for maj in [false, true]:
		await _touche(KEY_C, maj)
		_verifier("%s : %s l'ouvre" % [ou, "Maj+C" if maj else "C"], _ouvert(jeu))
		await _touche(KEY_C, maj)
		_verifier("%s : %s le referme" % [ou, "Maj+C" if maj else "C"], not _ouvert(jeu))


func _accoster(jeu: Node) -> Node:
	for i in 2400:
		await process_frame
		var v: Node = jeu.port.quai_couche if jeu.port else null
		if v and v.scene and jeu.voile.color.a < 0.05:
			if v.scene.get("attente_rade"):
				v.scene.attente_rade = false
			elif v.scene.get("arrive") == false and v.scene.has_method("accoster"):
				v.scene.accoster()
			elif v.scene.get("arrive") != false:
				await _attendre(60)
				return v
	return null


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	var v: Node = await _accoster(jeu)
	_verifier("Aden est ouvert", v != null)
	await _aller_retour(jeu, "Aden, sur le sambouk")
	# Devant Cowasjee : son bandeau est ouvert
	v.scene.position_sol = v._point("cowasjee") + Vector2(0, 1.2)
	for i in 240:
		await process_frame
		if v._bandeau_ouvert():
			break
	_verifier("le bandeau de Cowasjee est ouvert", v._bandeau_ouvert())
	await _aller_retour(jeu, "Aden, devant Cowasjee")
	_verifier("le bandeau de Cowasjee est toujours là", v._bandeau_ouvert())
	await _touche(KEY_C)
	await _touche(KEY_1)
	_verifier("carnet ouvert, la touche 1 ne répond pas à Cowasjee", v._bandeau_ouvert() and _ouvert(jeu))
	await _touche(KEY_C)
	# Le sambouk est racheté, puis « Continuer à naviguer »
	v.scene.position_sol = Vector2(0, 14)
	await _attendre(40)
	jeu.thalers = 900
	preload("res://scripts/palier.gd")._racheter(jeu, "comptant", 0)
	var fin: Node = null
	for i in 1500:
		await process_frame
		for c in jeu.get_children():
			if c is CanvasLayer and c.layer == 15 and c.get_child_count() > 0:
				fin = c.get_child(0)
		if fin:
			break
	_verifier("le bilan du rachat s'ouvre", fin != null)
	if fin == null:
		print("    encore ouvert : ", jeu._dialogue_ouvert(), ", avec : ", v._avec)
		quit(1)
		return
	await _attendre(20)
	for b in fin.find_children("*", "Button", true, false):
		if b.text.begins_with("Continuer"):
			b.pressed.emit()
	await _attendre(10)
	_verifier("la partie continue après le bilan", not jeu.fini)
	await _aller_retour(jeu, "Aden, sambouk racheté")
	jeu._on_arrivee("zeila")
	await _attendre(30)
	v = await _accoster(jeu)
	_verifier("Zeila est ouvert", v != null and jeu.lieu == "zeila")
	await _aller_retour(jeu, "Zeila, à terre")
	print("RÉSULTAT carnet : ", "tout va bien" if rates == 0 else "%d échec(s)" % rates)
	quit(1 if rates else 0)
