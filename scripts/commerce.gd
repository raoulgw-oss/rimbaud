extends RefCounted
## « Le pari » : les prix glissent chaque jour, baissent quand on vend beaucoup d'un coup,
## et se remettent en quelques jours. Tous les chiffres sont dans Reglages.
## Règle acceptée par Gwendal (23 déc., « essayons les règles du commerce ») : les prix changent d'une
## partie à l'autre, et de temps en temps un arrivage ou une disette les secoue pendant six jours.
## Les marchands l'annoncent avant : qui les écoute y gagne, qui charge sa cale en aveugle peut perdre.

var graine := 0
var saturation := {}   # port -> {"sacs": sacs vendus d'un coup, "jour": jour de la vente}
var majoration := {}   # port -> thalers en plus sur le prix du marchand (quête « La caravane retenue »)
var bonus := {}        # "port:sorte" -> [thalers en plus, jusqu'au jour] (rumeurs du palier 1)
var _humeurs := {}     # port:sorte -> tableau des humeurs du jour (-1 à 1)
var _secousses := {}   # port:sorte -> [{"debut": jour, "sens": -1 arrivage, 1 disette}]


func _init(g: int = 1880) -> void:
	graine = g


func humeur(port: String, sorte: String, jour: float) -> float:
	## Une marche au hasard, toujours la même pour une partie donnée : -1 (bas) à 1 (haut)
	var cle := port + ":" + sorte
	if not _humeurs.has(cle):
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(cle) + graine
		var h: Array[float] = []
		var v := rng.randf_range(-0.5, 0.5)
		for d in 400:
			v = clampf(v * 0.55 + rng.randf_range(-0.8, 0.8), -1.0, 1.0)
			h.append(v)
		_humeurs[cle] = h
	var tab: Array = _humeurs[cle]
	return tab[clampi(int(jour), 0, tab.size() - 1)]


func secousses(port: String, sorte: String) -> Array:
	## Les arrivages et les disettes de la saison, tirés une fois pour toutes au début de la partie
	var cle := port + ":" + sorte
	if not _secousses.has(cle):
		var rng := RandomNumberGenerator.new()
		rng.seed = hash("secousse:" + cle) + graine
		var l: Array = []
		var d := rng.randi_range(4, 12)   # jamais les tout premiers jours : on a le temps de l'entendre dire
		while d < 390:
			l.append({"debut": d, "sens": -1 if rng.randf() < 0.6 else 1})
			d += Reglages.DUREE_SECOUSSE + rng.randi_range(3, 10)
		_secousses[cle] = l
	return _secousses[cle]


func _secousse(port: String, sorte: String, jour: float) -> float:
	for e in secousses(port, sorte):
		if int(jour) >= e.debut and int(jour) < e.debut + Reglages.DUREE_SECOUSSE:
			if e.sens > 0:
				return Reglages.DISETTE
			return Reglages.ARRIVAGE_CHEZ_LUI if sorte == Reglages.MARCHES[port].vend else Reglages.ARRIVAGE_AILLEURS
	return 1.0


func facteur(port: String, sorte: String, jour: float) -> float:
	return (1.0 + Reglages.VARIATION_PRIX * humeur(port, sorte, jour)) * _secousse(port, sorte, jour)


func bruits(port: String, jour: float) -> Array:
	## Ce que le marchand de ce port sait des autres : [{"cle", "texte", "fin"}], le plus proche d'abord.
	## Il voit partir les bateaux chargés de sa marchandise, et il guette celle qu'il achète.
	var m: Dictionary = Reglages.MARCHES[port]
	var l: Array = []
	for autre in Reglages.MARCHES:
		if autre == port:
			continue
		var sortes: Array = []
		if Reglages.prix_achat_de(autre, m.vend) > 0:
			sortes.append(m.vend)
		if Reglages.MARCHES[autre].vend in Reglages.sortes_achetees(port):
			sortes.append(Reglages.MARCHES[autre].vend)
		for sorte in sortes:
			for e in secousses(autre, sorte):
				if jour >= e.debut - Reglages.ANNONCE_SECOUSSE and jour < e.debut + Reglages.DUREE_SECOUSSE - 1:
					l.append({"cle": "%s:%s:%d" % [autre, sorte, e.debut], "debut": e.debut,
						"fin": e.debut + Reglages.DUREE_SECOUSSE, "texte": _bruit(autre, sorte, e, jour)})
	l.sort_custom(func(a, b): return absf(a.debut - jour) < absf(b.debut - jour))
	return l


