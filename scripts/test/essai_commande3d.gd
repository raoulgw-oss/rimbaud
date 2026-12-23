extends SceneTree
## Missions à 1,5 m dans Aden en 3D (Gwendal, 22 déc.) : rien ne s'ouvre à l'arrivée ;
## Cowasjee, l'agent de Bardey (lettre, café) et Saïd au bout du quai parlent quand on s'approche.
## godot --path . -s res://scripts/test/essai_commande3d.gd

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
	s.aller_a("vue_rade")
	await _attendre(30)
	# Cowasjee peut s'être avancé vers nous puis être reparti à sa place : on attend qu'il y soit
	var c = s.get_meta("acteurs_du_jeu", {}).get("cowasjee")
	var t := 0
	while c and c.en_marche() and t < 400:
		await process_frame
		t += 1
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
	await _attendre(120)
	_verifier(_scene(jeu) == null, "rien ne s'ouvre à l'arrivée à Aden (%s)" % (_scene(jeu).titre if _scene(jeu) else ""))
	var port: Node2D = jeu.port
	port.descendre_a_terre()
	await _attendre(30)
	var s = port.quai_couche.scene
	_verifier(s.epaule, "vue V (épaule) par défaut")
	# Cowasjee et son commis, à 1,5 m
	await _approcher(s, "pnj_cowasjee")
	var r := _scene(jeu)
	_verifier(r != null and str(r.titre).contains("Cowasjee"), "Cowasjee parle quand on s'approche")
	root.get_texture().get_image().save_png("/tmp/cap/c3d-1-cowasjee.png")
	await _fermer(jeu)
	# La lettre de Rimbaud, chez l'agent de Bardey
	jeu.temps_jeu = 16.0 * Reglages.SECONDES_PAR_JOUR
	jeu.quete.etat = "faite"
	jeu.quete.caravane = "partie"
	jeu.quete.commande = "lettre"
	await _approcher(s, "comptoir_bardey")
	r = _scene(jeu)
	_verifier(r != null and str(r.titre).contains("commande de Harar"), "l'agent lit la lettre à 1,5 m (%s)" % (r.titre if r else "rien"))
	root.get_texture().get_image().save_png("/tmp/cap/c3d-2-lettre.png")
	await _choisir(jeu, "Charger")
	_verifier(Quete.commande(jeu) == "ballots", "ballots chargés")
	print("bourse : ", Quete.ligne_commande(jeu))
	# Retour avec le café : Saïd au bout du quai, puis l'agent
	jeu.quete.commande = "cafe"
	await _attendre(30)
	await _approcher(s, "pnj_said_quai")
	r = _scene(jeu)
	_verifier(r != null and str(r.titre).contains("café de Bardey"), "Saïd propose d'acheter le café (%s)" % (r.titre if r else "rien"))
	root.get_texture().get_image().save_png("/tmp/cap/c3d-3-said.png")
	await _fermer(jeu)
	await _approcher(s, "comptoir_bardey")
	r = _scene(jeu)
	_verifier(Quete.commande(jeu) == "livree", "café livré à l'agent (%s)" % (r.titre if r else "rien"))
	root.get_texture().get_image().save_png("/tmp/cap/c3d-4-livre.png")
	print("RÉSULTAT : ", "OK" if echecs.is_empty() else "ÉCHEC (%s)" % ", ".join(echecs))
	quit(0 if echecs.is_empty() else 1)
