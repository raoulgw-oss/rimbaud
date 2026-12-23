extends Control
## « Les marchés du golfe » : la vue d'ensemble des besoins des ports, ouverte depuis la carte
## (bouton discret de la colonne de gauche, ou touche M). Prix vus quand on est passé au port,
## sinon les prix habituels. En bas, les meilleures affaires connues.

const Icone := preload("res://scripts/icone.gd")

var jeu: Node
var panneau: PanelContainer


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
	vb.add_theme_constant_override("separation", 12)
	panneau.add_child(vb)
	var titre := Style.label("Les marchés du golfe", 30, true)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(titre)
	vb.add_child(_tableau())
	vb.add_child(_separateur())
	vb.add_child(Style.label("Les meilleures affaires", 21, true))
	for ligne in _affaires():
		vb.add_child(ligne)
	var bruits: Array = jeu.bruits_retenus() if jeu else []
	if not bruits.is_empty():
		vb.add_child(_separateur())
		vb.add_child(Style.label("Ce qu'on vous a dit", 21, true))
		for b in bruits.slice(0, 3):
			var l := Style.label("%s, le %s : %s" % [b.qui, Reglages.date_de(b.jour), b.texte], 18, false, Style.ENCRE)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size = Vector2(700, 0)
			vb.add_child(l)
	var note := Style.label("Prix en thalers. « − » : le port vend, vous payez ; « + » : il achète, on vous paie. Couleurs franches : prix vus à votre dernier passage ; pâles : prix habituels. Le prix baisse d'un thaler tous les 5 sacs vendus d'un coup.", 17, false, Style.ENCRE_DOUCE)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size = Vector2(700, 0)
	vb.add_child(note)
	var fermer := Style.bouton("Retour à la carte", 20, "secondaire")
	fermer.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fermer.pressed.connect(queue_free)
	vb.add_child(fermer)
	await get_tree().process_frame
	panneau.reset_size()
	# Centré sur la carte (à droite de la colonne)
	var cx := 640.0
	panneau.position = Vector2(clampf(cx - panneau.size.x * 0.5, 10, 1270 - panneau.size.x), maxf(10, 360 - panneau.size.y * 0.5))


func _gui_input(e: InputEvent) -> void:
	# Un clic hors de la fenêtre la referme
	if e is InputEventMouseButton and e.pressed and not panneau.get_global_rect().has_point(e.global_position):
		queue_free()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and (e.keycode == KEY_ESCAPE or e.keycode == KEY_M):
		get_viewport().set_input_as_handled()
		queue_free()


func _vu(port: String) -> bool:
	return jeu != null and jeu.prix_vus.has(port)


func _prix_vente(port: String) -> int:
	return int(jeu.prix_vus[port].vend) if _vu(port) else int(Reglages.MARCHES[port].prix_vente)


func _prix_achat(port: String, sorte: String) -> int:
	var m: Dictionary = Reglages.MARCHES[port]
	if _vu(port) and sorte == m.achete:
		return int(jeu.prix_vus[port].achete)
	return Reglages.prix_achat_de(port, sorte)


func _quand(port: String) -> String:
	if not _vu(port):
		return "jamais vu"
	var age := int(jeu.jour()) - int(jeu.prix_vus[port].jour)
	return "aujourd'hui" if age <= 0 else ("hier" if age == 1 else "il y a %d jours" % age)


func _tableau() -> GridContainer:
	# Un port par ligne, une marchandise par colonne : chaque prix tombe à sa place (Gwendal : « aligne-les »)
	var g := GridContainer.new()
	g.columns = 2 + Reglages.MARCHANDISES.size()
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	g.add_child(_case(Style.label("", 18), 130))
	for sorte in Reglages.MARCHANDISES:
		var tete := VBoxContainer.new()
		tete.alignment = BoxContainer.ALIGNMENT_CENTER
		var ic := Icone.creer(sorte, 34)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tete.add_child(ic)
		var n := Style.label(Reglages.MARCHANDISES[sorte].capitalize(), 18, true, Style.ENCRE)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tete.add_child(n)
		g.add_child(_case(tete, 128))
	g.add_child(_case(Style.label("Prix vus", 18, true, Style.ENCRE_DOUCE), 120))
	for port in Geo.PORTS:
		var m: Dictionary = Reglages.MARCHES[port]
		var ici: bool = jeu != null and jeu.lieu == port
		var nom := Style.label(Geo.PORTS[port].nom + (" ⚓" if ici else ""), 21, true)
		g.add_child(_case(nom, 130, HORIZONTAL_ALIGNMENT_LEFT))
		var vu := _vu(port)
		for sorte in Reglages.MARCHANDISES:
			if sorte == m.vend:
				g.add_child(_prix("−", _prix_vente(port), Color("853c26"), vu))
			elif sorte in Reglages.sortes_achetees(port):
				g.add_child(_prix("+", _prix_achat(port, sorte), Color("175453"), vu))
			else:
				g.add_child(_case(Style.label("·", 20, false, Color(Style.ENCRE_DOUCE, 0.5)), 128))
		g.add_child(_case(Style.label(_quand(port), 17, false, Style.ENCRE if vu else Style.ENCRE_DOUCE), 120))
	return g


