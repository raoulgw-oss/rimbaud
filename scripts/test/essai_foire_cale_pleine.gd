extends SceneTree
## Gwendal (0.14.9) : cale pleine de dattes en arrivant à la foire de Berbera. Le berger doit
## proposer de vendre d'abord, puis reprendre la conversation au retour du marché.
const Foire := preload("res://scripts/quete_foire.gd")
func _initialize() -> void:
	_go.call_deferred()
func _attendre(n: int) -> void:
	for i in n: await process_frame
func _rencontre(jeu: Node):
	for c in jeu.find_children("*", "Control", true, false):
		if c.get_script() == preload("res://scripts/rencontre.gd") and c.is_inside_tree() and not c.is_queued_for_deletion():
			return c
	return null
func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	await _attendre(60)
	jeu.quete.foire = "achat"
	jeu.cale["dattes"] = jeu.cale_max()
	jeu.cout_achat["dattes"] = 5 * jeu.cale_max()
	jeu.thalers = 40
	jeu.lieu = "berbera"
	jeu.port.construire("berbera")
	while jeu.port.etat != "a_quai":
		await process_frame
	for tour in 60:   # le berger vient de lui-même à l'arrivée (compté en secondes, pas en images)
		await create_timer(0.1).timeout
		if _rencontre(jeu): break
	var r = _rencontre(jeu)
	var libelles: Array = r.choix.map(func(c): return c[0]) if r else []
	print("cale pleine, choix : ", libelles)
	var ok1 := "Vendre d'abord au marché" in libelles
	var i := libelles.find("Vendre d'abord au marché")
	if i >= 0:
		r._boutons[i].pressed.emit()
	await _attendre(30)
	print("marché ouvert : ", jeu.port.etal.visible)
	jeu.port.vendre(99)
	await _attendre(10)
	jeu.port.etal.fermer()   # le bilan de la vente d'abord
	await _attendre(20)
	jeu.port.etal.fermer()
	for tour in 100:
		await create_timer(0.1).timeout
		if _rencontre(jeu): break
	libelles = []
	for c in jeu.find_children("*", "Control", true, false):
		if c.get_script() == preload("res://scripts/rencontre.gd") and not c.is_queued_for_deletion():
			r = c
			libelles.append_array(c.choix.map(func(x): return x[0]))
	print("après la vente (%d thalers, cale %d) : %s" % [jeu.thalers, jeu.sacs(), libelles])
	var ok2: bool = r != null and libelles.any(func(l): return str(l).begins_with("Avec fourrage") or str(l).begins_with("Sans fourrage"))
	print("RÉSULTAT : ", "OK" if ok1 and ok2 else "ÉCHEC")
	quit()
