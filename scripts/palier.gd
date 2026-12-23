extends RefCounted
## Le palier 1 : devenir propriétaire du sambouk (Gwendal, 22 déc. 2026 : « On va coder le palier 1 »).
## Plan validé dans le doc de refonte : une seule histoire en trois actes, reliée par Cowasjee Dinshaw,
## l'armateur parsi qui loue le sambouk. On le rachète quand on a tenu TROIS PAROLES (des affaires
## menées au bout) : comptant, avec un prêt de Nusserwanjee, ou avec une avance de la maison Bardey.
## Plus d'échéance unique au 15 décembre : seules les affaires ont leurs dates.

const Rencontre := preload("res://scripts/rencontre.gd")

const Foire := preload("res://scripts/quete_foire.gd")

const PAROLES_VOULUES := 3
const PRIX_SAMBOUK := Reglages.BUT_THALERS
const PRET_MIN := 300          # Nusserwanjee prête le reste si l'on a déjà 300 thalers
const INTERET := 0.20          # et se fait rembourser 20 % de plus
const AVANCE_MIN := 200        # Bardey avance le reste à un nakhoda qui l'a bien servi
const TRAVERSEES_BARDEY := 3   # contre trois traversées pour la maison
const BALLOTS_BARDEY := 6      # et six places de la cale pendant ces traversées
## Choix par défaut du 23 déc., à confirmer par Gwendal : quand trois paroles ne sont plus possibles
## cette saison, Cowasjee vend quand même, plus cher. Pour l'enlever : SUPPLEMENT_PAROLE = -1.
const SUPPLEMENT_PAROLE := 100
const RUMEUR_DATTES := 3       # Saïd : « Berbera manque de dattes » ; Jama les paie 3 thalers de plus
const ATTENTE_RACHAT := 3.0    # jours entre deux visites de Cowasjee, si l'on remet à plus tard


static func portrait(nom: String) -> String:
	## Les portraits de Codex, ou un visage proche en attendant (#78)
	var chemin := "res://art/portraits/%s.png" % nom
	if ResourceLoader.exists(chemin):
		return chemin
	match nom:
		"cowasjee", "nusserwanjee":
			return "res://art/portraits/commis_parsi.png"
	return "res://art/portraits/banian.png"


static func paroles(jeu: Node) -> Array:
	## Les paroles tenues : [visage, ce qu'on a tenu]. On les lit dans l'état des affaires.
	var q: Dictionary = jeu.quete
	var l: Array = []
	if q.get("foire", "") == "livree" and int(q.get("moutons_livres", 0)) >= Foire.MOUTONS_PAROLE:
		l.append(["cowasjee", "Cowasjee Dinshaw : les moutons de Berbera livrés à la garnison"])
	if q.get("etat", "") == "faite":
		l.append(["agent_bardey", "La maison Bardey : Rimbaud et Righas menés à Zeila"])
	if q.get("caravane", "") == "partie":
		l.append(["abban", "L'abban issa : la caravane de Harar a pu partir"])
	if q.get("commande", "") == "livree":
		l.append(["agent_bardey", "La maison Bardey : le café de la commande de Harar livré"])
	if q.get("fugitif", "") == "libre":
		l.append(["tolosa", "Tolosa : mené libre à la Résidence d'Aden"])
	return l


static func trahies(jeu: Node) -> Array:
	## Ce qu'on a gagné contre la confiance de quelqu'un, et ce que cela coûte (Gwendal, 23 déc. :
	## rendre Tolosa rapporte de l'argent, mais ce n'est pas une parole tenue)
	var q: Dictionary = jeu.quete
	var l: Array = []
	if q.get("fugitif", "") == "rendu":
		var prime := int(q.get("prime_maitre", 0))
		l.append("Tolosa rendu à son maître%s : à Tadjourah, le sel de Houmed coûte un thaler de plus" % (" pour %d thalers" % prime if prime > 0 else ""))
	if q.get("commande", "") == "vendue":
		l.append("Le café de Bardey vendu à Saïd : à Zeila, le café d'Abdi coûte un thaler de plus")
	return l


static func encore_possibles(jeu: Node) -> int:
	## Combien de paroles on peut encore tenir cette saison
	var q: Dictionary = jeu.quete
	var j: float = jeu.jour()
	var n := 0
	match q.get("foire", ""):
		"", "offre", "refusee":
			n += 1 if j < Foire.FIN_OFFRE else 0
		"achat":
			n += 1
		"a_bord":
			n += 1 if int(q.get("moutons", 0)) >= Foire.MOUTONS_PAROLE else 0
	var mener: bool = q.get("etat", "") in ["rumeur", "offre", "refusee", "a_bord"]
	n += 1 if mener else 0
	var guide: bool = mener or (q.get("etat", "") == "faite" and q.get("caravane", "") in ["", "retenue", "dattes"])
	n += 1 if guide else 0
	match q.get("commande", ""):
		"":
			n += 1 if j <= Reglages.JOURS_AVANT_MOUSSON - 4.0 and (guide or q.get("lettre_attend", "") != "") else 0
		"lettre", "ballots", "cafe":
			n += 1
	if q.get("fugitif", "") in ["", "cache", "affranchi"] and preload("res://scripts/quete_fugitif.gd").jouable(jeu):
		n += 1
	return n


