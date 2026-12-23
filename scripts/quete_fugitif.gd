extends RefCounted
## 5e quête : « Le fugitif de Tadjourah » (nuit du 21 décembre 2026, choisie par Claude).
## Vérité historique : vers 1880, Tadjourah est un petit sultanat afar par où passent les
## caravanes du Choa ; des captifs oromo y sont embarqués en secret vers l'Arabie, malgré les
## traités contre la traite que la Grande-Bretagne impose sur la côte. À Aden, la Résidence
## britannique libère les captifs qui parviennent jusqu'à elle. Sujet grave : on le traite
## sans pittoresque, du point de vue d'un capitaine qui doit choisir.
## États de jeu.quete.fugitif : "" → cache / affranchi → libre ; rendu ; repris.

const JOUR_MIN := 4.0
const RACHAT := 60
const RANCON := 40              # ce que demande le boutre poursuivant pour vous laisser passer
const PRIME_MAITRE := 30        # ce que son maître paie à qui le lui rend (Gwendal, 23 déc. : de l'argent, mais la confiance perdue)
const RECOMPENSE := 40          # la Résidence d'Aden dédommage le capitaine
const PORTRAIT_TOLOSA := "res://art/portraits/tolosa.png"
const PORTRAIT_MAITRE := "res://art/portraits/marchand_tadjourah.png"
const PORTRAIT_OFFICIER := "res://art/portraits/officier_residence.png"
const NUIT := "res://art/navires/barque_nuit.png"

const Rencontre := preload("res://scripts/rencontre.gd")


static func _portrait(chemin: String, secours: String) -> String:
	return chemin if ResourceLoader.exists(chemin) else secours


static func etat(jeu: Node) -> String:
	return jeu.quete.get("fugitif", "")


static func _montrer(jeu: Node, r: Control) -> void:
	var couche := CanvasLayer.new()
	couche.layer = 12
	jeu.add_child(couche)
	couche.add_child(r)
	r.tree_exited.connect(couche.queue_free)


static func ligne_bourse(jeu: Node) -> String:
	if etat(jeu) in ["cache", "affranchi"]:
		if not jouable(jeu):
			return "À bord : Tolosa. L'officier de la Résidence n'est pas encore à Aden."
		if jeu.lieu == "aden":
			return "À bord : Tolosa. L'officier de la Résidence l'attend au quai."
	match etat(jeu):
		"cache":
			return "À bord : Tolosa, caché dans la cale. Cap sur Aden."
		"affranchi":
			return "À bord : Tolosa, affranchi. Cap sur Aden."
	return ""


## Le modèle de l'officier (docs/PERSONNAGES.md, PER-11). Tant qu'il manque, l'histoire de Tolosa
## n'est pas proposée : personne ne l'attendrait à Aden (Gwendal, 0.14.11, est resté bloqué).
## Elle se rouvre d'elle-même à sa livraison.
const OFFICIER := "res://art/bibliotheque/personnages/officier_residence/officier_residence.tscn"


static func jouable(jeu: Node) -> bool:
	return ResourceLoader.exists(OFFICIER) or not preload("res://scripts/quete_bardey.gd").a_pied(jeu, "aden")


static func a_l_arrivee(jeu: Node, id: String) -> bool:
	var e := etat(jeu)
	if id == "tadjourah" and e == "" and jeu.jour() >= JOUR_MIN and jeu.quete.etat != "a_bord" and jouable(jeu):
		jeu.port.get_tree().create_timer(2.0).timeout.connect(func(): houmed(jeu))
		return true
	if id == "aden" and e in ["cache", "affranchi"]:
		jeu.port.get_tree().create_timer(1.0).timeout.connect(func(): residence(jeu))
		return true
	return false


static func _voile_de_nuit(jeu: Node, allumer: bool) -> void:
	## La rade de Tadjourah passe à la nuit (calque peint par Codex, #55)
	if not ResourceLoader.exists(NUIT) or jeu.port == null:
		return
	var n: Sprite2D = jeu.port.get_node_or_null("nuit")
	if n == null:
		if not allumer:
			return
		n = Sprite2D.new()
		n.name = "nuit"
		n.texture = load(NUIT)
		n.centered = false
		n.modulate.a = 0.0
		jeu.port.add_child(n)
	jeu.port.create_tween().tween_property(n, "modulate:a", 1.0 if allumer else 0.0, 2.0)


