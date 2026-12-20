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
	r.titre = "Zeila : le départ pour Harar"
	r.texte = "La barque vient chercher Rimbaud, Righas et les ballots pour les mener à la plage. La caravane de la maison Bardey les attend : une vingtaine de jours de marche à travers le pays issa, jusqu'à Harar.\n\nVous recevez les %d thalers promis par l'agence. Rimbaud salue d'un signe de tête et suit les chameaux." % PRIME
	r.choix = [["Bonne route, Monsieur Rimbaud", func(): jeu.port.debarquer_passagers()]]
	_montrer(jeu, r)
