extends SceneTree
## Tour d'Aden à pied dans le vrai jeu : Saïd, Bardey, les deux bouts du quai, le plan M, puis
## chaque étape de F9/F10 appliquée et retirée. Images dans /tmp/cap/tour-*.png pour la critique.
var jeu: Node
var v
var s


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _photo(nom: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/cap/tour-%s.png" % nom)


func _aller(but: Vector2, tol: float) -> void:
	var c: Array = v.plan_ciel.chemin(s.position_sol, but, tol)
	v.marcher_vers(c)
	for i in 250:
		await process_frame
		if v._chemin.is_empty():
			break
	print("  TOUR ", but, " atteint à ", snappedf(s.position_sol.distance_to(but), 0.01), " m, avec « ", v._avec, " »")
	await _attendre(12)


func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	jeu = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	if jeu.port.quai_couche == null:
		jeu.port.descendre_a_terre()
	v = jeu.port.quai_couche
	s = v.scene
	while s.arrive == false:
		await process_frame
	jeu.quete.foire = "refusee"
	jeu.quete.etat = "offre"
	jeu.temps_jeu = 10.2 * preload("res://scripts/reglages.gd").SECONDES_PAR_JOUR
	await _attendre(20)
	await _photo("0-pont")
	await _aller(v._point("said"), 0.3)
	await _photo("1-said")
	v._fermer_bandeaux()
	await _aller(v._point("rimbaud"), 1.1)
	await _photo("2-rimbaud-bardey")
	v._fermer_bandeaux()
	await _aller(v._point("bardey"), 0.3)
	await _photo("3-bardey")
	v._fermer_bandeaux()
	await _aller(Vector2(23, 1.6), 1.2)
	await _photo("4-douane")
	await _aller(Vector2(-22, 4.0), 1.2)
	await _photo("5-ouest")
	s.angle = -1.2
	await _attendre(10)
	await _photo("6-quai-entier")
	v.plan_ciel.ouvrir()
	await _attendre(6)
	await _photo("7-plan")
	v.plan_ciel.fermer()
	await _attendre(4)
	for e in v.ESSAIS_IMAGE:
		v._appliquer_essai(e)
		await _attendre(3)
		if "effets" in e[1] or "matieres" in e[1]:
			await _photo("f9-" + str(e[1]).validate_filename().left(24))
	v._appliquer_essai(v.ESSAIS_IMAGE[0])
	await _attendre(6)
	await _photo("8-retour-f9")
	print("TOUR FINI")
	quit()
