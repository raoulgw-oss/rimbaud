extends RefCounted
## Quête « Le commis de Bardey » (validée par Gwendal le 2026-12-20).
## Vérité historique : le 10 novembre 1880, Alfred Bardey engage Arthur Rimbaud pour son
## comptoir de Harar. Rimbaud traverse en boutre d'Aden à Zeila avec un autre employé,
## le Grec Constantin Righas, puis rejoint Harar en caravane (une vingtaine de jours,
## arrivée en décembre 1880). Rimbaud trie le café chez Bardey à Aden depuis août 1880.

const JOUR_CONTRAT := 9.0      # 10 novembre 1880 (le jour 0 est le 1er novembre)
const JOUR_LIMITE := 26.0      # après le 27 novembre, ils sont partis sur un autre boutre
const PRIME := 80              # thalers payés par l'agence à Zeila
const PORTRAIT := "res://art/rimbaud/portrait.png"

const Rencontre := preload("res://scripts/rencontre.gd")
const Foire := preload("res://scripts/quete_foire.gd")
const Fugitif := preload("res://scripts/quete_fugitif.gd")


static func maj(jeu: Node) -> void:
	## Fait avancer la quête avec le calendrier
	maj_caravane(jeu)
	maj_lettre(jeu)
	maj_commande(jeu)
	Foire.maj(jeu)
	var e: String = jeu.quete.etat
	if e in ["rumeur", "offre", "refusee"] and jeu.jour() > JOUR_LIMITE:
		jeu.quete.etat = "manquee"
		jeu.nouvelle("Rimbaud est parti", "Le 27 novembre est passé : Rimbaud et Righas ont trouvé un autre boutre pour Zeila.", PORTRAIT)
		jeu.maj_bourse()
	elif e == "rumeur" and jeu.jour() >= JOUR_CONTRAT:
		jeu.quete.etat = "offre"


static func mot_de_said(jeu: Node) -> String:
	## Ce que Saïd raconte, à Aden, selon l'avancée de la quête
	# Palier 1, acte I : la rumeur des dattes pour la foire de Berbera
	if jeu.quete.etat == "rumeur" and jeu.quete.get("foire", "") in ["", "offre", "achat"]:
		var r: String = preload("res://scripts/palier.gd").rumeur_de_said(jeu)
		if r != "":
			return r
	match jeu.quete.etat:
		"rumeur":
			return "Un jeune Français trie le café chez Bardey, la porte à côté. On dit que sa maison l'enverra bientôt à Harar."
		"offre":
			return "L'agence Bardey cherche un boutre pour Zeila. Passez la voir, sur le quai."
		"refusee":
			return "Les deux commis de Bardey attendent toujours un boutre, dit-on. L'agent n'est pas rancunier."
		"manquee":
			return "Les deux commis de Bardey sont partis pour Zeila sur un autre boutre."
	if jeu.quete.get("caravane", "") == "dattes":
		return "Des dattes pour une caravane de Harar ? Huit sacs, ça pèse, mais elles tiendront vingt jours de désert."
	match jeu.quete.get("commande", ""):
		"ballots":
			return "De l'abudjedid pour Harar ? Là-haut, une coudée de toile vaut plus qu'un thaler."
		"cafe":
			return "On dit que vous rapportez du café de Harar, capitaine… Venez me voir avant d'aller chez Bardey."
		"vendue":
			return "Quel café ? Je n'ai rien vu, rien acheté."
	return ""


static func agence_ouverte(jeu: Node) -> bool:
	return jeu.lieu == "aden" and (attend_boutre(jeu) or commande(jeu) in ["lettre", "cafe"])


static func attend_boutre(jeu: Node) -> bool:
	## Bardey cherche toujours un boutre pour ses deux commis (même après un refus)
	return jeu.quete.etat in ["offre", "refusee"]


static func _montrer(jeu: Node, r: Control) -> void:
	var couche := CanvasLayer.new()
	couche.layer = 12
	jeu.add_child(couche)
	couche.add_child(r)
	r.tree_exited.connect(couche.queue_free)


static func ouvrir_agence(jeu: Node) -> void:
	if commande(jeu) == "lettre":
		agence_commande(jeu)
		return
	if commande(jeu) == "cafe":
		livrer_cafe(jeu)
		return
	var r := Rencontre.new()
	r.portrait_chemin = _portrait(PORTRAIT_AGENT, PORTRAIT)
	r.titre = "L'agence Bardey, à Aden"
	r.texte = ("L'agent de la maison Bardey vous reçoit au milieu des balles de café. « Monsieur Bardey envoie deux commis à son comptoir de Harar : M. Rimbaud, un Français, et M. Righas, un Grec. Il faut les mener à Zeila avec cinq ballots de cotonnades pour la caravane. %d thalers à l'arrivée. »\n\nUn grand jeune homme maigre, aux yeux clairs, attend près de la porte sans rien dire. Les ballots prendront la place de 5 sacs dans votre cale." % PRIME)
	if jeu.quete.etat == "refusee":
		r.texte = "L'agent de la maison Bardey lève les yeux de son registre. « Vous avez réfléchi, capitaine ? M. Rimbaud et M. Righas attendent toujours leur boutre pour Zeila, avec cinq ballots de cotonnades. %d thalers à l'arrivée. »\n\nLes ballots prendront la place de 5 sacs dans votre cale." % PRIME
	if jeu.sacs() > jeu.cale_max() - 5:
		r.texte += "\n\nVotre cale est trop pleine : il faut 5 places libres. L'agent vous attend : vendez, donnez ou jetez le surplus. " + conseil_vente(jeu)
		r.choix = choix_vente(jeu, ouvrir_agence, 5) + [["Revenir plus tard", func(): pass]]
	else:
		r.choix = [
			["Les embarquer pour Zeila", func(): accepter(jeu)],
			["Refuser", func():
				jeu.quete.etat = "refusee"
				jeu.maj_bourse()
				jeu.port.annoncer("L'agent hoche la tête : « Ils peuvent attendre jusqu'au 27 novembre, capitaine. Pas plus. »")],
		]
	_montrer(jeu, r)


