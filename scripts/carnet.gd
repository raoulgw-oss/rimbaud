extends Control
## « Le carnet de bord » : les missions acceptées, où l'on en est, et la prochaine chose à faire
## (Gwendal, 21 déc. : « mieux rendre compte de leur déroulé, clairement montrer ce que l'on doit faire »).
## Ouvert depuis la carte (bouton de la colonne, ou touche J).

const Quete := preload("res://scripts/quete_bardey.gd")
const Geo := preload("res://scripts/geo.gd")
const Foire := preload("res://scripts/quete_foire.gd")
const Fugitif := preload("res://scripts/quete_fugitif.gd")

const VERT := Color(0.16, 0.42, 0.24)
const BLEU := Color("10213f")

var jeu: Node
var panneau: PanelContainer


static func _date(j: float) -> String:
	## Jour de jeu (0 = 1er novembre) → « 9 novembre »
	var n := int(j) + 1
	if n <= 30:
		return ("1er" if n == 1 else str(n)) + " novembre"
	return ("1er" if n == 31 else str(n - 30)) + " décembre"


static func missions(jeu: Node) -> Array:
	## Chaque mission : [titre, état, étapes [[texte, faite]], prochaine étape (ou "")]
	## état : en_cours, reussie, ratee, refusee (on peut encore changer d'avis), partielle, trahie.
	## Les missions pas encore proposées n'y sont pas.
	var l: Array = []
	var q: Dictionary = jeu.quete
	# 1. La foire de Berbera
	var f: String = Foire.etat(jeu)
	if f in ["achat", "a_bord", "livree", "ratee"]:
		var lim := _date(Foire.JOUR_LIMITE)
		var livres := int(q.get("moutons_livres", 0))
		var et := [
			["Accepter l'affaire de Cowasjee Dinshaw, à Aden", true],
			["Acheter %d moutons à la foire de Berbera (et du fourrage)" % Foire.MOUTONS, f in ["a_bord", "livree"]],
			["Les livrer vivants sur le quai d'Aden, %d au moins, avant le %s" % [Foire.MOUTONS_PAROLE, lim], f == "livree" and livres >= Foire.MOUTONS_PAROLE],
		]
		var p := ""
		match f:
			"achat": p = "Rencontrer le berger de l'Ogaden, à la foire de Berbera (avant le %s)" % lim
			"a_bord": p = "Rencontrer Cowasjee Dinshaw, à la sortie du ponton d'Aden (avant le %s)" % lim
		var etat1 := "en_cours"
		if f == "livree":
			etat1 = "reussie" if livres >= Foire.MOUTONS_PAROLE else "partielle"
			if etat1 == "partielle":
				et.append(["%d mouton%s vivant%s à l'arrivée : payé%s, mais il en fallait %d" % [livres, "s" if livres > 1 else "", "s" if livres > 1 else "", "s" if livres > 1 else "", Foire.MOUTONS_PAROLE] if livres > 0 else "Aucun mouton vivant à l'arrivée", false])
		elif f == "ratee":
			etat1 = "ratee"
		l.append(["La foire de Berbera", etat1, et, p])
	elif f == "refusee":
		l.append(["La foire de Berbera", "refusee", [["Cowasjee Dinshaw attend encore votre réponse, à la sortie du ponton d'Aden, jusqu'au %s" % _date(Foire.FIN_OFFRE - 1.0), false]], ""])
	elif f == "passee":
		l.append(["La foire de Berbera", "ratee", [["Cowasjee Dinshaw a confié ses moutons à un autre nakhoda", false]], ""])
	# 2. Le commis de Bardey, puis la caravane
	var e: String = q.etat
	if e == "refusee":
		l.append(["Le commis de Bardey", "refusee", [["L'agent de Bardey attend encore votre réponse, à Aden, jusqu'au %s" % _date(Quete.JOUR_LIMITE), false]], ""])
	elif e == "manquee":
		l.append(["Le commis de Bardey", "ratee", [["Rimbaud et Righas sont partis pour Zeila sur un autre boutre", false]], ""])
	elif e in ["a_bord", "faite"]:
		var et2 := [
			["Accepter la mission de l'agence Bardey, à Aden", true],
			["Mener Rimbaud, Righas et les ballots à Zeila", e == "faite"],
		]
		var p2 := "Rencontrer Rimbaud, sur la plage de Zeila" if e == "a_bord" else ""
		l.append(["Le commis de Bardey", "reussie" if e == "faite" else "en_cours", et2, p2])
	var c: String = q.get("caravane", "")
	if c != "":
		var lim_c := _date(Quete.JOUR_CARAVANE)
		var et3 := [
			["L'abban refuse de partir : trouver une solution", c != "retenue"],
			["Apporter %d sacs de dattes à Zeila (ou payer l'abban, ou voir le pacha)" % Quete.DATTES_ABBAN, c == "partie"],
			["La caravane part pour Harar", c == "partie"],
		]
		var p3 := ""
		match c:
			"retenue": p3 = ("Rencontrer Abou Bakr pacha, à la maison du gouverneur de Zeila (avant le %s)" if q.get("vers_pacha", false) else "Rencontrer l'abban, au caravansérail de Zeila (avant le %s)") % lim_c
			"dattes": p3 = ("Rencontrer Saïd, marchand de dattes à Aden, puis l'abban à Zeila (avant le %s)" % lim_c) if jeu.cale.get("dattes", 0) < Quete.DATTES_ABBAN else ("Rencontrer l'abban, au caravansérail de Zeila (avant le %s)" % lim_c)
		l.append(["La caravane de Harar", "reussie" if c == "partie" else ("ratee" if c == "ratee" else "en_cours"), et3, p3])
	# La lettre que Rimbaud veut nous confier avant de partir
	match "refus" if q.get("lettre_refus", false) and Quete.lettre_attend(jeu) != "" else Quete.lettre_attend(jeu):
		"refus":
			l.append(["La lettre de Rimbaud", "refusee", [["Elle attend encore chez le commis de Bardey, à la maison du gouverneur de Zeila", false]], ""])
		"rimbaud":
			l.append(["Le départ de Rimbaud", "en_cours", [["Saluer Rimbaud avant son départ", false]], "Rencontrer Rimbaud, au caravansérail de Zeila : il veut vous parler avant de partir"])
		"commis":
			l.append(["La lettre de Rimbaud", "en_cours", [["Prendre la lettre laissée par Rimbaud", false]], "Rencontrer le commis de Bardey, à la maison du gouverneur de Zeila : Rimbaud lui a laissé une lettre pour vous"])
	# 3. La commande de Harar
	var k: String = Quete.commande(jeu)
	if k in ["lettre", "ballots", "cafe", "livree", "vendue", "ratee"]:
		var lim_k := _date(Quete.JOUR_COMMANDE - 1.0)
		var et4 := [
			["Porter la lettre de Rimbaud à l'agence Bardey, à Aden", k != "lettre"],
			["Livrer les ballots de toile au commis de Zeila", k in ["cafe", "livree", "vendue"]],
			["Rapporter le café de Harar à l'agence Bardey, à Aden", k == "livree"],
		]
		var p4 := ""
		match k:
			"lettre": p4 = "Rencontrer l'agent de la maison Bardey, à Aden"
			"ballots": p4 = "Rencontrer le commis de Bardey, à Zeila"
			"cafe": p4 = "Rencontrer l'agent de la maison Bardey, à Aden"
		var etat4 := "en_cours"
		if k == "livree":
			etat4 = "reussie"
		elif k == "vendue":
			etat4 = "trahie"
		elif k == "ratee":
			etat4 = "ratee"
		l.append(["La commande de Harar", etat4, et4, p4 + ("" if p4 == "" else " (avant le %s)" % lim_k)])
	# 4. Le fugitif de Tadjourah
	var g: String = Fugitif.etat(jeu)
	if g == "rendu":
		l.append(["Le fugitif de Tadjourah", "trahie", [["Vous avez rendu Tolosa à son maître", true]], ""])
	elif g == "repris":
		l.append(["Le fugitif de Tadjourah", "ratee", [["Cacher Tolosa à bord, à Tadjourah", true], ["Le boutre de Tadjourah vous a rattrapés et l'a repris", false]], ""])
	elif g in ["cache", "affranchi", "libre"]:
		var et5 := [
			["Cacher Tolosa à bord, à Tadjourah", true],
			["Échapper au boutre de Tadjourah (ou payer)", g in ["affranchi", "libre"]],
			["Le conduire à la Résidence d'Aden" + ("" if Fugitif.jouable(jeu) or g == "libre" else " (l'officier n'est pas encore arrivé : Tolosa reste à l'abri à bord)"), g == "libre"],
		]
		var p5 := "Rencontrer l'officier de la Résidence, à la sortie du ponton d'Aden" if g in ["cache", "affranchi"] and Fugitif.jouable(jeu) else ""
		l.append(["Le fugitif de Tadjourah", "reussie" if g == "libre" else "en_cours", et5, p5])
	return l


