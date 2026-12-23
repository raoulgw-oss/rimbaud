extends RefCounted
## 4e quête : « La foire de Berbera » (nuit du 21 décembre 2026, choisie par Claude).
## Vérité historique : chaque hiver (octobre à avril), Berbera devient une ville de nattes où
## les caravanes de l'Ogaden et de Harar vendent moutons, peaux, gomme et beurre. Les moutons
## de Berbera nourrissent la garnison britannique d'Aden ; la maison parsie Cowasjee Dinshaw
## fournit l'armée et les navires. Berbera est alors égyptienne : la douane du khédive y prend
## sa part, et à Zeila le gouverneur Abou Bakr pacha a l'oreille des officiers égyptiens.
## États de jeu.quete.foire : "" → offre → achat → a_bord → livree / ratee.
## « refusee » n'est pas définitif : Cowasjee attend une autre réponse jusqu'à FIN_OFFRE, puis « passee »
## (il a trouvé un autre nakhoda).

const JOUR_OFFRE := 0.0         # 1er chapitre (Gwendal, 21 déc.) : le commis parsi cherche un boutre dès le 1er novembre
const JOUR_LIMITE := 8.0        # la garnison veut ses moutons le 9 novembre au plus tard, avant l'embauche de Rimbaud (10 nov.)
const FIN_DELAI := JOUR_LIMITE + 1.0   # une seule limite (#61) : achat et paiement plein jusqu'à la fin du 9 novembre
const FIN_OFFRE := JOUR_LIMITE - 4.0   # après le 4 novembre, il n'y a plus le temps d'aller à Berbera et d'en revenir
const MOUTONS := 10
const MOUTONS_PAROLE := 8       # en dessous, Cowasjee paie, mais la parole n'est pas tenue
const PRIX_MOUTON := 2          # à la foire, sur pied
const PAYE_MOUTON := 6          # payé par Cowasjee Dinshaw pour chaque mouton vivant
const PAYE_EN_RETARD := 4       # après le 9 novembre, l'armée a acheté ailleurs : il prend au rabais
const PRIME := 30               # si les dix arrivent à temps
const FOURRAGE_PRIX := 4
const FOURRAGE_PLACE := 2
const DOUANE := 1               # thaler par tête, à la douane égyptienne
const AMENDE := 15
const PORTRAIT_COMMIS := "res://art/portraits/commis_parsi.png"
const PORTRAIT_BERGER := "res://art/portraits/berger.png"
const PORTRAIT_DOUANIER := "res://art/portraits/douanier.png"

const Rencontre := preload("res://scripts/rencontre.gd")


static func _portrait(chemin: String, secours: String) -> String:
	return chemin if ResourceLoader.exists(chemin) else secours


static func etat(jeu: Node) -> String:
	return jeu.quete.get("foire", "")


static func _montrer(jeu: Node, r: Control) -> void:
	var couche := CanvasLayer.new()
	couche.layer = 12
	jeu.add_child(couche)
	couche.add_child(r)
	r.tree_exited.connect(couche.queue_free)


static func fret(jeu: Node) -> int:
	## Les moutons (et leur fourrage) prennent de la place dans la cale
	if etat(jeu) != "a_bord":
		return 0
	return int(jeu.quete.get("moutons", 0)) + (FOURRAGE_PLACE if jeu.quete.get("fourrage", false) else 0)


static func maj(jeu: Node) -> void:
	if jeu.quete.has("moutons_a_payer") and jeu.ecran != jeu.port:
		payer_moutons(jeu)
	var e := etat(jeu)
	var j: float = jeu.jour()
	if e in ["", "offre", "refusee"] and j >= FIN_OFFRE:
		jeu.quete.foire = "passee"
		jeu.nouvelle("La foire de Berbera", "Cowasjee Dinshaw a confié ses moutons à un autre nakhoda.", PORTRAIT_COMMIS)
		jeu.maj_bourse()
	elif e == "achat" and j >= FIN_DELAI:
		jeu.quete.foire = "ratee"
		jeu.nouvelle("Mission manquée", "Le 9 novembre est passé. La garnison d'Aden n'attend plus vos moutons de Berbera.", PORTRAIT_COMMIS)
		jeu.maj_bourse()
	elif e == "a_bord" and j >= FIN_DELAI and not jeu.quete.get("moutons_en_retard", false):
		jeu.quete["moutons_en_retard"] = true
		jeu.nouvelle("Les moutons sont en retard", "Le 9 novembre est passé : l'armée a acheté ailleurs. Cowasjee Dinshaw prendra vos moutons au rabais, à %d thalers." % PAYE_EN_RETARD, PORTRAIT_COMMIS)


