extends RefCounted
## La vie de la rue d'Aden, à pied (règle 14) : qui attend où, ce qu'il dit,
## et les marques du plan M. Le décor et les personnages en volume sont à Codex ;
## ici, seulement qui est là, selon l'avancée des quêtes.

const Quete := preload("res://scripts/quete_bardey.gd")
const Foire := preload("res://scripts/quete_foire.gd")
const Fugitif := preload("res://scripts/quete_fugitif.gd")
const Rencontre := preload("res://scripts/rencontre.gd")

## Gwendal (22 déc., 19 h 24) : Cowasjee attend sur le quai, à la sortie du ponton,
## et non loin sur le côté. La place de Codex est déplacée ici, au chargement de la rue.
const COWASJEE_QUAI := Vector3(-2.0, 0, 7.6)


## Gwendal (0.14.8) : le résultat de Tolosa ne doit plus tomber dès l'arrivée. En attendant
## l'officier en 3D (Humain générique, Codex), on va à la Résidence : l'endroit est marqué
## en rouge sur le plan M, à la sortie du ponton, et la scène s'ouvre à 1,5 m.
const RESIDENCE_QUAI := Vector3(2.4, 0, 7.6)


## Cowasjee en volume (Codex #78, Humain commun V3, pose d'attente seule pour l'instant).
## Son commis, une personne distincte (docs/PERSONNAGES.md), se tient un pas derrière lui.
const COWASJEE := "res://art/bibliotheque/personnages/cowasjee/cowasjee.tscn"
const COMMIS_DERRIERE := Vector3(-1.1, 0, -0.9)


static func muets() -> Array:
	## Présents dans la rue, mais c'est un autre qui parle pour eux
	return ["commis_parsi"]


static func placer(scene: Node, jeu: Node) -> void:
	var reperes: Node = scene.get_node_or_null("Reperes")
	var avec_cowasjee := ResourceLoader.exists(COWASJEE)
	for nom in ["Reperes/pnj_commis_parsi", "Reperes/zone_pnj_commis_parsi"]:
		var n: Node3D = scene.get_node_or_null(nom)
		if n:
			n.position = COWASJEE_QUAI + (COMMIS_DERRIERE if avec_cowasjee else Vector3.ZERO)
	if avec_cowasjee and reperes and not reperes.has_node("pnj_cowasjee"):
		var r := Marker3D.new()
		r.name = "pnj_cowasjee"
		r.position = COWASJEE_QUAI
		reperes.add_child(r)
		var c: Node3D = load(COWASJEE).instantiate()
		r.add_child(c)
		c.visible = bool(presents(jeu).get("cowasjee", false))
		if "personnages" in scene:
			scene.personnages["cowasjee"] = c
		var acteurs: Dictionary = scene.get_meta("acteurs_du_jeu", {})
		acteurs["cowasjee"] = c
		scene.set_meta("acteurs_du_jeu", acteurs)
	if reperes and not reperes.has_node("pnj_residence"):
		var r := Marker3D.new()
		r.name = "pnj_residence"
		r.position = RESIDENCE_QUAI
		reperes.add_child(r)


const RIMBAUD := "res://art/rimbaud/portrait.png"
const RIGHAS := "res://art/rimbaud/righas.png"


static func presents(jeu: Node) -> Dictionary:
	## nom du personnage → vrai s'il attend dans la rue
	var e: String = jeu.quete.etat
	var j: float = jeu.jour()
	return {
		# Les deux commis de Bardey attendent leur boutre devant l'agence
		"rimbaud": e == "offre",
		"righas": e == "offre",
		# Le commis parsi cherche un boutre pour les moutons de la garnison
		# Palier 1 : il attend aussi les moutons, et Cowasjee y revient pour vendre le sambouk
		"commis_parsi": _cowasjee_la(jeu),
		"cowasjee": _cowasjee_la(jeu) and ResourceLoader.exists(COWASJEE),
		# Avant l'offre, Rimbaud surveille les balances dans l'entrepôt de Bardey, avec les trieuses
		"rimbaud_entrepot": e == "rumeur",
		"trieuses": true,
		# Saïd guette au bout du quai quand on rapporte le café de Harar
		"said_quai": Quete.commande(jeu) == "cafe",
		# Tolosa à bord : l'officier de la Résidence attend à la sortie du ponton
		"residence": Fugitif.etat(jeu) in ["cache", "affranchi"],
	}


static func a_bord(jeu: Node) -> Dictionary:
	## Ce que la scène doit montrer sur notre sambouk : passagers et cargaison (Gwendal :
	## ce dont parle le jeu doit se voir)
	var c: Dictionary = jeu.cale
	return {
		"rimbaud": jeu.quete.etat == "a_bord",
		"righas": jeu.quete.etat == "a_bord",
		"tolosa": Fugitif.etat(jeu) in ["cache", "affranchi"],
		"ballots": 5 if jeu.quete.etat == "a_bord" else (Quete.BALLOTS if Quete.commande(jeu) == "ballots" else 0),
		"moutons": int(jeu.quete.get("moutons", 0)) if Foire.etat(jeu) == "a_bord" else 0,
		"dattes": int(c.get("dattes", 0)),
		"cafe": int(c.get("cafe", 0)) + (Quete.BALLOTS if Quete.commande(jeu) == "cafe" else 0),   # le café de Bardey se voit aussi
		"sel": int(c.get("sel", 0)),
		"peaux": int(c.get("peaux", 0)),
	}


