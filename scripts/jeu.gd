extends Node
## Rimbaud : capitaine de boutre dans le golfe d'Aden en 1880. Commercer entre les ports,
## suivre les missions, réunir 500 thalers pour racheter le sambouk avant le 15 décembre.

const Carte := preload("res://scripts/carte.gd")
const Port := preload("res://scripts/port.gd")
const Commerce := preload("res://scripts/commerce.gd")
const Depannage := preload("res://scripts/depannage.gd")
const Fin := preload("res://scripts/fin.gd")
const Quete := preload("res://scripts/quete_bardey.gd")
const Palier := preload("res://scripts/palier.gd")
const Carnet := preload("res://scripts/carnet.gd")
const MenuEssai := preload("res://scripts/menu_essai.gd")

var temps_jeu := 0.0          # secondes de jeu passées en mer
var thalers := Reglages.THALERS_DEPART
var cale := {}
var cout_achat := {}          # ce qu'a coûté la marchandise en cale
var visites := {"aden": 0}    # dernier jour de passage dans chaque port
var commerce := Commerce.new()
var prix_vus := {}            # port -> {"vend": prix, "achete": prix, "jour": jour}
var jour_depart := 0.0        # jour où l'on a quitté le dernier port
var voyage := {"recette": 0, "sacs": 0, "cout": 0, "frais": 0, "jours": 0.0, "sorte": ""}
var meilleur_voyage := -999999
var numero_voyage := 0
var fini := false
var quete := {"etat": "rumeur", "caravane": ""}   # Le commis de Bardey : rumeur, offre, a_bord, faite, refusee, manquee
var but_barre: Control
var bourse_panel: PanelContainer
var _tableau_reduit := false
var _texte_bourse_avant := ""
var bourse_label: Label
var bourse_cale: Label
var temps_rapide := false
var lieu := "aden"
var ecran: Node = null
var port: Node2D
var carte: Node2D
var poursuite_a_lancer := false   # Tolosa caché à bord : le boutre de Tadjourah nous suivra
var voile: ColorRect
var voile_titre: Label
var voile_barre: ColorRect   # avancement de la préparation d'un port 3D
var prechauffe: Node   # prépare le port 3D suivant pendant la traversée
var date_label: Label
var mousson_label: Label
var compteur: Label
var compteur_visible := true    # mesure de fluidité en haut à gauche (F3 pour la cacher)
var fluidite := {"fenetre": 0.0, "images": 0, "attente": 3.0, "seance": 999, "record": 999, "ou": "", "quand": ""}
const FICHIER_FLUIDITE := "user://fluidite.cfg"
var temps_images: Array[float] = []

# Mesures de fluidité par écran (pour l'essai automatique)
var mesures := {}
var facteur_test := 0.0


func sacs() -> int:
	var n := 0
	for k in cale:
		n += cale[k]
	return n


func cale_max() -> int:
	## Les ballots de Bardey prennent la place de 5 sacs pendant la quête
	return Reglages.CALE - (5 if quete.etat == "a_bord" else 0) - Quete.fret(self) - Depannage.fret(self) - Palier.fret(self)


func frais_en_cours() -> int:
	## Vivres et équipage : 2 thalers par jour de mer commencé
	return int(ceil(maxf(jour() - jour_depart, 0.0) - 0.0001)) * Reglages.FRAIS_PAR_JOUR


var frais_du := 0
var _paroles_vues := -1
var _consigne_vue := ""
var _consigne_ms := 0
var _rappels := 0


func _maj_consigne() -> void:
	## Une seule ligne « À faire » (Gwendal, 0.14.8) : la jauge du palier dit déjà les paroles.
	if mousson_label == null:
		return
	var c := Carnet.consigne(self)
	_ecrire_consigne(c)
	if c != _consigne_vue:
		_consigne_vue = c
		_consigne_ms = Time.get_ticks_msec()
		_rappels = 0
		# Gwendal (0.14.9) : savoir tout de suite qui aller voir ensuite
		if _paroles_vues >= 0 and c != "" and ecran == port and Palier.nombre(self) == _paroles_vues and not _parole_en_attente:
			_montrer_consigne()
	var n := Palier.nombre(self)
	if _paroles_vues >= 0 and n > _paroles_vues and not Palier.franchi(self) and n <= Palier.PAROLES_VOULUES:
		# Gwendal (0.14.10) : une seule consigne à la fois. « Ensuite » se calcule une fois la
		# scène finie et la mission suivante ouverte (ex. la caravane retenue à Zeila).
		_parole_en_attente = true
		get_tree().create_timer(0.8).timeout.connect(func():
			_parole_en_attente = false
			var suite := Carnet.consigne(self)
			_consigne_vue = suite
			_ecrire_consigne(suite)
			var mot := "Parole tenue (%d / %d)." % [mini(Palier.nombre(self), Palier.PAROLES_VOULUES), Palier.PAROLES_VOULUES]
			if ecran == port:
				port.annoncer(mot)
				_montrer_consigne()
			else:
				Journal.noter(mot))
	_paroles_vues = n


func _montrer_consigne() -> void:
	## La consigne n'est écrite qu'à un seul endroit (revue, 53 et 54 : la même phrase trois fois à
	## l'écran) : au lieu de la répéter, sa ligne s'éclaire trois fois.
	if not (mousson_label and mousson_label.is_visible_in_tree()):
		return
	Journal.noter("Consigne montrée : " + mousson_label.text.replace("\n", " · "))
	if _eclat and _eclat.is_valid():
		_eclat.kill()
	_eclat = create_tween()
	for i in 3:
		_eclat.tween_property(mousson_label, "modulate", Color(1.45, 1.2, 0.62), 0.35).set_trans(Tween.TRANS_SINE)
		_eclat.tween_property(mousson_label, "modulate", Color.WHITE, 0.6).set_trans(Tween.TRANS_SINE)


var _eclat: Tween