static func attend_reponse(jeu: Node) -> bool:
	## Cowasjee a encore ses moutons à confier (même après un refus)
	return etat(jeu) in ["", "offre", "refusee"] and jeu.jour() >= JOUR_OFFRE and jeu.jour() < FIN_OFFRE and jeu.quete.etat != "a_bord"


static func ligne_bourse(jeu: Node) -> String:
	match etat(jeu):
		"achat":
			return "Mission : %d moutons de Berbera pour Aden (9 nov.)" % MOUTONS
		"a_bord":
			return "À bord : %d moutons pour Aden (9 nov.)%s" % [jeu.quete.get("moutons", 0), "" if jeu.quete.get("fourrage", false) else "\nSans fourrage : un mort par jour de mer, après le premier"]
	return ""


static func a_l_arrivee(jeu: Node, id: String) -> bool:
	## Renvoie vrai si une scène de la foire s'ouvre (pour ne pas en ouvrir deux à la fois)
	var e := etat(jeu)
	if id == "aden" and e == "" and attend_reponse(jeu):
		offre(jeu)
		return true
	if id == "aden" and e == "a_bord":
		livrer(jeu)
		return true
	if id == "berbera" and e == "achat":
		jeu.port.get_tree().create_timer(1.0).timeout.connect(func(): foire(jeu))
		return true
	return false


static func offre(jeu: Node, premiere := true) -> void:
	## En deux temps (revue, 33 : 148 mots d'un bloc, qui cachaient les deux personnes) : qui il est
	## et sa règle, puis sa première affaire
	var refusee := etat(jeu) == "refusee"
	jeu.quete.foire = "offre"
	var r := Rencontre.new()
	# Palier 1 (22 déc.) : c'est Cowasjee Dinshaw lui-même, le propriétaire du sambouk, qui ouvre la partie
	r.portrait_chemin = preload("res://scripts/palier.gd").portrait("cowasjee")
	r.titre = "Aden : Cowasjee Dinshaw, votre armateur"
	if premiere and not refusee:
		r.texte = "« Cowasjee Dinshaw, armateur. Ce sambouk est à moi, capitaine ; il est à vous pour la saison. Vous pourrez me le racheter %d thalers. Mais je ne vends qu'à un nakhoda qui tient parole : trois paroles tenues, et nous en parlerons. »" % Reglages.BUT_THALERS
		r.choix = [["Par où commencer ?", func(): offre(jeu, false)], ["Plus tard", func(): pass]]
		_montrer(jeu, r)
		return
	r.texte = ("« Par ma parole à moi. Ma maison nourrit la garnison anglaise, et elle mange des moutons de Berbera. Il m'en faut %d, vivants, le 9 novembre au plus tard. Je paie %d thalers par mouton qui marche sur ce quai, et %d de plus si les dix arrivent à temps. À moins de huit, je paie, mais ce n'est pas une parole tenue. »\n\nUn mouton coûte %d thalers à la foire. Ils prennent de la place, et il faut les nourrir en mer : jusqu'à %d thalers de gain, avant douane et fourrage." % [MOUTONS, PAYE_MOUTON, PRIME, PRIX_MOUTON, MOUTONS * (PAYE_MOUTON - PRIX_MOUTON) + PRIME])
	if refusee:
		r.texte = ("Cowasjee Dinshaw sourit derrière ses lunettes. « Vous avez réfléchi, capitaine ? Mes moutons attendent toujours un nakhoda. »\n\nIl lui en faut %d, vivants, de la foire de Berbera, le 9 novembre au plus tard : %d thalers par mouton qui marche sur ce quai, et %d de plus si les dix arrivent à temps. À moins de huit, il paie, mais ce n'est pas une parole tenue." % [MOUTONS, PAYE_MOUTON, PRIME])
	r.choix = [
		["Accepter : cap sur Berbera", func():
			jeu.quete.foire = "achat"
			jeu.maj_bourse()
			jeu.port.annoncer("Mission : %d moutons de la foire de Berbera, à Aden le 9 novembre au plus tard." % MOUTONS)],
		["Refuser poliment", func():
			jeu.quete.foire = "refusee"
			jeu.maj_bourse()
			jeu.port.annoncer("Cowasjee Dinshaw s'incline : « D'autres paroles, alors. Si vous changez d'avis, je suis au quai. Après le 4 novembre, il sera trop tard. »")],
	]
	_montrer(jeu, r)