static func conseil_vente(jeu: Node) -> String:
	## Ce qui ne se vend pas ici, et où le vendre (Gwendal 0.14.9 : 20 sacs de sel à Aden, impasse)
	var l: Array = []
	for sorte in jeu.cale:
		if int(jeu.cale[sorte]) <= 0 or Reglages.prix_achat_de(jeu.lieu, sorte) > 0:
			continue
		var ou: Array = []
		for p in Reglages.MARCHES:
			if Reglages.prix_achat_de(p, sorte) > 0:
				ou.append("%s (%s)" % [p.capitalize(), String(Reglages.MARCHES[p].marchand).get_slice(",", 0)])
		var art: String = Reglages.ARTICLES[sorte][1]
		l.append("%s ne se vend%s pas ici : %s en achète%s." % [art.left(1).to_upper() + art.substr(1), "ent" if art.begins_with("les ") else "", " ou ".join(ou), "nt" if ou.size() > 1 else ""])
	return " ".join(l)


static func choix_vente(jeu: Node, reprendre: Callable, place_voulue := 0) -> Array:
	## « Vendre d'abord au marché », seulement si le marché d'ici achète quelque chose de la cale ;
	## et toujours « Faire de la place » (Gwendal 0.14.9 : la cale pleine bloque, mais on peut
	## donner le surplus aux habitants ou le jeter à la mer pour continuer la mission).
	var l: Array = []
	for sorte in jeu.cale:
		if int(jeu.cale[sorte]) > 0 and Reglages.prix_achat_de(jeu.lieu, sorte) > 0:
			l.append(["Vendre d'abord au marché", func(): vendre_puis(jeu, reprendre)])
			break
	if place_voulue > 0 and jeu.sacs() > 0:
		l.append(["Donner ou jeter le surplus", func(): faire_place(jeu, place_voulue, reprendre)])
	return l


static func faire_place(jeu: Node, place_voulue: int, reprendre: Callable) -> void:
	## On choisit la marchandise ; seulement ce qu'il faut pour faire la place, perte affichée.
	## La cargaison des missions (ballots, moutons) n'est pas dans la cale de commerce : intouchable.
	var manque: int = place_voulue - (jeu.cale_max() - jeu.sacs())
	if manque <= 0:
		reprendre.call(jeu)
		return
	var r := Rencontre.new()
	r.portrait_chemin = ""   # pas de visage : c'est l'équipage qui décharge
	r.titre = "Faire de la place dans la cale"
	r.texte = "Il manque %d places. Les habitants du port prendront volontiers ce que vous donnez ; ce qui est jeté à la mer est perdu." % manque
	var choix: Array = []
	for sorte in jeu.cale:
		var n: int = mini(int(jeu.cale[sorte]), manque)
		if n <= 0:
			continue
		var perte := int(round(float(jeu.cout_achat.get(sorte, 0)) / maxf(int(jeu.cale[sorte]), 1) * n))
		var nom: String = Reglages.MARCHANDISES[sorte]
		choix.append(["Donner %d sacs de %s aux habitants · perte %d th." % [n, nom, perte], func(): _retirer(jeu, sorte, n, true, reprendre)])
		choix.append(["Jeter %d sacs de %s à la mer · perte %d th." % [n, nom, perte], func(): _retirer(jeu, sorte, n, false, reprendre)])
	choix.append(["Garder ma cargaison", func(): pass])
	r.choix = choix
	_montrer(jeu, r)


static func _retirer(jeu: Node, sorte: String, n: int, donne: bool, reprendre: Callable) -> void:
	var avant: int = int(jeu.cale[sorte])
	var cout: float = float(jeu.cout_achat.get(sorte, 0))
	jeu.cale[sorte] = avant - n
	jeu.cout_achat[sorte] = int(round(cout / maxf(avant, 1) * (avant - n)))
	if jeu.cale[sorte] <= 0:
		jeu.cale.erase(sorte)
		jeu.cout_achat.erase(sorte)
	jeu.maj_bourse()
	var nom: String = Reglages.MARCHANDISES[sorte]
	# Donner n'est pas jeter (revue, 50) : on vous raconte ce qui se dit des prix, ou l'on vous fait
	# un meilleur prix quelque part pendant quelques jours
	var mot := "%d sacs de %s jetés à la mer." % [n, nom]
	if donne:
		mot = "%d sacs de %s donnés aux habitants. " % [n, nom] + _merci(jeu)
	jeu.port.annoncer(mot)
	jeu.port.get_tree().create_timer(0.8).timeout.connect(func(): reprendre.call(jeu))