func _ecrire_consigne(c: String) -> void:
	var aussi := Carnet.aussi(self)
	# Rien d'ouvert : la jauge dit déjà où en est le palier, on ne le répète pas (photos 9 et 10)
	var libre := "Commerce libre : achetez et vendez d'un port à l'autre" if Palier.franchi(self) else Palier.ligne(self)
	mousson_label.text = (Carnet.titre(self, c) + c if c != "" else libre) \
		+ ("" if aussi == "" else "\n" + Carnet.titre(self, aussi).replace("À faire", "Aussi") + aussi)
	# Une phrase longue passe à la ligne : le tableau ne couvre jamais plus de la moitié de l'écran
	mousson_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	mousson_label.custom_minimum_size.x = 0
	if mousson_label.get_minimum_size().x > LARGEUR_CONSIGNE:
		mousson_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		mousson_label.custom_minimum_size.x = LARGEUR_CONSIGNE
	if bourse_panel:
		bourse_panel.reset_size.call_deferred()


const LARGEUR_CONSIGNE := 500.0
var _parole_en_attente := false


func _annoncer_ici(id: String) -> void:
	## Gwendal (0.14.10, le 17 novembre à Aden) : à l'arrivée dans le port où attend la
	## prochaine rencontre, on le redit une fois, quand le voile est levé.
	var c := Carnet.consigne_ici(self, id)
	if c == "":
		return
	get_tree().create_timer(4.0).timeout.connect(func():
		if lieu == id and ecran == port and not fini and Carnet.consigne_ici(self, id) == c:
			_montrer_consigne())


func _payer_equipage() -> void:
	## La solde en retard se prend sur le premier argent qui rentre
	var gagne := thalers - _thalers_vus
	_thalers_vus = thalers
	if frais_du <= 0 or gagne <= 0 or ecran != port:
		return
	var v := mini(frais_du, gagne)
	frais_du -= v
	thalers -= v
	_thalers_vus = thalers
	voyage.frais += v
	if port:
		port.annoncer("L'équipage prend sa solde en retard : −%d thalers%s." % [v, "" if frais_du == 0 else ", encore %d à payer" % frais_du])


var _thalers_vus := 0


func maj_bourse() -> void:
	_payer_equipage()
	_maj_consigne()
	bourse_label.text = "%d thalers" % thalers
	var parts := []
	for k in Reglages.MARCHANDISES:
		if cale.get(k, 0) > 0:
			parts.append("%d %s" % [cale.get(k, 0), Reglages.MARCHANDISES[k]])
	var moutons: int = int(quete.get("moutons", 0)) if quete.get("foire", "") == "a_bord" else 0
	if moutons > 0:
		parts.append("%d moutons" % moutons)
	bourse_cale.text = "Cale %d / %d : %s" % [sacs() + moutons, cale_max() + moutons, ", ".join(parts) if parts.size() > 0 else "vide"]
	if quete.etat == "a_bord":
		bourse_cale.text += "\nÀ bord : Rimbaud, Righas et 5 ballots de Bardey"
	var mission := Quete.ligne_bourse(self)
	if mission != "":
		bourse_cale.text += "\n" + mission
	var confies := Depannage.fret(self)
	if confies > 0:
		bourse_cale.text += "\nÀ bord : dix sacs confiés par %s" % Depannage.nom(Depannage.confie(self).de)
	if Palier.fret(self) > 0:
		bourse_cale.text += "\nÀ bord : %d ballots de Bardey, encore %d traversée%s" % [Palier.fret(self), int(quete.traversees_bardey), "s" if int(quete.traversees_bardey) > 1 else ""]
	if ecran == carte:
		bourse_cale.text += "\nVivres à payer à l'arrivée : %d thalers" % (frais_en_cours() + frais_du)
	elif frais_du > 0:
		bourse_cale.text += "\nSolde due à l'équipage : %d thalers" % frais_du
	if but_barre:
		but_barre.queue_redraw()
	if bourse_panel and bourse_cale.text != _texte_bourse_avant:
		_texte_bourse_avant = bourse_cale.text
		bourse_panel.reset_size.call_deferred()   # le tableau grandit ou rétrécit avec ses lignes


func retenir_bruit(b: Dictionary, port_id: String) -> void:
	## Ce qu'un marchand nous a dit : gardé dans « Les marchés du golfe » jusqu'à ce que ce soit passé
	if not quete.has("bruits"):
		quete["bruits"] = {}
	if not quete.bruits.has(b.cle):
		Journal.noter("Bruit du marché : %s" % b.texte)
	quete.bruits[b.cle] = {"texte": b.texte, "fin": b.fin, "qui": Depannage.nom(port_id), "jour": jour()}


func bruits_retenus() -> Array:
	var l: Array = []
	for cle in quete.get("bruits", {}):
		if jour() < float(quete.bruits[cle].fin):
			l.append(quete.bruits[cle])
	l.sort_custom(func(a, b): return a.jour > b.jour)
	return l


func noter_prix(id: String) -> void:
	prix_vus[id] = {"vend": commerce.prix_vente(id, jour()), "achete": commerce.prix_achat(id, jour()), "jour": jour()}


func verifier_but() -> void:
	## Victoire dès 500 thalers ; échec doux si l'on reprend la mer après la renverse
	# Palier 1 (22 déc.) : le rachat passe par Cowasjee Dinshaw, à Aden, après trois paroles tenues
	# (palier.gd). L'ancienne offre « 500 thalers » ne s'ouvre plus.
	return
	if fini:
		return
	# 500 thalers : on peut racheter le sambouk, mais la saison ne s'arrête pas d'office
	# (Gwendal : pouvoir finir les quêtes). On le propose une fois ; sinon, bilan au 15 décembre.
	if thalers >= Reglages.BUT_THALERS and not quete.get("but_propose", false):
		quete["but_propose"] = true
		_proposer_rachat()


func _proposer_rachat() -> void:
	await get_tree().process_frame
	while _dialogue_ouvert():
		await get_tree().create_timer(0.25).timeout
	var r := preload("res://scripts/rencontre.gd").new()
	r.portrait_chemin = "res://art/navires/sambouk.png"
	r.titre = "%d thalers : le sambouk peut être à vous" % thalers
	r.texte = "Vous avez de quoi racheter le sambouk à son propriétaire.\n\nVous pouvez le faire tout de suite, ou continuer la saison jusqu'au 15 décembre pour finir vos missions et grossir la bourse. Le bilan se fera alors à cette date, et le sambouk sera à vous si vous avez encore %d thalers." % Reglages.BUT_THALERS
	r.choix = [
		["Racheter le sambouk", func():
			fini = true
			_fin_apres_dialogues()],
		["Continuer la saison", func():
			if port:
				port.annoncer("La saison continue : bilan le 15 décembre.")],
	]
	var couche := CanvasLayer.new()
	couche.layer = 12
	add_child(couche)
	couche.add_child(r)
	r.tree_exited.connect(couche.queue_free)


