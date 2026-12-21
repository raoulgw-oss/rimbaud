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

static func _police(fichier: String, poids: int) -> Font:
	## Les polices d'époque de Codex (art/polices, OFL) ; les symboles viennent d'une police du système
	var secours := SystemFont.new()
	secours.font_names = PackedStringArray(["DejaVu Sans", "DejaVu Serif", "Noto Sans Symbols", "FreeSerif", "sans-serif"])
	secours.font_weight = poids
	var c := "res://art/polices/%s.ttf" % fichier
	if ResourceLoader.exists(c):
		var f: FontFile = load(c)
		f.fallbacks = [secours]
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
	# Les grands cadres prennent le panneau peint de Codex (#25) ; les petits restent unis
	if radius >= 8:
		var peint := cadre("panneau", 24, minf(1.0, alpha + 0.04), Vector4(20, 14, 20, 14))
		if peint:
			return peint
	return parchemin_uni(radius, alpha)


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
