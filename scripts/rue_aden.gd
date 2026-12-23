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


## L'officier de la Résidence (Gwendal, 23/12 : « à créer puis mettre sur le quai ») : demandé à
## Codex (#85). Sa place, de l'autre côté du ponton, à six mètres de Cowasjee.
const PREMIERS_PAS := Vector3(0.2, 0, -1.6)
const OFFICIER_QUAI := Vector3(4.2, 0, 7.4)
## Son interprète somali, puis Tolosa, à ses côtés (agent artistique, 23/12) : [modèle, place, tour]
const INTERPRETE := ["res://art/bibliotheque/personnages/quai_residence/interprete.tscn", Vector3(3.42, 0, 7.05), 0.12]
const TOLOSA := ["res://art/bibliotheque/personnages/quai_residence/tolosa.tscn", Vector3(4.98, 0, 7.75), -0.12]


## Cowasjee en volume (Codex #78, Humain commun V3, pose d'attente seule pour l'instant).
## Son commis, une personne distincte (docs/PERSONNAGES.md), se tient un pas derrière lui.
const COWASJEE := "res://art/bibliotheque/personnages/cowasjee/cowasjee.tscn"
const COMMIS_DERRIERE := Vector3(-1.1, 0, -0.9)
## Les jours de moutons, il se tient à la barrière du parc, tourné vers le battant, hors de sa course
## (Gwendal, 23 déc. : « le commis ne ferme pas la porte, elle reste ouverte »). [place, cap]
const COMMIS_BARRIERE := [Vector3(-2.95, 0, 7.05), -2.51]


const Depannage := preload("res://scripts/depannage.gd")


static func muets() -> Array:
	## Présents dans la rue, mais c'est un autre qui parle pour eux
	return ["commis_parsi", "interprete", "tolosa"]


static func deplaces(jeu: Node) -> Dictionary:
	## Qui change de place selon la journée (port3d.gd attend que le joueur ne le voie plus)
	return {"commis_parsi": Foire.etat(jeu) == "a_bord" or parc_plein(jeu)}


static func placer(scene: Node, jeu: Node) -> void:
	var reperes: Node = scene.get_node_or_null("Reperes")
	var avec_cowasjee := ResourceLoader.exists(COWASJEE)
	var a_la_barriere: bool = deplaces(jeu).commis_parsi
	for nom in ["Reperes/pnj_commis_parsi", "Reperes/zone_pnj_commis_parsi"]:
		var n: Node3D = scene.get_node_or_null(nom)
		if n:
			n.position = COMMIS_BARRIERE[0] if a_la_barriere else COWASJEE_QUAI + (COMMIS_DERRIERE if avec_cowasjee else Vector3.ZERO)
			n.rotation.y = COMMIS_BARRIERE[1] if a_la_barriere else 0.0
	# Premiers pas devant le mât, pas derrière : il bouchait un tiers de la vue (revue, 91)
	var pont: Node3D = reperes.get_node_or_null("arrivee_bateau") if reperes else null
	if pont and not pont.has_meta("avance"):
		pont.set_meta("avance", true)
		pont.position += PREMIERS_PAS
		if scene.get("arrive") == false:
			scene.position_sol = Vector2(pont.position.x, pont.position.z)
	if reperes:
		# Gwendal (0.14.10) : « un petit bonhomme ». 1,56 m sans bonnet, contre 1,89 m pour son commis :
		# 1,68 m en attendant la taille réglable de l'Humain commun (#85)
		_poser_acteur(scene, reperes, jeu, "cowasjee", COWASJEE, COWASJEE_QUAI, 1.08)
		_poser_acteur(scene, reperes, jeu, "officier_residence", Fugitif.OFFICIER, OFFICIER_QUAI, 1.0)
		_poser_acteur(scene, reperes, jeu, "interprete", INTERPRETE[0], INTERPRETE[1], 1.0, INTERPRETE[2])
		_poser_acteur(scene, reperes, jeu, "tolosa", TOLOSA[0], TOLOSA[1], 1.0, TOLOSA[2])