static func en_plus(jeu: Node, m: Array) -> bool:
	## Gwendal (23 déc.) : « la mission avec le commis de Bardey à Zeila paraît hors palier ». Une
	## affaire dont la parole ne compte plus pour racheter le sambouk est présentée comme telle.
	var P := preload("res://scripts/palier.gd")
	if m[1] == "en_cours":
		return P.franchi(jeu) or P.nombre(jeu) >= P.PAROLES_VOULUES
	return P.franchi(jeu) and jeu.quete.has("du_palier") and not m[0] in jeu.quete.du_palier


static func titre(jeu: Node, c: String) -> String:
	## Ce qui précède la consigne au tableau de bord
	for m in missions(jeu):
		if m[1] == "en_cours" and m[3] == c and en_plus(jeu, m):
			return "En plus, hors palier : "
	return "À faire : "


static func prochaine(jeu: Node) -> String:
	## La prochaine chose à faire, pour la ligne de la bourse
	for m in missions(jeu):
		if m[1] == "en_cours" and m[3] != "":
			return m[3]
	return ""


static func consigne(jeu: Node) -> String:
	## Gwendal (0.14.8) : « améliorer la visibilité sur l'acte à venir ». Une seule chose à faire,
	## en une phrase : l'étape en cours, sinon la parole suivante à tenir, sinon Cowasjee.
	var P := preload("res://scripts/palier.gd")
	# Gwendal (0.14.10) : trois paroles tenues, le but du palier passe avant le reste
	# sauf un homme caché à bord : lui n'attend pas (Gwendal, 0.14.11, l'avait perdu de vue)
	if Fugitif.etat(jeu) in ["cache", "affranchi"] and Fugitif.jouable(jeu):
		for m in missions(jeu):
			if m[0] == "Le fugitif de Tadjourah":
				return m[3]
	var confie := preload("res://scripts/depannage.gd").consigne(jeu)
	if confie != "":
		return confie
	if P.a_vendre(jeu):
		# La somme qu'il faut réunir se dit ici, pas seulement une fois devant lui
		var mini_ := P.AVANCE_MIN if P.bardey_ami(jeu) else P.PRET_MIN
		if int(jeu.thalers) < mini_:
			return "Réunir %d thalers, puis rencontrer Cowasjee Dinshaw à Aden pour racheter le sambouk" % mini_
		return "Rencontrer Cowasjee Dinshaw, à la sortie du ponton d'Aden, pour racheter le sambouk"
	var p := prochaine(jeu)
	if p != "":
		return p
	if P.franchi(jeu):
		var dette := int(jeu.quete.get("dette", 0))
		if dette > 0:
			return "Rembourser Nusserwanjee (reste %d thalers) : Cowasjee prend les versements, à la sortie du ponton d'Aden" % dette
		var pour_bardey := int(jeu.quete.get("traversees_bardey", 0))
		if pour_bardey > 0:
			return "Mener les ballots de la maison Bardey : encore %d traversée%s, vers n'importe quel port" % [pour_bardey, "s" if pour_bardey > 1 else ""]
		return ""
	var q: Dictionary = jeu.quete
	if Foire.etat(jeu) in ["", "offre"] and jeu.jour() < Foire.FIN_OFFRE:
		return "Rencontrer Cowasjee Dinshaw, à la sortie du ponton d'Aden"
	# Seulement une rencontre déjà ouverte : en « rumeur », l'agent n'a encore rien à proposer
	if q.get("etat", "") == "offre":
		return "Rencontrer l'agent de la maison Bardey, à Aden"
	if q.get("etat", "") == "faite" and q.get("caravane", "") == "":
		return "Rencontrer l'abban, au caravansérail de Zeila"
	if Fugitif.jouable(jeu) and Fugitif.etat(jeu) == "" and jeu.jour() >= Fugitif.JOUR_MIN:
		return "Rencontrer Houmed, marchand de sel à Tadjourah"
	# Un but, une somme, une date (revue, 32)
	var manque: int = P.prix(jeu) - int(jeu.thalers)
	if manque > 0:
		return "Commercer avec Saïd (Aden) ou Abdi (Zeila) : encore %d thalers pour le sambouk" % manque
	return "Tenir encore une parole pour racheter le sambouk : écoutez Saïd (Aden) et Abdi (Zeila)"