func _fin_apres_dialogues() -> void:
	# Le dernier échange se termine d'abord (#61) : le bilan attend que la scène ouverte soit fermée
	await get_tree().process_frame
	while _dialogue_ouvert():
		await get_tree().create_timer(0.25).timeout
	await get_tree().create_timer(0.6).timeout
	if not _dialogue_ouvert():
		_fin(true)
	else:
		_fin_apres_dialogues()


func _dialogue_ouvert(sauf_bandeaux := false) -> bool:
	for c in get_children():
		if c is CanvasLayer and c.layer == 12 and not c.is_queued_for_deletion():
			if sauf_bandeaux and c.get_child_count() > 0 and c.get_child(0).get("marche_libre") == true:
				continue
			return true
	return false


func carnet_ouvert() -> bool:
	return is_instance_valid(_carnet) and not _carnet.is_queued_for_deletion()


func _fin(victoire: bool) -> void:
	# On ferme ce qui est ouvert (scènes de quête, échoppe) : la fin se lit seule
	for c in get_children():
		if c is CanvasLayer and c.layer == 12:
			c.queue_free()
	if port and port.etal and port.etal.visible:
		port.etal.visible = false
	Journal.noter("Fin de la partie (%s) : %s" % ["sambouk racheté" if victoire else "saison perdue", Palier.epilogue(self)])
	var f := Fin.new()
	f.jeu = self
	f.victoire = victoire
	var couche := CanvasLayer.new()
	couche.layer = 15
	add_child(couche)
	couche.add_child(f)


func _curseurs() -> void:
	# Curseurs peints par Codex, s'ils sont livrés (art/curseurs/). Sinon, ceux du système.
	var formes := {"doigt": Input.CURSOR_POINTING_HAND, "compas": Input.CURSOR_CROSS, "fleche": Input.CURSOR_ARROW}
	for nom in formes:
		var chemin := "res://art/curseurs/%s.png" % nom
		if ResourceLoader.exists(chemin):
			var tex: Texture2D = load(chemin)
			var pointe := Vector2(6, 2) if nom != "compas" else tex.get_size() * 0.5
			Input.set_custom_mouse_cursor(tex, formes[nom], pointe)


var essai_sans_3d := false   # les essais de commerce restent sur la rade


func _ready() -> void:
	_curseurs()
	Port.Port3D.preparer_scripts()
	# Gwendal (21 déc., 18 h 16) : « un peu long à charger ». Le port de départ en 3D se charge
	# en arrière-plan dès le début de la partie : à l'arrivée, il est déjà prêt.
	lieu = MenuEssai.port_de_depart()   # Aden, sauf un moment choisi dans le menu de test (F2)
	if Port.Port3D.existe(lieu) and not Port.Port3D.en_memoire(lieu):
		Port.Port3D.lacher()
		ResourceLoader.load_threaded_request(Port.Port3D.chemin_scene(lieu), "PackedScene", true)
	port = Port.new()
	port.jeu = self
	port.depart.connect(_on_depart)
	carte = Carte.new()
	carte.jeu = self
	carte.arrivee.connect(_on_arrivee)
	carte.intercepte.connect(func(): Quete.Fugitif.intercepte(self))
	_interface()
	# Les prix changent d'une partie à l'autre ; les essais et le menu de test gardent toujours les mêmes
	if MenuEssai.choisi == "" and not Port.Port3D.essai_auto and OS.get_environment("GRAINE") == "":
		commerce = Commerce.new(randi() % 1000000)
	MenuEssai.placer(self)
	noter_prix(lieu)
	port.construire(lieu)
	_montrer(port)
	essai_sans_3d = "--essai" in OS.get_cmdline_user_args()
	prechauffe = preload("res://scripts/prechauffe.gd").new()
	prechauffe.jeu = self
	add_child(prechauffe)
	# Début de partie (Gwendal, 22 déc. 23 h 14 : « essayons tes préconisations ») : qui l'on est,
	# ce que l'on veut, en une phrase de 5 secondes ; la ligne « À faire » prend le relais.
	# Gwendal (0.14.11) : « message de départ trop haut ». Entre le bandeau du haut et le turban.
	if not essai_sans_3d and not Port.Port3D.essai_auto and jour() == 0.0:
		get_tree().create_timer(2.5).timeout.connect(func():
			while voile.color.a > 0.05:
				await get_tree().process_frame   # le port se prépare encore derrière le voile
			if not fini and ecran == port:
				port.annoncer("Vous êtes capitaine de ce sambouk, mais il appartient à Cowasjee Dinshaw.\nGagnez 500 thalers et sa confiance, et il sera à vous.",
					HAUT_OUVERTURE, 22))
	# Journal de partie : dans le jeu livré (ou RIMBAUD_JOURNAL=1 pour l'essayer)
	if (OS.has_feature("template") and not essai_sans_3d) or OS.get_environment("RIMBAUD_JOURNAL") == "1":
		var j := Journal.new()
		j.jeu = self
		add_child(j)
	var menu := MenuEssai.new()
	menu.jeu = self
	add_child(menu)
	if Port.Port3D.existe(lieu) and not essai_sans_3d:
		# Le nom du port et la date pendant qu'il se prépare, plutôt qu'une image figée
		voile.color.a = 1.0
		voile_titre.text = String(Geo.PORTS[lieu].nom).to_upper() + "\n\n" + date_texte()
		_ouvrir_premier_port()
	_maj_date()
	maj_bourse()
	_essais()


func _ouvrir_premier_port() -> void:
	# Deux images d'abord : le nom du port est à l'écran avant le chargement, qui bloque un moment
	if not Port.Port3D.essai_auto:
		for i in 2:
			await RenderingServer.frame_post_draw
	port.descendre_a_terre(true)
	_lever_voile()


# ---------- Le temps et le vent ----------

func jour() -> float:
	return temps_jeu / Reglages.SECONDES_PAR_JOUR


func vent() -> float:
	return Reglages.VENT_DIRECTION + Reglages.VENT_OSCILLATION * sin(TAU * jour() / Reglages.VENT_PERIODE_JOURS)