static func foire_ouverte(jeu: Node) -> bool:
	return jeu.lieu == "berbera" and etat(jeu) == "achat"


static func foire(jeu: Node) -> void:
	## Le berger, à la foire : les moutons, et la question du fourrage
	if jeu.fini or not foire_ouverte(jeu):
		return
	var r := Rencontre.new()
	r.portrait_chemin = _portrait(PORTRAIT_BERGER, "res://art/portraits/abban.png")
	r.titre = "Berbera : la foire aux moutons"
	var place: int = jeu.cale_max() - jeu.sacs()
	r.texte = ("Des milliers de moutons blancs à tête noire bêlent entre les huttes de nattes. Un berger de l'Ogaden vous en montre %d, gras et vifs. « %d thalers la tête, capitaine. »\n\nSans fourrage, ils ne tiendront pas plus d'un jour en mer : chaque jour de plus, même entamé, l'un d'eux mourra. Le fourrage coûte %d thalers et prend %d places." % [MOUTONS, PRIX_MOUTON, FOURRAGE_PRIX, FOURRAGE_PLACE])
	var choix: Array = []
	var prix := MOUTONS * PRIX_MOUTON
	# Gwendal (0.14.9) : il avait rempli la cale de dattes pour rentabiliser le voyage, et a dû
	# repartir sans moutons. Le berger attend : on vend au marché, puis on revient le voir.
	var Q := preload("res://scripts/quete_bardey.gd")
	if place < MOUTONS:
		r.texte += "\n\nVotre cale %s, il en faut %d (%d avec le fourrage). Vendez une partie de votre cargaison au marché de Berbera : le berger vous attend. " % [Reglages.places(place), MOUTONS, MOUTONS + FOURRAGE_PLACE] + Q.conseil_vente(jeu)
		# Assez d'argent pour le fourrage : on lui garde sa place aussi (revue, 51)
		choix.append_array(Q.choix_vente(jeu, _rouvrir, MOUTONS + (FOURRAGE_PLACE if jeu.thalers >= prix + FOURRAGE_PRIX else 0)))
	else:
		if jeu.thalers >= prix + FOURRAGE_PRIX and place >= MOUTONS + FOURRAGE_PLACE:
			choix.append(["Avec fourrage · %d th." % (prix + FOURRAGE_PRIX), func(): acheter(jeu, true)])
		elif jeu.thalers >= prix + FOURRAGE_PRIX and jeu.sacs() > 0:
			choix.append(["Faire de la place pour le fourrage", func(): Q.faire_place(jeu, MOUTONS + FOURRAGE_PLACE, _rouvrir)])
		if jeu.thalers >= prix:
			choix.append(["Sans fourrage · %d th." % prix, func(): acheter(jeu, false)])
		else:
			r.texte += "\n\nIl vous faut %d thalers : vendez d'abord au marché de Berbera, le berger vous attend." % prix
			choix.append_array(Q.choix_vente(jeu, _rouvrir))
	# La douane, dite avant l'achat (#61)
	if jeu.quete.get("caravane_comment", "") == "pacha":
		r.texte += "\n\nÀ la douane, le sceau d'Abou Bakr pacha vous dispensera des droits."
	elif place >= MOUTONS:
		r.texte += "\n\nComptez ensuite %d thalers de douane pour le khédive (%d par tête)." % [DOUANE * MOUTONS, DOUANE]
		if jeu.thalers >= prix and jeu.thalers < prix + DOUANE * MOUTONS:
			r.texte += " Il ne vous en restera pas assez : il faudra charger de nuit, à vos risques."
		elif jeu.thalers >= prix + FOURRAGE_PRIX and jeu.thalers < prix + FOURRAGE_PRIX + DOUANE * MOUTONS:
			r.texte += " Avec le fourrage, il faudra passer de nuit, à vos risques."
	choix.append(["Revenir plus tard", func():
		jeu.port.annoncer("Le berger reste à la foire tant que vous êtes à Berbera : cliquez sur « La foire aux moutons ».")])
	r.choix = choix
	_montrer(jeu, r)


static func _rouvrir(jeu: Node) -> void:
	## Retour du marché : le berger reprend la conversation
	if foire_ouverte(jeu):
		jeu.port.get_tree().create_timer(0.6).timeout.connect(func(): foire(jeu))


static func acheter(jeu: Node, fourrage: bool) -> void:
	jeu.thalers -= MOUTONS * PRIX_MOUTON + (FOURRAGE_PRIX if fourrage else 0)
	jeu.quete.moutons = MOUTONS
	jeu.quete.fourrage = fourrage
	jeu.quete.foire = "a_bord"
	jeu.quete.embarque = jeu.jour()
	jeu.maj_bourse()
	douane(jeu)


