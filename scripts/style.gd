class_name Style
## Couleurs et boîtes de l'interface : texte sépia foncé sur parchemin clair.

const ENCRE := Color(0.24, 0.15, 0.08)
const ENCRE_DOUCE := Color(0.38, 0.27, 0.16)
const PARCHEMIN := Color(0.95, 0.89, 0.76)
const PARCHEMIN_FONCE := Color(0.86, 0.77, 0.60)
const OR := Color(1.0, 0.80, 0.35)
const ROUGE := Color(0.70, 0.16, 0.12)

static var _police_titre: Font
static var _police_texte: Font

static func _nette(f: Font) -> void:
	## Même tracé qu'un navigateur (comparé à Chromium, captures_textes.gd) : lettres placées au
	## quart de pixel, donc espacées régulièrement, et redressement léger
	f.set("hinting", TextServer.HINTING_LIGHT)
	f.set("subpixel_positioning", TextServer.SUBPIXEL_POSITIONING_ONE_QUARTER)


static func _police(fichier: String, poids: int) -> Font:
	## Les polices d'époque de Codex (art/polices, OFL) ; les symboles viennent d'une police du système
	var secours := SystemFont.new()
	secours.font_names = PackedStringArray(["DejaVu Sans", "DejaVu Serif", "Noto Sans Symbols", "FreeSerif", "sans-serif"])
	secours.font_weight = poids
	var c := "res://art/polices/%s.ttf" % fichier
	if ResourceLoader.exists(c):
		var f: FontFile = load(c)
		f.fallbacks = [secours]
		_nette(f)
		_nette(secours)
		return f
	var sf := SystemFont.new()
	sf.font_names = PackedStringArray(["DejaVu Serif", "Liberation Serif", "Noto Serif", "FreeSerif", "serif"])
	sf.font_weight = poids
	return sf


static func police_titre() -> Font:
	if _police_titre == null:
		_police_titre = _police("titre", 700)
	return _police_titre


static func police_texte() -> Font:
	if _police_texte == null:
		_police_texte = _police("texte", 500)
	return _police_texte


static var _textures := {}

static func texture_ui(nom: String) -> Texture2D:
	## Les cadres peints par Codex (art/ui/*.png), ou null s'ils manquent
	if not _textures.has(nom):
		var chemin := "res://art/ui/%s.png" % nom
		_textures[nom] = load(chemin) if ResourceLoader.exists(chemin) else null
	return _textures[nom]


static func cadre(nom: String, marge: float, alpha: float = 1.0, contenu := Vector4(16, 10, 16, 10)) -> StyleBoxTexture:
	## Cadre peint étirable en 9 parts (coins intacts). contenu = marges gauche, haut, droite, bas du texte.
	var tex := texture_ui(nom)
	if tex == null:
		return null
	var s := StyleBoxTexture.new()
	s.texture = tex
	s.set_texture_margin_all(marge)
	s.content_margin_left = contenu.x
	s.content_margin_top = contenu.y
	s.content_margin_right = contenu.z
	s.content_margin_bottom = contenu.w
	s.modulate_color = Color(1, 1, 1, alpha)
	return s


static func parchemin(radius: int = 10, alpha: float = 0.94) -> StyleBox:
	# Gwendal (21 déc., 18 h 22) : plus de fenêtres pâles. Toutes les fenêtres et cartouches
	# prennent le bleu nuit du bandeau, filet d'or ; leurs textes s'éclaircissent tout seuls
	# (voir eclaircir, branché sur l'arbre des scènes par jeu.gd).
	return bandeau_bleu(radius, alpha)


static func bandeau_bleu(radius: int = 9, alpha: float = 0.94) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(Color("172528"), maxf(alpha, 0.9))
	s.border_color = Color(OR, 0.35)
	s.set_border_width_all(1)
	s.set_corner_radius_all(clampi(radius, 6, 10))
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	s.shadow_color = Color(0, 0, 0, 0.3)
	s.shadow_size = 5
	s.shadow_offset = Vector2(0, 2)
	s.set_meta("bandeau", true)
	return s


## Les textes posés sur un bandeau bleu : l'encre brune devient crème, les couleurs vives s'éclaircissent
static func couleur_sur_bleu(c: Color) -> Color:
	if c.get_luminance() >= 0.45:
		return c
	var a := maxf(c.a, 0.95)   # l'encre à demi transparente devenait grise sur le bleu
	if c.s > 0.45 and c.v > 0.4:   # couleurs vives (rouge, vert), pas l'encre brune
		return Color(c.lightened(0.5), a)
	var douce := c.get_luminance() > 0.22
	return Color(Color("d9cfb8") if douce else Color("fff0d3"), a)


