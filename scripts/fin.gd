extends Control
## La fin de la saison : le sambouk est à vous, ou son propriétaire le reprend.

var jeu: Node
var victoire := true


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var fond := ColorRect.new()
	fond.color = Color(0.08, 0.05, 0.02, 0.0)
	fond.size = size
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fond)
	create_tween().tween_property(fond, "color:a", 0.72, 1.2)
	var p := PanelContainer.new()
	var st := Style.parchemin(14, 0.98)
	st.content_margin_left = 40
	st.content_margin_right = 40
	st.content_margin_top = 28
	st.content_margin_bottom = 28
	p.add_theme_stylebox_override("panel", st)
	add_child(p)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(vb)
	p.custom_minimum_size = Vector2(760, 0)
	var reste := Reglages.JOURS_AVANT_MOUSSON - int(jeu.jour())
	# Le solde, bien en vue (audit des textes de Codex, #57)
	var solde := HBoxContainer.new()
	solde.add_theme_constant_override("separation", 10)
	solde.add_child(preload("res://scripts/icone.gd").creer("thaler", 40))
	var chiffre := Style.label("%d thalers" % jeu.thalers, 32, true, Color("8a5a12"))
	chiffre.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	solde.add_child(chiffre)
	if victoire:
		vb.add_child(Style.label("Le sambouk est à vous !", 38, true))
		vb.add_child(solde)
		vb.add_child(Style.label("Vous avez payé son propriétaire.\nIl restait %d jour%s avant son retour : c'est votre score." % [reste, "s" if reste > 1 else ""], 22, false, Style.ENCRE))
	else:
		vb.add_child(Style.label("Le propriétaire est revenu", 36, true))
		vb.add_child(solde)
		vb.add_child(Style.label("Il en fallait %d : vous n'avez pas pu acheter le sambouk.\nSon propriétaire le reprend. La saison prochaine, vous ferez mieux." % Reglages.BUT_THALERS, 22, false, Style.ENCRE))
	vb.add_child(Style.label("Meilleur voyage : %+d thalers de gain net." % maxi(jeu.meilleur_voyage, 0) if jeu.meilleur_voyage > -999999 else "", 18, false, Style.ENCRE_DOUCE))
	if jeu.quete.etat == "faite":
		var c: String = jeu.quete.get("caravane", "")
		var lettre := "Le 13 décembre 1880, une lettre arrive par la caravane : Rimbaud est bien arrivé à Harar."
		if c == "ratee":
			lettre = "La caravane Bardey a dû attendre un autre abban. Rimbaud finira par arriver à Harar, mais sans votre aide."
		elif c == "partie" and jeu.quete.get("caravane_comment", "") == "dattes":
			lettre += " Righas ajoute : « Vos dattes nous ont nourris jusqu'au bout. »"
		match jeu.quete.get("commande", ""):
			"livree":
				lettre += " Grâce à votre toile, le comptoir de Harar a pu acheter le café de la saison."
			"vendue":
				lettre += " À Aden, on murmure qu'un capitaine a vendu le café de Bardey. La maison ne vous confiera plus rien."
			"ratee":
				lettre += " La commande de Harar n'est jamais arrivée à temps."
		var l := Style.label(lettre, 18, false, Style.ENCRE_DOUCE)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(700, 0)
		vb.add_child(l)
	# Les autres histoires de la saison (foire de Berbera, fugitif de Tadjourah)
	var autres: Array = []
	for autre in [preload("res://scripts/quete_foire.gd").epilogue(jeu), preload("res://scripts/quete_fugitif.gd").epilogue(jeu)]:
		if autre != "":
			autres.append(autre)
	if autres.size() > 0:
		var la := Style.label(" ".join(autres), 18, false, Style.ENCRE_DOUCE)
		la.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		la.custom_minimum_size = Vector2(700, 0)
		vb.add_child(la)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 20)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(hb)
	var re := Style.bouton("Recommencer une saison", 21)
	re.pressed.connect(func(): get_tree().reload_current_scene())
	hb.add_child(re)
	if victoire:
		var cont := Style.bouton("Continuer à naviguer", 21, "secondaire")
		cont.pressed.connect(queue_free)
		hb.add_child(cont)
	p.modulate.a = 0.0
	await get_tree().process_frame
	p.reset_size()
	p.position = (size - p.size) * 0.5
	create_tween().tween_property(p, "modulate:a", 1.0, 0.8)