const MERCI := 1               # thaler de plus par sac, chez le marchand du port où l'on a donné
const MERCI_JOURS := 8.0


static func _merci(jeu: Node) -> String:
	## Le marchand du port entend parler du don : il paie un peu mieux pendant huit jours
	var id: String = jeu.lieu
	if not Reglages.MARCHES.has(id):
		return "On vous remercie d'un signe de la main."
	var m: Dictionary = Reglages.MARCHES[id]
	var cle: String = id + ":" + str(m.achete)
	var b: Array = jeu.commerce.bonus.get(cle, [0, 0.0])
	if int(b[0]) < MERCI or jeu.jour() >= float(b[1]):
		jeu.commerce.bonus[cle] = [MERCI, jeu.jour() + MERCI_JOURS]
	var qui: String = str(m.marchand).get_slice(",", 0)
	return "Le quai en parle : %s vous paiera %s %d thaler de plus par sac jusqu'au %s." % [qui, Reglages.ARTICLES[m.achete][1], MERCI, Reglages.date_de(int(jeu.jour() + MERCI_JOURS))]


static func vendre_puis(jeu: Node, reprendre: Callable) -> void:
	## Gwendal (0.14.9) : une cale pleine ne ferme jamais une mission. On ouvre le marché du port ;
	## en le refermant, la personne reprend la conversation.
	jeu.port.ouvrir_marche()
	if jeu.port.etal:
		jeu.port.etal.ferme.connect(func():
			jeu.port.get_tree().create_timer(0.6).timeout.connect(func(): reprendre.call(jeu)), CONNECT_ONE_SHOT)


static func agence_fermee(jeu: Node) -> void:
	## On entre chez Bardey quand il n'y a pas de mission
	var r := Rencontre.new()
	r.portrait_chemin = _portrait(PORTRAIT_AGENT, PORTRAIT)   # c'est lui qui parle (revue, 19)
	r.titre = "La maison Bardey, à Aden"
	match jeu.quete.etat:
		"rumeur":
			r.texte = "Dans la pénombre de l'entrepôt, des femmes trient le café grain à grain. Un grand jeune homme aux yeux clairs surveille les balances et note les poids sans lever la tête.\n\nL'agent vous salue : « Rien pour vous aujourd'hui, capitaine. Repassez dans quelques jours : Monsieur Bardey prépare une expédition pour Harar. »"
		"a_bord":
			r.texte = "L'agent vous presse : « Nos deux commis sont à votre bord, capitaine. La caravane les attend à Zeila ! »"
		"faite":
			r.texte = "L'agent vous serre la main : « Nos commis sont arrivés à Zeila grâce à vous. La maison Bardey s'en souviendra. »"
			match commande(jeu):
				"ballots":
					r.texte = "L'agent lève à peine les yeux : « Nos ballots sont à votre bord, capitaine. Zeila les attend. »"
				"cafe":
					r.texte = "L'agent s'impatiente : « Et notre café, capitaine ? »"
				"livree":
					r.texte = "L'agent vous offre un verre de thé : « La maison Bardey n'oublie pas ses amis. »"
				"vendue":
					r.texte = "Le commis ferme le registre en vous voyant. « Monsieur Bardey n'a plus besoin de vos services. »"
		_:
			r.texte = "L'agent est occupé à ses comptes. « Rien pour vous aujourd'hui, capitaine. »"
	r.choix = [["Ressortir sur le quai", func(): pass]]
	_montrer(jeu, r)


static func accepter(jeu: Node) -> void:
	jeu.quete.etat = "a_bord"
	jeu.maj_bourse()
	jeu.port.annoncer("Rimbaud et Righas embarquent avec les ballots de Bardey. Cap sur Zeila !")
	jeu.port.embarquer_passagers()


static func au_depart(jeu: Node) -> String:
	## Une phrase pour la vignette de la carte quand Rimbaud est à bord
	if jeu.quete.etat != "a_bord":
		return ""
	if jeu.lieu == "aden":
		return "Rimbaud regarde Aden s'éloigner. Il l'a écrit à sa famille : « un roc affreux, sans un seul brin d'herbe ni une goutte d'eau bonne »."
	return "Rimbaud et Righas sont toujours à bord : on les attend à Zeila."


static func a_pied(jeu: Node, id: String) -> bool:
	## Gwendal (22 déc.) : dans un port en 3D, les missions s'ouvrent seulement à 1,5 m du
	## personnage concerné (port3d.gd), jamais à l'arrivée. Aden : Cowasjee et son commis,
	## l'agent de Bardey, Saïd au bout du quai.
	## Zeila (#76) : Rimbaud et Righas au caravansérail, l'abban, le pacha, le commis de Bardey.
	return id in ["aden", "zeila"] and not jeu.essai_sans_3d and preload("res://scripts/port3d.gd").existe(id)