func facteur_temps() -> float:
	if facteur_test > 0.0:
		return facteur_test
	# Gwendal : on navigue toujours en vitesse rapide ; quand le pilote mène le boutre
	# vers un port, l'écran file encore plus (le temps du jeu, lui, reste le même)
	if carte and not carte.poursuite.is_empty() and not carte.poursuite.fin:
		return Reglages.TEMPS_RAPIDE   # pendant la poursuite, on prend le temps de la voir venir
	if carte and carte.autopilote_dest != "":
		return Reglages.TEMPS_PILOTE
	return Reglages.TEMPS_RAPIDE


func date_texte() -> String:
	return Reglages.date_de(jour(), true)


## Ce qui vient d'arriver sans nous (une mission dont la date est passée) : dit une seule fois, sur
## la carte ou au port. Avant, la mission s'effaçait du tableau sans un mot (revue, défaut 7).
var _nouvelles: Array = []


func nouvelle(titre: String, texte: String, portrait := "") -> void:
	_nouvelles.append([titre, texte, portrait])


func _dire_nouvelles() -> void:
	if _nouvelles.is_empty() or fini or _dialogue_ouvert():
		return
	if ecran == carte:
		if carte == null or is_instance_valid(carte.avis_panel):
			return
		var n: Array = _nouvelles.pop_front()
		Journal.noter("Nouvelle : %s. %s" % [n[0], n[1]])
		_avis_ouvert = ""
		carte.avis(n[0], n[1], n[2])
	elif ecran == port and port != null and voile.color.a < 0.1:
		var n: Array = _nouvelles.pop_front()
		port.annoncer("%s : %s" % [n[0], n[1]])


var _avis_ouvert := ""   # l'avis affiché sur la carte (sa clé), pour le retirer dès qu'il n'est plus vrai


func _avis_quetes() -> void:
	## Prévenir sur la carte quand une quête s'ouvre (Gwendal) ; le port où elle attend brille
	if ecran != carte or carte == null:
		return
	var j := jour()
	var avis := [
		["offre_annoncee", quete.etat == "offre", "aden", "Une nouvelle d'Aden",
			"Les bateaux qui passent le disent : la maison Bardey cherche un boutre pour mener deux commis à Zeila, avec des ballots pour la caravane de Harar. Un certain Rimbaud est du voyage. Passez à l'agence, sur le quai d'Aden, avant le 27 novembre.",
			Quete.PORTRAIT],
		["foire_annoncee", Quete.Foire.etat(self) == "" and j < Quete.Foire.FIN_OFFRE, "aden", "La foire de Berbera",
			"Un commis parsi cherchait un nakhoda sur le quai d'Aden : la garnison anglaise veut dix moutons de la foire de Berbera, le 9 novembre au plus tard. Retournez à Aden pour lui parler.",
			Quete.Foire.PORTRAIT_COMMIS],
		["fugitif_annonce", Quete.Fugitif.jouable(self) and Quete.Fugitif.etat(self) == "" and j >= Quete.Fugitif.JOUR_MIN and quete.etat != "a_bord", "tadjourah", "Une rumeur de Tadjourah",
			"On murmure dans les ports qu'un homme cherche un boutre, à Tadjourah, pour s'enfuir de nuit. Le risque est grand. Allez mouiller à Tadjourah pour en savoir plus.",
			Quete.Fugitif.PORTRAIT_TOLOSA],
	]
	var signale := ""
	for a in avis:
		if not a[1]:
			# On vient de refuser, ou d'accepter : l'avis resté ouvert ne dit plus vrai
			if _avis_ouvert == a[0]:
				_avis_ouvert = ""
				if is_instance_valid(carte.avis_panel):
					carte.avis_panel.queue_free()
			continue
		if signale == "":
			signale = a[2]
		if not quete.get(a[0], false) and not is_instance_valid(carte.avis_panel):
			quete[a[0]] = true
			_avis_ouvert = a[0]
			carte.avis(a[3], a[4], a[5], a[2])
	carte.port_signale = signale


func _maj_date() -> void:
	Quete.maj(self)
	_avis_quetes()
	date_label.text = "Jour %d · %s" % [int(jour()) + 1, date_texte()]
	Palier.maj(self)
	_maj_consigne()
	# À terre, dans le port en 3D : un tableau réduit (date, bourse, cale), pour voir le port.
	var a_terre: bool = port != null and ecran == port and port.a_terre()
	if a_terre != _tableau_reduit:
		_tableau_reduit = a_terre
		mousson_label.visible = true   # la consigne « À faire » reste visible à pied
		but_barre.visible = not a_terre
		bourse_panel.modulate.a = 0.92 if a_terre else 1.0
		bourse_panel.reset_size.call_deferred()


# ---------- Écrans ----------

func _montrer(n: Node) -> void:
	if ecran != null and ecran.get_parent() == self:
		remove_child(ecran)
	ecran = n
	add_child(n)
	move_child(n, 0)


func _fondu(apres: Callable) -> void:
	var tw := create_tween()
	tw.tween_property(voile, "color:a", 1.0, 0.45)
	tw.tween_callback(func():
		apres.call()
		_lever_voile())


func couper(pendant: Callable) -> void:
	## Un fondu court, comme une coupe de cinéma : ce qui doit changer de place change dans le noir
	if voile.color.a > 0.05:
		pendant.call()
		return
	var tw := create_tween()
	tw.tween_property(voile, "color:a", 1.0, 0.3)
	tw.tween_callback(pendant)
	tw.tween_interval(0.25)
	tw.tween_property(voile, "color:a", 0.0, 0.4)


func _lever_voile() -> void:
	## Gwendal (0.14.8) : à l'arrivée dans un port en 3D, les premières images sont lentes.
	## Le voile reste fermé jusqu'à ce qu'elles soient dessinées : pas d'image figée à moitié.
	if port and ecran == port and port.quai_couche and port.quai_couche.scene:
		await _preparer_vue(port.quai_couche)
		voile_barre.visible = false
	for i in 3:
		await RenderingServer.frame_post_draw
	var tw := create_tween()
	tw.tween_property(voile, "color:a", 0.0, 0.55)
	tw.tween_callback(func(): voile_titre.text = "")