static func hors_de_portee(jeu: Node) -> bool:
	## Trois paroles ne sont plus possibles cette saison : on le dit, on ne laisse pas chercher
	return not franchi(jeu) and nombre(jeu) + encore_possibles(jeu) < PAROLES_VOULUES


static func prix(jeu: Node) -> int:
	## Ce que Cowasjee demande : plus cher s'il manque des paroles et qu'on ne peut plus les tenir
	if SUPPLEMENT_PAROLE > 0 and hors_de_portee(jeu):
		return PRIX_SAMBOUK + SUPPLEMENT_PAROLE * (PAROLES_VOULUES - nombre(jeu))
	return PRIX_SAMBOUK


static func a_vendre(jeu: Node) -> bool:
	## Cowasjee accepte de parler du prix
	return not jeu.fini and not franchi(jeu) and (nombre(jeu) >= PAROLES_VOULUES or (SUPPLEMENT_PAROLE > 0 and hors_de_portee(jeu)))


static func fret(jeu: Node) -> int:
	return BALLOTS_BARDEY if int(jeu.quete.get("traversees_bardey", 0)) > 0 else 0


static func traversee_bardey(jeu: Node, id: String) -> void:
	## Une traversée de plus avec les ballots de Bardey : l'avance se rembourse ainsi, en travail
	var reste := int(jeu.quete.get("traversees_bardey", 0))
	if reste <= 0 or id == jeu.quete.get("bardey_depuis", "aden"):
		return
	jeu.quete["bardey_depuis"] = id
	jeu.quete["traversees_bardey"] = reste - 1
	if reste > 1:
		jeu.nouvelle("La maison Bardey", "Ses six ballots sont débarqués, six autres embarqués. Encore %d traversée%s pour rembourser l'avance." % [reste - 1, "s" if reste > 2 else ""], portrait("agent_bardey"))
	else:
		jeu.nouvelle("La maison Bardey", "Les derniers ballots sont débarqués : l'avance est remboursée. Le sambouk ne doit plus rien à personne.", portrait("agent_bardey"))


static func nombre(jeu: Node) -> int:
	return paroles(jeu).size()


static func franchi(jeu: Node) -> bool:
	return jeu.quete.get("rachat", "") != ""


static func ligne(jeu: Node) -> String:
	## La ligne du but, sur la carte et dans le port
	if franchi(jeu):
		return "Palier 1 franchi : le sambouk est à vous"
	var n := mini(nombre(jeu), PAROLES_VOULUES)
	return "Palier 1 · paroles tenues %d / %d · sambouk %d thalers" % [n, PAROLES_VOULUES, prix(jeu)]


static func maj(jeu: Node) -> void:
	## Une parole tenue de plus : on le dit, dans le port (là où on vient de la tenir)
	appliquer_confiance(jeu)
	var n := nombre(jeu)
	var vues: int = int(jeu.quete.get("paroles_vues", 0))
	if n <= vues or jeu.port == null or jeu.ecran != jeu.port:
		return
	jeu.quete["paroles_vues"] = n
	var derniere: Array = paroles(jeu)[n - 1]
	var suite := ""
	if n == PAROLES_VOULUES:
		suite = " Cowasjee Dinshaw voudra vous parler à Aden."
	elif n < PAROLES_VOULUES:
		suite = " Encore %d pour pouvoir racheter le sambouk." % (PAROLES_VOULUES - n)
	jeu.port.annoncer("Parole tenue (%d / %d) : %s.%s" % [mini(n, PAROLES_VOULUES), PAROLES_VOULUES, derniere[1], suite])
	jeu.maj_bourse()


# ---------- Acte I : la rumeur de Saïd ----------

static func rumeur_de_said(jeu: Node) -> String:
	## Saïd glisse la rumeur des dattes tant que la foire de Berbera n'est pas finie
	if jeu.jour() >= Foire.FIN_DELAI - 1.0:
		return ""
	if not jeu.quete.get("rumeur_dattes", false):
		jeu.quete["rumeur_dattes"] = true
		jeu.commerce.bonus["berbera:dattes"] = [RUMEUR_DATTES, Foire.FIN_DELAI]
	return "À Berbera, la foire a fait venir toute la brousse : on y manque de dattes. Jama, le marchand de peaux, les paiera cher jusqu'au 9 novembre."