static func a_l_arrivee(jeu: Node, id: String) -> void:
	var avant := commande(jeu)
	if a_pied(jeu, id):
		# Personne ne parle plus à l'arrivée : la Résidence se trouve à la sortie du ponton
		# (rue_aden.gd), Tolosa se règle en allant la voir
		return
	commande_a_l_arrivee(jeu, id)
	# La foire de Berbera, si aucune autre scène ne s'ouvre déjà
	var occupe: bool = (avant == "lettre" and id == "aden") or (avant == "ballots" and id == "zeila") or (avant == "cafe" and id == "aden")
	if not occupe and not (jeu.quete.etat == "a_bord" and id == "zeila"):
		# Tolosa d'abord (la Résidence), puis la foire de Berbera
		if not Fugitif.a_l_arrivee(jeu, id):
			if not Foire.a_l_arrivee(jeu, id):
				# Palier 1, acte III : Cowasjee Dinshaw veut reprendre son sambouk
				preload("res://scripts/palier.gd").a_l_arrivee(jeu, id)
	if jeu.quete.etat != "a_bord" or id != "zeila":
		return
	arrivee_zeila(jeu)


static func arrivee_zeila(jeu: Node) -> void:
	## Rimbaud et Righas à Zeila : la maison Bardey paie la traversée
	if jeu.quete.etat != "a_bord":
		return
	var pied := a_pied(jeu, "zeila")
	jeu.quete.etat = "faite"
	jeu.thalers += PRIME
	jeu.maj_bourse()
	jeu.verifier_but()
	var r := Rencontre.new()
	r.portrait_chemin = PORTRAIT
	r.titre = "Zeila : la caravane Bardey"
	if pied:
		# Gwendal (0.14.8) : il s'est éloigné sans cliquer, et la mission de la caravane ne s'est
		# jamais ouverte. Ce qui compte pour la suite se décide ici, pas au bouton.
		jeu.quete.caravane = "retenue"
		# C'est Righas qui parle (revue, 20) ; la mauvaise nouvelle vient après lui (revue, 61)
		r.portrait_chemin = _portrait("res://art/rimbaud/righas.png", PORTRAIT)
		r.tree_exited.connect(func():
			if not jeu.is_inside_tree() or jeu.quete.get("caravane", "") != "retenue":
				return
			jeu.get_tree().create_timer(6.0).timeout.connect(func():
				if jeu.ecran == jeu.port and jeu.quete.get("caravane", "") == "retenue":
					jeu.port.annoncer("Un garçon court vers la plage : l'abban de la caravane refuse de partir.")))
		r.texte = "Righas compte les ballots posés sur le sable. « Nos porteurs arrivent, capitaine. Nous vous retrouvons au caravansérail. » La caravane de la maison Bardey en partira pour Harar : une vingtaine de jours de marche à travers le pays issa.\n\nVous recevez les %d thalers promis par l'agence." % PRIME
		r.choix = [["À tout à l'heure, Monsieur Rimbaud", func(): jeu.maj_bourse()]]
	else:
		r.texte = "La barque vient chercher Rimbaud, Righas et les ballots pour les mener à la plage, où attend la caravane de la maison Bardey : une vingtaine de jours de marche à travers le pays issa, jusqu'à Harar.\n\nVous recevez les %d thalers promis par l'agence." % PRIME
		r.choix = [["Bonne route, Monsieur Rimbaud", func():
			jeu.port.debarquer_passagers()
			jeu.quete.caravane = "retenue"]]   # quand la barque a déposé tout le monde, Righas revient (port.gd)
	_montrer(jeu, r)


# ---------- 2e quête : « La caravane retenue » (Zeila, novembre 1880) ----------
# Vérité historique : Zeila est gouvernée pour l'Égypte par Abou Bakr pacha (Abubakr Ibrahim
# Chehem), grand marchand qui tient les caravanes. Aucune caravane ne part vers Harar sans un
# « abban », protecteur issa ou somali qu'on paie en cadeaux et en vivres. La caravane de
# Rimbaud part de Zeila vers le 23 novembre ; il arrive à Harar le 13 décembre 1880.

const JOUR_CARAVANE := 30.0     # le 1er décembre, l'abban s'en va avec une autre caravane
const DATTES_ABBAN := 8         # sacs de dattes demandés pour les vivres de la caravane
const PRIX_DATTE_BARDEY := 7    # Righas rembourse chaque sac (au-dessus du prix de Zeila)
const PRIME_CARAVANE := 30
const PRIX_ABBAN := 50          # payer l'abban tout de suite
const PRIX_PACHA := 25          # ou payer le pacha, qui lui donne l'ordre de partir
const PORTRAIT_ABBAN := "res://art/portraits/abban.png"
const PORTRAIT_PACHA := "res://art/portraits/abou_bakr.png"


