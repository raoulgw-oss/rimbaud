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
	var note := Style.label("Prix vus à votre dernier passage ; ailleurs, prix habituels (en gris). Le prix baisse d'un thaler tous les 5 sacs vendus d'un coup.", 17, false, Style.ENCRE_DOUCE)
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
	var cx := 394.0 + (1280.0 - 394.0) * 0.5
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
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 26)
	g.add_theme_constant_override("v_separation", 10)
	for t in ["Port", "Il vend", "Il achète", "Prix vus"]:
		g.add_child(Style.label(t, 18, true, Style.ENCRE_DOUCE))
	for port in Geo.PORTS:
		var m: Dictionary = Reglages.MARCHES[port]
		var ici: bool = jeu != null and jeu.lieu == port
		g.add_child(Style.label(Geo.PORTS[port].nom + ("  ⚓" if ici else ""), 21, true))
		var couleur: Color = Style.ENCRE if _vu(port) else Style.ENCRE_DOUCE
		g.add_child(_marchandise(m.vend, _prix_vente(port), couleur))
		var achats := HBoxContainer.new()
		achats.add_theme_constant_override("separation", 14)
		for sorte in Reglages.sortes_achetees(port):
			achats.add_child(_marchandise(sorte, _prix_achat(port, sorte), couleur))
		g.add_child(achats)
		g.add_child(Style.label(_quand(port), 18, false, couleur))
	return g


func _marchandise(sorte: String, prix: int, couleur: Color) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.add_child(Icone.creer(sorte, 28))
	var l := Style.label("%s %d" % [Reglages.MARCHANDISES[sorte], prix], 19, false, couleur)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(l)
	return h


func _separateur() -> Control:
	var c := ColorRect.new()
	c.color = Color(Style.ENCRE_DOUCE, 0.35)
	c.custom_minimum_size = Vector2(0, 2)
	return c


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
	var lignes: Array = []
	for a in liste.slice(0, 3):
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		h.add_child(Icone.creer(a[1], 26))
		var texte := "%s : acheté %d à %s, revendu %d à %s" % [Reglages.MARCHANDISES[a[1]].capitalize(), a[3], Geo.PORTS[a[2]].nom, a[5], Geo.PORTS[a[4]].nom]
		var l := Style.label(texte, 19, false, Style.ENCRE)
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(l)
		var gain := Style.label("+%d le %s" % [a[0], Reglages.unite(a[1])], 19, true, Color("175453"))
		gain.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(gain)
		lignes.append(h)
	return lignes