func _preparer_vue(p3d: Node) -> void:
	## Tout le port est dessiné une fois derrière le voile (preparation.gd) : plus d'arrêt en marchant
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var t0 := Time.get_ticks_msec()
	var prep := preload("res://scripts/preparation.gd").new()
	var mode := p3d.process_mode
	p3d.process_mode = Node.PROCESS_MODE_DISABLED
	prep.commencer(p3d.scene, cam, lieu)
	while true:
		var fini_ := prep.etape()
		_avancement(1.0 if fini_ else float(prep.fait) / maxf(prep.total, 1))
		await RenderingServer.frame_post_draw
		if not is_instance_valid(p3d):
			return
		if fini_:
			break
	prep.finir()
	p3d.process_mode = mode
	_avancement(-1.0)
	Journal.noter("Préparation de la vue 3D (%s) : %d objets, %d sortes de matières dont %d nouvelles, en %.1f s, image la plus longue %.1f s." % [lieu.capitalize(), prep.total, prep.matieres(), prep.neuves, (Time.get_ticks_msec() - t0) / 1000.0, prep.plus_longue / 1000.0])


func _avancement(part: float) -> void:
	## La barre de préparation, sous le nom du port. Moins de 0 : on la retire.
	if part < 0.0:
		voile_barre.visible = false
		return
	voile_barre.visible = true
	(voile_barre.get_child(0) as ColorRect).size.x = voile_barre.size.x * clampf(part, 0.0, 1.0)


func _on_depart() -> void:
	# Palier 1 (22 déc.) : plus de fin au 15 décembre ; seules les affaires ont leurs dates
	jour_depart = jour()
	_fondu(func():
		if port.a_terre():
			port.remonter_a_bord()   # on quitte le port en 3D
		_montrer(carte)
		carte.partir_de(lieu)
		var mot := Quete.au_depart(self)
		if poursuite_a_lancer:
			# Tolosa caché à bord : une voile quitte Tadjourah derrière nous
			poursuite_a_lancer = false
			carte.lancer_poursuite()
			mot = "Tolosa est caché dans la cale. Une voile quitte Tadjourah derrière nous : à Aden, vite !"
		if mot != "":
			# Gwendal (18 h 32) : un message de l'histoire sur la carte prend le bandeau bleu
			carte.avis("En mer", mot, ""))


func _on_arrivee(id: String) -> void:
	prechauffe.arreter(id)
	lieu = id
	voile_titre.text = String(Geo.PORTS[id].nom).to_upper() + "\n\n" + date_texte()
	visites[id] = jour()
	Palier.appliquer_confiance(self)   # les prix tiennent compte des paroles tenues ou trahies
	noter_prix(id)
	# On paie les vivres et l'équipage de la traversée
	var jours_mer := jour() - jour_depart
	var solde := frais_du + frais_en_cours()   # avec les traversées restées sans solde
	var frais := mini(solde, thalers)
	frais_du = solde - frais
	Palier.traversee_bardey(self, id)
	thalers -= frais
	voyage.frais += frais
	voyage.jours += jours_mer
	_fondu(func():
		port.construire(id)
		_montrer(port)
		# Un port en vraie 3D (règle 14) : on y arrive directement, depuis la mer
		if Port.Port3D.existe(id) and not essai_sans_3d:
			port.descendre_a_terre(true)
		maj_bourse()
		var du := frais_du
		if frais > 0 or du == 0:
			port.annoncer("Vivres et équipage : −%d thalers pour %s de mer." % [frais, texte_jours(jours_mer)])
		else:
			# Gwendal (0.14.10) : plus de « −0 thalers » quand la bourse est vide
			port.annoncer("Bourse vide : l'équipage attend sa solde, %d thalers. Il la prendra sur votre prochaine vente." % du)
		Quete.maj(self)
		_annoncer_ici(id))   # à Zeila, la quête se termine quand le sambouk a mouillé (port.gd)


func rentrer_au_port(id: String) -> void:
	## On vient de quitter ce port et on y rentre (Gwendal, 0.14.8) : pas de frais, pas de prix
	## relevés à nouveau, pas de scène d'arrivée rejouée.
	prechauffe.arreter()
	lieu = id
	voile_titre.text = String(Geo.PORTS[id].nom).to_upper() + "\n\n" + date_texte()
	Journal.noter("Retour au port qu'on vient de quitter.")
	_fondu(func():
		# Gwendal (0.14.9) : la foire de Berbera ne revenait pas en rentrant. Les rencontres d'une
		# mission en cours se rouvrent ; chacune est gardée par l'état de sa mission (rien ne se rejoue).
		port.construire(id)
		_montrer(port)
		if Port.Port3D.existe(id) and not essai_sans_3d:
			port.descendre_a_terre(false)
		maj_bourse()
		Quete.maj(self))


static func texte_jours(j: float) -> String:
	if j < 1.0:
		return "moins d'un jour"
	var s := ("%.1f" % j).replace(".", ",").replace(",0", "")
	return s + " jour" + ("s" if j >= 2.0 else "")


func _rappel_consigne() -> void:
	## Un rappel court si l'on tourne une minute sans rencontrer personne (3 fois au plus)
	# Gwendal : « garder de la liberté ». Le rappel ne sert qu'à la première mission, et se tait
	# dès qu'on parle à quelqu'un ou qu'on commerce (Rencontre.derniere_ms).
	if _consigne_vue == "" or ecran != port or _rappels >= 3 or fini or Palier.nombre(self) > 0:
		return
	if port.etal and port.etal.visible:
		preload("res://scripts/rencontre.gd").derniere_ms = Time.get_ticks_msec()
		return
	var depuis := Time.get_ticks_msec() - maxi(_consigne_ms, preload("res://scripts/rencontre.gd").derniere_ms)
	if depuis > 60000 * (_rappels + 1):
		_rappels += 1
		_montrer_consigne()


func _process(delta: float) -> void:
	if Engine.get_process_frames() % 30 == 0:
		_rappel_consigne()
		_dire_nouvelles()
	voile_titre.modulate.a = voile.color.a if voile_titre.text != "" else 0.0
	compteur.visible = compteur_visible and voile.color.a < 0.5   # rien à mesurer pendant un chargement
	temps_images.append(delta)
	if temps_images.size() > 120:
		temps_images.pop_front()
	var nom := "port" if ecran == port else "carte"
	if facteur_test > 0.0 or mesures.has("_actif"):
		var m: Dictionary = mesures.get(nom, {"n": 0, "somme": 0.0, "pire": 0.0})
		if voile.color.a <= 0.0:
			m.n += 1
			m.somme += delta
			m.pire = maxf(m.pire, delta)
		mesures[nom] = m
	if ecran == carte:
		var dj := delta * facteur_temps()
		# À la sortie du port, le temps ne passe pas tant qu'on n'a pas choisi où aller
		var compte: bool = not carte.en_attente and not carte.en_pause and not carte.immobile()
		# Par petits pas, pour que le boutre ne saute pas par-dessus la côte quand le temps file
		var pas := maxi(1, ceili(dj / 0.12))
		for i in pas:
			if compte:
				temps_jeu += dj / pas
			carte.avancer(dj / pas, vent())
			if carte.arrive:
				break
		_maj_date()
		maj_bourse()
	_mesurer_fluidite()