static func houmed(jeu: Node) -> void:
	## Gwendal (0.14.9) : « le jeu est construit sur les rencontres ». On rencontre Houmed, et c'est
	## lui qui conseille de rester en rade pour la nuit (vrai même sans Tolosa : le sel part à l'aube).
	if jeu.fini or jeu.lieu != "tadjourah" or etat(jeu) != "":
		return
	var r := Rencontre.new()
	r.portrait_chemin = _portrait("res://art/portraits/houmed.png", "res://art/portraits/abban.png")
	r.titre = "Tadjourah : Houmed, marchand de sel"
	r.texte = "Houmed vous attend sur la plage, au milieu des pains de sel du lac Assal.\n\n« Restez en rade cette nuit, capitaine. Les barques du sel partent à l'aube, et la nuit, ici, on voit des choses. Gardez une lanterne, et l'œil ouvert. »"
	# Un vrai choix, et une vraie nuit : le jour change (revue, 43)
	var rester := [true]
	r.choix = [["Passer la nuit en rade", func(): pass], ["Repartir avant la nuit", func(): rester[0] = false]]
	r.tree_exited.connect(func():
		if rester[0]:
			jeu.port.get_tree().create_timer(1.0).timeout.connect(func(): nuit(jeu)))
	_montrer(jeu, r)


static func nuit(jeu: Node) -> void:
	if jeu.fini or jeu.lieu != "tadjourah" or etat(jeu) != "":
		return
	jeu.quete.fugitif = "nuit"
	jeu.temps_jeu += Reglages.SECONDES_PAR_JOUR
	jeu.maj_bourse()
	_voile_de_nuit(jeu, true)
	var r := Rencontre.new()
	r.portrait_chemin = _portrait(PORTRAIT_TOLOSA, "res://art/portraits/abban.png")
	r.titre = "Tadjourah, la nuit"
	r.texte = "Vers minuit, un bruit d'eau contre la coque. Un jeune homme s'accroche au plat-bord, à bout de souffle, une corde encore nouée au poignet. Il dit s'appeler Tolosa, oromo, pris dans le Choa et vendu sur la route du sel. Demain, on l'embarque pour l'Arabie.\n\n« Aden… les Anglais… » C'est tout ce qu'il sait dire dans votre langue. Sur la plage, une lanterne se déplace d'une barque à l'autre : on le cherche, et son maître promet %d thalers à qui le ramène." % PRIME_MAITRE
	var choix: Array = []
	choix.append(["Le cacher sous les sacs", func(): cacher(jeu)])
	if jeu.thalers >= RACHAT:
		choix.append(["Racheter · %d th." % RACHAT, func(): racheter(jeu)])
	choix.append(["Le ramener à la plage · +%d th." % PRIME_MAITRE, func(): rendre(jeu)])
	r.choix = choix
	_montrer(jeu, r)


static func cacher(jeu: Node) -> void:
	jeu.quete.fugitif = "cache"
	jeu.maj_bourse()
	# Gwendal (0.14.8) : on ne quitte plus le port tout seul. Le jour se lève, on finit son
	# commerce ; la poursuite commence quand on lève l'ancre soi-même (jeu._on_depart).
	_voile_de_nuit(jeu, false)
	jeu.port.annoncer("Tolosa est caché sous les sacs. Le boutre de son maître vous suivra dès que vous lèverez l'ancre.")
	jeu.poursuite_a_lancer = true


static func racheter(jeu: Node) -> void:
	var r := Rencontre.new()
	r.portrait_chemin = _portrait(PORTRAIT_MAITRE, "res://art/portraits/houmed.png")
	r.titre = "Tadjourah : le maître de Tolosa"
	r.texte = "Au matin, vous allez voir son maître, un marchand de la route du Choa, sous l'auvent de sa maison. Il compte longtemps les thalers, sans un regard pour Tolosa. « Il ne valait pas tant. Prenez-le, et qu'on ne vous revoie pas. »\n\nVous rédigez un acte devant le cadi. Tolosa le tient à deux mains, sans savoir le lire."
	r.choix = [["Emmener Tolosa à Aden", func():
		jeu.thalers -= RACHAT
		jeu.quete.fugitif = "affranchi"
		_voile_de_nuit(jeu, false)
		jeu.maj_bourse()
		jeu.port.annoncer("Tolosa est libre. Il veut aller à Aden, où la Résidence protège les affranchis.")]]
	_montrer(jeu, r)


static func rendre(jeu: Node) -> void:
	jeu.quete.fugitif = "rendu"
	jeu.quete["prime_maitre"] = PRIME_MAITRE
	jeu.thalers += PRIME_MAITRE
	_voile_de_nuit(jeu, false)
	jeu.maj_bourse()
	var r := Rencontre.new()
	r.portrait_chemin = _portrait(PORTRAIT_TOLOSA, "res://art/portraits/abban.png")
	r.titre = "Tadjourah, la nuit"
	r.texte = "Vos hommes le ramènent à la plage dans la barque. Il ne se débat pas. La lanterne s'approche, puis s'éloigne avec lui.\n\nAu matin, son maître vous fait porter %d thalers, noués dans un chiffon. Votre équipage travaille en silence. Houmed a tout vu : son sel vous coûtera un thaler de plus, et personne ici ne parlera de vous comme d'un homme de parole." % PRIME_MAITRE
	r.choix = [["…", func(): pass]]
	_montrer(jeu, r)


