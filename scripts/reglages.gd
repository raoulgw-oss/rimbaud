class_name Reglages
## Tous les chiffres du jeu au même endroit, faciles à régler après les essais de Gwendal.

# --- Le temps ---
const SECONDES_PAR_JOUR := 30.0        # une journée de jeu dure 30 secondes
const TEMPS_RAPIDE := 8.0              # en mer, quand on barre soi-même, le temps file 8 fois plus vite
const TEMPS_PILOTE := 26.0             # Gwendal (21 déc.) : traversée choisie, l'écran file : retour ≈ 4 s à l'écran,
                                       # mais toujours 3 à 4 jours dans le jeu
const JOURS_AVANT_MOUSSON := 45        # le propriétaire reprend son sambouk le 15 décembre (45 jours : Gwendal veut pouvoir faire toutes les quêtes)
const DATE_DEPART := [1, 11, 1880]     # jour, mois, année du premier jour (décision de Gwendal : novembre 1880)

# --- Le vent ---
const VENT_DIRECTION := 80.0           # d'où vient le vent, en degrés (0 = nord, 90 = est)
const VENT_OSCILLATION := 12.0         # le vent tourne lentement de plus ou moins 12 degrés
const VENT_PERIODE_JOURS := 3.0        # en 3 jours environ

# --- Le boutre ---
const VITESSE_MAX := 25.5              # pixels de carte par seconde de jeu (×3 demandé par Gwendal pour la 0.5)
const ANGLE_FACE_AU_VENT := 40.0       # en dessous : le boutre s'arrête
const ANGLE_LENT := 70.0               # entre 40 et 70 : il avance lentement
const VITESSE_LENTE := 0.6             # part de la vitesse maximale à 70 degrés du vent
const VIRAGE_DEGRES_SECONDE := 90.0    # vitesse à laquelle la barre fait tourner le boutre
const PERTE_CHANGEMENT_BORD := 0.6     # vitesse gardée juste après un changement de bord
const REPRISE_PAR_SECONDE := 0.35      # vitesse regagnée chaque seconde après un changement de bord

# --- Les ports ---
const RAYON_ARRIVEE := 26.0            # distance (pixels) à laquelle on entre au port

static func vitesse_relative(angle_au_vent: float) -> float:
	## angle_au_vent : écart entre le cap et la direction d'où vient le vent (0 à 180).
	var a := absf(angle_au_vent)
	if a < ANGLE_FACE_AU_VENT:
		return 0.0
	if a < ANGLE_LENT:
		return lerpf(0.2, VITESSE_LENTE, (a - ANGLE_FACE_AU_VENT) / (ANGLE_LENT - ANGLE_FACE_AU_VENT))
	if a < 95.0:
		return lerpf(VITESSE_LENTE, 1.0, (a - ANGLE_LENT) / (95.0 - ANGLE_LENT))
	if a < 150.0:
		return 1.0
	return lerpf(1.0, 0.85, (a - 150.0) / 30.0)


static func zone(angle_au_vent: float) -> int:
	## 0 = face au vent, 1 = lent, 2 = il file
	var a := absf(angle_au_vent)
	if a < ANGLE_FACE_AU_VENT:
		return 0
	if a < ANGLE_LENT:
		return 1
	return 2


# --- Le commerce (version 0.5 : un marchand par port, une marchandise chacun) ---
const THALERS_DEPART := 100
const CALE := 20                       # sacs que le sambouk peut porter
const MARCHANDISES := {"dattes": "dattes", "cafe": "café", "sel": "sel", "peaux": "peaux"}
const ARTICLES := {"dattes": ["des dattes", "les dattes"], "cafe": ["du café", "le café"], "sel": ["du sel", "le sel"], "peaux": ["des peaux", "les peaux"]}
const MARCHES := {
	"aden": {"marchand": "Saïd, marchand de dattes", "portrait": "said", "mot": "« Des dattes d'Oman et de Bassora, les meilleures d'Aden. »", "vend": "dattes", "prix_vente": 3, "achete": "cafe", "prix_achat": 14,
		"aussi": {"peaux": 9}},   # les peaux de Berbera partent d'Aden vers Marseille et l'Amérique
	"zeila": {"marchand": "Abdi, marchand de café", "portrait": "abdi", "mot": "« Mon café descend de Harar, à dos de chameau. »", "vend": "cafe", "prix_vente": 8, "achete": "dattes", "prix_achat": 6,
		"aussi": {"sel": 5}},   # le sel part avec les caravanes de Harar
	# Tadjourah (0.8) : le sel du lac Assal ; on y manque de vivres, les dattes s'y vendent bien
	"tadjourah": {"marchand": "Houmed, marchand de sel", "portrait": "houmed", "mot": "« Le sel du lac Assal, blanc comme le lait. »", "vend": "sel", "prix_vente": 2, "achete": "dattes", "prix_achat": 7},
	# Berbera (nuit du 21 déc.) : la foire d'hiver, peaux de chèvre et de mouton de l'Ogaden
	"berbera": {"marchand": "Jama, marchand de peaux", "portrait": "jama", "mot": "« Des peaux de l'Ogaden, séchées au soleil de la foire. »", "vend": "peaux", "prix_vente": 4, "achete": "dattes", "prix_achat": 6,
		"aussi": {"sel": 4}},
}