# Mesure de fluidité : images par seconde, et le plus bas atteint (cette séance et
# depuis le début de l'élaboration, gardé dans user://fluidite.cfg).
var _image_us := 0   # le vrai temps : Godot plafonne delta, le compteur ne descendait jamais sous 7 images/s


func _mesurer_fluidite() -> void:
	var f := fluidite
	var us := Time.get_ticks_usec()
	f.fenetre += (us - _image_us) / 1000000.0 if _image_us > 0 else 0.0
	_image_us = us
	f.images += 1
	if f.fenetre < 1.0:
		return
	var ips := int(round(f.images / f.fenetre))
	f.fenetre = 0.0
	f.images = 0
	# On ne compte ni le démarrage, ni les fondus au noir, ni une fenêtre en arrière-plan
	if f.attente > 0.0:
		f.attente -= 1.0
	elif voile.color.a <= 0.0 and get_window().has_focus() and not mesures.has("_actif"):
		f.seance = mini(f.seance, ips)
		# Règle de Gwendal : jamais de perte de fluidité. Si l'image nette fait tomber le jeu
		# sous 45 images/s pendant 8 secondes, on passe tout seul en image légère (F4 pour revenir).
		if not image_legere and facteur_test <= 0.0 and not OS.has_feature("editor"):
			# Une scène qui bride elle-même ses images (le port 3D de Codex à 30 i/s) n'est pas « lente »
			var seuil := 45 if Engine.max_fps <= 0 or Engine.max_fps > 50 else Engine.max_fps - 4
			lentes = lentes + 1 if ips < seuil else 0
			if lentes >= 8:
				lentes = 0
				_appliquer_nettete(true)
		if ips < f.record:
			f.record = ips
			f.ou = _lieu_mesure()
			f.quand = Time.get_date_string_from_system()
			var c := ConfigFile.new()
			c.set_value("record", "images", f.record)
			c.set_value("record", "ou", f.ou)
			c.set_value("record", "quand", f.quand)
			c.save(FICHIER_FLUIDITE)
	if not compteur_visible:
		return
	var t := "%d images/s" % ips
	if f.seance < 999:
		t += "  ·  au plus bas %d" % f.seance
	if f.record < 999:
		t += "  ·  record bas %d (%s)" % [f.record, f.ou]
	compteur.text = t
	var couleur := Color(0.55, 1.0, 0.6)
	if ips < 40:
		couleur = Color(1.0, 0.45, 0.4)
	elif ips < 55:
		couleur = Color(1.0, 0.8, 0.35)
	compteur.add_theme_color_override("font_color", couleur)


func _lieu_mesure() -> String:
	if ecran != port:
		return "en mer"
	var noms := {"aden": "Aden", "zeila": "Zeila", "tadjourah": "Tadjourah", "berbera": "Berbera"}
	var t: String = noms.get(lieu, lieu)
	if port.has_method("a_terre") and port.a_terre():
		t += ", à terre"
	return t


func _lire_record() -> void:
	var c := ConfigFile.new()
	if FileAccess.file_exists(FICHIER_FLUIDITE) and c.load(FICHIER_FLUIDITE) == OK:
		fluidite.record = int(c.get_value("record", "images", 999))
		fluidite.ou = str(c.get_value("record", "ou", ""))
		fluidite.quand = str(c.get_value("record", "quand", ""))


# ---------- Interface commune ----------

func _interface() -> void:
	if not get_tree().node_added.is_connected(Style.eclaircir):
		get_tree().node_added.connect(Style.eclaircir)
	var hud := CanvasLayer.new()
	hud.layer = 6
	add_child(hud)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Style.parchemin(8))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 0)
	date_label = Style.label("", 20, true)
	mousson_label = Style.label("", 16, false, Style.ENCRE_DOUCE)
	bourse_label = Style.label("", 19, true, Style.ENCRE)
	bourse_cale = Style.label("", 15, false, Style.ENCRE_DOUCE)
	vb.add_child(date_label)
	vb.add_child(mousson_label)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	hb.add_child(preload("res://scripts/icone.gd").creer("thaler", 26))
	bourse_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(bourse_label)
	vb.add_child(hb)
	vb.add_child(bourse_cale)
	# Le but : 500 thalers pour acheter le sambouk
	but_barre = Control.new()
	but_barre.custom_minimum_size = Vector2(290, 42)
	but_barre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	but_barre.draw.connect(_dessiner_but)
	vb.add_child(but_barre)
	p.add_child(vb)
	p.position = Vector2(16, 22)
	hud.add_child(p)
	bourse_panel = p
	var top := CanvasLayer.new()
	top.layer = 20
	add_child(top)
	voile = ColorRect.new()
	voile.color = Color(0, 0, 0, 0)
	voile.size = Vector2(1280, 720)
	voile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(voile)
	# Pendant que le port se prépare derrière le voile : son nom, plutôt qu'un écran figé
	voile_titre = Label.new()
	voile_titre.add_theme_font_override("font", Style.police_titre())
	voile_titre.add_theme_font_size_override("font_size", 44)
	voile_titre.add_theme_color_override("font_color", Color(0.86, 0.78, 0.62))
	voile_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	voile_titre.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	voile_titre.size = voile.size
	voile_titre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	voile_titre.modulate.a = 0.0
	voile.add_child(voile_titre)
	voile_barre = ColorRect.new()
	voile_barre.color = Color(0.86, 0.78, 0.62, 0.18)
	voile_barre.size = Vector2(320, 4)
	voile_barre.position = Vector2(480, 470)
	voile_barre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	voile_barre.visible = false
	var plein := ColorRect.new()
	plein.color = Color(0.86, 0.68, 0.36)
	plein.size = Vector2(0, 4)
	plein.mouse_filter = Control.MOUSE_FILTER_IGNORE
	voile_barre.add_child(plein)
	voile.add_child(voile_barre)
	compteur = Label.new()
	# Une petite pastille sombre et discrète, en haut à gauche
	compteur.add_theme_font_override("font", Style.police_texte())
	compteur.add_theme_font_size_override("font_size", 12)
	compteur.add_theme_color_override("font_color", Color(0.55, 1, 0.6))
	var pastille := StyleBoxFlat.new()
	pastille.bg_color = Color(0.06, 0.04, 0.03, 0.55)
	pastille.set_corner_radius_all(9)
	pastille.content_margin_left = 9
	pastille.content_margin_right = 9
	pastille.content_margin_top = 1
	pastille.content_margin_bottom = 2
	compteur.add_theme_stylebox_override("normal", pastille)
	compteur.position = Vector2(4, 2)
	compteur.text = "mesure en cours…"
	compteur.mouse_filter = Control.MOUSE_FILTER_IGNORE
	compteur.visible = compteur_visible
	top.add_child(compteur)
	_lire_record()
	_appliquer_nettete()