static func aussi(jeu: Node) -> String:
	## Gwendal (0.14.11) : une mission en cours ne disparaît jamais du tableau. Quand la consigne
	## parle d'autre chose, la mission suivante est rappelée dessous.
	if Quete.ligne_bourse(jeu) != "":
		return ""   # déjà dite au bas du tableau (« Mission : … », « À bord : … »)
	var c := consigne(jeu)
	for m in missions(jeu):
		if m[1] == "en_cours" and m[3] != "" and m[3] != c:
			return m[3]
	return ""


static func consigne_ici(jeu: Node, id: String) -> String:
	## Ce qu'il y a à faire dans CE port ("" : rien ici), pour l'annonce « À faire ici »
	var c := consigne(jeu)
	if c.contains("Abdi (Zeila)"):
		return {"aden": "Rencontrer Saïd (dattes) pour commercer", "zeila": "Rencontrer Abdi (café) pour commercer"}.get(id, "")
	if not c.get_slice(", puis ", 0).contains(Geo.PORTS[id].nom):
		return ""
	return c


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var voile := ColorRect.new()
	voile.color = Color(0.05, 0.03, 0.02, 0.45)
	voile.size = size
	voile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(voile)
	panneau = PanelContainer.new()
	var st := Style.parchemin(14, 0.98)
	st.content_margin_left = 30
	st.content_margin_right = 30
	st.content_margin_top = 22
	st.content_margin_bottom = 22
	panneau.add_theme_stylebox_override("panel", st)
	add_child(panneau)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	panneau.add_child(vb)
	var titre := Style.label("Le carnet de bord", 30, true)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(titre)
	_palier(vb)
	# Gwendal (22 déc.) : le carnet défile, par actes ; un acte franchi se replie sur son titre
	var defile := ScrollContainer.new()
	defile.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	defile.custom_minimum_size = Vector2(780, 0)
	vb.add_child(defile)
	var liste := VBoxContainer.new()
	liste.add_theme_constant_override("separation", 8)
	liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	defile.add_child(liste)
	var ms := missions(jeu)
	for a in actes(jeu, ms):
		liste.add_child(_acte(a))
	var fermer := Style.bouton("Fermer (C)", 20, "secondaire")
	fermer.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fermer.pressed.connect(queue_free)
	vb.add_child(fermer)
	await get_tree().process_frame
	defile.custom_minimum_size.y = minf(liste.get_combined_minimum_size().y, 340.0)
	await get_tree().process_frame
	panneau.reset_size()
	panneau.position = Vector2(clampf(640.0 - panneau.size.x * 0.5, 10, 1270 - panneau.size.x), maxf(10, 360 - panneau.size.y * 0.5))


