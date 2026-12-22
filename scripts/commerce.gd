extends RefCounted
## « Le pari » : les prix glissent chaque jour, baissent quand on vend beaucoup d'un coup,
## et se remettent en quelques jours. Tous les chiffres sont dans Reglages.

var graine := 0
var saturation := {}   # port -> {"sacs": sacs vendus d'un coup, "jour": jour de la vente}
var majoration := {}   # port -> thalers en plus sur le prix du marchand (quête « La caravane retenue »)
var bonus := {}        # "port:sorte" -> [thalers en plus, jusqu'au jour] (rumeurs du palier 1)
var _humeurs := {}     # port:sorte -> tableau des humeurs du jour (-1 à 1)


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


func facteur(port: String, sorte: String, jour: float) -> float:
	return 1.0 + Reglages.VARIATION_PRIX * humeur(port, sorte, jour)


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
	c.majoration = majoration
	c.bonus = bonus
	return c