# ---------- Acte II : les choix laissent des traces ----------
# La confiance ouvre les bons prix (plan du palier 1) : un marchand à qui l'on a tenu parole
# vend moins cher ; celui qu'on a trahi, plus cher. Appliqué à chaque mise à jour, sans cumul.

static func appliquer_confiance(jeu: Node) -> void:
	var q: Dictionary = jeu.quete
	# Zeila : la caravane (l'abban) et la commande de Harar (Bardey) comptent ensemble
	var z := 0
	match q.get("caravane_comment", ""):
		"dattes", "thalers":
			z -= 1   # l'abban a dit votre nom au marché
		"pacha":
			z += 1   # forcer la main d'un Issa se paie
	match q.get("commande", ""):
		"livree":
			z -= 1   # la lettre de recommandation de Bardey
		"vendue":
			z += 1
	if z != 0 or jeu.commerce.majoration.has("zeila"):
		jeu.commerce.majoration["zeila"] = z
	match q.get("fugitif", ""):
		"libre":
			jeu.commerce.majoration["tadjourah"] = -1
		"rendu":
			jeu.commerce.majoration["tadjourah"] = 1


static func mot_du_marchand(jeu: Node, port_id: String) -> String:
	## Une phrase de plus dans la bulle du marchand : ce qu'il sait de vous
	var q: Dictionary = jeu.quete
	match port_id:
		"zeila":
			match q.get("caravane_comment", ""):
				"dattes", "thalers":
					return "L'abban a dit votre nom au marché. Pour vous, le café est moins cher."
				"pacha":
					return "Vous avez fait plier un Issa par le pacha. Mon café vous coûtera un thaler de plus."
			if q.get("fugitif", "") == "" and jeu.jour() >= preload("res://scripts/quete_fugitif.gd").JOUR_MIN:
				return "Un porteur se cache à Tadjourah, dit-on. Les Anglais d'Aden le cherchent."
		"tadjourah":
			match q.get("fugitif", ""):
				"libre":
					return "Tolosa est libre, grâce à vous. Pour vous, mon sel coûte un thaler de moins."
				"rendu":
					return "Vous avez rendu Tolosa à son maître. Ici, on s'en souvient : mon sel vous coûte un thaler de plus."
				"repris":
					return "Ils ont repris Tolosa. Vous avez essayé, capitaine. Je ne l'oublie pas."
		"berbera":
			if jeu.commerce.prix_achat("berbera", jeu.jour(), "dattes") > Reglages.prix_achat_de("berbera", "dattes") and q.get("rumeur_dattes", false) and jeu.jour() < preload("res://scripts/quete_foire.gd").FIN_DELAI:
				return "Des dattes ? Toute la foire en réclame, je les paie bien."
	return ""


# ---------- Acte III : Cowasjee veut reprendre son sambouk ----------

static func a_l_arrivee(jeu: Node, id: String) -> bool:
	## À Aden, avec trois paroles tenues, Cowasjee attend au pied de la passerelle
	if id != "aden" or not a_vendre(jeu):
		return false
	if jeu.jour() < float(jeu.quete.get("rachat_vu", -99.0)) + ATTENTE_RACHAT:
		return false
	jeu.quete["rachat_vu"] = jeu.jour()
	jeu.port.get_tree().create_timer(1.0).timeout.connect(func(): rachat(jeu))
	return true


static func _manque(jeu: Node) -> int:
	return maxi(0, prix(jeu) - int(jeu.thalers))


static func bardey_ami(jeu: Node) -> bool:
	return jeu.quete.get("etat", "") == "faite" and jeu.quete.get("commande", "") != "vendue"