# Netteté (nuit du 21 déc.) : par défaut l'image est tracée à la taille de l'écran, textes nets.
# F4 passe le décor 3D en image légère (tracé en 1280×720 puis agrandi) si le PC peine.
const FICHIER_REGLAGES := "user://reglages.cfg"
const HAUT_OUVERTURE := 238.0   # hauteur de la phrase d'ouverture, sur 720
var lentes := 0   # secondes de suite sous 45 images/s en image nette

func _appliquer_nettete(basculer := false) -> void:
	var c := ConfigFile.new()
	c.load(FICHIER_REGLAGES)
	var nette: bool = c.get_value("image", "nette_v2", true)   # v2 : remise à zéro (la bascule se déclenchait à tort dans le port 3D bridé à 30 i/s)
	if basculer:
		nette = not nette
		c.set_value("image", "nette_v2", nette)
		c.save(FICHIER_REGLAGES)
	# Gwendal (23 déc.) : « qualité navigateur » pour tous les textes. Avant, l'image légère traçait
	# TOUT en 1280×720, textes compris, puis l'agrandissait (ses photos du jeu le montrent), et elle
	# s'enclenchait seule en 8 secondes sur le Latitude. Maintenant, textes et interface sont toujours
	# tracés à la taille de l'écran ; seule la 3D des ports reste en 1280×720 en image légère.
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	image_legere = not nette
	if basculer and port:
		port.annoncer("Décor à la taille de l'écran" if nette else "Décor allégé (plus fluide) · F4 pour changer")


var image_legere := false


func echelle_3d() -> float:
	## Part de l'écran à laquelle les ports en 3D sont tracés : 1 en image nette ; en image
	## légère, l'équivalent de 1280×720, comme avant
	if not image_legere:
		return 1.0
	var w := Vector2(get_window().size)
	return minf(1.0, 720.0 / maxf(1.0, minf(w.y, w.x * 9.0 / 16.0)))


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_F4:
				_appliquer_nettete(true)
			KEY_F3, KEY_I:
				compteur_visible = not compteur_visible
				compteur.visible = compteur_visible
			KEY_C, KEY_J:
				# Gwendal (22 déc.) : le carnet lisible partout, aussi dans les ports (touche C)
				ouvrir_carnet()
			KEY_F11, KEY_F:
				var w := get_window()
				w.mode = Window.MODE_MAXIMIZED if w.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN


var _carnet: Control = null


func ouvrir_carnet() -> void:
	if ecran == carte and carte != null:
		carte.ouvrir_carnet()
		return
	if is_instance_valid(_carnet):
		_carnet.queue_free()
		return
	# Un bandeau de conversation, à pied, n'empêche pas de lire son carnet (Gwendal, 23 déc.) :
	# seules les fenêtres qui demandent une réponse tout de suite le retiennent.
	if fini or _dialogue_ouvert(true):
		return
	var couche := CanvasLayer.new()
	couche.layer = 13
	add_child(couche)
	var f := preload("res://scripts/carnet.gd").new()
	f.jeu = self
	_carnet = f
	f.tree_exited.connect(couche.queue_free)
	couche.add_child(f)


# ---------- Essai automatique : un voyage aller-retour joué tout seul ----------

func _essais() -> void:
	var args := OS.get_cmdline_user_args()
	var dossier := ""
	for a in args:
		if a.begins_with("--captures="):
			dossier = a.substr(11)
	if "--essai" in args:
		await _essai_voyage(dossier)
		get_tree().quit()


func _capture(dossier: String, nom: String) -> void:
	if dossier == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dossier.path_join(nom + ".png"))


