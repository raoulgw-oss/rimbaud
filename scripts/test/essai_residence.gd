extends SceneTree
## Tolosa à Aden (Gwendal, 0.14.11 : l'officier était introuvable) : tant que son modèle manque,
## l'histoire n'est pas proposée et le tableau le dit ; dès qu'il existe, il attend au quai.
## Puis le rachat du sambouk s'ouvre avec 58 et 320 thalers.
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
	return await _voir("cowasjee", photo)


func _voir(nom: String, photo: String) -> String:
	var v = jeu.port.quai_couche
	_fermer()
	v.scene.position_sol = Vector2(0.5, 14.5)
	await _attendre(12)
	v.scene.angle = atan2(0.9, -0.8) if nom != "cowasjee" else v.scene.angle
	v.scene.position_sol = v._point(nom) + Vector2(0.9, -0.8)
	for i in 60:
		await process_frame
		if _titre() != "":
			break
	await _attendre(25)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/cap/%s.png" % photo)
	return _titre()


func _photo_tableau() -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/cap/tolosa-attente.png")


func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	jeu = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	if jeu.port.quai_couche == null:
		jeu.port.descendre_a_terre()
	while jeu.port.quai_couche.scene.arrive == false:   # la manœuvre d'arrivée, 12 s
		await process_frame
	await _attendre(30)
	# Comme dans la partie de Gwendal le 17 novembre : trois paroles tenues, Tolosa toujours à bord
	jeu.temps_jeu = 16.2 * preload("res://scripts/reglages.gd").SECONDES_PAR_JOUR
	jeu.quete.fugitif = "cache"
	jeu.quete.foire = "livree"
	jeu.quete.moutons_livres = 10
	jeu.quete.etat = "faite"
	jeu.quete.caravane = "partie"
	jeu.quete.commande = "lettre"
	jeu.thalers = 58
	jeu.port.quai_couche.scene.position_sol = Vector2(-12.0, 5.0)   # le regard ailleurs : il peut venir
	jeu.port.quai_couche.scene.angle = 1.2
	await _attendre(40)
	print("À faire : ", Carnet.consigne(jeu), " / aussi : ", Carnet.aussi(jeu))
	var F := preload("res://scripts/quete_fugitif.gd")
	if F.jouable(jeu):
		_verifier("l'officier en tête", "officier" in Carnet.consigne(jeu))
		_verifier("l'officier attend au quai", jeu.port.quai_couche._candidats().has("officier_residence"))
		_verifier("l'officier reçoit Tolosa", await _voir("officier_residence", "tolosa-officier") == "Aden : la Résidence britannique" and jeu.quete.fugitif == "libre")
		jeu.port.quai_couche.scene.position_sol = Vector2(6.5, 5.0)
		await _attendre(12)
		_verifier("il reste là près de nous", jeu.port.quai_couche.scene.get_meta("acteurs_du_jeu")["officier_residence"].visible)
	else:
		_verifier("sans officier : dit au tableau", "pas encore à Aden" in F.ligne_bourse(jeu))
		_verifier("personne d'invisible ne parle", not jeu.port.quai_couche._candidats().has("officier_residence"))
		var avant: String = jeu.quete.fugitif
		jeu.quete.fugitif = ""
		_verifier("l'histoire n'est pas proposée", not F.a_l_arrivee(jeu, "tadjourah") and not "Houmed" in Carnet.consigne(jeu))
		jeu.quete.fugitif = avant
	await _photo_tableau()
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