static func rachat(jeu: Node) -> void:
	if jeu.fini or franchi(jeu):
		return
	var r := Rencontre.new()
	r.portrait_chemin = portrait("cowasjee")
	r.titre = "Aden : Cowasjee Dinshaw et son sambouk"
	var manque := _manque(jeu)
	r.texte = "Cowasjee Dinshaw vous attend à la sortie du ponton, son commis un pas derrière lui.\n\n« On parle de vous sur les quais, capitaine : vous tenez parole. Mon sambouk m'est demandé par un autre nakhoda. Je préfère vous le vendre, %d thalers, aujourd'hui. Sinon, je reviendrai vous voir. »" % prix(jeu)
	if nombre(jeu) < PAROLES_VOULUES:
		var manquent := PAROLES_VOULUES - nombre(jeu)
		r.texte = "Cowasjee Dinshaw vous attend à la sortie du ponton, son commis un pas derrière lui.\n\n« Je voulais trois paroles tenues, capitaine. Il en manque %s, et la saison n'en offrira plus. Un autre nakhoda me demande le sambouk. Je vous le laisse quand même, mais au prix d'un inconnu : %d thalers, cent de plus par parole. »" % [["", "une", "deux", "trois"][manquent], prix(jeu)]
	var choix: Array = []
	if manque == 0:
		choix.append(["Payer comptant · %d th." % prix(jeu), func(): _racheter(jeu, "comptant", 0)])
	else:
		r.texte += "\n\nIl vous manque %d thalers." % manque
		if int(jeu.thalers) >= PRET_MIN:
			var du := ceili(manque * (1.0 + INTERET))
			r.texte += " Nusserwanjee, le changeur parsi, prête le reste : vous lui rendrez %d thalers." % du
			choix.append(["Emprunter à Nusserwanjee", func(): _pret(jeu, manque, du)])
		if int(jeu.thalers) >= AVANCE_MIN and bardey_ami(jeu):
			r.texte += " La maison Bardey avancerait le reste, contre %d traversées pour elle." % TRAVERSEES_BARDEY
			choix.append(["Demander l'avance de Bardey", func(): _avance(jeu, manque)])
		if choix.is_empty():
			r.texte += " Rassemblez au moins %d thalers : Nusserwanjee le changeur prêtera alors le reste." % PRET_MIN
	choix.append(["Plus tard", func(): jeu.port.annoncer("Cowasjee Dinshaw reviendra vous voir à Aden.")])
	r.choix = choix
	_montrer(jeu, r)


static func _pret(jeu: Node, manque: int, du: int) -> void:
	var r := Rencontre.new()
	r.portrait_chemin = portrait("nusserwanjee")
	r.titre = "Aden : Nusserwanjee, changeur et prêteur"
	r.texte = "Cowasjee envoie son commis au Crater. Il revient avec une bourse cachetée et le billet de Nusserwanjee, le changeur.\n\n« %d thalers pour Cowasjee, capitaine. Vous m'en rendrez %d. Je sais compter, et je sais attendre, mais pas toujours. »" % [manque, du]
	r.choix = [
		["Signer le prêt", func():
			jeu.quete["dette"] = du
			_racheter(jeu, "pret", manque)],
		["Renoncer", func(): jeu.port.annoncer("Cowasjee Dinshaw reviendra vous voir à Aden.")],
	]
	_montrer(jeu, r)


static func _avance(jeu: Node, manque: int) -> void:
	var r := Rencontre.new()
	r.portrait_chemin = portrait("agent_bardey")
	r.titre = "Aden : l'avance de la maison Bardey"
	r.texte = "Cowasjee envoie son commis à l'agence Bardey, à quelques portes. Il revient avec la réponse de l'agent. « Vous avez mené nos commis à Zeila, capitaine. La maison avance %d thalers. En échange, votre sambouk fera %d traversées pour nous, à nos prix. »" % [manque, TRAVERSEES_BARDEY]
	r.choix = [
		["Accepter", func():
			jeu.quete["traversees_bardey"] = TRAVERSEES_BARDEY
			_racheter(jeu, "bardey", manque)],
		["Renoncer", func(): jeu.port.annoncer("Cowasjee Dinshaw reviendra vous voir à Aden.")],
	]
	_montrer(jeu, r)


static func _racheter(jeu: Node, comment: String, prete: int) -> void:
	jeu.quete["rachat_prix"] = prix(jeu)
	jeu.thalers = int(jeu.thalers) + prete - prix(jeu)
	# Les affaires réglées avant le rachat sont celles du palier ; les suivantes sont en plus
	var faites: Array = []
	for m in preload("res://scripts/carnet.gd").missions(jeu):
		if m[1] != "en_cours":
			faites.append(m[0])
	jeu.quete["du_palier"] = faites
	jeu.quete["rachat"] = comment
	jeu.maj_bourse()
	jeu.fini = true
	jeu._fin_apres_dialogues()


static func epilogue(jeu: Node) -> String:
	match jeu.quete.get("rachat", ""):
		"comptant":
			return "Cowasjee Dinshaw compte vos %d thalers et vous serre la main : « Le sambouk est à vous, nakhoda. Il ne doit rien à personne. »" % int(jeu.quete.get("rachat_prix", PRIX_SAMBOUK))
		"pret":
			return "Le sambouk est à vous. Vous devez %d thalers à Nusserwanjee, le changeur." % int(jeu.quete.get("dette", 0))
		"bardey":
			return "Le sambouk est à vous, et il porte les ballots de la maison Bardey : %d traversées promises, à ses prix." % int(jeu.quete.get("traversees_bardey", 0))
	return ""


static func _montrer(jeu: Node, r: Control) -> void:
	var couche := CanvasLayer.new()
	couche.layer = 12
	jeu.add_child(couche)
	couche.add_child(r)
	r.tree_exited.connect(couche.queue_free)