static func caravane_retenue(jeu: Node) -> void:
	## Righas revient en barque : l'abban refuse de partir
	if jeu.fini or jeu.quete.get("caravane", "") != "retenue" or jeu.lieu != "zeila":
		return
	jeu.quete.erase("vers_pacha")
	jeu.maj_bourse()
	var r := Rencontre.new()
	r.portrait_chemin = PORTRAIT_ABBAN
	r.titre = "La caravane retenue"
	var pied := a_pied(jeu, "zeila")
	var debut := "L'abban parle bas. Righas, assis au fond de la cour, traduit sans se lever." if pied else "Righas revient en barque, l'air sombre."
	var decor := "Rimbaud attend à l'ombre du mur." if pied else "Sur la plage, Rimbaud attend près des chameaux, les mains dans le dos."
	r.texte = ((debut + " « Notre abban refuse de partir. C'est l'Issa qui répond de nous sur sa terre, et il dit que la caravane n'a pas de quoi nourrir ses hommes pendant vingt jours. Il veut %d sacs de dattes d'Aden, ou %d thalers. Sans lui, personne ne part. »\n\n" + decor + " L'abban s'en ira avec une autre caravane le %s.\n\nRighas ajoute : « Les dattes, la maison vous les paiera %d thalers le sac, avec %d de prime. »") % [DATTES_ABBAN, PRIX_ABBAN, "1er décembre", PRIX_DATTE_BARDEY, PRIME_CARAVANE])
	var choix: Array = []
	if jeu.cale.get("dattes", 0) >= DATTES_ABBAN:
		choix.append(["Lui donner %d sacs de dattes" % DATTES_ABBAN, func(): donner_dattes(jeu)])
	else:
		choix.append(["Rapporter des dattes d'Aden", func(): partir_chercher(jeu)])
	if jeu.thalers >= PRIX_ABBAN:
		choix.append(["Payer %d thalers" % PRIX_ABBAN, func(): payer_abban(jeu)])
	# Gwendal (0.14.11) : une rencontre ne s'ouvre plus toute seule après une autre ; on va voir
	# les gens là où ils sont
	choix.append(["Voir Abou Bakr pacha", func():
		if pied:
			jeu.quete.vers_pacha = true
			jeu.maj_bourse()
			jeu.port.annoncer("Abou Bakr pacha reçoit dans la maison du gouverneur, de l'autre côté de la ville.")
		else:
			voir_pacha(jeu)])
	r.choix = choix
	_montrer(jeu, r)


static func partir_chercher(jeu: Node) -> void:
	jeu.quete.caravane = "dattes"
	jeu.maj_bourse()
	jeu.port.annoncer("Mission : %d sacs de dattes pour l'abban, à Zeila avant le 1er décembre." % DATTES_ABBAN)


static func caravane_ouverte(jeu: Node) -> bool:
	## La caravane, sur la plage de Zeila, tant que la mission n'est pas réglée
	return jeu.lieu == "zeila" and jeu.quete.get("caravane", "") in ["retenue", "dattes"]


static func ouvrir_caravane(jeu: Node) -> void:
	jeu.quete.caravane = "retenue"
	caravane_retenue(jeu)


static func donner_dattes(jeu: Node) -> void:
	var n: int = jeu.cale.get("dattes", 0)
	var cout_moyen: float = float(jeu.cout_achat.get("dattes", 0)) / maxf(n, 1)
	jeu.cale["dattes"] = n - DATTES_ABBAN
	jeu.cout_achat["dattes"] = int(round(cout_moyen * (n - DATTES_ABBAN)))
	var paye := DATTES_ABBAN * PRIX_DATTE_BARDEY + PRIME_CARAVANE
	jeu.thalers += paye
	_caravane_partie(jeu, "dattes",
		"L'abban fait ouvrir un sac, goûte une datte et hoche la tête. Ses hommes chargent les vivres sur les chameaux.\n\nRighas vous paie les dattes au prix de Harar, et ajoute la prime de la maison Bardey : %d thalers. %s" % [paye, "La caravane se prépare." if a_pied(jeu, "zeila") else "Rimbaud, déjà en selle, lève la main."])


static func payer_abban(jeu: Node) -> void:
	jeu.thalers -= PRIX_ABBAN
	_caravane_partie(jeu, "thalers",
		"L'abban compte les thalers un par un, les glisse dans sa ceinture et donne le signal. %s\n\nRighas vous serre la main : « Monsieur Bardey saura ce que vous avez fait pour nous. »" % ("Ses hommes commencent à charger les chameaux." if a_pied(jeu, "zeila") else "La caravane s'ébranle vers l'ouest, dans la poussière."))


static func voir_pacha(jeu: Node) -> void:
	var r := Rencontre.new()
	r.portrait_chemin = PORTRAIT_PACHA
	r.titre = "Abou Bakr pacha"
	r.texte = ("Le gouverneur de Zeila vous reçoit dans la fraîcheur de sa maison, entouré de ses fils. Rien ne part de Zeila sans lui.\n\n« L'abban est un Issa : il m'écoutera. Mais un ordre a un prix, capitaine. %d thalers, et la caravane part demain. » Les marchands issa du marché n'aimeront pas qu'on ait forcé la main à l'un des leurs." % PRIX_PACHA)
	var choix: Array = []
	if jeu.thalers >= PRIX_PACHA:
		choix.append(["Payer %d thalers au pacha" % PRIX_PACHA, func(): payer_pacha(jeu)])
	if a_pied(jeu, "zeila"):
		choix.append(["Plus tard", func():
			jeu.quete.erase("vers_pacha")
			jeu.maj_bourse()])
	else:
		choix.append(["Revenir voir l'abban", func(): caravane_retenue(jeu)])
	r.choix = choix
	_montrer(jeu, r)