func _case(c: Control, largeur: float, aligne := HORIZONTAL_ALIGNMENT_CENTER) -> Control:
	c.custom_minimum_size.x = largeur
	if c is Label:
		(c as Label).horizontal_alignment = aligne
		(c as Label).vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return c


func _prix(sens: String, prix: int, couleur: Color, vu: bool) -> Control:
	# « −3 » en brun (le port vend : vous payez), « +16 » en vert (il achète : on vous paie) ;
	# plus pâle si le port n'a pas encore été vu
	var fond := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(couleur, 0.10 if vu else 0.05)
	sb.set_corner_radius_all(8)
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	fond.add_theme_stylebox_override("panel", sb)
	fond.custom_minimum_size = Vector2(128, 0)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 2)
	var teinte := couleur if vu else Color(couleur, 0.6)
	var mot := Style.label(sens, 22, false, teinte)
	mot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(mot)
	# Chiffres de la police du texte : bien alignés sur la ligne (ceux du titre descendent)
	var chiffre := Style.label("%d" % prix, 22, false, teinte)
	chiffre.add_theme_constant_override("outline_size", 1)
	chiffre.add_theme_color_override("font_outline_color", teinte)
	h.add_child(chiffre)
	fond.add_child(h)
	return fond


func _separateur() -> Control:
	var c := ColorRect.new()
	c.color = Color(Style.ENCRE_DOUCE, 0.35)
	c.custom_minimum_size = Vector2(0, 2)
	return c


func _gain_cale(sorte: String, revente: int) -> int:
	# Ce que rapporterait notre cargaison de cette sorte, vendue d'un coup (le prix baisse tous les 5),
	# moins ce qu'on l'a payée
	var n := int(jeu.cale.get(sorte, 0)) if jeu else 0
	var recette := 0
	for i in n:
		recette += maxi(1, revente - i / Reglages.SACS_PAR_THALER_DE_BAISSE)
	return recette - int(jeu.cout_achat.get(sorte, 0))


func _affaires() -> Array:
	# Chaque marchandise achetée dans un port et revendue dans un autre, la meilleure marge d'abord
	var liste: Array = []
	for depart in Geo.PORTS:
		var sorte: String = Reglages.MARCHES[depart].vend
		var achat := _prix_vente(depart)
		for arrivee in Geo.PORTS:
			if arrivee == depart:
				continue
			var revente := _prix_achat(arrivee, sorte)
			if revente > achat:
				liste.append([revente - achat, sorte, depart, achat, arrivee, revente])
	liste.sort_custom(func(a, b): return a[0] > b[0])
	var retenues: Array = liste.slice(0, 3)
	# Une marchandise de notre cale qui n'y figure pas : on ajoute sa meilleure revente
	if jeu:
		for sorte in jeu.cale:
			if int(jeu.cale[sorte]) <= 0 or retenues.any(func(a): return a[1] == sorte):
				continue
			for a in liste:
				if a[1] == sorte:
					retenues.append(a)
					break
	var lignes: Array = []
	for a in retenues:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		h.add_child(Icone.creer(a[1], 26))
		var texte := "%s : acheté %d à %s, revendu %d à %s" % [Reglages.MARCHANDISES[a[1]].capitalize(), a[3], Geo.PORTS[a[2]].nom, a[5], Geo.PORTS[a[4]].nom]
		var l := Style.label(texte, 19, false, Style.ENCRE)
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(l)
		var gain := Style.label("+%d le %s" % [a[0], Reglages.unite(a[1])], 19, false, Color("175453"))
		gain.add_theme_constant_override("outline_size", 1)
		gain.add_theme_color_override("font_outline_color", Color("175453"))
		gain.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(gain)
		# Gwendal : entre parenthèses, le gain espéré avec la cargaison réellement achetée
		var n := int(jeu.cale.get(a[1], 0)) if jeu else 0
		if n > 0:
			var g := _gain_cale(a[1], a[5])
			var espoir := Style.label("(vos %d %s : %s%d thalers)" % [n, Reglages.unite(a[1], n), "+" if g >= 0 else "", g], 19, false, Style.ENCRE)
			espoir.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			h.add_child(espoir)
		lignes.append(h)
	return lignes
