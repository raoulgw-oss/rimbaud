extends SceneTree
## Amarrage de côté à Aden (agent artistique, 23/12) dans le vrai jeu : arrivée, descente à pied,
## retour à bord, passagers et moutons, départ. Images dans /tmp/cap/am-*.png.
var jeu: Node
var v
var s
var fautes: Array = []


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _photo(nom: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/cap/am-%s.png" % nom)


func _verifier(quoi: String, ok: bool) -> void:
	print("  ", "OK    " if ok else "ÉCHEC ", quoi)
	if not ok:
		fautes.append(quoi)


func _marcher(but: Vector2, tol: float) -> bool:
	var c: Array = v.plan_ciel.chemin(s.position_sol, but, tol)
	print("  chemin ", s.position_sol.snappedf(0.01), " → ", but.snappedf(0.01), " : ", c)
	if c.is_empty():
		return false
	v.marcher_vers(c)
	for i in 3000:   # assez aussi quand les images vont vite
		await process_frame
		if v._chemin.is_empty():
			break
	return s.position_sol.distance_to(but) <= tol + 0.4


func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	var P3 = load("res://scripts/port3d.gd")
	jeu = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	await _attendre(20)
	P3.essai_auto = false
	# On revient de Berbera avec les moutons, sans avoir encore livré
	jeu.port.prendre_la_mer()
	while jeu.ecran != jeu.carte:
		await process_frame
	await _attendre(20)
	jeu.quete.foire = "a_bord"
	jeu.quete.moutons = 10
	jeu.quete.fourrage = true
	jeu.quete.embarque = jeu.jour()
	jeu._on_arrivee("aden")
	while jeu.port.port_id != "aden" or jeu.port.quai_couche == null:
		await process_frame
	v = jeu.port.quai_couche
	s = v.scene
	await _attendre(10)
	await _photo("0-rade")
	s.attente_rade = false
	var t0: float = s.temps
	var n := 0
	while not v.accoste and n < 900:
		await process_frame
		n += 1
		if n % 25 == 0 and n <= 100:
			await _photo("1-manoeuvre-%d" % (n / 25))
	_verifier("le bateau accoste seul", v.accoste)
	print("  manœuvre : %.1f s de jeu, %d images" % [s.temps - t0, n])
	await _attendre(20)
	await _photo("2-a-bord")
	print("  à bord en ", s.position_sol)
	_verifier("descendre au quai à pied", await _marcher(Vector2(0.6, 8.4), 0.3))
	await _photo("3-quai")
	_verifier("Cowasjee reçoit les moutons", await _livrer())
	await _attendre(130)
	s.position_sol = Vector2(1.5, 8.0)
	s.angle = PI
	await _attendre(5)
	await _photo("4-moutons")
	_verifier("moutons au parc", s.troupeau != null and s.troupeau.nombre == 10)
	for r in v._rencontres():
		r.get_parent().queue_free()
	await _attendre(5)
	var emb: Vector2 = v.plan_ciel._rep("embarquer")
	_verifier("remonter à bord par le plan M", await _marcher(emb, 0.3))
	await _attendre(20)
	await _photo("5-depart-demande")
	print("  fenêtres : ", v._rencontres().map(func(r): return r.get("titre")))
	# Rimbaud embarque à pied
	for r in v._rencontres():
		r.get_parent().queue_free()
	s.position_sol = Vector2(3.5, 6.0)
	s.angle = PI
	jeu.quete.etat = "offre"
	await _attendre(20)
	jeu.quete.etat = "a_bord"
	await _attendre(40)
	await _photo("6-rimbaud-part")
	for i in 3000:   # assez aussi quand les images vont vite
		await process_frame
		if s.trajet == null:
			break
		if i == 90:
			await _photo("7-rimbaud-passerelle")
	_verifier("Rimbaud est à bord", s.trajet == null and s.cargaison.passagers["rimbaud"].visible)
	# Départ
	jeu.port.prendre_la_mer()
	await _attendre(25)
	await _photo("8-depart")
	n = 0
	while jeu.ecran != jeu.carte and n < 500:
		await process_frame
		n += 1
	_verifier("on part en mer", jeu.ecran == jeu.carte)
	print("RÉSULTAT : ", "OK" if fautes.is_empty() else "ÉCHEC %s" % [fautes])
	quit()


func _livrer() -> bool:
	for i in 200:
		await process_frame
		if v._avec == "cowasjee":
			break
		if i == 60:
			v.marcher_vers(v.plan_ciel.chemin(s.position_sol, v._point("cowasjee"), 1.1))
	await _attendre(10)
	return str(jeu.quete.foire) == "livree"