static func _poser_acteur(scene: Node, reperes: Node, jeu: Node, nom: String, chemin: String, ou: Vector3, taille: float, tour := 0.0) -> void:
	## Une personne de l'Humain commun posée par le jeu, dès que son modèle est livré
	if not ResourceLoader.exists(chemin) or scene.get_meta("acteurs_du_jeu", {}).has(nom):
		return
	# Le repère de la scène s'il existe un jour (#85), sinon le nôtre
	var r: Node3D = reperes.get_node_or_null("pnj_" + nom)
	if r == null:
		r = Marker3D.new()
		r.name = "pnj_" + nom
		r.position = ou
		r.rotation.y = tour
		reperes.add_child(r)
	# Sa place au quai, où il revient après nous avoir parlé (le repère pnj_ le suit quand il marche)
	var place := Marker3D.new()
	place.name = "place_" + nom
	place.position = r.position
	reperes.add_child(place)
	var c: Node3D = load(chemin).instantiate()
	r.add_child(c)
	c.scale = Vector3.ONE * taille
	c.visible = bool(presents(jeu).get(nom, false))
	if "personnages" in scene:
		scene.personnages[nom] = c
	var acteurs: Dictionary = scene.get_meta("acteurs_du_jeu", {})
	acteurs[nom] = c
	scene.set_meta("acteurs_du_jeu", acteurs)


const RIMBAUD := "res://art/rimbaud/portrait.png"
const RIGHAS := "res://art/rimbaud/righas.png"


static func presents(jeu: Node) -> Dictionary:
	## nom du personnage → vrai s'il attend dans la rue
	var e: String = jeu.quete.etat
	return {
		# Les deux commis de Bardey attendent leur boutre devant l'agence
		"rimbaud": Quete.attend_boutre(jeu),
		"righas": Quete.attend_boutre(jeu),
		# Le commis parsi cherche un boutre pour les moutons de la garnison
		# Palier 1 : il attend aussi les moutons, et Cowasjee y revient pour vendre le sambouk
		# Gwendal (0.14.10) : Cowasjee « disparaît direct » dès qu'on se retourne. Tant qu'il ne sait pas
		# marcher (Codex #78), il reste au quai toute la partie, son commis derrière lui.
		"commis_parsi": _cowasjee_la(jeu) or ResourceLoader.exists(COWASJEE),
		"cowasjee": ResourceLoader.exists(COWASJEE),
		# Avant l'offre, Rimbaud surveille les balances dans l'entrepôt de Bardey, avec les trieuses
		"rimbaud_entrepot": e == "rumeur",
		"trieuses": true,
		# Saïd guette au bout du quai quand on rapporte le café de Harar
		"said_quai": Quete.commande(jeu) == "cafe",
		# Tolosa à bord : l'officier l'attend au quai, dès que son modèle existe
		# et il y reste la journée, avec son interprète et Tolosa devenu libre
		"officier_residence": (tolosa_a_bord(jeu) or _tolosa_libere(jeu)) and ResourceLoader.exists(Fugitif.OFFICIER),
		"interprete": tolosa_a_bord(jeu) or _tolosa_libere(jeu),
		"tolosa": _tolosa_libere(jeu),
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
		"dattes": int(c.get("dattes", 0)) + Depannage.sacs(jeu, "dattes"),
		"cafe": int(c.get("cafe", 0)) + Depannage.sacs(jeu, "cafe") + (Quete.BALLOTS if Quete.commande(jeu) == "cafe" else 0),   # le café de Bardey se voit aussi
		"sel": int(c.get("sel", 0)) + Depannage.sacs(jeu, "sel"),
		"peaux": int(c.get("peaux", 0)) + Depannage.sacs(jeu, "peaux"),
	}


