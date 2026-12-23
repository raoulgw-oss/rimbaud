extends SceneTree
## Réparations de la revue de la 0.14.12 : refus réversibles (2, 30, 31), huit moutons (4),
## missions expirées annoncées (7), Tolosa rendu (3, 36, 37), actes du carnet (42).
## godot --path . -s res://scripts/test/essai_refus.gd   (port peint : rapide)

const Palier := preload("res://scripts/palier.gd")
const Foire := preload("res://scripts/quete_foire.gd")
const Quete := preload("res://scripts/quete_bardey.gd")
const Fugitif := preload("res://scripts/quete_fugitif.gd")
const Rue := preload("res://scripts/rue_aden.gd")
const Carnet := preload("res://scripts/carnet.gd")

var jeu: Node
var echecs := 0


func _initialize() -> void:
	_go.call_deferred()


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _verifier(ok: bool, quoi: String) -> void:
	print(("ok    " if ok else "ÉCHEC ") + quoi)
	echecs += 0 if ok else 1


func _scene() -> Node:
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12 and not c.is_queued_for_deletion() and c.get_child_count() > 0:
			return c.get_child(0)
	return null


func _choisir(debut: String) -> bool:
	var r := _scene()
	if r == null:
		return false
	for ch in r.choix:
		if str(ch[0]).begins_with(debut):
			ch[1].call()
			r.queue_free()
			await _attendre(5)
			return true
	return false


func _fermer() -> void:
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	await _attendre(3)


func _mission(nom: String) -> Array:
	for m in Carnet.missions(jeu):
		if m[0] == nom:
			return m
	return []


func _neuf(jour: float, quete := {}) -> void:
	await _fermer()
	jeu.temps_jeu = jour * Reglages.SECONDES_PAR_JOUR
	jeu.quete = {"etat": "rumeur", "caravane": ""}
	jeu.quete.merge(quete, true)
	jeu._nouvelles.clear()
	jeu.commerce.majoration.clear()
	jeu.thalers = 100
	jeu.maj_bourse()


func _dites() -> String:
	return " | ".join(jeu._nouvelles.map(func(n): return n[0] + " : " + n[1]))


