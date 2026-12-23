extends SceneTree
## On quitte Aden puis on clique tout de suite sur Aden : on y rentre, sans frais ni temps.
func _initialize() -> void:
	_go.call_deferred()
func _attendre(n: int) -> void:
	for i in n: await process_frame
func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	await _attendre(30)
	var argent: int = jeu.thalers
	var jour: float = jeu.jour()
	jeu.port.prendre_la_mer()
	while jeu.ecran != jeu.carte:
		await process_frame
	await _attendre(20)
	jeu.carte._input_carte(Geo.PORTS["aden"].repere)
	var n := 0
	while (jeu.ecran != jeu.port or jeu.port.etat != "a_quai") and n < 900:
		await process_frame
		n += 1
	await _attendre(60)
	var ok: bool = jeu.ecran == jeu.port and jeu.lieu == "aden" and jeu.thalers == argent and jeu.jour() - jour < 0.3
	print("au port : %s, argent %d → %d, jours %.2f, à pied %s" % [jeu.ecran == jeu.port, argent, jeu.thalers, jeu.jour() - jour, jeu.port.quai_couche != null])
	print("RÉSULTAT : ", "OK" if ok else "ÉCHEC")
	quit()