static func parc_plein(jeu: Node) -> bool:
	## Gwendal (0.14.11) : les moutons livrés et leur parc restent au quai la journée de la
	## livraison ; le lendemain, la garnison les a emmenés
	return Foire.etat(jeu) == "livree" and int(jeu.quete.get("moutons_livres", 0)) > 0 \
		and int(jeu.jour()) == int(jeu.quete.get("moutons_jour", -1))


static func marques(jeu: Node) -> Dictionary:
	var e: String = jeu.quete.etat
	## repère → [sorte, texte] pour le plan M ; sorte : marchand, quete, bateau
	var m := {
		"porte_said": ["marchand", "Saïd · dattes"],
		"embarquer": ["bateau", "Votre sambouk"],
	}
	# Un refus se respecte : la porte reste ouverte, mais elle n'est plus marquée comme une mission
	var bardey: bool = e == "offre" or Quete.commande(jeu) in ["lettre", "cafe"]
	m["porte_bardey"] = ["quete" if bardey else "", "Maison Bardey"]
	var p := presents(jeu)
	if p.rimbaud:
		m["pnj_rimbaud"] = ["quete" if e == "offre" else "", "Un jeune Français"]
	if p.righas:
		m["pnj_righas"] = ["quete" if e == "offre" else "", "Un commis grec"]
	if p.cowasjee:
		var dette: bool = preload("res://scripts/palier.gd").franchi(jeu) and int(jeu.quete.get("dette", 0)) > 0
		m["pnj_cowasjee"] = ["quete" if _cowasjee_la(jeu) or dette else "", "Cowasjee Dinshaw"]
	elif p.commis_parsi:
		m["pnj_commis_parsi"] = ["quete", "Cowasjee Dinshaw"]
	if p.said_quai:
		m["pnj_said_quai"] = ["quete", "Saïd, au bout du quai"]
	if p.officier_residence:
		m["pnj_officier_residence"] = ["quete" if tolosa_a_bord(jeu) else "", "L'officier de la Résidence"]
	return m


static func tolosa_a_bord(jeu: Node) -> bool:
	return Fugitif.etat(jeu) in ["cache", "affranchi"]


static func _tolosa_libere(jeu: Node) -> bool:
	## Le jour où il est libéré, il reste au quai entre l'officier et son interprète
	return Fugitif.etat(jeu) == "libre" and int(jeu.quete.get("residence_jour", -1)) == int(jeu.jour())


static func _cowasjee_la(jeu: Node) -> bool:
	return (Foire.attend_reponse(jeu) and Foire.etat(jeu) != "refusee") \
		or Foire.etat(jeu) == "a_bord" or _rachat_possible(jeu)


static func _rachat_possible(jeu: Node) -> bool:
	var P := preload("res://scripts/palier.gd")
	return P.a_vendre(jeu)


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
			elif Foire.attend_reponse(jeu):
				Foire.offre(jeu)   # même après un refus : on peut changer d'avis en revenant le voir
			elif _rachat_possible(jeu):
				preload("res://scripts/palier.gd").rachat(jeu)
			else:
				_cowasjee_en_passant(jeu)
		"said_quai":
			Quete.tentation(jeu)
		"officier_residence":
			if tolosa_a_bord(jeu):
				_remettre_tolosa(jeu)
			else:
				_dire(jeu, Fugitif.PORTRAIT_OFFICIER, "L'officier de la Résidence",
					"« Tout est en ordre, capitaine. La Mission l'attend à Steamer Point. »", [["Bonne journée", func(): pass]])
	return true


static func _remettre_tolosa(jeu: Node) -> void:
	## Tolosa sort de la cale pendant un fondu : il ne surgit pas sous les yeux du joueur
	if jeu.quete.get("residence_en_cours", false):
		return
	jeu.quete.residence_en_cours = true
	jeu.couper(func():
		jeu.quete.erase("residence_en_cours")
		if not tolosa_a_bord(jeu):
			return
		Fugitif.residence(jeu)
		jeu.port.montrer_sans_attendre())