func _palier(vb: VBoxContainer) -> void:
	## Palier 1 (22 déc.) : les paroles tenues, et ce qu'il faut pour racheter le sambouk
	var P := preload("res://scripts/palier.gd")
	vb.add_child(Style.label(P.ligne(jeu), 22, true))
	var tenues: Array = P.paroles(jeu)
	for t in tenues:
		vb.add_child(Style.label("   ✓  " + t[1], 18, false, Style.ENCRE_DOUCE))
	for t in P.trahies(jeu):
		vb.add_child(Style.texte_marque("   ✗  " + t, 18, false, Color("f0b8a0"), 720))
	if not P.franchi(jeu):
		var reste := P.PAROLES_VOULUES - tenues.size()
		var txt := ""
		if P.hors_de_portee(jeu):
			txt = "   Trois paroles ne sont plus possibles cette saison. Cowasjee vendra quand même le sambouk, %d thalers." % P.prix(jeu) if P.SUPPLEMENT_PAROLE > 0 \
				else "   Il ne reste plus assez d'affaires cette saison pour tenir trois paroles."
		elif reste > 0:
			txt = "   Encore %d parole%s à tenir : menez une affaire jusqu'au bout." % [reste, "s" if reste > 1 else ""]
		else:
			txt = "   Cowasjee Dinshaw vous attend à Aden pour vous vendre le sambouk."
		vb.add_child(Style.label(txt, 18, false, Style.ENCRE))
	var filet := ColorRect.new()
	filet.color = Color(Style.ENCRE_DOUCE, 0.5)
	filet.custom_minimum_size = Vector2(0, 2)
	vb.add_child(filet)


