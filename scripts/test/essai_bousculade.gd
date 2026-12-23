extends SceneTree
## On ne traverse personne et personne ne disparaît (Gwendal, 23 déc. : « quand on les bouscule
## dans la rue, ils disparaissent puis réapparaissent derrière »). À Aden : le capitaine se plante
## devant chaque passant, puis marche droit sur chacun. À Aden et à Zeila : il fonce sur chaque
## personne qui attend, et doit pouvoir passer à côté.

const PAS := 1.0 / 20.0
var rates := 0


func _initialize() -> void:
	_go.call_deferred()


func _verifier(quoi: String, juste: bool, detail := "") -> void:
	print("  %s %s%s" % ["OK   " if juste else "ÉCHEC", quoi, "" if detail == "" else "  (%s)" % detail])
	if not juste:
		rates += 1


func _accoster(jeu: Node, port: String) -> Node:
	while true:
		await process_frame
		var v: Node = jeu.port.quai_couche if jeu.port else null
		if v and v.scene and jeu.port.port_id == port and jeu.voile.color.a < 0.05:
			if v.scene.get("attente_rade"):
				v.scene.attente_rade = false
			elif v.scene.get("arrive") == false:
				v.scene.accoster()
			else:
				v.sans_paroles = true   # personne ne l'aborde : on ne mesure que les corps
				return v
	return null


func _passant(s: Node, i: int, fonce: bool) -> void:
	## Le capitaine attend sur sa ligne, ou marche droit sur lui. Le temps avance à la main.
	var g: Node3D = s.troupe[i]
	s.arriere_rue.visible = true
	for k in 2:   # loin du capitaine, sa place n'est plus tenue à jour
		s.position_sol = Vector2(clampf(g.position.x, -30, 30), g.position.z + 3.0)
		s.temps += PAS
		s.vie()
	var p := Vector2(g.position.x, g.position.z)
	var av: Vector2 = s.esquive.axe[i]
	var ici := p + av * 3.2
	for essai in 40:   # un endroit libre devant lui
		if s.libre(ici):
			break
		s.position_sol = p + av * 6.0
		s.temps += PAS
		s.vie()
		p = Vector2(g.position.x, g.position.z)
		av = s.esquive.axe[i]
		ici = p + av * 3.2
	if not s.libre(ici):
		print("  --    passant %d : pas de place devant lui, laissé de côté" % i)
		return
	s.position_sol = ici
	var pres := INF
	var cache := false
	var saut := 0.0
	var chemin := 0.0
	var avant := p
	for k in 200:
		if fonce:
			s.avancer((avant - s.position_sol).limit_length(PAS * 3.65))
		s.temps += PAS
		s.vie()
		var la := Vector2(g.position.x, g.position.z)
		pres = minf(pres, la.distance_to(s.position_sol))
		cache = cache or not g.visible
		saut = maxf(saut, la.distance_to(avant))
		chemin += la.distance_to(avant)
		avant = la
	_verifier("passant %d, %s" % [i, "bousculé" if fonce else "croisé"],
		not cache and pres > 0.45 and saut < 0.2 and (fonce or pres > 1.5 or chemin > 4.0),
		"au plus près %.2f m, plus grand pas %.2f m, chemin fait %.1f m%s" % [pres, saut, chemin, ", DISPARU" if cache else ""])


func _fixe(s: Node, nom: String, lui: Vector2, large := 0.45) -> void:
	## Droit sur la personne, depuis quatre côtés
	var faits := 0
	var pres := INF
	var passes := 0
	var attendus := 0
	for q in 4:
		var axe := Vector2.from_angle(q * PI / 2.0)
		var ici := lui - axe * 1.6
		s.position_sol = Vector2(1000, 1000)
		if not s.libre(ici):
			continue
		faits += 1
		attendus += int(s.libre(lui + axe * 1.3))   # un mur ou un siège derrière elle : on ne passe pas
		s.position_sol = ici
		for k in 120:
			s.avancer(axe * PAS * 3.65)
			pres = minf(pres, s.position_sol.distance_to(lui))
		if (s.position_sol - lui).dot(axe) > -0.3:
			passes += 1
	if faits == 0:
		print("  --    %s : aucun côté accessible" % nom)
		return
	_verifier(nom, pres > large and (passes > 0 or attendus == 0), "au plus près %.2f m, contournée %d fois sur %d, passage derrière %d" % [pres, passes, faits, attendus])


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	var v: Node = await _accoster(jeu, "aden")
	var s: Node = v.scene
	for i in 20:
		await process_frame
	print("ADEN, les passants")
	s.set_process(false)
	for i in s.troupe.size():
		if i in [10, 11]:
			continue   # les dromadaires
		if i >= 12 + s.DECALAGES_MARCHE.size():
			_fixe(s, "client du marché %d" % i, Vector2(s.troupe[i].position.x, s.troupe[i].position.z))
			continue
		_passant(s, i, false)
		_passant(s, i, true)
	print("ADEN, les gens du quai")
	for nom in s.personnages:
		var a: Node3D = s.personnages[nom]
		if nom in ["rimbaud_entrepot", "trieuses", "said_quai"]:
			continue   # derrière leur comptoir ou leur table
		a.visible = true
		_fixe(s, nom, Vector2(a.global_position.x, a.global_position.z))
	# Cowasjee rentre à sa place alors que le capitaine est au milieu du chemin
	var cow: Node3D = s.personnages.get("cowasjee")
	if cow and cow.has_method("aller_vers"):
		var place: Node3D = s.get_node("Reperes/place_cowasjee")
		cow.get_parent().global_position = place.global_position + Vector3(2.6, 0, 0.3)
		cow.position = Vector3.ZERO
		s.position_sol = Vector2(place.global_position.x + 1.3, place.global_position.z + 0.1)
		v.Esquive.joueur = s.position_sol
		cow.regagner_place(place.global_transform)
		var pres := INF
		for k in 600:
			if cow.en_marche():
				cow._process(PAS)
			pres = minf(pres, Vector2(cow.global_position.x, cow.global_position.z).distance_to(s.position_sol))
		_verifier("Cowasjee contourne le capitaine pour rentrer", pres > 0.6 and cow.global_position.distance_to(place.global_position) < 0.4,
			"au plus près %.2f m, à %.2f m de sa place" % [pres, cow.global_position.distance_to(place.global_position)])
	jeu._on_arrivee("zeila")
	v = await _accoster(jeu, "zeila")
	s = v.scene
	s.set_process(false)
	print("ZEILA")
	for n in s.obstacles:
		n.visible = true
		_fixe(s, str(n.name), Vector2(n.position.x, n.position.z))
	print("RÉSULTAT bousculade : ", "tout va bien" if rates == 0 else "%d échec(s)" % rates)
	quit(1 if rates else 0)
