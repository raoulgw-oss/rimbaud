extends SceneTree
## Zeila (retours de Gwendal sur la 0.14.11) : personne ne disparaît de près, la lettre est remise
## en main propre, le chemin du caravansérail passe par la grande porte, l'abban se joint par-dessus
## sa table. Images dans /tmp/cap/zd-*.png.
const Quete := preload("res://scripts/quete_bardey.gd")
const Carnet := preload("res://scripts/carnet.gd")
var jeu: Node
var v
var s
var fautes: Array = []


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	## n images, et au moins n vingtièmes de seconde : le résultat ne dépend pas de la vitesse du PC
	var fin := Time.get_ticks_msec() + n * 50
	for i in n:
		await process_frame
	while Time.get_ticks_msec() < fin:
		await process_frame


func _photo(nom: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/cap/zd-%s.png" % nom)


func _verifier(quoi: String, ok: bool) -> void:
	print("  ", "OK    " if ok else "ÉCHEC ", quoi)
	if not ok:
		fautes.append(quoi)


func _montre(nom: String) -> bool:
	var n: Node3D = s.find_child(nom, true, false)
	return n != null and n.is_visible_in_tree()


func _place(nom: String) -> Vector2:
	var n: Node3D = s.find_child(nom, true, false)
	return Vector2(n.global_position.x, n.global_position.z)


func _titres() -> Array:
	var l := []
	for r in v._rencontres():
		l.append(r.titre)
	return l


func _choisir(debut: String) -> void:
	for r in v._rencontres():
		for c in r.choix:
			if str(c[0]).begins_with(debut):
				c[1].call()
				r.get_parent().queue_free()
				return
	_verifier("choix « %s » dans %s" % [debut, _titres()], false)


func _aller(nom: String) -> void:
	## Par le chemin du plan M, depuis quelques pas
	var but: Vector2 = v._point(nom)
	v.marcher_vers(v.plan_ciel.chemin(s.position_sol, but, maxf(1.1, v.portee(nom) - 0.5)))
	var fin := Time.get_ticks_msec() + 30000
	Engine.time_scale = 4.0
	while v._avec != nom and Time.get_ticks_msec() < fin:
		await process_frame
	Engine.time_scale = 1.0
	if v._avec != nom:
		print("  pas arrivé devant ", nom, " : à ", s.position_sol, ", reste ", v._chemin)
	await _attendre(6)


func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	var P3 = load("res://scripts/port3d.gd")
	jeu = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	await _attendre(20)
	P3.essai_auto = false
	jeu.quete.etat = "a_bord"
	jeu.thalers = 300
	jeu._on_arrivee("zeila")
	while jeu.port.quai_couche == null or jeu.port.port_id != "zeila":
		await process_frame
	await _attendre(5)
	v = jeu.port.quai_couche
	s = v.scene
	s.attente_rade = false
	while not v.accoste:
		await process_frame
	await _attendre(20)
	await _photo("1-plage")

	print("La plage")
	await _aller("rimbaud")
	var avant := [_place("Expedition"), _place("Righas")]
	await _photo("2-rimbaud")
	_choisir("À tout")
	await _attendre(6)
	var saut := 0.0
	var la: Vector2 = _place("Expedition")
	var fin := Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < fin:
		await process_frame
		saut = maxf(saut, la.distance_to(_place("Expedition")))
		la = _place("Expedition")
	print("  Rimbaud a marché ", snappedf(la.distance_to(avant[0]), 0.1), " m, au plus ", snappedf(saut, 0.01), " m par image")
	_verifier("Rimbaud part à pied, sans saut", s.trajet != null and la.distance_to(avant[0]) > 1.0 and saut < 0.6)
	_verifier("Righas reste près de nous", _place("Righas") == avant[1] and _montre("Righas"))
	await _photo("2-rimbaud-marche")
	var trajet: Array = v.plan_ciel.itineraire(s.position_sol, v.plan_ciel._rep("porte_caravanserail"), 1.0)
	var porte := false
	for p in trajet:
		porte = porte or p.distance_to(Vector2(0, -24)) < 1.0
	print("  chemin : ", trajet)
	_verifier("plan M : par la grande porte", porte)
	Engine.time_scale = 4.0   # deux longues marches : le temps du jeu va plus vite que la montre
	v.marcher_vers(trajet)
	var plus_pres := 999.0
	var t := 0
	var limite := Time.get_ticks_msec() + 120000
	while v._chemin.size() > 0 and Time.get_ticks_msec() < limite:
		var ou: Vector2 = _place("Expedition")
		await process_frame
		if _place("Expedition").distance_to(ou) > 1.0:
			plus_pres = minf(plus_pres, s.position_sol.distance_to(ou))
		t += 1
	print("  arrivé en ", t, " images à ", s.position_sol, " ; Rimbaud déplacé quand on était à ", snappedf(plus_pres, 0.1), " m")
	_verifier("Rimbaud ne saute jamais", plus_pres > 900.0)
	s.cible = Vector2.INF
	s.position_sol = Vector2(-2.8, -50.0)   # on lui laisse le passage : il attend si on lui barre la porte
	# 97 m à pied : plus d'une minute. On compte en secondes, pas en images (elles dépendent du PC)
	var depart := Time.get_ticks_msec()
	while s.trajet != null and Time.get_ticks_msec() - depart < 60000:
		await process_frame
	print("  il a marché encore ", (Time.get_ticks_msec() - depart) / 1000, " s")
	Engine.time_scale = 1.0
	_verifier("Rimbaud arrive au caravansérail", s.trajet == null and _place("Expedition").distance_to(avant[0]) > 40.0)
	_verifier("Righas aussi", _place("Righas") != avant[1] and _montre("Righas"))

	print("L'abban")
	await _aller("abban")
	print("  à ", snappedf(s.position_sol.distance_to(v._point("abban")), 0.01), " m de lui")
	_verifier("la rencontre s'ouvre par-dessus la table", v._avec == "abban" and "La caravane retenue" in _titres())
	await _photo("3-abban")
	_choisir("Voir Abou Bakr")
	await _attendre(25)
	_verifier("le pacha ne s'ouvre pas à distance", _titres().is_empty())

	print("Le gouverneur")
	s.position_sol = v._point("pacha") + Vector2(0.2, 3.0)
	await _attendre(3)
	await _aller("pacha")
	_choisir("Payer")
	await _attendre(12)
	_verifier("seulement la suite du pacha", _titres() == ["Zeila : le départ pour Harar"])
	await _photo("4-pacha")
	_choisir("Aller le voir")
	await _attendre(25)
	_verifier("aucune lettre ne s'ouvre", _titres().is_empty() and Quete.commande(jeu) == "")
	print("  À faire : ", Carnet.consigne(jeu))
	_verifier("À faire : Rimbaud", "Rencontrer Rimbaud" in Carnet.consigne(jeu))
	await _photo("5-a-faire")

	print("La lettre")
	s.position_sol = v._point("rimbaud") + Vector2(-3.0, 3.0)
	await _attendre(3)
	_verifier("Rimbaud, Righas et l'abban attendent", _montre("Expedition") and _montre("Righas") and _montre("Abban"))
	await _aller("rimbaud")
	_verifier("Rimbaud donne la lettre", _titres() == ["Une lettre pour Aden"])
	await _photo("6-lettre")
	_choisir("Porter")
	await _attendre(25)
	_verifier("mission de la lettre ouverte", Quete.commande(jeu) == "lettre")
	_verifier("ils sont encore là, près de nous", _montre("Expedition") and _montre("Righas") and _montre("Abban"))
	s.position_sol = Vector2(1.0, -3.0)
	await _attendre(25)
	_verifier("partis une fois loin", not _montre("Expedition") and not _montre("Righas") and not _montre("Abban"))

	print("Si l'on part sans la lettre")
	jeu.quete.commande = ""
	jeu.quete.lettre_attend = "rimbaud"
	var ecran = jeu.ecran
	jeu.ecran = jeu.carte
	Quete.maj_lettre(jeu)
	jeu.ecran = ecran
	_verifier("le commis la garde", Quete.lettre_attend(jeu) == "commis" and "commis de Bardey" in Carnet.consigne(jeu))
	s.position_sol = v._point("agent_bardey") + Vector2(2.0, 0.6)
	await _attendre(3)
	await _aller("agent_bardey")
	_verifier("le commis donne la lettre", _titres() == ["Une lettre pour Aden"])
	await _photo("7-commis")
	print("RÉSULTAT : ", "OK" if fautes.is_empty() else "ÉCHEC %s" % [fautes])
	quit()