static func douane(jeu: Node) -> void:
	## Au bord de l'eau, le douanier du khédive attend les moutons
	var r := Rencontre.new()
	r.portrait_chemin = _portrait(PORTRAIT_DOUANIER, "res://art/portraits/abou_bakr.png")
	r.titre = "Berbera : la douane du khédive"
	var droits := DOUANE * MOUTONS
	r.texte = ("Au bord de l'eau, un officier égyptien en tarbouche rouge compte vos bêtes avec sa canne. « La douane du khédive : %d thaler par tête, capitaine. Rien ne quitte Berbera sans payer l'Égypte. »\n\nLes nakhodas de la foire chuchotent qu'on peut aussi charger de nuit, quand la garde dort. Une fois sur deux, elle ne dort pas : %d thalers d'amende et 3 bêtes saisies. Il en resterait 7, et Cowasjee en veut huit au moins." % [DOUANE, AMENDE])
	var choix: Array = []
	if jeu.quete.get("caravane_comment", "") == "pacha":
		choix.append(["Montrer le sceau d'Abou Bakr pacha", func():
			_fin_douane(jeu, "L'officier lit le nom du gouverneur de Zeila, pâlit un peu et vous rend la lettre en s'inclinant. « Les amis du pacha sont les amis de l'Égypte. » Vos moutons passent sans un para de droits.")])
	if jeu.thalers >= droits:
		choix.append(["Payer %d thalers" % droits, func():
			jeu.thalers -= droits
			_fin_douane(jeu, "L'officier inscrit vos %d moutons dans son registre et empoche les thalers. Vos hommes les poussent dans la barque, deux par deux." % MOUTONS)])
	choix.append(["De nuit · risqué", func(): _de_nuit(jeu)])
	r.choix = choix
	_montrer(jeu, r)


static func _de_nuit(jeu: Node) -> void:
	## Une vraie nuit (revue, 77) : on attend le noir, et le jour suivant est là quand on a fini
	jeu.couper(func():
		jeu.port.modulate = Color(0.30, 0.38, 0.60)
		_charger_dans_le_noir(jeu))


static func _jour_leve(jeu: Node) -> void:
	jeu.couper(func():
		jeu.port.modulate = Color.WHITE
		jeu.temps_jeu += Reglages.SECONDES_PAR_JOUR * 0.6
		jeu.quete.embarque = jeu.jour()   # les bêtes sont montées dans la nuit : la mer compte à partir de là
		jeu.maj_bourse())


static func _charger_dans_le_noir(jeu: Node) -> void:
	if randf() < 0.5:
		_fin_douane(jeu, "Pas de lune. Vos hommes passent les moutons dans la barque en leur tenant le museau. Au matin, le sambouk est déjà loin, et le douanier dort encore.")
	else:
		var saisis := 3
		jeu.quete.moutons = int(jeu.quete.moutons) - saisis
		var amende := mini(AMENDE, int(jeu.thalers))
		jeu.thalers -= amende
		_fin_douane(jeu, "Une lanterne s'allume sur la plage : la garde ! L'officier saisit %d moutons et vous fait payer %d thalers d'amende. Il vous en reste %d : Cowasjee les paiera, mais il en voulait huit au moins pour parler d'une parole tenue." % [saisis, amende, jeu.quete.moutons])


static func _fin_douane(jeu: Node, texte: String) -> void:
	jeu.maj_bourse()
	var r := Rencontre.new()
	r.portrait_chemin = _portrait(PORTRAIT_DOUANIER, "res://art/portraits/abou_bakr.png")
	r.titre = "Berbera : les moutons sont à bord"
	r.texte = texte + "\n\nCap sur Aden, le 9 novembre au plus tard."
	var nuit: bool = jeu.port.modulate != Color.WHITE
	r.choix = [["En route", func():
		if nuit:
			_jour_leve(jeu)
		jeu.port.annoncer("%d moutons à bord, cap sur Aden." % jeu.quete.moutons)]]
	_montrer(jeu, r)


