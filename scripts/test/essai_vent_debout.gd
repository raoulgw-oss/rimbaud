extends SceneTree
## Défaut 10 : face au vent, à l'arrêt, les jours ne filent plus ; la barre tournée, ils reprennent.
func _initialize() -> void:
	_go.call_deferred()


func _attendre(s: float) -> void:
	var fin := Time.get_ticks_msec() + s * 1000.0
	while Time.get_ticks_msec() < fin:
		await process_frame


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	jeu.essai_sans_3d = true
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.quete.foire = "refusee"
	jeu.port.prendre_la_mer()
	while jeu.ecran != jeu.carte:
		await process_frame
	await _attendre(1.0)
	var c = jeu.carte
	c.en_attente = false
	c.pos = (Geo.PORTS.aden.mouillage + Geo.PORTS.zeila.mouillage) * 0.5   # au large, loin des côtes
	c.autopilote_dest = ""
	c.cap = jeu.vent()
	c.cap_vise = c.cap
	for i in 200:
		c.cap = jeu.vent(); c.cap_vise = c.cap
		await process_frame
		if c.immobile(): break
	var j0: float = jeu.temps_jeu
	for i in 60:
		c.cap = jeu.vent(); c.cap_vise = c.cap
		await process_frame
	print("OK     " if is_equal_approx(jeu.temps_jeu, j0) and c.immobile() else "ÉCHEC  ", "à l'arrêt face au vent, le temps attend · ", c.message.text)
	c.cap = fposmod(jeu.vent() + 120.0, 360.0)
	c.cap_vise = c.cap
	await _attendre(3.0)
	print("OK     " if jeu.temps_jeu > j0 else "ÉCHEC  ", "la barre tournée, on repart et les jours aussi (vitesse %.1f)" % c.vitesse)
	quit()