static func actes(jeu: Node, ms: Array) -> Array:
	## [titre, refermé, missions, réussi] pour les trois actes du palier 1. Un acte refermé sans que rien
	## n'y ait été tenu ne se dit plus « franchi » (revue, défaut 42).
	var P := preload("res://scripts/palier.gd")
	var un: Array = []
	var deux: Array = []
	var plus: Array = []
	for m in ms:
		(plus if en_plus(jeu, m) else (un if m[0] == "La foire de Berbera" else deux)).append(m)
	var f: String = Foire.etat(jeu)
	var e: String = jeu.quete.etat
	var deux_fini := e in ["faite", "manquee"]
	for m in deux:
		if m[1] == "en_cours":
			deux_fini = false
	# L'acte III : racheter le sambouk à Cowasjee
	var n := P.nombre(jeu)
	var riche: bool = int(jeu.thalers) >= P.prix(jeu)
	var trois := [["Racheter le sambouk", "reussie" if P.franchi(jeu) else "en_cours", [
		["Tenir trois paroles (%d / %d)" % [mini(n, P.PAROLES_VOULUES), P.PAROLES_VOULUES], n >= P.PAROLES_VOULUES],
		["Réunir %d thalers (ou %d avec un prêt de Nusserwanjee, %d avec l'avance de Bardey)" % [P.prix(jeu), P.PRET_MIN, P.AVANCE_MIN], riche or P.franchi(jeu)],
		["Voir Cowasjee Dinshaw au pied de la passerelle, à Aden", P.franchi(jeu)],
	], "" if P.franchi(jeu) else ("Aller voir Cowasjee Dinshaw à Aden" if P.a_vendre(jeu) else "")]]
	var l := [
		["Acte I · Le sambouk loué", f in ["livree", "ratee", "passee"], un, _reussi(un)],
		["Acte II · La route de Harar", deux_fini, deux, _reussi(deux)],
		["Acte III · Le nakhoda", P.franchi(jeu), trois, P.franchi(jeu)],
	]
	if not plus.is_empty():
		l.append(["En plus, hors palier · Pour le gain et la réputation", false, plus, false])
	return l


static func _reussi(ms: Array) -> bool:
	for m in ms:
		if m[1] == "reussie":
			return true
	return false


func _acte(a: Array) -> Control:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	var details := VBoxContainer.new()
	details.add_theme_constant_override("separation", 8)
	for m in a[2]:
		details.add_child(_mission(m))
	if a[2].is_empty():
		details.add_child(Style.label("   Rien d'ouvert pour l'instant : les nouvelles arrivent par les quais et la carte.", 18, false, Style.ENCRE_DOUCE))
	details.visible = not a[1]
	var tete := Button.new()
	tete.flat = true
	tete.alignment = HORIZONTAL_ALIGNMENT_LEFT
	tete.focus_mode = Control.FOCUS_NONE
	tete.add_theme_font_override("font", Style.police_titre())
	tete.add_theme_font_size_override("font_size", 24)
	for etat in ["font_color", "font_hover_color", "font_pressed_color"]:
		tete.add_theme_color_override(etat, (Color("9fd29a") if a[3] else Color("c9bda6")) if a[1] else Color("f3c66b"))
	var maj := func():
		tete.text = ("▾ " if details.visible else "▸ ") + a[0] + (("   ✓ franchi" if a[3] else "   · refermé") if a[1] else "")
	maj.call()
	tete.pressed.connect(func():
		details.visible = not details.visible
		maj.call())
	vb.add_child(tete)
	vb.add_child(details)
	return vb


func _mission(m: Array) -> Control:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	var etiquette := {"en_cours": "en cours", "reussie": "réussie", "ratee": "manquée", "refusee": "refusée, vous pouvez changer d'avis",
		"partielle": "payée, parole non tenue", "trahie": "parole trahie"}
	var couleur := {"en_cours": BLEU, "reussie": VERT, "ratee": Style.ROUGE, "refusee": Style.ENCRE_DOUCE, "partielle": Style.ROUGE, "trahie": Style.ROUGE}
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	h.add_child(Style.label(m[0], 22, true))
	h.add_child(Style.label("· " + etiquette[m[1]], 19, false, couleur[m[1]]))
	vb.add_child(h)
	for e in m[2]:
		var fait: bool = e[1]
		# Ce qui reste à faire ressort en rouge (Gwendal, 18 h 27) ; ce qui est fait reste discret
		if fait:
			vb.add_child(Style.label("   ✓  " + e[0], 18, false, Style.ENCRE_DOUCE))
		else:
			vb.add_child(Style.texte_marque("   ○  " + e[0], 18, false, Color("fff0d3"), 720))
	if m[3] != "":
		vb.add_child(Style.texte_marque("   ➜  " + m[3], 19, true, Color("b9d4ff"), 720))
	return vb


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and not panneau.get_global_rect().has_point(e.global_position):
		queue_free()


func _unhandled_key_input(e: InputEvent) -> void:
	## Tant qu'on lit, les touches ne vont pas à la conversation ni à l'échoppe restées ouvertes
	## derrière (1, 2, 3, Échap)
	if not (e is InputEventKey) or not e.pressed or (e.keycode >= KEY_F1 and e.keycode <= KEY_F12):
		return
	get_viewport().set_input_as_handled()
	if not e.echo and e.keycode in [KEY_ESCAPE, KEY_J, KEY_C]:
		queue_free()