static func _sur_bandeau(n: Node) -> bool:
	var p := n.get_parent()
	for i in 8:
		if p == null:
			return false
		if p is PanelContainer:
			var sb: StyleBox = (p as PanelContainer).get_theme_stylebox("panel")
			if sb and sb.has_meta("bandeau"):
				return true
		p = p.get_parent()
	return false


static func eclaircir(n: Node) -> void:
	if not (n is Label or n is RichTextLabel) or not _sur_bandeau(n):
		return
	var cle := "font_color" if n is Label else "default_color"
	var c: Color = (n as Control).get_theme_color(cle)
	var claire := couleur_sur_bleu(c)
	if claire != c:
		(n as Control).add_theme_color_override(cle, claire)


static func parchemin_uni(radius: int = 10, alpha: float = 0.94) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(PARCHEMIN, alpha)
	s.border_color = Color(ENCRE_DOUCE, 0.85)
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 6
	s.shadow_offset = Vector2(0, 3)
	return s


static func label(texte: String, taille: int = 20, titre: bool = false, couleur: Color = ENCRE) -> Label:
	var l := Label.new()
	l.text = texte
	l.add_theme_font_override("font", police_titre() if titre else police_texte())
	# Charte des textes de Codex (#57) : 17 px au moins, 2 px d'interligne en plus
	l.add_theme_font_size_override("font_size", maxi(taille, 17))
	l.add_theme_constant_override("line_spacing", 2)
	l.add_theme_color_override("font_color", couleur)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


const TEXTE_CLAIR := Color("fff0cc")     # sur les boutons bleus
const TEXTE_BRUN := Color("302317")      # sur les boutons clairs
const TEXTE_INACTIF := Color("eee7d9")

static func bouton(texte: String, taille: int = 20, sorte := "action") -> Button:
	## sorte : action (bleu), secondaire (clair), retour, lot — fonds peints par Codex (art/ui/boutons)
	var b := Button.new()
	b.text = texte
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", police_titre())
	b.add_theme_font_size_override("font_size", taille)
	var bleu := sorte == "action"
	b.add_theme_color_override("font_color", TEXTE_CLAIR if bleu else TEXTE_BRUN)
	for etat in ["font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(etat, TEXTE_CLAIR)
	b.add_theme_color_override("font_disabled_color", TEXTE_INACTIF)
	b.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.35))
	b.add_theme_constant_override("shadow_offset_x", 0)
	b.add_theme_constant_override("shadow_offset_y", 1)
	var cote := 12.0 if sorte == "lot" else 24.0
	var etats := {"normal": "normal", "hover": "survol", "pressed": "appui", "disabled": "inactif"}
	var ok := true
	for etat in etats:
		var tex := texture_ui("boutons/%s_%s" % [sorte, etats[etat]])
		if tex == null:
			ok = false
			break
		var st := StyleBoxTexture.new()
		st.texture = tex
		st.texture_margin_left = cote
		st.texture_margin_right = cote
		st.texture_margin_top = 12
		st.texture_margin_bottom = 15
		# Libellé 2 px au-dessus du milieu ; descendu de 3 px à l'appui
		var bas := 3.0 if etat == "pressed" else 0.0
		st.content_margin_left = cote + 6
		st.content_margin_right = cote + 6
		st.content_margin_top = 10 + bas
		st.content_margin_bottom = 14 - bas
		b.add_theme_stylebox_override(etat, st)
	if ok:
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.custom_minimum_size = Vector2(0, 54 if sorte == "lot" else (52 if sorte == "retour" else 56))
		return b
	# Sans les fonds de Codex : boutons de parchemin
	for etat in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(etat, ENCRE)
	b.add_theme_color_override("font_disabled_color", Color(ENCRE, 0.4))
	var nu := parchemin_uni(10)
	var hu := parchemin_uni(10)
	hu.bg_color = Color(1.0, 0.94, 0.80)
	hu.border_color = OR.darkened(0.2)
	hu.set_border_width_all(3)
	var pu := parchemin_uni(10)
	pu.bg_color = PARCHEMIN_FONCE
	b.add_theme_stylebox_override("normal", nu)
	b.add_theme_stylebox_override("hover", hu)
	b.add_theme_stylebox_override("pressed", pu)
	b.add_theme_stylebox_override("disabled", parchemin_uni(10, 0.6))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b


static func lueur() -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 64
	t.height = 64
	return t


