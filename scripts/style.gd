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

static func police_titre() -> Font:
	if _police_titre == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["DejaVu Serif", "Liberation Serif", "Noto Serif", "FreeSerif", "serif"])
		f.font_weight = 700
		_police_titre = f
	return _police_titre


static func police_texte() -> Font:
	if _police_texte == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["DejaVu Serif", "Liberation Serif", "Noto Serif", "FreeSerif", "serif"])
		_police_texte = f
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
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", couleur)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func bouton(texte: String, taille: int = 20) -> Button:
	var b := Button.new()
	b.text = texte
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", police_titre())
	b.add_theme_font_size_override("font_size", taille)
	for etat in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(etat, ENCRE)
	b.add_theme_color_override("font_disabled_color", Color(ENCRE, 0.4))
	var contenu := Vector4(26, 7, 26, 7)   # assez de place pour les rivets peints
	var n: StyleBox = cadre("bouton", 10, 1.0, contenu)
	var h: StyleBox = cadre("bouton_survol", 10, 1.0, contenu)
	var p: StyleBox = cadre("bouton_survol", 10, 1.0, contenu)
	var d: StyleBox = cadre("bouton", 10, 0.5, contenu)
	if p:
		(p as StyleBoxTexture).modulate_color = Color(0.85, 0.80, 0.72)
	if n == null or h == null:
		var nu := parchemin_uni(10)
		var hu := parchemin_uni(10)
		hu.bg_color = Color(1.0, 0.94, 0.80)
		hu.border_color = OR.darkened(0.2)
		hu.set_border_width_all(3)
		var pu := parchemin_uni(10)
		pu.bg_color = PARCHEMIN_FONCE
		n = nu
		h = hu
		p = pu
		d = parchemin_uni(10, 0.6)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("disabled", d)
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
