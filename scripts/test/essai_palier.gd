extends SceneTree
## Palier 1 (22 déc.) : Cowasjee ouvre la partie, rumeur des dattes, paroles tenues, rachat.
## godot --path . -s res://scripts/test/essai_palier.gd

const Palier := preload("res://scripts/palier.gd")
const Foire := preload("res://scripts/quete_foire.gd")
const Quete := preload("res://scripts/quete_bardey.gd")

var echecs: Array[String] = []


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _verifier(ok: bool, quoi: String) -> void:
	print(("ok   " if ok else "ÉCHEC ") + quoi)
	if not ok:
		echecs.append(quoi)


func _cap(nom: String) -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	root.get_texture().get_image().save_png("/tmp/cap/palier-%s.png" % nom)


func _scene(jeu: Node) -> Node:
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12 and not c.is_queued_for_deletion() and c.get_child_count() > 0:
			return c.get_child(0)
	return null


func _choisir(jeu: Node, debut: String) -> bool:
	var r := _scene(jeu)
	if r == null:
		return false
	for ch in r.choix:
		if str(ch[0]).begins_with(debut):
			ch[1].call()
			r.queue_free()
			await _attendre(5)
			return true
	return false


func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	jeu.essai_sans_3d = true
	root.add_child(jeu)
	await _attendre(400)
	# Acte I : Cowasjee ouvre la partie
	if _scene(jeu) == null:
		Foire.offre(jeu)
		await _attendre(20)
	var r := _scene(jeu)
	_verifier(r != null and str(r.titre).contains("Cowasjee"), "Cowasjee ouvre la partie (%s)" % (r.titre if r else "rien"))
	_cap("1-cowasjee")
	await _choisir(jeu, "Par où commencer")
	await _attendre(20)
	_verifier(await _choisir(jeu, "Accepter"), "accepter les moutons")
	_verifier(jeu.quete.foire == "achat", "foire en achat")
	# La rumeur de Saïd fait monter les dattes à Berbera
	var mot: String = Quete.mot_de_said(jeu)
	var apres: int = jeu.commerce.prix_achat("berbera", jeu.jour(), "dattes")
	var b: Array = jeu.commerce.bonus["berbera:dattes"]
	jeu.commerce.bonus.erase("berbera:dattes")
	var avant: int = jeu.commerce.prix_achat("berbera", jeu.jour(), "dattes")
	jeu.commerce.bonus["berbera:dattes"] = b
	_verifier(mot.contains("Berbera") and apres == avant + Palier.RUMEUR_DATTES, "rumeur des dattes : %d → %d" % [avant, apres])
	_verifier(jeu.commerce.prix_achat("berbera", Foire.FIN_DELAI + 0.5, "dattes") < apres, "la rumeur s'éteint après la foire")
	_verifier(jeu.carte == null or jeu.carte.bouton_marches == null or not jeu.carte.bouton_marches.visible, "plus de fenêtre des marchés")
	# Paroles tenues
	_verifier(Palier.nombre(jeu) == 0, "aucune parole au début")
	jeu.quete.foire = "livree"
	jeu.quete.moutons_livres = 10
	await _attendre(40)
	_verifier(Palier.nombre(jeu) == 1, "moutons livrés = 1 parole")
	_cap("2-parole")
	print("ligne : ", Palier.ligne(jeu), " / but : ", jeu.texte_but_carte())
	jeu.quete.etat = "faite"
	jeu.quete.caravane = "partie"
	await _attendre(40)
	_verifier(Palier.nombre(jeu) == 3, "trois paroles")
	# Acte II : les traces (caravane payée à l'abban, Tolosa libre)
	jeu.quete.caravane_comment = "thalers"
	jeu.quete.fugitif = "libre"
	jeu.commerce.majoration.erase("zeila")
	var cafe_avant: int = jeu.commerce.prix_vente("zeila", jeu.jour())
	Palier.appliquer_confiance(jeu)
	_verifier(jeu.commerce.prix_vente("zeila", jeu.jour()) == cafe_avant - 1, "café d'Abdi un thaler moins cher")
	_verifier(Palier.mot_du_marchand(jeu, "tadjourah").contains("Tolosa"), "Houmed se souvient de Tolosa")
	_verifier(Palier.nombre(jeu) == 4, "Tolosa libre = une parole de plus")
	# Acte III : Cowasjee à Aden, avec 350 thalers : prêt ou avance de Bardey
	jeu.thalers = 350
	jeu.lieu = "aden"
	Palier.rachat(jeu)
	await _attendre(20)
	r = _scene(jeu)
	var libelles: Array = []
	if r:
		for ch in r.choix:
			libelles.append(ch[0])
	print("choix : ", libelles)
	_verifier(libelles.has("Emprunter à Nusserwanjee") and libelles.has("Demander l'avance de Bardey"), "prêt et avance proposés")
	_cap("3-rachat")
	await _choisir(jeu, "Emprunter")
	await _attendre(20)
	_cap("4-pret")
	await _choisir(jeu, "Signer")
	await _attendre(200)
	_verifier(jeu.quete.get("rachat", "") == "pret" and jeu.thalers == 0 and int(jeu.quete.dette) == 180, "rachat avec prêt (dette %s, thalers %d)" % [jeu.quete.get("dette"), jeu.thalers])
	_cap("5-fin")
	print("RÉSULTAT : ", "OK" if echecs.is_empty() else "ÉCHEC (%s)" % ", ".join(echecs))
	quit(0 if echecs.is_empty() else 1)
