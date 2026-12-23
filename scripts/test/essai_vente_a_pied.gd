extends SceneTree
## Partie complète de Gwendal (23 déc., 17 h 10) : la vente ne s'ouvre plus dans le bureau de Bardey,
## on y va à pied ; une conversation ouverte se ferme quand on prend la mer ; les affaires d'après le
## palier sont dites « en plus » ; la ligne du palier n'est écrite qu'une fois.
const MenuEssai := preload("res://scripts/menu_essai.gd")
const Carnet := preload("res://scripts/carnet.gd")
var rates := 0


func _initialize() -> void:
	_go.call_deferred()


func _verifier(quoi: String, juste: bool, detail := "") -> void:
	print("  %s %s%s" % ["OK   " if juste else "ÉCHEC", quoi, "" if detail == "" else "  (%s)" % detail])
	rates += int(not juste)


func _choisir(jeu: Node, debut: String) -> bool:
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12 and c.get_child_count() > 0 and "choix" in c.get_child(0):
			var r: Node = c.get_child(0)
			for k in r.choix.size():
				if str(r.choix[k][0]).begins_with(debut):
					r._boutons[k].pressed.emit()
					return true
	return false


func _go() -> void:
	MenuEssai.choisi = "rachat"
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.quai_couche == null or jeu.port.quai_couche.scene == null or jeu.voile.color.a > 0.05:
		await process_frame
	var v: Node = jeu.port.quai_couche
	var s: Node = v.scene
	s.attente_rade = false
	s.accoster()
	jeu.quete.commande = "lettre"
	jeu.cale = {"cafe": 18}
	jeu.maj_bourse()
	await create_timer(0.3).timeout
	print("Chez Bardey, cale pleine")
	s.position_sol = v._point("bardey")
	for i in 90:
		await process_frame
		if v._bandeau_ouvert():
			break
	_verifier("l'agent parle", v._avec == "bardey")
	_verifier("choix « Vendre d'abord chez Saïd »", _choisir(jeu, "Vendre d'abord chez Saïd"))
	await create_timer(0.3).timeout
	_verifier("la vente ne s'ouvre pas chez Bardey", not jeu.port.etal.visible)
	Engine.time_scale = 3.0
	var fin := Time.get_ticks_msec() + 25000
	while v._avec != "said" and Time.get_ticks_msec() < fin:
		await process_frame
	Engine.time_scale = 1.0
	await create_timer(0.3).timeout
	_verifier("elle s'ouvre devant Saïd", v._avec == "said" and jeu.port.etal.visible, "à %.1f m de lui" % s.position_sol.distance_to(v._point("said")))
	print("Le tableau de bord")
	jeu.quete.commande = "ballots"
	jeu.maj_bourse()
	await process_frame
	_verifier("avant le rachat : « À faire » le rachat, « En plus » la commande",
		jeu.mousson_label.text.begins_with("À faire : Re") and jeu.mousson_label.text.contains("Cowasjee"), jeu.mousson_label.text.replace("\n", " | "))
	preload("res://scripts/palier.gd")._racheter(jeu, "comptant", 400)
	jeu.maj_bourse()
	_verifier("après : la commande est « en plus »", jeu.mousson_label.text.begins_with("En plus, hors palier : Rencontrer le commis de Bardey, à Zeila"), jeu.mousson_label.text.replace("\n", " | "))
	var actes: Array = Carnet.actes(jeu, Carnet.missions(jeu))
	_verifier("carnet : un chapitre à part", actes.size() == 4 and actes[3][2].size() == 1 and actes[3][2][0][0] == "La commande de Harar", str(actes[-1][0]))
	jeu.quete.commande = "livree"
	jeu.maj_bourse()
	_verifier("plus rien d'ouvert : le palier n'est pas écrit deux fois", not jeu.mousson_label.text.contains("Palier"), jeu.mousson_label.text)
	for i in 400:
		await process_frame
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 15:
			c.queue_free()
	jeu.fini = false
	print("Le départ")
	s.position_sol = v._point("cowasjee") + Vector2(0, 1.2)
	for i in 120:
		await process_frame
		if v._avec == "cowasjee":
			break
	_verifier("Cowasjee parle", v._avec == "cowasjee" and v._bandeau_ouvert())
	v._partir()
	await create_timer(0.5).timeout
	_verifier("sa conversation se ferme au départ", not jeu._dialogue_ouvert())
	print("RÉSULTAT vente à pied : ", "tout va bien" if rates == 0 else "%d échec(s)" % rates)
	quit(1 if rates else 0)
