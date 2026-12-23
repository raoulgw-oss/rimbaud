extends SceneTree
## Zeila en 3D (#76) : rien ne s'ouvre à l'arrivée ; Rimbaud, l'abban, le pacha, le commis
## de Bardey et Abdi parlent à 1,5 m.
## godot --path . -s res://scripts/test/essai_zeila3d.gd

const Quete := preload("res://scripts/quete_bardey.gd")

var echecs: Array[String] = []


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _verifier(ok: bool, quoi: String) -> void:
	print(("ok   " if ok else "ÉCHEC ") + quoi)
	if not ok:
		echecs.append(quoi)


func _scene(jeu: Node) -> Node:
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12 and not c.is_queued_for_deletion() and c.get_child_count() > 0:
			return c.get_child(0)
	return null


func _fermer(jeu: Node) -> void:
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	await _attendre(5)


func _choisir(jeu: Node, debut: String) -> bool:
	var r := _scene(jeu)
	if r == null:
		return false
	for ch in r.choix:
		if str(ch[0]).begins_with(debut):
			ch[1].call()
			r.get_parent().queue_free()
			await _attendre(5)
			return true
	return false


func _approcher(s, rep: String) -> void:
	s.aller_a("arrivee_bateau")
	await _attendre(30)
	s.aller_a(rep)
	await _attendre(60)


func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	var attente := 0
	while jeu.port.etat != "a_quai" and attente < 1800:
		await process_frame
		attente += 1
	await _attendre(60)
	await _fermer(jeu)
	# On arrive à Zeila avec Rimbaud et Righas à bord
	jeu.temps_jeu = 12.0 * Reglages.SECONDES_PAR_JOUR
	jeu.quete.etat = "a_bord"
	jeu.lieu = "zeila"
	jeu._on_arrivee("zeila")
	attente = 0
	while (jeu.port.quai_couche == null or jeu.port.port_id != "zeila") and attente < 600:
		await process_frame
		attente += 1
	await _attendre(200)
	var port: Node2D = jeu.port
	_verifier(port.a_terre() and port.port_id == "zeila", "à terre à Zeila en 3D")
	_verifier(_scene(jeu) == null, "rien ne s'ouvre à l'arrivée (%s)" % (_scene(jeu).titre if _scene(jeu) else ""))
	var s = port.quai_couche.scene
	_verifier(s.epaule, "vue V par défaut")
	root.get_texture().get_image().save_png("/tmp/cap/z3d-0-arrivee.png")
	_verifier(s.get_node("Expedition").visible and s.get_node("Righas").visible, "Rimbaud et Righas visibles")
	_verifier(s.get_node("Expedition").position.z > -8.0 and s.get_node("Righas").position.z > -8.0, "Rimbaud et Righas débarquent sur la plage, près de nous")
	s.aller_a("arrivee_bateau")
	await _attendre(40)
	root.get_texture().get_image().save_png("/tmp/cap/z3d-0b-plage.png")
	# Le plan M
	var ev := InputEventKey.new()
	ev.keycode = KEY_M
	ev.pressed = true
	port.quai_couche._unhandled_key_input(ev)
	await _attendre(10)
	_verifier(port.quai_couche.plan_ciel != null and port.quai_couche.plan_ciel.visible, "plan M ouvert à Zeila")
	root.get_texture().get_image().save_png("/tmp/cap/z3d-plan.png")
	port.quai_couche._unhandled_key_input(ev)
	await _attendre(10)
	_verifier(not port.quai_couche.plan_ciel.visible, "plan M refermé")
	_verifier(not s.get_node("Tolosa").visible, "Tolosa n'est pas à Zeila")
	await _approcher(s, "pnj_rimbaud")
	var r := _scene(jeu)
	_verifier(r != null and str(r.titre).contains("caravane Bardey"), "Rimbaud à 1,5 m : la traversée payée (%s)" % (r.titre if r else "rien"))
	root.get_texture().get_image().save_png("/tmp/cap/z3d-1-rimbaud.png")
	await _choisir(jeu, "Bonne route")
	_verifier(jeu.quete.etat == "faite" and jeu.quete.caravane == "retenue", "quête faite, caravane retenue")
	await _attendre(40)
	# Grand principe : personne ne disparaît sous les yeux du joueur
	_verifier(s.get_node("Expedition").position.z > -60.0, "Rimbaud reste sur la plage tant qu'on le voit")
	await _approcher(s, "porte_abdi")
	await _fermer(jeu)
	await _attendre(40)
	_verifier(s.get_node("Expedition").position.z < -60.0, "Rimbaud rejoint le caravansérail hors de vue")
	await _attendre(20)
	_verifier(_scene(jeu) == null, "l'abban n'ouvre rien à distance")
	await _approcher(s, "pnj_abban")
	r = _scene(jeu)
	_verifier(r != null and str(r.titre).contains("caravane retenue") and not str(r.texte).contains("barque"), "l'abban à 1,5 m (%s)" % (r.titre if r else "rien"))
	root.get_texture().get_image().save_png("/tmp/cap/z3d-2-abban.png")
	await _choisir(jeu, "Rapporter")
	_verifier(jeu.quete.caravane == "dattes", "mission dattes notée")
	await _approcher(s, "pnj_pacha")
	r = _scene(jeu)
	_verifier(r != null and str(r.titre).contains("Abou Bakr"), "le pacha à 1,5 m (%s)" % (r.titre if r else "rien"))
	root.get_texture().get_image().save_png("/tmp/cap/z3d-3-pacha.png")
	jeu.thalers = 200
	await _choisir(jeu, "Payer")
	await _attendre(10)
	_verifier(jeu.quete.caravane == "partie", "caravane partie (pacha)")
	await _fermer(jeu)
	await _attendre(60)
	await _approcher(s, "arrivee_bateau")
	await _attendre(60)
	_verifier(not s.get_node("Expedition").visible and not s.get_node("Abban").visible, "Rimbaud et l'abban sont partis (hors de vue)")
	# La commande de Harar : les ballots au commis de Bardey
	jeu.quete.commande = "ballots"
	await _approcher(s, "pnj_agent_bardey")
	r = _scene(jeu)
	_verifier(r != null and str(r.titre).contains("commis de Bardey"), "le commis de Bardey prend les ballots (%s)" % (r.titre if r else "rien"))
	root.get_texture().get_image().save_png("/tmp/cap/z3d-4-agent.png")
	await _choisir(jeu, "Embarquer")
	_verifier(Quete.commande(jeu) == "cafe", "café de Bardey à bord")
	# Houmed, puis Abdi à son comptoir
	await _approcher(s, "pnj_houmed")
	r = _scene(jeu)
	# Houmed se tient devant le comptoir d'Abdi : c'est souvent l'échoppe qui s'ouvre la première
	print("près de Houmed : ", r.titre if r else ("échoppe d'Abdi" if port.etal.visible else "rien"))
	await _fermer(jeu)
	if port.etal.visible:
		port.etal.fermer()
		await _attendre(20)
	await _approcher(s, "comptoir_abdi")
	var e = port.etal
	_verifier(e != null and e.visible and e.en_scene and e.lieu3d == "abdi", "l'échoppe d'Abdi s'ouvre à son comptoir")
	root.get_texture().get_image().save_png("/tmp/cap/z3d-5-abdi.png")
	print("RÉSULTAT : ", "OK" if echecs.is_empty() else "ÉCHEC (%s)" % ", ".join(echecs))
	quit(0 if echecs.is_empty() else 1)
