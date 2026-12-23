extends SceneTree
## Le prêt de Nusserwanjee se rembourse en plusieurs fois, auprès de Cowasjee (Gwendal, 0.14.10)
var ok := true
func _initialize() -> void:
	_go.call_deferred()
func _attendre(n: int) -> void:
	for i in n:
		await process_frame
func _verifier(c: bool, t: String) -> void:
	print(("OK   " if c else "ÉCHEC ") + t)
	ok = ok and c
func _rencontre(jeu) -> Control:
	for l in jeu.get_children():
		if l is CanvasLayer and l.layer == 12:
			for x in l.get_children():
				if not x.is_queued_for_deletion():
					return x
	return null
func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	if jeu.port.quai_couche == null:
		jeu.port.descendre_a_terre()
	await _attendre(90)
	var s = jeu.port.quai_couche.scene
	jeu.quete.foire = "livree"
	jeu.quete.rachat = "pret"
	jeu.quete.dette = 220
	jeu.fini = true
	jeu.thalers = 130
	jeu.temps_jeu = 22.0 * Reglages.SECONDES_PAR_JOUR
	jeu.maj_bourse()
	await _attendre(30)
	_verifier(str(jeu.mousson_label.text).contains("Rembourser Nusserwanjee (reste 220"), "À faire : %s" % jeu.mousson_label.text)
	var c = s.get_meta("acteurs_du_jeu", {}).get("cowasjee")
	_verifier(c != null and c.visible, "Cowasjee toujours au quai")
	s.aller_a("arrivee_bateau")
	await _attendre(30)
	s.aller_a("pnj_cowasjee")
	await _attendre(60)
	var r := _rencontre(jeu)
	var choix: Array = r.choix.map(func(x): return x[0]) if r else []
	_verifier(r != null and str(r.titre).contains("prêt"), "rencontre : %s %s" % [r.titre if r else "aucune", choix])
	if r:
		r.choix[1][1].call()
		r.queue_free()
	await _attendre(10)
	_verifier(int(jeu.quete.dette) == 120 and int(jeu.thalers) == 30, "versé 100 : dette %d, bourse %d" % [jeu.quete.dette, jeu.thalers])
	print("RÉSULTAT : ", "OK" if ok else "ÉCHEC")
	quit()