static func payer_pacha(jeu: Node) -> void:
	jeu.thalers -= PRIX_PACHA
	jeu.commerce.majoration["zeila"] = 1   # Abdi vendra son café un thaler plus cher
	_caravane_partie(jeu, "pacha",
		("Le pacha dit deux mots à un garde, qui part en courant vers le caravansérail. L'abban obéira. La caravane peut partir, mais les Issa" if a_pied(jeu, "zeila") else "Un garde du pacha court sur la plage. L'abban écoute, crache dans le sable et se lève. La caravane part, mais les Issa") + " du marché vous regardent de travers : Abdi vous vendra son café un thaler plus cher jusqu'à la fin de la saison.")


static func _caravane_partie(jeu: Node, comment: String, texte: String) -> void:
	jeu.quete.caravane = "partie"
	jeu.quete["caravane_comment"] = comment
	jeu.maj_bourse()
	jeu.verifier_but()
	var r := Rencontre.new()
	r.portrait_chemin = PORTRAIT
	r.titre = "Zeila : le départ pour Harar"
	r.texte = texte
	if a_pied(jeu, "zeila"):
		# Gwendal (0.14.11) : « la lettre est apparue juste après la réponse ». La rencontre se
		# termine, on reprend la main ; Rimbaud attend au caravansérail et donne la lettre lui-même.
		if _lettre_possible(jeu):
			jeu.quete["lettre_attend"] = "rimbaud"
			r.texte += "\n\nAvant de partir, Rimbaud voudrait vous dire un mot. Il attend dans la cour du caravansérail."
			r.choix = [["Aller le voir", func(): pass]]
		else:
			r.choix = [["Bonne route à eux", func(): pass]]
		jeu.maj_bourse()
		_montrer(jeu, r)
		return
	r.choix = [["Bonne route, Monsieur Rimbaud", func(): confier_lettre(jeu)]]
	_montrer(jeu, r)
	jeu.port.annoncer("La caravane Bardey est partie pour Harar.")


static func _lettre_possible(jeu: Node) -> bool:
	# Pas d'autre affaire tant que son avance n'est pas remboursée en traversées
	return commande(jeu) == "" and jeu.jour() <= JOUR_COMMANDE - 4.0 and int(jeu.quete.get("traversees_bardey", 0)) == 0


static func lettre_attend(jeu: Node) -> String:
	## Qui a une lettre pour nous, à Zeila : "rimbaud", "commis" (il l'a gardée), ou ""
	return jeu.quete.get("lettre_attend", "")


static func maj_lettre(jeu: Node) -> void:
	## La caravane n'attend pas : si l'on quitte Zeila sans voir Rimbaud, il laisse sa lettre au
	## commis de la maison Bardey. Trop tard dans la saison, il n'y a plus rien à porter.
	if lettre_attend(jeu) == "":
		return
	if not _lettre_possible(jeu):
		jeu.quete["lettre_attend"] = ""
		jeu.nouvelle("La lettre de Rimbaud", "Le commis de Zeila a confié la lettre de Rimbaud à un autre boutre.", _portrait(PORTRAIT_LETTRE, PORTRAIT))
	elif lettre_attend(jeu) == "rimbaud" and jeu.ecran != jeu.port:
		jeu.quete["lettre_attend"] = "commis"


static func maj_caravane(jeu: Node) -> void:
	## Le calendrier : l'abban n'attend pas après le 1er décembre
	if jeu.quete.get("caravane", "") in ["retenue", "dattes"] and jeu.jour() >= JOUR_CARAVANE:
		jeu.quete.caravane = "ratee"
		jeu.nouvelle("Mission manquée", "L'abban est parti avec une autre caravane. À Zeila, Rimbaud et Righas doivent chercher un autre guide.", PORTRAIT_ABBAN)
		jeu.maj_bourse()


static func ligne_bourse(jeu: Node) -> String:
	if jeu.quete.get("caravane", "") == "dattes":
		return "Mission : %d sacs de dattes à Zeila (1er déc.)" % DATTES_ABBAN
	var lignes: Array = []
	for l in [ligne_commande(jeu), Foire.ligne_bourse(jeu), Fugitif.ligne_bourse(jeu)]:
		if l != "":
			lignes.append(l)
	return "\n".join(lignes)


# ---------- 3e quête : « La commande de Harar » (fin novembre 1880) ----------
# Vérité historique : à Harar, la monnaie du commerce est l'« abudjedid », une cotonnade écrue
# américaine ; la maison Bardey l'échange contre le café et les peaux qui descendent à Zeila
# puis à Aden. Les commis banians (marchands indiens) tiennent les comptes des comptoirs de la
# côte. Rimbaud écrit beaucoup à Aden, à la maison Bardey comme à sa famille.
# États de jeu.quete.commande : "" → lettre → ballots → cafe → livree / vendue ; ratee si trop tard.

