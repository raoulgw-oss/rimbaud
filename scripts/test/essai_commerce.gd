extends SceneTree
## Règle du commerce (acceptée par Gwendal, 23 déc.) : prix qui changent d'une partie à l'autre,
## arrivages et disettes annoncés, solde due, bourse vide, avance de Bardey, rachat plus cher.
const Commerce := preload("res://scripts/commerce.gd")
const Palier := preload("res://scripts/palier.gd")
const Depannage := preload("res://scripts/depannage.gd")
var jeu: Node
var rates := 0


func _initialize() -> void:
	_go.call_deferred()


func _verifier(ok: bool, quoi: String) -> void:
	print(("OK     " if ok else "ÉCHEC  ") + quoi)
	rates += 0 if ok else 1


func _attendre(n: int) -> void:
	for i in n:
		await process_frame


func _au_port() -> void:
	## Le voile est retombé et l'on est à quai
	for i in 20:
		await process_frame
	while jeu.port.etat != "a_quai" or jeu.voile.color.a > 0.05:
		await process_frame


func _fermer() -> void:
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	await _attendre(2)


func _scene() -> Control:
	for c in jeu.get_children():
		if c is CanvasLayer and c.layer == 12 and not c.is_queued_for_deletion() and c.get_child_count() > 0:
			return c.get_child(0)
	return null


func _go() -> void:
	# 1. Les prix
	var a := Commerce.new(1)
	var b := Commerce.new(1)
	var c := Commerce.new(2)
	var meme := true
	var autre := 0
	for j in 40:
		for p in Reglages.MARCHES:
			meme = meme and a.prix_vente(p, j) == b.prix_vente(p, j) and a.prix_achat(p, j) == b.prix_achat(p, j)
			autre += 1 if a.prix_achat(p, j) != c.prix_achat(p, j) else 0
	_verifier(meme and autre > 40, "même partie, mêmes prix ; autre partie, autres prix (%d sur 160 diffèrent)" % autre)
	# 2. Chaque secousse est annoncée avant d'arriver, par un marchand d'un autre port
	var vues := 0
	var annoncees := 0
	for g in 30:
		var m := Commerce.new(g)
		for e in m.secousses("aden", "cafe"):
			if e.debut < 40:
				vues += 1
				annoncees += 1 if m.bruits("zeila", e.debut - 3.0).any(func(x): return x.cle == "aden:cafe:%d" % e.debut) else 0
	_verifier(vues > 30 and vues == annoncees, "arrivages de café à Aden : %d sur %d annoncés trois jours avant par Abdi" % [annoncees, vues])
	var exemples := {}
	for g in 40:
		for p in Reglages.MARCHES:
			for x in Commerce.new(g).bruits(p, 8.0):
				exemples[x.texte] = true
	for t in exemples.keys().slice(0, 14):
		print("         « ", t, " »")
	# 3. En moyenne, une cale de café vendue sans écouter perd souvent
	var pertes := 0
	var essais := 0
	for g in 200:
		var m := Commerce.new(g)
		for j in range(3, 38, 7):
			var achat := m.prix_vente("zeila", j) * 20
			var d := m.duplicate_etat()
			var recette := 0
			for i in 20:
				recette += d.prix_achat("aden", j + 3, "cafe")
				d.vendu("aden", j + 3, 1)
			essais += 1
			pertes += 1 if recette - achat - 6 < 0 else 0
	print("         café acheté et vendu sans écouter : %d %% de traversées à perte" % (100 * pertes / essais))
	# 4. Dans le jeu
	jeu = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	jeu.essai_sans_3d = true
	while jeu.port.etat != "a_quai":
		await process_frame
	await _attendre(10)
	await _fermer()
	jeu.quete.foire = "refusee"
	jeu.thalers = 1
	jeu._thalers_vus = 1
	jeu.jour_depart = jeu.jour() - 3.0
	jeu._on_arrivee("aden")
	await _au_port()
	await _fermer()
	_verifier(jeu.thalers == 0 and jeu.frais_du == 5, "bourse presque vide : 1 thaler payé, solde due %d" % jeu.frais_du)
	jeu.port.ouvrir_marche()
	await _attendre(5)
	var s := _scene()
	_verifier(s != null and s.titre == "La bourse vide", "à sec : le marchand confie dix sacs")
	if s:
		print("         ", s.texte.replace("\n", " "))
		s.choix[0][1].call()
	await _fermer()
	_verifier(Depannage.fret(jeu) == 10 and jeu.cale_max() == Reglages.CALE - 10, "dix places prises dans la cale")
	print("         À faire : ", Depannage.consigne(jeu))
	_verifier(preload("res://scripts/carnet.gd").consigne(jeu) == Depannage.consigne(jeu), "le tableau dit où les porter")
	jeu.jour_depart = jeu.jour()
	jeu._on_arrivee(Depannage.confie(jeu).vers)
	await _au_port()
	await _fermer()
	jeu.port.ouvrir_marche()
	await _attendre(5)
	_verifier(jeu.thalers == Depannage.PAYE - 5 and jeu.frais_du == 0 and Depannage.fret(jeu) == 0, "livrés à bon port : 20 thalers, dont 5 à l'équipage (bourse %d)" % jeu.thalers)
	await _fermer()
	# 5. L'avance de Bardey se rembourse en traversées
	jeu.quete.traversees_bardey = 3
	jeu.quete.bardey_depuis = "zeila"
	_verifier(jeu.cale_max() == Reglages.CALE - 6, "avance de Bardey : six places prises")
	Palier.traversee_bardey(jeu, "zeila")
	_verifier(jeu.quete.traversees_bardey == 3, "rester au port ne compte pas")
	for p in ["aden", "berbera", "aden"]:
		Palier.traversee_bardey(jeu, p)
	_verifier(jeu.quete.traversees_bardey == 0 and jeu.cale_max() == Reglages.CALE, "trois traversées : avance remboursée, cale libre")
	# 6. Trois paroles impossibles : Cowasjee vend quand même, plus cher
	jeu.quete.foire = "livree"
	jeu.quete.moutons_livres = 10
	jeu.quete.etat = "manquee"
	jeu.temps_jeu = 27.0 * Reglages.SECONDES_PAR_JOUR
	_verifier(Palier.hors_de_portee(jeu) and Palier.prix(jeu) == 700, "une parole seulement : le sambouk coûte %d thalers" % Palier.prix(jeu))
	jeu.thalers = 710
	Palier.rachat(jeu)
	await _attendre(3)
	s = _scene()
	_verifier(s != null and s.texte.contains("700"), "Cowasjee dit pourquoi")
	print("         ", s.texte.replace("\n", " ") if s else "")
	if s:
		s.choix[0][1].call()
	_verifier(jeu.thalers == 10 and Palier.franchi(jeu), "payé : il reste %d thalers" % jeu.thalers)
	print("RÉSULTAT : ", "tout est bon" if rates == 0 else "%d échec(s)" % rates)
	quit()