static func affaire(jeu: Node, nom: String) -> String:
	## Ce que la personne a à proposer en ce moment ("" : rien, elle ne vient pas vers nous)
	if nom != "cowasjee":
		return ""
	if Foire.etat(jeu) == "a_bord":
		return "moutons"
	if Foire.attend_reponse(jeu) and Foire.etat(jeu) != "refusee":
		return "offre"
	if _rachat_possible(jeu):
		return "rachat"
	return ""


static func _cowasjee_en_passant(jeu: Node) -> void:
	## Rien à proposer : une phrase courte, selon où l'on en est du palier
	var P := preload("res://scripts/palier.gd")
	var n: int = P.nombre(jeu)
	var texte := ""
	if P.franchi(jeu) and int(jeu.quete.get("dette", 0)) > 0:
		_rembourser(jeu)
		return
	if P.franchi(jeu):
		texte = "Cowasjee Dinshaw lève sa canne en guise de salut.\n\n« Il est à vous, nakhoda. Prenez-en soin, il m'a bien servi. »"
	elif n == 0:
		texte = "Cowasjee Dinshaw regarde passer les porteurs, les mains sur sa canne.\n\n« Le sambouk vous attend, capitaine. Une parole tenue, puis deux autres, et nous parlerons de son prix. »"
	else:
		var reste: int = maxi(1, P.PAROLES_VOULUES - n)
		texte = "Cowasjee Dinshaw vous rend votre salut.\n\n« %s parole%s tenue%s, capitaine. Encore %d, et nous parlerons du sambouk. »" % [str(n).capitalize() if n > 1 else "Une", "s" if n > 1 else "", "s" if n > 1 else "", reste]
	_dire(jeu, P.portrait("cowasjee"), "Cowasjee Dinshaw, armateur", texte, [["Saluer", func(): pass]])


static func _rembourser(jeu: Node) -> void:
	## Gwendal (0.14.10, « oui, bonne fin du palier ») : le prêt de Nusserwanjee se rembourse
	## en plusieurs fois. Cowasjee, son voisin du Crater, prend les versements au ponton.
	var P := preload("res://scripts/palier.gd")
	var dette := int(jeu.quete.get("dette", 0))
	var bourse := int(jeu.thalers)
	var choix := []
	for v in [50, 100]:
		if v < dette and bourse >= v:
			choix.append(["Verser %d thalers" % v, func(): _verser(jeu, v)])
	if bourse >= dette:
		choix.append(["Tout rembourser · %d thalers" % dette, func(): _verser(jeu, dette)])
	choix.append(["Plus tard", func(): pass])
	var texte := "Cowasjee Dinshaw sort un petit registre de sa redingote.\n\n« Nusserwanjee passe chez moi chaque soir, capitaine. Laissez-moi vos versements, je les lui remets, et j'inscris tout ici. »\n\nVous devez encore %d thalers à Nusserwanjee." % dette
	if bourse < 50 and bourse < dette:
		texte += "\n\n« Rien aujourd'hui ? Revenez quand la cale aura rapporté. »"
	_dire(jeu, P.portrait("cowasjee"), "Cowasjee Dinshaw : le prêt de Nusserwanjee", texte, choix)


static func _verser(jeu: Node, v: int) -> void:
	v = mini(v, int(jeu.thalers))
	jeu.thalers = int(jeu.thalers) - v
	var reste := int(jeu.quete.get("dette", 0)) - v
	jeu.quete["dette"] = maxi(0, reste)
	jeu.maj_bourse()
	if reste <= 0:
		jeu.port.annoncer("Le prêt de Nusserwanjee est remboursé. Le sambouk ne doit plus rien à personne.")
	else:
		jeu.port.annoncer("Versé %d thalers à Nusserwanjee. Reste à rembourser : %d thalers." % [v, reste])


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
