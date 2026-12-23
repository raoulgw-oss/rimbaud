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
	create_tween().tween_property(fond, "color:a", 0.80, 1.2)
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
	p.custom_minimum_size = Vector2(900, 0)
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 24)
	vb.add_child(ligne)
	var bateau := TextureRect.new()
	var tex := AtlasTexture.new()
	tex.atlas = load("res://art/navires/sambouk.png" if victoire else "res://art/navires/sambouk_mouille.png")
	tex.region = Rect2(0,0,320,240)
	bateau.texture = tex
	bateau.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bateau.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bateau.custom_minimum_size = Vector2(176,132)
	ligne.add_child(bateau)
	var resume := VBoxContainer.new()
	resume.alignment = BoxContainer.ALIGNMENT_CENTER
	resume.add_theme_constant_override("separation", 4)
	ligne.add_child(resume)
	resume.add_child(Style.label("Le sambouk est à vous !" if victoire else "Le propriétaire reprend le sambouk",34,true))
	var solde := HBoxContainer.new()
	solde.add_theme_constant_override("separation", 10)
	solde.add_child(preload("res://scripts/icone.gd").creer("thaler", 40))
	var chiffre := Style.label("%d thalers" % jeu.thalers, 32, true, Color("8a5a12"))
	chiffre.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	solde.add_child(chiffre)
	var manque := maxi(0, Reglages.BUT_THALERS - jeu.thalers)
	var note := "Palier 1 franchi" if victoire else "Il manque %d thaler%s" % [manque,"s" if manque>1 else ""]
	var resultat := Style.label("·   " + note, 22, true, Color("175453") if victoire else Color("853c26"))
	resultat.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	solde.add_child(resultat)
	resume.add_child(solde)
	_recit(vb, "cowasjee" if ResourceLoader.exists("res://art/portraits/cowasjee.png") else "commis_parsi", preload("res://scripts/palier.gd").epilogue(jeu))
	if jeu.meilleur_voyage > -999999:
		resume.add_child(Style.label("Meilleur voyage   ·   %d thalers de bénéfice" % maxi(jeu.meilleur_voyage,0),18,false,Style.ENCRE_DOUCE))
	if jeu.quete.etat == "faite":
		var c: String = jeu.quete.get("caravane", "")
		var lettre := "Le 13 décembre 1880, une lettre arrive par la caravane : Rimbaud est bien arrivé à Harar."
		# Le sambouk peut être racheté bien avant : la fin ne raconte pas demain au passé (revue, 29)
		if jeu.jour() < 42.0:
			lettre = "Une lettre viendra par la caravane : Rimbaud entrera à Harar le 13 décembre 1880."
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
		_recit(vb,"agent_bardey",lettre)
	_recit(vb,"commis_parsi",preload("res://scripts/quete_foire.gd").epilogue(jeu))
	_recit(vb,"tolosa",preload("res://scripts/quete_fugitif.gd").epilogue(jeu))
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 20)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(hb)
	var re := Style.bouton("Recommencer une saison", 21)
	re.pressed.connect(func(): get_tree().reload_current_scene())
	hb.add_child(re)
	if victoire:
		var cont := Style.bouton("Continuer à naviguer", 21, "secondaire")
		# La partie continue pour de bon : sans cela, plus de carnet à terre, plus de foire, plus de
		# nouvelles après le rachat (Gwendal, 23 déc. ; revue, 5)
		cont.pressed.connect(func():
			jeu.fini = false
			queue_free())
		hb.add_child(cont)
	p.modulate.a = 0.0
	await get_tree().process_frame
	p.reset_size()
	p.position = (size - p.size) * 0.5
	create_tween().tween_property(p, "modulate:a", 1.0, 0.8)

func _recit(vb: VBoxContainer, visage: String, recit: String) -> void:
	if recit.is_empty(): return
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation",16)
	vb.add_child(ligne)
	var portrait := TextureRect.new()
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(60,75)
	var chemin := "res://art/portraits/" + visage + ".png"
	if ResourceLoader.exists(chemin):
		portrait.texture = load(chemin)
	ligne.add_child(portrait)
	var l := Style.label(recit,18,false,Style.ENCRE)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(740,0)
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	ligne.add_child(l)