func _attendre(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _essai_voyage(dossier: String) -> void:
	compteur_visible = true
	compteur.visible = true
	mesures["_actif"] = true
	print("Essai : départ d'Aden")
	await _attendre(5.0)
	port.ouvrir_marche()
	port.acheter(99)
	await _attendre(1.0)
	await _capture(dossier, "1-aden")
	print("Aden : achat de dattes, bourse %d, cale %d" % [thalers, sacs()])
	port.prendre_la_mer()
	while ecran != carte:
		await get_tree().process_frame
	await _attendre(1.5)
	var j0 := jour()
	carte.aller_vers("zeila")
	facteur_test = 1.0
	await _attendre(6.0)
	await _capture(dossier, "2-carte-aller")
	facteur_test = 6.0
	while lieu != "zeila":
		await get_tree().process_frame
		if jour() > 40:
			print("ÉCHEC : le boutre n'est pas arrivé à Zeila")
			return
	var aller := jour() - j0
	print("Arrivée à Zeila après %.1f jours" % aller)
	facteur_test = 0.0
	await _attendre(5.5)
	port.ouvrir_marche()
	port.vendre(99)
	port.acheter(99)
	await _attendre(3.0)
	await _capture(dossier, "3-zeila")
	print("Zeila : dattes vendues, café acheté, bourse %d, cale %d" % [thalers, sacs()])
	port.prendre_la_mer()
	while ecran != carte:
		await get_tree().process_frame
	await _attendre(1.0)
	var j1 := jour()
	carte.aller_vers("aden")
	facteur_test = 1.0
	await _attendre(8.0)
	await _capture(dossier, "4-carte-retour")
	facteur_test = 6.0
	var dbg := 0.0
	while lieu != "aden":
		await get_tree().process_frame
		if OS.has_environment("RIMBAUD_DEBUG") and jour() - dbg > 0.5:
			dbg = jour()
			print("j%.1f pos %s cap %d vise %d vit %.2f reprise %.2f vent %d" % [jour(), carte.pos, carte.cap, carte.cap_vise, carte.vitesse, carte.reprise, vent()])
		if jour() > 60:
			print("ÉCHEC : le boutre n'est pas revenu à Aden")
			return
	var retour := jour() - j1
	print("Retour à Aden après %.1f jours" % retour)
	facteur_test = 0.0
	await _attendre(5.5)
	port.ouvrir_marche()
	port.vendre(99)
	port.etal.vendu_ici = true
	port.etal.montrer_bilan()
	print("Aden : café vendu, bourse %d" % thalers)
	await _attendre(0.8)
	await _capture(dossier, "5-retour-aden")
	if "--saison" in OS.get_cmdline_user_args():
		await _essai_saison(dossier)
	print("RÉSULTAT : aller %.1f jours, retour %.1f jours, total %.1f jours" % [aller, retour, jour()])
	for nom in ["port", "carte"]:
		var m: Dictionary = mesures.get(nom, {"n": 0, "somme": 1.0, "pire": 1.0})
		print("Fluidité %s : moyenne %d images/s, pire %d" % [nom, round(m.n / maxf(m.somme, 0.001)), round(1.0 / maxf(m.pire, 0.001))])


func texte_but_carte() -> String:
	# Le but, et le rythme qu'il faut tenir pour l'atteindre
	# La cargaison compte : elle sera vendue au meilleur prix d'habitude
	var valeur_cale := 0
	for sorte in cale:
		var meilleur := 0
		for p in Reglages.MARCHES:
			meilleur = maxi(meilleur, Reglages.prix_achat_de(p, sorte))
		# Le prix baisse d'un thaler tous les 5 sacs vendus d'un coup
		for i in int(cale[sorte]):
			valeur_cale += maxi(1, meilleur - i / Reglages.SACS_PAR_THALER_DE_BAISSE)
	var manque := Reglages.BUT_THALERS - thalers - valeur_cale
	var texte_but := Palier.ligne(self)
	if Palier.franchi(self):
		return texte_but
	var paroles := Palier.nombre(self)
	if paroles < Palier.PAROLES_VOULUES:
		return "Palier 1 : tenez parole (%d / %d), gagnez %d thalers" % [paroles, Palier.PAROLES_VOULUES, Reglages.BUT_THALERS]
	if manque > 0 and jour() >= 0.5:
		texte_but = "Il manque %d thalers pour le sambouk" % manque
		if valeur_cale > 0:
			texte_but = "Il manque %d thalers, une fois la cale vendue" % manque
	elif thalers < Reglages.BUT_THALERS and manque <= 0:
		texte_but = "Cale vendue, ce serait assez : voyez le marchand"
	return texte_but


func part_du_but() -> float:
	## Une seule chose à la fois dans la jauge (revue, 58 : elle mêlait paroles et argent, et
	## reculait quand on achetait) : d'abord les paroles tenues, puis la somme pour le sambouk
	if Palier.franchi(self):
		return 1.0
	var n := Palier.nombre(self)
	if n < Palier.PAROLES_VOULUES:
		return float(n) / Palier.PAROLES_VOULUES
	return clampf(float(thalers) / Palier.prix(self), 0.0, 1.0)


func _dessiner_but() -> void:
	var b := but_barre
	var f := part_du_but()
	var r := Rect2(0, 26, 290, 10)
	var texte_but := texte_but_carte()
	b.draw_string(Style.police_texte(), Vector2(0, 17), texte_but, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Style.couleur_sur_bleu(Style.ENCRE_DOUCE))
	var fond := Style.texture_ui("jauge")
	var plein := Style.texture_ui("jauge_remplissage")
	if fond and plein:
		# Jauge peinte par Codex (#25) : le remplissage est rogné selon la progression
		r = Rect2(0, 25, 290, 14)
		b.draw_texture_rect(fond, r, false)
		if f > 0.0:
			b.draw_texture_rect_region(plein, Rect2(r.position, Vector2(290 * f, 14)), Rect2(0, 0, 290 * f, 14))
		return
	b.draw_rect(r, Color(Style.ENCRE_DOUCE, 0.25))
	b.draw_rect(Rect2(r.position, Vector2(r.size.x * f, r.size.y)), Color(0.80, 0.58, 0.16))
	b.draw_rect(r, Color(Style.ENCRE_DOUCE, 0.8), false, 1.5)


func _traversee(vers: String) -> void:
	port.etal.fermer()
	if port.etal.visible:
		port.etal.fermer()
	while port.etat != "a_quai":
		await get_tree().process_frame
	port.prendre_la_mer()
	while ecran != carte:
		if fini:
			return
		await get_tree().process_frame
	await _attendre(1.0)
	carte.aller_vers(vers)
	facteur_test = 6.0
	while lieu != vers:
		await get_tree().process_frame
	facteur_test = 0.0
	await _attendre(5.5)


func _essai_saison(dossier: String) -> void:
	## Des allers-retours joués tout seuls jusqu'à la fin de la saison
	while not fini:
		var avant := thalers
		var depuis := lieu
		port.ouvrir_marche()
		var frais_voyage: int = voyage.frais
		var r: Array = port.vendre(99)
		port.etal.vendu_ici = r[0] > 0
		if r[0] > 0:
			print("  bilan : recette %d, coût %d, frais %d, net %d" % [voyage.recette, voyage.cout, frais_voyage, voyage.recette - voyage.cout - frais_voyage])
			port.etal.montrer_bilan()
		verifier_but()
		if fini:
			break
		port.acheter(99)
		if "--moyen" in OS.get_cmdline_user_args():
			temps_jeu += Reglages.SECONDES_PAR_JOUR   # joueur moyen : un jour à flâner au port
		print("Jour %.1f à %s : vente %d sacs pour %d, bourse %d → %d (frais payés : voir bilan), cale %d" % [jour(), depuis, r[0], r[1], avant, thalers, sacs()])
		await _traversee("zeila" if lieu == "aden" else "aden")
	await _attendre(2.0)
	await _capture(dossier, "6-fin")
	print("FIN DE SAISON : jour %.1f, %d thalers, meilleur voyage %+d" % [jour(), thalers, meilleur_voyage])