static func marques(jeu: Node) -> Dictionary:
	## repère → [sorte, texte] pour le plan M ; sorte : marchand, quete, bateau
	var m := {
		"porte_said": ["marchand", "Saïd · dattes"],
		"embarquer": ["bateau", "Votre sambouk"],
	}
	var bardey := Quete.agence_ouverte(jeu) or Quete.commande(jeu) in ["cafe"]
	m["porte_bardey"] = ["quete" if bardey else "", "Maison Bardey"]
	var p := presents(jeu)
	if p.rimbaud:
		m["pnj_rimbaud"] = ["quete", "Un jeune Français"]
	if p.righas:
		m["pnj_righas"] = ["quete", "Un commis grec"]
	if p.cowasjee:
		m["pnj_cowasjee"] = ["quete", "Cowasjee Dinshaw"]
	elif p.commis_parsi:
		m["pnj_commis_parsi"] = ["quete", "Cowasjee Dinshaw"]
	if p.said_quai:
		m["pnj_said_quai"] = ["quete", "Saïd, au bout du quai"]
	if p.residence:
		m["pnj_residence"] = ["quete", "L'officier de la Résidence"]
	return m


static func _cowasjee_la(jeu: Node) -> bool:
	var j: float = jeu.jour()
	return (Foire.etat(jeu) in ["", "offre"] and j >= Foire.JOUR_OFFRE and j < Foire.JOUR_LIMITE - 4.0 and jeu.quete.etat != "a_bord") \
		or Foire.etat(jeu) == "a_bord" or _rachat_possible(jeu)


static func _rachat_possible(jeu: Node) -> bool:
	var P := preload("res://scripts/palier.gd")
	return not jeu.fini and not P.franchi(jeu) and P.nombre(jeu) >= P.PAROLES_VOULUES


static func parler(jeu: Node, nom: String) -> bool:
	## Vrai si quelqu'un répond
	if not presents(jeu).get(nom, false):
		return false
	match nom:
		"rimbaud":
			_dire(jeu, RIMBAUD, "Devant la maison Bardey",
				"Un grand jeune homme maigre, aux yeux clairs, attend près de la porte, un carnet sous le bras. Il vous regarde des pieds à la tête.\n\n« Vous êtes le nakhoda du sambouk ? On nous envoie à Harar, Righas et moi. Il faut d'abord passer la mer jusqu'à Zeila. »\n\nIl montre la porte de l'agence du menton : « C'est l'agent qui paie. »",
				[["Entrer chez Bardey", func(): _entrer_chez_bardey(jeu)], ["Plus tard", func(): pass]])
		"righas":
			_dire(jeu, RIGHAS, "Un commis de la maison Bardey",
				"Un homme brun, la moustache soignée, est assis sur une malle cerclée de fer.\n\n« Constantin Righas, de la maison Bardey. Nous partons pour le comptoir de Harar avec des cotonnades. Cinq ballots, pas plus. L'agent cherche un boutre pour Zeila. »",
				[["Entrer chez Bardey", func(): _entrer_chez_bardey(jeu)], ["Plus tard", func(): pass]])
		"cowasjee", "commis_parsi":
			if Foire.etat(jeu) == "a_bord":
				Foire.livrer(jeu)
			elif Foire.etat(jeu) in ["", "offre"] and jeu.jour() < Foire.JOUR_LIMITE - 4.0:
				Foire.offre(jeu)
			else:
				preload("res://scripts/palier.gd").rachat(jeu)
		"said_quai":
			Quete.tentation(jeu)
		"residence":
			Fugitif.residence(jeu)
	return true


static func _dire(jeu: Node, portrait: String, titre: String, texte: String, choix: Array) -> void:
	var r := Rencontre.new()
	r.portrait_chemin = portrait if ResourceLoader.exists(portrait) else RIMBAUD
	r.titre = titre
	r.texte = texte
	r.choix = choix
	var couche := CanvasLayer.new()
	couche.layer = 12
	jeu.add_child(couche)
	couche.add_child(r)
	r.tree_exited.connect(couche.queue_free)


static func _entrer_chez_bardey(jeu: Node) -> void:
	## À pied dans le port en 3D : on entre en marchant jusqu'au bureau, l'agent parle en arrivant
	var v = jeu.port.quai_couche if jeu.port.a_terre() else null
	if v != null and v.has_method("entrer_chez"):
		v.entrer_chez("bardey")
	else:
		Quete.ouvrir_agence(jeu)
