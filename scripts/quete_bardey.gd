extends RefCounted
## Quête « Le commis de Bardey » (validée par Gwendal le 2026-12-20).
## Vérité historique : le 10 novembre 1880, Alfred Bardey engage Arthur Rimbaud pour son
## comptoir de Harar. Rimbaud traverse en boutre d'Aden à Zeila avec un autre employé,
## le Grec Constantin Righas, puis rejoint Harar en caravane (une vingtaine de jours,
## arrivée en décembre 1880). Rimbaud trie le café chez Bardey à Aden depuis août 1880.

const JOUR_CONTRAT := 9.0      # 10 novembre 1880 (le jour 0 est le 1er novembre)
const JOUR_LIMITE := 22.0      # après le 23 novembre, ils sont partis sur un autre boutre
const PRIME := 40              # thalers payés par l'agence à Zeila
const PORTRAIT := "res://art/rimbaud/portrait.png"

const Rencontre := preload("res://scripts/rencontre.gd")


static func maj(jeu: Node) -> void:
	## Fait avancer la quête avec le calendrier
	maj_caravane(jeu)
	var e: String = jeu.quete.etat
	if e in ["rumeur", "offre"] and jeu.jour() > JOUR_LIMITE:
		jeu.quete.etat = "manquee"
	elif e == "rumeur" and jeu.jour() >= JOUR_CONTRAT:
		jeu.quete.etat = "offre"


static func mot_de_said(jeu: Node) -> String:
	## Ce que Saïd raconte, à Aden, selon l'avancée de la quête
	match jeu.quete.etat:
		"rumeur":
			return "Un jeune Français trie le café chez Bardey, au Crater. On dit que sa maison l'enverra bientôt à Harar."
		"offre":
			return "L'agence Bardey cherche un boutre pour Zeila. Passez la voir, sur le quai."
		"manquee":
			return "Les deux commis de Bardey sont partis pour Zeila sur un autre boutre."
	if jeu.quete.get("caravane", "") == "dattes":
		return "Des dattes pour une caravane de Harar ? Huit sacs, ça pèse, mais elles tiendront vingt jours de désert."
	return ""


static func agence_ouverte(jeu: Node) -> bool:
	return jeu.lieu == "aden" and jeu.quete.etat == "offre"


static func _montrer(jeu: Node, r: Control) -> void:
	var couche := CanvasLayer.new()
	couche.layer = 12
	jeu.add_child(couche)
	couche.add_child(r)
	r.tree_exited.connect(couche.queue_free)


static func ouvrir_agence(jeu: Node) -> void:
	var r := Rencontre.new()
	r.portrait_chemin = PORTRAIT
	r.titre = "L'agence Bardey, à Aden"
	r.texte = ("L'agent de la maison Bardey vous reçoit au milieu des balles de café. « Monsieur Bardey envoie deux commis à son comptoir de Harar : M. Rimbaud, un Français, et M. Righas, un Grec. Il faut les mener à Zeila avec cinq ballots de cotonnades pour la caravane. %d thalers à l'arrivée. »\n\nUn grand jeune homme maigre, aux yeux clairs, attend près de la porte sans rien dire. Les ballots prendront la place de 5 sacs dans votre cale." % PRIME)
	if jeu.sacs() > Reglages.CALE - 5:
		r.texte += "\n\nVotre cale est trop pleine : vendez d'abord quelques sacs."
		r.choix = [["Revenir plus tard", func(): pass]]
	else:
		r.choix = [
			["Les embarquer pour Zeila", func(): accepter(jeu)],
			["Refuser", func(): jeu.quete.etat = "refusee"],
		]
	_montrer(jeu, r)