static func livrer(jeu: Node) -> void:
	var jours: float = jeu.jour() - float(jeu.quete.get("embarque", jeu.jour()))
	var morts := 0
	if not jeu.quete.get("fourrage", false):
		# Un jour entamé compte (revue, 49 : à 1,4 jour de mer, s'en passer ne coûtait jamais rien)
		morts = mini(int(jeu.quete.moutons), maxi(0, int(ceil(jours - 1.05))))
	var vivants: int = int(jeu.quete.moutons) - morts
	var a_temps: bool = jeu.jour() < FIN_DELAI
	var paye := vivants * (PAYE_MOUTON if a_temps else PAYE_EN_RETARD)
	if a_temps and vivants == MOUTONS:
		paye += PRIME
	# On est payé quand les moutons sont à terre, pas avant qu'un seul ait bougé (revue, 48)
	jeu.quete["moutons_a_payer"] = paye
	jeu.quete.foire = "livree"
	jeu.quete.moutons_livres = vivants
	jeu.quete.moutons_jour = int(jeu.jour())
	jeu.maj_bourse()
	var r := Rencontre.new()
	# C'est lui qu'on est venu voir : c'est lui qui parle, son commis compte (revue, 47)
	r.portrait_chemin = preload("res://scripts/palier.gd").portrait("cowasjee")
	r.titre = "Aden : les moutons de la garnison"
	var texte := ""
	if morts == 1:
		texte = "Un mouton est mort en mer, faute de fourrage. "
	elif morts > 1:
		texte = "%d moutons sont morts en mer, faute de fourrage. " % morts
	if vivants == 0:
		texte = "Aucun mouton n'a survécu à la traversée, faute de fourrage. Cowasjee Dinshaw regarde longtemps la cale vide. Son commis referme le registre : il n'y a rien à payer."
	elif vivants == 1 and a_temps:
		texte += "Cowasjee Dinshaw se penche sur la cale. Un seul mouton lève la tête. « %d thalers quand il sera à terre, capitaine. »" % paye
	elif a_temps:
		texte += "Cowasjee Dinshaw se penche sur la cale. « La garnison mangera, capitaine. Mon commis compte %d bêtes : %d thalers%s, quand la dernière sera à terre. »" % [vivants, paye, " avec la prime" if vivants == MOUTONS else ""]
	else:
		texte += "Cowasjee Dinshaw soupire : « L'armée a acheté ailleurs. Je vous les prends quand même, à %d thalers la tête : %d thalers, quand ils seront à terre. »" % [PAYE_EN_RETARD, paye]
	if vivants > 0 and vivants < MOUTONS_PAROLE:
		texte += "\n\nCowasjee Dinshaw secoue la tête : « %d sur dix, capitaine. Il m'en fallait huit au moins. Je paie ce qui marche, mais la parole n'y est pas. »" % vivants
	r.texte = texte
	r.choix = [["Débarquer les moutons" if vivants > 0 else "Nettoyer la cale", func(): pass]]
	r.tree_exited.connect(func():
		# Le temps que le troupeau descende la passerelle (en 3D) ; tout de suite dans un port peint
		if is_instance_valid(jeu) and jeu.is_inside_tree():
			var attente := 9.0 if jeu.port and jeu.port.quai_couche else 0.6
			jeu.get_tree().create_timer(attente).timeout.connect(func(): if is_instance_valid(jeu): payer_moutons(jeu)))
	_montrer(jeu, r)


static func payer_moutons(jeu: Node) -> void:
	## Une seule fois ; si l'on part avant la fin du débarquement, maj() paie en mer
	var paye := int(jeu.quete.get("moutons_a_payer", 0))
	jeu.quete.erase("moutons_a_payer")
	if paye <= 0:
		return
	jeu.thalers += paye
	jeu.maj_bourse()
	jeu.verifier_but()
	if jeu.port and jeu.ecran == jeu.port:
		jeu.port.annoncer("Le commis compte la dernière bête et vous paie %d thalers." % paye)


static func epilogue(jeu: Node) -> String:
	match etat(jeu):
		"livree":
			if int(jeu.quete.get("moutons_livres", 0)) == MOUTONS:
				return "Les moutons de Berbera ont nourri la garnison d'Aden : chez Cowasjee Dinshaw, on parle de vous comme d'un nakhoda sûr."
			if int(jeu.quete.get("moutons_livres", 0)) == 0:
				return "Aucun des moutons de Berbera n'a vu Aden. Le commis de Cowasjee Dinshaw cherche un autre nakhoda."
			return "Une partie des moutons de Berbera est arrivée à Aden ; les autres sont restés en mer."
		"passee", "refusee":
			return "Un autre nakhoda a porté les moutons de Berbera à la garnison d'Aden."
		"ratee", "achat":
			return "Le commis de Cowasjee Dinshaw attend toujours ses moutons de Berbera."
	return ""