const JOUR_COMMANDE := float(Reglages.JOURS_AVANT_MOUSSON)     # tout doit être réglé avant que le propriétaire reprenne le sambouk
const BALLOTS := 6              # ballots d'abudjedid pour Zeila, puis autant de sacs de café pour Aden
const FRET_CAFE := 5            # thalers par sac de café rapporté à Aden
const PRIME_COMMANDE := 40
const PORTRAIT_AGENT := "res://art/portraits/agent_bardey.png"
const PORTRAIT_BANIAN := "res://art/portraits/banian.png"
const PORTRAIT_LETTRE := "res://art/rimbaud/lettre.png"
const PORTRAIT_SAID := "res://art/portraits/said.png"


static func _portrait(chemin: String, secours: String) -> String:
	return chemin if ResourceLoader.exists(chemin) else secours


static func commande(jeu: Node) -> String:
	return jeu.quete.get("commande", "")


static func fret(jeu: Node) -> int:
	## Place prise dans la cale par la marchandise de Bardey
	return (BALLOTS if commande(jeu) in ["ballots", "cafe"] else 0) + Foire.fret(jeu)


static func confier_lettre(jeu: Node) -> void:
	## Au départ de la caravane, Rimbaud confie une lettre pour Aden
	if not _lettre_possible(jeu):
		return
	var garde := lettre_attend(jeu) == "commis"
	var r := Rencontre.new()
	r.portrait_chemin = _portrait(PORTRAIT_LETTRE, PORTRAIT)
	r.titre = "Une lettre pour Aden"
	if garde:
		r.portrait_chemin = _portrait(PORTRAIT_BANIAN, PORTRAIT_PACHA)
	r.texte = ("Le commis banian sort une lettre de son registre. « Monsieur Rimbaud l'a laissée pour vous avant de partir : elle va à la maison Bardey, à Aden. Il n'y aura pas assez d'abudjedid à Harar pour acheter le café de la saison. Là-haut, on ne paie qu'en toile. »\n\nIl ajoute : « Il a dit que vous étiez le seul ici qui allait vite. »") if garde else "Avant de monter en selle, Rimbaud vous tend une lettre pliée en quatre. « Pour la maison Bardey, à Aden. Righas a compté nos ballots : il n'y aura pas assez d'abudjedid pour acheter le café de la saison. Là-haut, on ne paie qu'en toile. »\n\nIl ajoute, plus bas : « Vous êtes le seul ici qui va vite. »"
	r.choix = [
		["Porter la lettre à Aden", func():
			jeu.quete["commande"] = "lettre"
			jeu.quete["lettre_attend"] = ""
			jeu.quete.erase("lettre_refus")
			jeu.maj_bourse()
			jeu.port.annoncer("Mission : porter la lettre de Rimbaud à la maison Bardey, à Aden.")],
		["Refuser", func():
			# Un refus n'est pas définitif : la lettre reste chez le commis, tant qu'elle peut servir
			jeu.quete["lettre_refus"] = true
			jeu.quete["lettre_attend"] = "commis"
			jeu.maj_bourse()
			jeu.port.annoncer("La lettre reste chez le commis de Bardey, à la maison du gouverneur." if garde else "Rimbaud range sa lettre : « Je la laisserai au commis, alors. »")],
	]
	_montrer(jeu, r)


static func agence_commande(jeu: Node) -> void:
	## À Aden, l'agent lit la lettre et confie les ballots pour Zeila
	var r := Rencontre.new()
	r.portrait_chemin = _portrait(PORTRAIT_AGENT, PORTRAIT)
	r.titre = "La maison Bardey : la commande de Harar"
	r.texte = ("L'agent décachette la lettre, la lit deux fois et jure entre ses dents. « Il a raison, ce garçon. Sans toile, Harar ne vend rien. »\n\nIl fait sortir %d ballots d'abudjedid. « Portez-les à notre commis de Zeila. Il vous rendra %d sacs de café de Harar pour nous. Tout doit être ici avant le 15 décembre : %d thalers par sac rapporté, et %d de prime. »\n\nSoit %d thalers à la livraison. Les ballots puis le café prendront %d places dans votre cale." % [BALLOTS, BALLOTS, FRET_CAFE, PRIME_COMMANDE, BALLOTS * FRET_CAFE + PRIME_COMMANDE, BALLOTS])
	if jeu.sacs() > jeu.cale_max() - BALLOTS:
		r.texte += ("\n\nVotre cale est trop pleine : il faut %d places libres. L'agent vous attend : vendez, donnez ou jetez le surplus. " % BALLOTS) + conseil_vente(jeu)
		r.choix = choix_vente(jeu, agence_commande, BALLOTS) + [["Revenir plus tard", func(): pass]]
	else:
		r.choix = [
			["Charger les ballots", func():
				jeu.quete["commande"] = "ballots"
				jeu.maj_bourse()
				jeu.port.annoncer("%d ballots d'abudjedid à bord. Cap sur Zeila !" % BALLOTS)],
			["Plus tard", func(): pass],
		]
	_montrer(jeu, r)