# ---------- Les boutons des bandeaux bleus (Gwendal, 21 déc. 17 h 50 : trois propositions) ----------
# A « Filet doré » : fond transparent, filet d'or fin ; le bouton s'éclaire au survol.
# B « Liste numérotée » : les choix en colonne à droite, chacun avec sa touche (1, 2, 3).
# C « Plaque de laiton » : le choix principal en laiton plein, les autres en simple contour.
static var modele_bandeau := "B"   # choisi par Gwendal (17 h 56) : liste numérotée

const LAITON := Color("d4a556")
const LAITON_SOMBRE := Color("8a6228")
const CLAIR_BANDEAU := Color("fff0d3")


static func _boite(fond: Color, bord: Color, epaisseur: float, rayon: int, marges: Vector4) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fond
	s.border_color = bord
	s.set_border_width_all(int(epaisseur))
	s.set_corner_radius_all(rayon)
	s.content_margin_left = marges.x
	s.content_margin_top = marges.y
	s.content_margin_right = marges.z
	s.content_margin_bottom = marges.w
	s.anti_aliasing = true
	return s


static func bouton_bandeau(texte: String, principal := false, taille := 17, touche := 0) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", police_titre())
	b.add_theme_font_size_override("font_size", taille)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.text = texte
	var etats := {}
	var coul := {}
	match modele_bandeau:
		"B":
			# Gwendal (17 h 56) : la liste numérotée, sans accolade ; le numéro dans un repère
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			var m := Vector4(44 if touche > 0 else 14, 6, 12, 7)
			var n := _boite(Color(1, 1, 1, 0.0), Color(0, 0, 0, 0), 0, 6, m)
			var h := n.duplicate()
			h.bg_color = Color(1, 0.94, 0.8, 0.09)
			var p := h.duplicate()
			p.bg_color = Color(1, 0.94, 0.8, 0.16)
			etats = {"normal": n, "hover": h, "pressed": p, "disabled": n}
			coul = {"font_color": CLAIR_BANDEAU, "font_hover_color": OR, "font_pressed_color": OR}
			if touche > 0:
				var rep := Control.new()
				rep.mouse_filter = Control.MOUSE_FILTER_IGNORE
				rep.position = Vector2(8, 0)
				rep.size = Vector2(28, 36)
				b.add_child(rep)
				b.resized.connect(func(): rep.size.y = b.size.y)
				b.mouse_entered.connect(rep.queue_redraw)
				b.mouse_exited.connect(rep.queue_redraw)
				rep.draw.connect(func(): _repere_choix(rep, touche, b.is_hovered()))
		"C":
			var m := Vector4(20, 6, 20, 8)
			if principal:
				var n := _boite(LAITON, LAITON_SOMBRE, 0, 17, m)
				n.border_width_bottom = 3
				n.shadow_color = Color(0, 0, 0, 0.35)
				n.shadow_size = 3
				n.shadow_offset = Vector2(0, 2)
				var h := n.duplicate()
				h.bg_color = LAITON.lightened(0.15)
				var p := n.duplicate()
				p.bg_color = LAITON.darkened(0.1)
				p.border_width_bottom = 1
				p.content_margin_top = m.y + 2
				p.content_margin_bottom = m.w - 2
				etats = {"normal": n, "hover": h, "pressed": p, "disabled": _boite(Color(LAITON, 0.35), LAITON_SOMBRE, 0, 17, m)}
				coul = {"font_color": Color("2a1a0c"), "font_hover_color": Color("2a1a0c"), "font_pressed_color": Color("2a1a0c")}
			else:
				var n := _boite(Color(0, 0, 0, 0), Color(LAITON, 0.8), 1.5, 17, m)
				var h := n.duplicate()
				h.bg_color = Color(LAITON, 0.15)
				var p := n.duplicate()
				p.bg_color = Color(LAITON, 0.28)
				etats = {"normal": n, "hover": h, "pressed": p, "disabled": _boite(Color(0, 0, 0, 0), Color(LAITON, 0.3), 1.5, 17, m)}
				coul = {"font_color": LAITON, "font_hover_color": Color("ffd98f"), "font_pressed_color": Color("ffd98f")}
		_:
			var m := Vector4(18, 6, 18, 7)
			var n := _boite(Color(1, 0.94, 0.8, 0.04), Color(OR, 0.75), 1.0, 6, m)
			var h := n.duplicate()
			h.bg_color = Color(OR, 0.20)
			h.border_color = OR
			var p := n.duplicate()
			p.bg_color = Color(OR, 0.32)
			etats = {"normal": n, "hover": h, "pressed": p, "disabled": _boite(Color(0, 0, 0, 0), Color(OR, 0.25), 1.0, 6, m)}
			coul = {"font_color": CLAIR_BANDEAU, "font_hover_color": Color.WHITE, "font_pressed_color": Color.WHITE}
	for e in etats:
		b.add_theme_stylebox_override(e, etats[e])
	for c in coul:
		b.add_theme_color_override(c, coul[c])
	b.add_theme_color_override("font_disabled_color", Color(CLAIR_BANDEAU, 0.35))
	return b


