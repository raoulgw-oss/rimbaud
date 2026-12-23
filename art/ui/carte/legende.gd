extends Control
## Carte marine. La bourse d'origine conserve ses valeurs, seule la présentation change en mer.
const ENCRE := Color("10234e")
const PLUME := preload("LiberationSerif-Italic.ttf")
const TITRE := preload("LiberationSerif-BoldItalic.ttf")
const PAPIER := preload("tableau.png")
const ANCRE := preload("ancre.png")
const BOURSE := preload("bourse.png")
const THALER := preload("res://art/icones/thaler.png")
const MOUTON := preload("res://art/icones/mouton.png")
const JAUGE := preload("res://art/ui/jauge.png")
const PLEIN := preload("res://art/ui/jauge_remplissage.png")
const LARGEUR := 400
var jeu: Node
var lignes: Array[Dictionary] = []
var dernier := ""
var en_caisse := 0

static func cadre(texture: Texture2D, marge: int, hauteur: int) -> StyleBoxTexture:
	var fond := StyleBoxTexture.new()
	fond.texture = texture
	fond.texture_margin_left = 22
	fond.texture_margin_right = 22
	fond.texture_margin_top = 16
	fond.texture_margin_bottom = 16
	fond.content_margin_left = marge
	fond.content_margin_right = marge
	fond.content_margin_top = hauteur
	fond.content_margin_bottom = hauteur
	return fond

static func bouton(b: Button, petite: bool, icone: Texture2D = null) -> void:
	var papier := preload("zoom.png") if petite else preload("bouton.png")
	for etat in ["normal", "hover", "pressed"]:
		var fond := cadre(papier, 10 if petite else 21, 4)
		if etat == "hover":
			fond.modulate_color = Color("fff3bf")
		elif etat == "pressed":
			fond.modulate_color = Color("c2d7ee")
		b.add_theme_stylebox_override(etat, fond)
	for cle in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(cle, ENCRE)
	b.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	b.add_theme_font_override("font", TITRE)
	b.add_theme_font_size_override("font_size", 28 if petite else 22)
	b.icon = icone
	b.add_theme_constant_override("h_separation", 9)
	b.custom_minimum_size = Vector2(54 if petite else 198, 43)

static func etiquette(l: Label, taille: int) -> void:
	l.add_theme_font_override("font", TITRE)
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", ENCRE)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2(7, 9)
	actualiser()

func _ligne(texte: String, image: Texture2D = null, taille := 18, gras := false) -> void:
	var font: Font = TITRE if gras else PLUME
	var largeur := LARGEUR - (70 if image else 38)
	var rang := ""
	var x := 51 if image else 20
	for mot in texte.split(" ", false):
		var suite := mot if rang.is_empty() else rang + " " + mot
		if not rang.is_empty() and font.get_string_size(suite, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x > largeur * 1.14:
			lignes.append({"x": x, "texte": rang, "icone": image, "police": font, "taille": taille})
			image = null
			rang = mot
		else:
			rang = suite
	lignes.append({"x": x, "texte": rang, "icone": image, "police": font, "taille": taille})

func actualiser() -> void:
	if not jeu or not jeu.get("bourse_cale"):
		return
	var etat: String = jeu.date_label.text + jeu.mousson_label.text + jeu.bourse_label.text + jeu.bourse_cale.text + str(jeu.jour() >= 0.5)
	if etat == dernier:
		return
	dernier = etat
	en_caisse = jeu.thalers
	lignes.clear()
	_ligne(jeu.mousson_label.text, null, 17)
	_ligne(jeu.bourse_label.text, THALER, 20, true)
	var fret := "ballot"
	for sorte in jeu.cale:
		if jeu.cale[sorte] > 0 and ResourceLoader.exists("res://art/icones/%s.png" % sorte):
			fret = sorte
			break
	for ligne in jeu.bourse_cale.text.split("\n", false):
		var ico := ANCRE
		if ligne.begins_with("Cale"):
			ico = load("res://art/icones/%s.png" % fret)
			if jeu.cale.is_empty() and "mouton" in ligne:
				ico = MOUTON
		elif ligne.begins_with("Vivres"):
			ico = BOURSE
		elif "mouton" in ligne:
			ico = MOUTON
		_ligne(ligne, ico, 17)
	_ligne(jeu.texte_but_carte(), ANCRE, 17)
	size = Vector2(LARGEUR, 104 + 24 * lignes.size())
	queue_redraw()

func _draw() -> void:
	if not jeu or dernier.is_empty():
		return
	draw_texture_rect(PAPIER, Rect2(Vector2.ZERO, size), false)
	var jour: String = jeu.date_label.text.replace("· 1 novembre", "· 1er novembre")
	draw_string(TITRE, Vector2(23, 42), jour, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, ENCRE)
	var y := 74
	for l in lignes:
		if l.icone:
			draw_texture_rect(l.icone, Rect2(24, y - 19, 26, 26), false)
		# Éviter un mot isolé sur une deuxième ligne, notamment le mois de la mission.
		var police: Font = l.police
		var largeur := police.get_string_size(l.texte, HORIZONTAL_ALIGNMENT_LEFT, -1, l.taille).x
		var facteur := minf(1.0, (LARGEUR - l.x - 19.0) / maxf(1.0, largeur))
		draw_set_transform(Vector2(l.x, y), 0.0, Vector2(facteur, 1.0))
		draw_string(police, Vector2.ZERO, l.texte, HORIZONTAL_ALIGNMENT_LEFT, -1, l.taille, ENCRE)
		draw_set_transform(Vector2.ZERO)
		y += 24
	var r := Rect2(54, y - 14, 288, 14)
	draw_texture_rect(JAUGE, r, false)
	var part: float = jeu.part_du_but()   # les paroles d'abord, puis la somme (revue, 58)
	if part > 0:
		draw_texture_rect_region(PLEIN, Rect2(r.position, Vector2(r.size.x * part, r.size.y)), Rect2(0, 0, PLEIN.get_width() * part, PLEIN.get_height()))