static func magasin_zeila(jeu: Node) -> void:
	## À Zeila, le commis banian échange les ballots contre le café
	var r := Rencontre.new()
	r.portrait_chemin = _portrait(PORTRAIT_BANIAN, PORTRAIT_PACHA)
	r.titre = "Zeila : le commis de Bardey"
	r.texte = ("Le commis banian de la maison Bardey inscrit vos ballots dans son registre, à l'encre rouge ; ses hommes les ont comptés sur la plage. Puis ses porteurs chargent dans la barque %d sacs de café de Harar, arrivés la semaine passée par une caravane qui descendait.\n\n« Pour Aden, capitaine. Ce café-là, Monsieur Bardey l'attend : il est déjà vendu à Marseille. »" % BALLOTS)
	r.choix = [["Embarquer le café", func():
		jeu.quete["commande"] = "cafe"
		jeu.maj_bourse()
		jeu.port.annoncer("%d sacs de café de Bardey à bord, pour Aden." % BALLOTS)]]
	_montrer(jeu, r)


static func prix_said(jeu: Node) -> int:
	return BALLOTS * (jeu.commerce.prix_achat("aden", jeu.jour(), "cafe") + 1)


static func tentation(jeu: Node) -> void:
	## À Aden, Saïd propose de racheter le café de Bardey
	var r := Rencontre.new()
	r.portrait_chemin = PORTRAIT_SAID
	r.titre = "Aden : le café de Bardey"
	var paye := BALLOTS * FRET_CAFE + PRIME_COMMANDE
	r.texte = ("Saïd vous attend au bout du quai, l'air de rien. « Du café de Harar, capitaine ? Le meilleur. Je vous le prends au-dessus du cours, %d thalers les %d sacs, et personne n'en saura rien. Vous direz que la barque a chaviré. »\n\nChez Bardey, on vous doit %d thalers." % [prix_said(jeu), BALLOTS, paye])
	r.choix = [
		["Livrer à la maison Bardey", func():
			if a_pied(jeu, "aden"):
				jeu.port.annoncer("L'agent de la maison Bardey attend son café, dans son bureau.")
			else:
				livrer_cafe(jeu)],
		["Vendre à Saïd", func(): vendre_a_said(jeu)],
	]
	_montrer(jeu, r)


static func livrer_cafe(jeu: Node) -> void:
	var paye := BALLOTS * FRET_CAFE + PRIME_COMMANDE
	jeu.thalers += paye
	jeu.quete["commande"] = "livree"
	# Les gens de Bardey vous recommandent : Abdi vous vend son café un thaler moins cher
	jeu.commerce.majoration["zeila"] = int(jeu.commerce.majoration.get("zeila", 0)) - 1
	jeu.maj_bourse()
	jeu.verifier_but()
	var r := Rencontre.new()
	r.portrait_chemin = _portrait(PORTRAIT_AGENT, PORTRAIT)
	r.titre = "La maison Bardey vous remercie"
	r.texte = ("L'agent fait peser les sacs : pas un grain ne manque. « %d thalers, capitaine, et ceci. » C'est une lettre de recommandation pour les marchands de Zeila.\n\nAbdi vous vendra son café un thaler moins cher jusqu'à la fin de la saison." % paye)
	r.choix = [["Merci", func(): pass]]
	_montrer(jeu, r)


static func vendre_a_said(jeu: Node) -> void:
	var paye := prix_said(jeu)
	jeu.thalers += paye
	jeu.quete["commande"] = "vendue"
	# Le commis banian de Zeila l'apprend : Abdi vous vendra son café un thaler plus cher
	jeu.commerce.majoration["zeila"] = int(jeu.commerce.majoration.get("zeila", 0)) + 1
	jeu.maj_bourse()
	jeu.verifier_but()
	var r := Rencontre.new()
	r.portrait_chemin = PORTRAIT_SAID
	r.titre = "Le café de Harar"
	r.texte = "Saïd compte %d thalers dans votre main. Ses porteurs emportent les sacs vers le Crater avant la nuit.\n\nLe lendemain, l'agent de Bardey vous croise sur le quai et détourne les yeux. Sa porte vous restera fermée, et à Zeila, son commis l'a déjà dit à tout le marché : Abdi vous vendra son café un thaler plus cher." % paye
	r.choix = [["Tant pis", func(): pass]]
	_montrer(jeu, r)


static func commande_a_l_arrivee(jeu: Node, id: String) -> void:
	match [commande(jeu), id]:
		["lettre", "aden"]:
			agence_commande(jeu)
		["ballots", "zeila"]:
			magasin_zeila(jeu)
		["cafe", "aden"]:
			tentation(jeu)


static func maj_commande(jeu: Node) -> void:
	if commande(jeu) in ["lettre", "ballots", "cafe"] and jeu.jour() >= JOUR_COMMANDE:
		jeu.quete["commande"] = "ratee"
		jeu.nouvelle("Mission manquée", "Le 15 décembre est passé. La maison Bardey a repris sa commande pour Harar.", _portrait(PORTRAIT_AGENT, PORTRAIT))
		jeu.maj_bourse()


static func ligne_commande(jeu: Node) -> String:
	match commande(jeu):
		"lettre":
			return "Mission : la lettre de Rimbaud, à l'agent de Bardey (Aden)"
		"ballots":
			return "À bord : %d ballots de toile pour le commis de Bardey, à Zeila (15 déc.)" % BALLOTS
		"cafe":
			return "À bord : %d sacs de café pour l'agent de Bardey, à Aden (15 déc.)" % BALLOTS
	return ""