## Le repère devant un choix du bandeau B : « touche » (de clavier), « losange » ou « piece » (d'or)
static var repere_choix := "violet"   # Gwendal (18 h 01) : la touche violette à contour


static func _repere_choix(c: Control, n: int, survol: bool) -> void:
	var centre := Vector2(13, c.size.y * 0.5)
	var or_vif := OR.lightened(0.2) if survol else OR
	var police := police_titre()
	var chiffre := str(n)
	var taille := 15
	var w := police.get_string_size(chiffre, HORIZONTAL_ALIGNMENT_LEFT, -1, taille)
	var pos := centre + Vector2(-w.x * 0.5, police.get_ascent(taille) * 0.5 - 2)
	match repere_choix:
		"violet":
			var r := Rect2(centre - Vector2(13, 13), Vector2(26, 26))
			var fond := StyleBoxFlat.new()
			fond.bg_color = Color("3a2458") if survol else Color("2c1c42")
			fond.border_color = Color("b48cf0") if survol else Color("9664dc")
			fond.set_border_width_all(2)
			fond.set_corner_radius_all(5)
			fond.anti_aliasing = true
			c.draw_style_box(fond, r)
			var filet := StyleBoxFlat.new()
			filet.draw_center = false
			filet.border_color = Color("d6b26e")
			filet.set_border_width_all(1)
			filet.set_corner_radius_all(2)
			filet.anti_aliasing = true
			c.draw_style_box(filet, r.grow(-4))
			c.draw_string(police, pos + Vector2(0, -1), chiffre, HORIZONTAL_ALIGNMENT_LEFT, -1, taille, Color("d6baff"))
		"losange":
			var r := 12.5
			var pts := PackedVector2Array([centre + Vector2(0, -r), centre + Vector2(r, 0), centre + Vector2(0, r), centre + Vector2(-r, 0)])
			c.draw_colored_polygon(pts, or_vif)
			c.draw_string(police, pos, chiffre, HORIZONTAL_ALIGNMENT_LEFT, -1, taille, Color("2a1a0c"))
		"piece":
			c.draw_circle(centre, 12.0, LAITON_SOMBRE)
			c.draw_circle(centre, 11.0, or_vif)
			c.draw_arc(centre, 8.6, 0, TAU, 32, Color(LAITON_SOMBRE, 0.7), 1.0, true)
			c.draw_string(police, pos, chiffre, HORIZONTAL_ALIGNMENT_LEFT, -1, taille, Color("2a1a0c"))
		_:
			var r := Rect2(centre - Vector2(12, 12), Vector2(24, 24))
			var fond := StyleBoxFlat.new()
			fond.bg_color = Color(OR, 0.22 if survol else 0.08)
			fond.border_color = or_vif
			fond.set_border_width_all(1)
			fond.border_width_bottom = 3
			fond.set_corner_radius_all(4)
			fond.anti_aliasing = true
			c.draw_style_box(fond, r)
			c.draw_string(police, pos + Vector2(0, -1), chiffre, HORIZONTAL_ALIGNMENT_LEFT, -1, taille, or_vif)


## Un texte sur bandeau bleu dont les mots importants (lieux, quantités, primes, dates) ressortent en rouge
static func texte_marque(texte: String, taille := 18, titre := false, couleur := Color("fff0d3"), largeur := 420.0) -> RichTextLabel:
	var l := RichTextLabel.new()
	l.bbcode_enabled = true
	l.fit_content = true
	l.scroll_active = false
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(largeur, 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var police := police_titre() if titre else police_texte()
	l.add_theme_font_override("normal_font", police)
	l.add_theme_font_override("bold_font", police_titre())
	l.add_theme_font_size_override("normal_font_size", maxi(taille, 17))
	l.add_theme_font_size_override("bold_font_size", maxi(taille, 17))
	l.add_theme_color_override("default_color", couleur)
	l.text = preload("res://scripts/rencontre.gd").marquer(texte)
	return l