static func intercepte(jeu: Node) -> void:
	## Le boutre de Tadjourah a rattrapé le sambouk en mer
	var r := Rencontre.new()
	r.portrait_chemin = _portrait(PORTRAIT_MAITRE, "res://art/portraits/houmed.png")
	r.titre = "Une voile vous a rattrapés"
	r.texte = "Le boutre de Tadjourah se range bord à bord. Des hommes armés de jiles vous font signe de mettre en panne. Leur chef crie : « Vous avez pris ce qui est à nous. Rendez-le, ou payez %d thalers, et allez où vous voulez. »\n\nSous les sacs, Tolosa ne bouge plus." % RANCON
	var choix: Array = []
	if jeu.thalers >= RANCON:
		choix.append(["Payer %d thalers" % RANCON, func():
			jeu.thalers -= RANCON
			jeu.maj_bourse()
			_reprendre(jeu, "Le chef compte les thalers et fait virer son boutre. Tolosa reste à bord.")])
	choix.append(["Hisser toute la toile", func():
		if randf() < 0.55:
			_reprendre(jeu, "Le sambouk prend le vent avant eux. Leur boutre reste dans votre sillage, puis renonce.")
		else:
			jeu.quete.fugitif = "repris"
			jeu.maj_bourse()
			_reprendre(jeu, "Ils sont plus rapides. Deux hommes sautent à bord, fouillent la cale et emmènent Tolosa. Personne n'est blessé. Le silence, ensuite, est pire. Vous aurez essayé.")])
	choix.append(["Le leur rendre", func():
		jeu.quete.fugitif = "rendu"
		jeu.maj_bourse()
		_reprendre(jeu, "Tolosa monte lui-même dans leur barque. Il ne vous regarde pas. Leur chef ne vous donne rien, et rit. À Tadjourah, Houmed le saura avant vous.")])
	r.choix = choix
	_montrer(jeu, r)


static func _reprendre(jeu: Node, texte: String) -> void:
	var r := Rencontre.new()
	r.portrait_chemin = _portrait(PORTRAIT_TOLOSA, "res://art/portraits/abban.png")
	r.titre = "En mer"
	r.texte = texte
	r.choix = [["Reprendre la route", func(): jeu.carte.fin_poursuite()]]
	_montrer(jeu, r)


static func residence(jeu: Node) -> void:
	var cache: bool = etat(jeu) == "cache"
	jeu.quete.fugitif = "libre"
	jeu.quete.residence_jour = int(jeu.jour())
	jeu.thalers += RECOMPENSE
	jeu.maj_bourse()
	jeu.verifier_but()
	var r := Rencontre.new()
	r.portrait_chemin = _portrait(PORTRAIT_OFFICIER, "res://art/portraits/agent_bardey.png")
	r.titre = "Aden : la Résidence britannique"
	var mot := "Vous avez pris un risque, capitaine." if cache else "Son acte d'affranchissement est en règle."
	r.texte = "Un officier de la Résidence écoute Tolosa par la voix d'un interprète somali, puis écrit longtemps. « %s Il est libre sur le sol d'Aden. La Mission de Steamer Point le logera. »\n\nIl vous remet %d thalers « pour sa nourriture en mer ». Tolosa vous serre la main, longtemps.\n\nÀ Tadjourah, on saura vite qui l'a emmené. Houmed vous avait dit de garder l'œil ouvert : son sel vous coûtera un thaler de moins." % [mot, RECOMPENSE]
	# Puis la foire, si des moutons attendent à bord (#61 : les deux dénouements s'enchaînent)
	# La suite ne dépend pas du bouton : on peut s'éloigner sans cliquer (bandeau à pied)
	r.choix = [["Adieu, Tolosa", func(): pass]]
	if not preload("res://scripts/quete_bardey.gd").a_pied(jeu, "aden"):
		r.tree_exited.connect(func(): preload("res://scripts/quete_foire.gd").a_l_arrivee(jeu, "aden"))
	_montrer(jeu, r)


static func epilogue(jeu: Node) -> String:
	match etat(jeu):
		"libre":
			return "Tolosa est resté à Aden. On dit qu'il travaille au dépôt de charbon de Steamer Point, et qu'il demande parfois des nouvelles de votre sambouk."
		"rendu", "repris":
			return "Vous pensez encore, certaines nuits, à la lanterne sur la plage de Tadjourah."
	return ""
