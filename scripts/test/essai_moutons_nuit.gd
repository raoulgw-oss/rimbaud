extends SceneTree
## Berbera de nuit (revue, 77) et paiement une fois les moutons à terre (47, 48)
## godot --path . -s res://scripts/test/essai_moutons_nuit.gd

const Foire := preload("res://scripts/quete_foire.gd")
const Rencontre := preload("res://scripts/rencontre.gd")
var echecs: Array[String] = []


func _initialize() -> void:
	_go.call_deferred()


func _verifier(ok: bool, quoi: String) -> void:
	print("OK     " if ok else "ÉCHEC  ", quoi)
	if not ok:
		echecs.append(quoi)


func _dialogue(jeu: Node, contient: String) -> Node:
	for tour in 80:
		for c in jeu.find_children("*", "Control", true, false):
			if c.get_script() == Rencontre and not c.is_queued_for_deletion() and str(c.titre).contains(contient):
				return c
		await create_timer(0.1).timeout
	return null


func _choisir(r: Node, debut: String) -> bool:
	for i in r.choix.size():
		if str(r.choix[i][0]).begins_with(debut):
			await create_timer(0.3).timeout
			r._boutons[i].pressed.emit()
			return true
	return false


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	jeu.essai_sans_3d = true
	while jeu.port.etat != "a_quai":
		await process_frame
	jeu.quete.foire = "achat"
	jeu.thalers = 40
	jeu.lieu = "berbera"
	jeu.port.construire("berbera")
	while jeu.port.etat != "a_quai":
		await process_frame
	var r = await _dialogue(jeu, "foire")
	_verifier(r != null, "le berger parle")
	if r == null:
		_fin()
		return
	await _choisir(r, "Sans fourrage")
	r = await _dialogue(jeu, "douane")
	var j0: float = jeu.jour()
	_verifier(r != null and await _choisir(r, "De nuit"), "on choisit la nuit")
	r = await _dialogue(jeu, "à bord")
	_verifier(jeu.port.modulate != Color.WHITE, "il fait nuit sur Berbera")
	await create_timer(1.5).timeout
	root.get_texture().get_image().save_png("/tmp/cap/berbera-nuit.png")
	await _choisir(r, "En route")
	await create_timer(1.5).timeout
	_verifier(jeu.port.modulate == Color.WHITE, "le jour est revenu")
	_verifier(jeu.jour() - j0 > 0.5, "la nuit a passé (%.1f jour)" % (jeu.jour() - j0))
	_verifier(absf(jeu.quete.embarque - jeu.jour()) < 0.2, "la mer compte à partir du matin")
	jeu.lieu = "aden"
	var avant: int = jeu.thalers
	Foire.livrer(jeu)
	r = await _dialogue(jeu, "garnison")
	_verifier(jeu.thalers == avant, "pas encore payé pendant qu'on parle")
	await _choisir(r, "Débarquer")
	await create_timer(1.5).timeout
	_verifier(jeu.thalers > avant, "payé une fois à terre (+%d)" % (jeu.thalers - avant))
	var apres: int = jeu.thalers
	Foire.payer_moutons(jeu)
	_verifier(jeu.thalers == apres, "payé une seule fois")
	_fin()


func _fin() -> void:
	print("RÉSULTAT : ", "OK" if echecs.is_empty() else "ÉCHEC (%s)" % ", ".join(echecs))
	quit()