func _bruit(ou: String, sorte: String, e: Dictionary, jour: float) -> String:
	var lui := String(Reglages.MARCHES[ou].marchand).get_slice(",", 0)
	var ville: String = Geo.PORTS[ou].nom
	var de := "de " + String(Reglages.MARCHANDISES[sorte])
	var debut := Reglages.date_de(e.debut)
	var fin := Reglages.date_de(e.debut + Reglages.DUREE_SECOUSSE)
	var a_venir: bool = jour < e.debut
	if sorte == Reglages.MARCHES[ou].vend:   # ce que %lui% vend : bon marché ou cher à l'achat
		if e.sens < 0:
			return ("Une grande caravane %s est attendue à %s vers le %s : %s vendra moins cher." % [de, ville, debut, lui]) if a_venir 				else "%s a trop %s, à %s : il brade jusqu'au %s." % [lui, de, ville, fin]
		return ("On va manquer %s à %s dès le %s : %s vendra plus cher." % [de, ville, debut, lui]) if a_venir 			else "On manque %s à %s : %s vend plus cher jusqu'au %s." % [de, ville, lui, fin]
	if e.sens < 0:
		return ("Deux boutres chargés %s sont partis pour %s. À partir du %s, %s paiera moitié moins." % [de, ville, debut, lui]) if a_venir 			else "%s croule sous les arrivages %s : %s paie moitié moins jusqu'au %s." % [ville, de, lui, fin]
	return ("Un vapeur doit charger à %s le %s et cherche partout du fret : %s paiera un tiers de plus le %s." % [ville, debut, lui, Reglages.unite(sorte) + " " + de]) if a_venir 		else "On manque %s à %s : %s paie un tiers de plus jusqu'au %s." % [de, ville, lui, fin]


func prix_vente(port: String, jour: float) -> int:
	## Ce que le marchand demande pour un sac de sa marchandise
	var m: Dictionary = Reglages.MARCHES[port]
	return maxi(1, maxi(1, roundi(m.prix_vente * facteur(port, m.vend, jour))) + int(majoration.get(port, 0)))


func _sacs_restants(port: String, jour: float) -> float:
	## Les sacs vendus d'un coup pèsent sur le prix, puis le marché les absorbe en 4 jours environ
	if not saturation.has(port):
		return 0.0
	var s: Dictionary = saturation[port]
	return s.sacs * maxf(0.0, 1.0 - (jour - s.jour) / Reglages.JOURS_POUR_REGAGNER)


func baisse(port: String, jour: float) -> int:
	## Thalers de moins parce qu'on lui a déjà vendu beaucoup de sacs
	return int(floor(_sacs_restants(port, jour) / Reglages.SACS_PAR_THALER_DE_BAISSE))


func prix_achat(port: String, jour: float, sorte := "") -> int:
	## Ce que le marchand paie pour le prochain sac qu'on lui vend (par défaut, sa sorte principale)
	if sorte == "":
		sorte = Reglages.MARCHES[port].achete
	var b: Array = bonus.get(port + ":" + sorte, [0, 0.0])
	var en_plus: int = int(b[0]) if jour < float(b[1]) else 0
	return maxi(1, roundi(Reglages.prix_achat_de(port, sorte) * facteur(port, sorte, jour)) - baisse(port, jour) + en_plus)


func vendu(port: String, jour: float, n: int) -> void:
	saturation[port] = {"sacs": _sacs_restants(port, jour) + n, "jour": jour}


func tendance(port: String, sorte: String, jour: float) -> int:
	## 1 en hausse, -1 en baisse, 0 normal
	var f := facteur(port, sorte, jour)
	return 1 if f > 1.07 else (-1 if f < 0.93 else 0)


func duplicate_etat() -> RefCounted:
	## Une copie pour calculer un prix total sans rien vendre
	var c = get_script().new(graine)
	c.saturation = saturation.duplicate(true)
	c._humeurs = _humeurs
	c._secousses = _secousses
	c.majoration = majoration
	c.bonus = bonus
	return c