static func agence_fermee(jeu: Node) -> void:
	## On entre chez Bardey quand il n'y a pas de mission
	var r := Rencontre.new()
	r.portrait_chemin = PORTRAIT
	r.titre = "La maison Bardey, à Aden"
	match jeu.quete.etat:
		"rumeur":
			r.texte = "Dans la pénombre de l'entrepôt, des femmes trient le café grain à grain. Un grand jeune homme aux yeux clairs surveille les balances et note les poids sans lever la tête.\n\nL'agent vous salue : « Rien pour vous aujourd'hui, capitaine. Repassez dans quelques jours : Monsieur Bardey prépare une expédition pour Harar. »"
		"a_bord":
			r.texte = "L'agent vous presse : « Nos deux commis sont à votre bord, capitaine. La caravane les attend à Zeila ! »"
		"faite":
			r.texte = "L'agent vous serre la main : « Nos commis sont arrivés à Zeila grâce à vous. La maison Bardey s'en souviendra. »"
		_:
			r.texte = "L'agent est occupé à ses comptes. « Rien pour vous aujourd'hui, capitaine. »"
	r.choix = [["Ressortir sur le quai", func(): pass]]
	_montrer(jeu, r)


static func accepter(jeu: Node) -> void:
	jeu.quete.etat = "a_bord"
	jeu.maj_bourse()
	jeu.port.annoncer("Rimbaud, Righas et les ballots de Bardey sont à bord. Cap sur Zeila !")
	jeu.port.embarquer_passagers()


static func au_depart(jeu: Node) -> String:
	## Une phrase pour la vignette de la carte quand Rimbaud est à bord
	if jeu.quete.etat != "a_bord":
		return ""
	if jeu.lieu == "aden":
		return "Rimbaud regarde Aden s'éloigner. Il l'a écrit à sa famille : « un roc affreux, sans un seul brin d'herbe ni une goutte d'eau bonne »."
	return "Rimbaud et Righas sont toujours à bord : on les attend à Zeila."


static func a_l_arrivee(jeu: Node, id: String) -> void:
	if jeu.quete.etat != "a_bord" or id != "zeila":
		return
	jeu.quete.etat = "faite"
	jeu.thalers += PRIME
	jeu.maj_bourse()
	jeu.verifier_but()
	var r := Rencontre.new()
	r.portrait_chemin = PORTRAIT
	r.titre = "Zeila : la caravane Bardey"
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

const JOUR_CARAVANE := 24.0     # le 25 novembre, l'abban s'en va avec une autre caravane
const DATTES_ABBAN := 8         # sacs de dattes demandés pour les vivres de la caravane
const PRIX_DATTE_BARDEY := 7    # Righas rembourse chaque sac (au-dessus du prix de Zeila)
const PRIME_CARAVANE := 20
const PRIX_ABBAN := 50          # payer l'abban tout de suite
const PRIX_PACHA := 25          # ou payer le pacha, qui lui donne l'ordre de partir
const PORTRAIT_ABBAN := "res://art/portraits/abban.png"
const PORTRAIT_PACHA := "res://art/portraits/abou_bakr.png"


static func caravane_retenue(jeu: Node) -> void:
	## Righas revient en barque : l'abban refuse de partir
	if jeu.fini or jeu.quete.get("caravane", "") != "retenue" or jeu.lieu != "zeila":
		return
	var r := Rencontre.new()
	r.portrait_chemin = PORTRAIT_ABBAN
	r.titre = "La caravane retenue"
	r.texte = ("Righas revient en barque, l'air sombre. « Notre abban refuse de partir. C'est l'Issa qui répond de nous sur sa terre, et il dit que la caravane n'a pas de quoi nourrir ses hommes pendant vingt jours. Il veut %d sacs de dattes d'Aden, ou %d thalers. Sans lui, personne ne part. »\n\nSur la plage, Rimbaud attend près des chameaux, les mains dans le dos. L'abban s'en ira avec une autre caravane le %s." % [DATTES_ABBAN, PRIX_ABBAN, "25 novembre"])
	var choix: Array = []
	if jeu.cale.get("dattes", 0) >= DATTES_ABBAN:
		choix.append(["Lui donner %d sacs de dattes" % DATTES_ABBAN, func(): donner_dattes(jeu)])
	else:
		choix.append(["Rapporter des dattes d'Aden", func(): partir_chercher(jeu)])
	if jeu.thalers >= PRIX_ABBAN:
		choix.append(["Payer %d thalers" % PRIX_ABBAN, func(): payer_abban(jeu)])
	choix.append(["Voir Abou Bakr pacha", func(): voir_pacha(jeu)])
	r.choix = choix
	_montrer(jeu, r)