# --- « Le pari » (validé par Gwendal le 2026-12-20) ---
const VARIATION_PRIX := 0.20           # chaque jour, le prix glisse de ±20 % autour du prix normal
const SACS_PAR_THALER_DE_BAISSE := 5   # le marchand paie 1 thaler de moins tous les 5 sacs vendus d'un coup
const JOURS_POUR_REGAGNER := 4.0       # le marché a tout absorbé en 4 jours environ
const FRAIS_PAR_JOUR := 2              # vivres et équipage, par jour de mer, payés à l'arrivée
const BUT_THALERS := 500               # le prix du sambouk
# Les secousses du marché (règle acceptée par Gwendal, 23 déc. 2026). Simulé sur 4 000 parties : une
# traversée sur trois perd de l'argent si l'on charge sa cale sans écouter les marchands.
const DUREE_SECOUSSE := 6              # jours
const ANNONCE_SECOUSSE := 5.0          # jours d'avance : le temps d'une traversée ou deux
const ARRIVAGE_AILLEURS := 0.5         # le marchand qui en achète paie moitié moins
const ARRIVAGE_CHEZ_LUI := 0.7         # celui qui en vend brade
const DISETTE := 1.35                  # un tiers plus cher, à l'achat comme à la vente
const MOIS := ["janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre"]
const JOURS_MOIS := [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]


static func liste(noms: Array) -> String:
	## « Zeila, Tadjourah et Berbera »
	if noms.size() < 2:
		return "" if noms.is_empty() else str(noms[0])
	return ", ".join(noms.slice(0, -1)) + " et " + str(noms[-1])


static func thalers(n: int) -> String:
	return "%d thaler%s" % [n, "s" if n > 1 else ""]


static func places(n: int) -> String:
	## « n'a plus de place libre », « n'a qu'une place libre », « n'a que 5 places libres »
	return "n'a plus de place libre" if n <= 0 else ("n'a qu'une place libre" if n == 1 else "n'a que %d places libres" % n)


static func date_de(jour: float, annee := false) -> String:
	## « 12 novembre » (jour 0 : le 1er novembre 1880)
	var j: int = DATE_DEPART[0] + int(jour)
	var m: int = DATE_DEPART[1] - 1
	var a: int = DATE_DEPART[2]
	while j > JOURS_MOIS[m]:
		j -= JOURS_MOIS[m]
		m += 1
		if m >= 12:
			m = 0
			a += 1
	return "%s %s" % ["1er" if j == 1 else str(j), MOIS[m]] + (" %d" % a if annee else "")


static func unite(sorte: String, n: int = 1) -> String:
	## Les peaux se vendent en ballots, le reste en sacs
	var u := "ballot" if sorte == "peaux" else "sac"
	return u + ("s" if n > 1 else "")


static func prix_achat_de(port: String, sorte: String) -> int:
	## Le prix normal que le marchand de ce port paie pour un sac de cette sorte (0 s'il n'en veut pas)
	var m: Dictionary = MARCHES[port]
	if sorte == m.achete:
		return m.prix_achat
	return int(m.get("aussi", {}).get(sorte, 0))


static func sortes_achetees(port: String) -> Array:
	var m: Dictionary = MARCHES[port]
	return [m.achete] + m.get("aussi", {}).keys()