func _go() -> void:
	jeu = load("res://scenes/jeu.tscn").instantiate()
	jeu.essai_sans_3d = true
	root.add_child(jeu)
	while jeu.port == null or jeu.port.etat != "a_quai":
		await process_frame
	await _attendre(120)
	# 1. Les moutons : refuser, puis changer d'avis
	await _neuf(1.0)
	Foire.offre(jeu)
	await _choisir("Par où commencer")
	await _attendre(2)
	await _choisir("Refuser")
	_verifier(jeu.quete.foire == "refusee", "moutons refusés")
	_verifier(not jeu.mousson_label.text.contains("Cowasjee"), "30 · la consigne ne renvoie plus à Cowasjee : " + jeu.mousson_label.text)
	_verifier(Rue.affaire(jeu, "cowasjee") == "", "Cowasjee ne revient pas insister")
	_verifier(_mission("La foire de Berbera")[1] == "refusee", "le carnet dit « refusée » : " + str(_mission("La foire de Berbera")[2][0][0]))
	_verifier(Palier.encore_possibles(jeu) == 5, "cinq paroles encore possibles : %d" % Palier.encore_possibles(jeu))
	Rue.parler(jeu, "cowasjee")
	await _attendre(2)
	_verifier(_scene() != null and _scene().texte.contains("réfléchi"), "2 · on retourne le voir : il repropose")
	await _choisir("Accepter")
	_verifier(jeu.quete.foire == "achat", "et l'on peut accepter")
	# 2. Les dates passent : on le dit
	for cas in [
		[5.0, {}, "foire", "passee", "autre nakhoda"], [5.0, {"foire": "refusee"}, "foire", "passee", "autre nakhoda"],
		[9.1, {"foire": "achat"}, "foire", "ratee", "9 novembre"], [26.2, {"foire": "livree", "etat": "offre"}, "etat", "manquee", "27 novembre"],
		[26.2, {"foire": "livree", "etat": "refusee"}, "etat", "manquee", "27 novembre"],
		[30.1, {"foire": "livree", "etat": "faite", "caravane": "retenue"}, "caravane", "ratee", "autre caravane"],
		[45.1, {"foire": "livree", "etat": "faite", "caravane": "partie", "commande": "ballots"}, "commande", "ratee", "15 décembre"],
	]:
		await _neuf(cas[0], cas[1])
		Quete.maj(jeu)
		_verifier(str(jeu.quete[cas[2]]) == cas[3] and _dites().contains(cas[4]), "7 · %s, jour %.0f : %s" % [cas[2], cas[0], _dites()])
		Quete.maj(jeu)
		_verifier(jeu._nouvelles.size() == 1, "    dit une seule fois")
	jeu._dire_nouvelles()
	_verifier(jeu._nouvelles.is_empty(), "    et montré au port")
	await _neuf(9.2, {"foire": "a_bord", "moutons": 10})
	Quete.maj(jeu)
	_verifier(_dites().contains("rabais"), "7 · moutons en retard : " + _dites())
	# 3. Bardey : refuser, la consigne change, on peut revenir
	await _neuf(12.0, {"foire": "livree", "moutons_livres": 10, "etat": "offre"})
	_verifier(jeu.mousson_label.text.contains("Bardey"), "avant : " + jeu.mousson_label.text)
	Quete.ouvrir_agence(jeu)
	await _choisir("Refuser")
	_verifier(jeu.quete.etat == "refusee" and not jeu.mousson_label.text.contains("Bardey"), "30 · Bardey refusé : " + jeu.mousson_label.text)
	_verifier(Rue.presents(jeu).rimbaud and Rue.marques(jeu)["porte_bardey"][0] == "", "Rimbaud attend toujours, sans marque de mission")
	_verifier(Quete.agence_ouverte(jeu), "2 · l'agent reçoit encore")
	Quete.ouvrir_agence(jeu)
	_verifier(_scene().texte.contains("réfléchi"), "    et repropose")
	await _choisir("Les embarquer")
	_verifier(jeu.quete.etat == "a_bord", "    on peut accepter")
	# 4. Sept moutons
	await _neuf(7.0, {"foire": "a_bord", "moutons": 7, "fourrage": true, "embarque": 5.0})
	Foire.livrer(jeu)
	await _attendre(2)
	_verifier(_scene().texte.contains("huit au moins"), "4 · Cowasjee le dit : " + _scene().texte.replace("\n", " "))
	await _choisir("Débarquer")
	_verifier(Palier.nombre(jeu) == 0 and _mission("La foire de Berbera")[1] == "partielle", "    le carnet : payée, parole non tenue")
	var actes := Carnet.actes(jeu, Carnet.missions(jeu))
	_verifier(actes[0][1] and not actes[0][3], "42 · l'acte I est refermé, pas « franchi »")
	# 5. Tolosa
	await _neuf(6.0, {"foire": "livree", "moutons_livres": 10})
	Fugitif.rendre(jeu)
	await _attendre(2)
	Palier.appliquer_confiance(jeu)
	_verifier(jeu.thalers == 100 + Fugitif.PRIME_MAITRE, "3 · rendu à la plage : +%d thalers" % (jeu.thalers - 100))
	_verifier(Palier.nombre(jeu) == 1 and Palier.trahies(jeu).size() == 1, "3 · ce n'est plus une parole tenue : " + str(Palier.trahies(jeu)))
	_verifier(jeu.commerce.majoration["tadjourah"] == 1 and Palier.mot_du_marchand(jeu, "tadjourah").contains("maître"), "36 · Houmed : " + Palier.mot_du_marchand(jeu, "tadjourah"))
	_verifier(_mission("Le fugitif de Tadjourah")[1] == "trahie", "36 · le carnet dit « parole trahie »")
	await _neuf(8.0, {"foire": "livree", "moutons_livres": 10, "fugitif": "cache"})
	Fugitif.residence(jeu)
	await _attendre(2)
	Palier.appliquer_confiance(jeu)
	_verifier(_scene().texte.contains("un thaler de moins") and jeu.commerce.majoration["tadjourah"] == -1, "37 · officier et Houmed d'accord : sel un thaler de moins")
	_verifier(Palier.nombre(jeu) == 2, "    Tolosa libre : parole tenue")
	# 6. Plus assez d'affaires : le carnet le dit
	await _neuf(27.0, {"foire": "passee", "etat": "manquee"})
	_verifier(Palier.hors_de_portee(jeu), "2 · deux occasions perdues : plus assez d'affaires (%d possibles)" % Palier.encore_possibles(jeu))
	await _neuf(27.0, {"foire": "livree", "moutons_livres": 10, "etat": "faite", "caravane": "retenue"})
	_verifier(not Palier.hors_de_portee(jeu), "    mais pas quand l'abban attend encore")
	# 7. En mer : l'avis de Bardey disparaît quand on l'a refusé (31)
	await _neuf(10.0, {"foire": "livree", "moutons_livres": 10, "etat": "offre"})
	jeu.port.prendre_la_mer()
	while jeu.ecran != jeu.carte:
		await process_frame
	await _attendre(20)
	_verifier(is_instance_valid(jeu.carte.avis_panel), "31 · avis de Bardey en mer")
	jeu.quete.etat = "refusee"
	await _attendre(40)
	_verifier(jeu._avis_ouvert != "offre_annoncee", "31 · il s'efface après un refus (à l'écran : %s)" % (jeu._avis_ouvert if jeu._avis_ouvert != "" else "rien"))
	jeu.quete.etat = "refusee"
	jeu.temps_jeu = 26.5 * Reglages.SECONDES_PAR_JOUR
	await _attendre(80)
	_verifier(is_instance_valid(jeu.carte.avis_panel) and jeu.quete.etat == "manquee", "7 · en mer, la date passée se dit sur la carte")
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	root.get_texture().get_image().save_png("/tmp/cap/refus-carte.png")
	print("RÉSULTAT : ", "OK" if echecs == 0 else "%d ÉCHEC(S)" % echecs)
	quit()