static func partir_chercher(jeu: Node) -> void:
	jeu.quete.caravane = "dattes"
	jeu.maj_bourse()
	jeu.port.annoncer("Mission : %d sacs de dattes pour l'abban, à Zeila avant le 25 novembre." % DATTES_ABBAN)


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
		"L'abban fait ouvrir un sac, goûte une datte et hoche la tête. Ses hommes chargent les vivres sur les chameaux.\n\nRighas vous paie les dattes au prix de Harar, et ajoute la prime de la maison Bardey : %d thalers. Rimbaud, déjà en selle, lève la main." % paye)


static func payer_abban(jeu: Node) -> void:
	jeu.thalers -= PRIX_ABBAN
	_caravane_partie(jeu, "thalers",
		"L'abban compte les thalers un par un, les glisse dans sa ceinture et donne le signal. La caravane s'ébranle vers l'ouest, dans la poussière.\n\nRighas vous serre la main : « Monsieur Bardey saura ce que vous avez fait pour nous. »")


static func voir_pacha(jeu: Node) -> void:
	var r := Rencontre.new()
	r.portrait_chemin = PORTRAIT_PACHA
	r.titre = "Abou Bakr pacha"
	r.texte = ("Le gouverneur de Zeila vous reçoit dans la fraîcheur de sa maison, entouré de ses fils. Rien ne part de Zeila sans lui.\n\n« L'abban est un Issa : il m'écoutera. Mais un ordre a un prix, capitaine. %d thalers, et la caravane part demain. » Les marchands issa du marché n'aimeront pas qu'on ait forcé la main à l'un des leurs." % PRIX_PACHA)
	var choix: Array = []
	if jeu.thalers >= PRIX_PACHA:
		choix.append(["Payer %d thalers au pacha" % PRIX_PACHA, func(): payer_pacha(jeu)])
	choix.append(["Revenir voir l'abban", func(): caravane_retenue(jeu)])
	r.choix = choix
	_montrer(jeu, r)


static func payer_pacha(jeu: Node) -> void:
	jeu.thalers -= PRIX_PACHA
	jeu.commerce.majoration["zeila"] = 1   # Abdi vendra son café un thaler plus cher
	_caravane_partie(jeu, "pacha",
		"Un garde du pacha court sur la plage. L'abban écoute, crache dans le sable et se lève. La caravane part, mais les Issa du marché vous regardent de travers : Abdi vous vendra son café un thaler plus cher jusqu'à la fin de la saison.")


static func _caravane_partie(jeu: Node, comment: String, texte: String) -> void:
	jeu.quete.caravane = "partie"
	jeu.quete["caravane_comment"] = comment
	jeu.maj_bourse()
	jeu.verifier_but()
	var r := Rencontre.new()
	r.portrait_chemin = PORTRAIT
	r.titre = "Zeila : le départ pour Harar"
	r.texte = texte
	r.choix = [["Bonne route, Monsieur Rimbaud", func(): pass]]
	_montrer(jeu, r)
	jeu.port.annoncer("La caravane Bardey est partie pour Harar.")


static func maj_caravane(jeu: Node) -> void:
	## Le calendrier : l'abban n'attend pas après le 25 novembre
	if jeu.quete.get("caravane", "") in ["retenue", "dattes"] and jeu.jour() >= JOUR_CARAVANE:
		jeu.quete.caravane = "ratee"
		jeu.maj_bourse()


static func ligne_bourse(jeu: Node) -> String:
	if jeu.quete.get("caravane", "") == "dattes":
		return "Mission : %d sacs de dattes à Zeila (25 nov.)" % DATTES_ABBAN
	return ""
