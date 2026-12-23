extends SceneTree
## Tolosa à Aden (Gwendal, 0.14.11 : l'officier était introuvable) : Cowasjee, visible à la sortie
## du ponton, le conduit à la Résidence ; la mission reste au tableau ; puis le rachat s'ouvre.
const Carnet := preload("res://scripts/carnet.gd")
var jeu: Node
var fautes: Array = []


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _verifier(quoi: String, ok: bool) -> void:
	print("  ", "OK    " if ok else "ÉCHEC ", quoi)
	if not ok:
		fautes.append(quoi)


func _titre() -> String:
	for r in jeu.port.quai_couche._rencontres():
		return r.titre
	return ""


func _fermer() -> void:
	for r in jeu.port.quai_couche._rencontres():
		r.get_parent().queue_free()


func _voir_cowasjee(photo: String) -> String:
	var v = jeu.port.quai_couche
	_fermer()
	v.scene.position_sol = Vector2(3.0, 10.5)
	await _attendre(12)
	v.scene.position_sol = v._point("cowasjee") + Vector2(1.0, 0.7)
	for i in 60:
		await process_frame
		if _titre() != "":
			break
	await _attendre(25)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/cap/%s.png" % photo)
	return _titre()


func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	jeu = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	if jeu.port.quai_couche == null:
		jeu.port.descendre_a_terre()
	await _attendre(60)
	# Comme dans la partie de Gwendal le 17 novembre : trois paroles tenues, Tolosa toujours à bord
	jeu.temps_jeu = 16.2 * preload("res://scripts/reglages.gd").SECONDES_PAR_JOUR
	jeu.quete.fugitif = "cache"
	jeu.quete.foire = "livree"
	jeu.quete.etat = "faite"
	jeu.quete.caravane = "partie"
	jeu.quete.commande = "lettre"
	jeu.thalers = 58
	await _attendre(20)
	print("À faire : ", Carnet.consigne(jeu), " / aussi : ", Carnet.aussi(jeu))
	_verifier("Tolosa en tête", "Tolosa" in Carnet.consigne(jeu))
	_verifier("la lettre reste au tableau", "Bardey" in Carnet.aussi(jeu) + preload("res://scripts/quete_bardey.gd").ligne_bourse(jeu))
	_verifier("personne d'invisible ne parle", not jeu.port.quai_couche._candidats().has("residence"))
	_verifier("Cowasjee s'occupe de Tolosa", await _voir_cowasjee("tolosa-1") == "Aden : Tolosa est libre" and jeu.quete.fugitif == "libre")
	jeu.thalers = 58
	await _attendre(20)
	print("À faire : ", Carnet.consigne(jeu), " / aussi : ", Carnet.aussi(jeu))
	_verifier("rachat ouvert avec 58 thalers", "sambouk" in await _voir_cowasjee("rachat-58"))
	jeu.thalers = 320
	await _attendre(20)
	print("À faire : ", Carnet.consigne(jeu), " / aussi : ", Carnet.aussi(jeu))
	_verifier("rachat ouvert avec 320 thalers", "sambouk" in await _voir_cowasjee("rachat-320"))
	print("RÉSULTAT : ", "OK" if fautes.is_empty() else "ÉCHEC %s" % [fautes])
	quit()
