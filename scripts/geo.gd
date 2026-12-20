class_name Geo
## Géographie de la carte marine peinte par Codex (art/carte/fond.png, 1280 × 720),
## prolongée vers le sud jusqu'à Berbera (art/carte/fond_sud.png, 1280 × 320, sous la première).
## Emprise : 42,20 à 45,94° E et 10,19 à 13,11° N, nord en haut ; même échelle partout.
## La terre et la mer se lisent dans un petit masque tiré de la carte (donnees/terre.png).

const TAILLE := Vector2(1280, 1040)

const PORTS := {
	"aden": {"nom": "Aden", "repere": Vector2(965, 103), "mouillage": Vector2(968, 130), "sortie": Vector2(955, 175)},
	"zeila": {"nom": "Zeila", "repere": Vector2(425, 610), "mouillage": Vector2(450, 604), "sortie": Vector2(490, 585)},
	# Tadjourah (11,79° N, 42,88° E) : au nord du golfe de Tadjourah (choix de Gwendal, 0.8)
	"tadjourah": {"nom": "Tadjourah", "repere": Vector2(236, 462), "mouillage": Vector2(244, 480), "sortie": Vector2(268, 494)},
	# Berbera (10,44° N, 45,03° E) : la foire d'hiver, au sud du golfe (nuit du 20-21 déc. 2026)
	"berbera": {"nom": "Berbera", "repere": Vector2(970, 930), "mouillage": Vector2(972, 905), "sortie": Vector2(980, 868)},
}

static var _masque: Image


static func _charger() -> void:
	if _masque == null:
		var tex: Texture2D = load("res://donnees/terre.png")
		_masque = tex.get_image()
		if _masque.is_compressed():
			_masque.decompress()


static func est_sur_terre(p: Vector2) -> bool:
	_charger()
	if p.x < 0 or p.y < 0 or p.x >= TAILLE.x or p.y >= TAILLE.y:
		return true
	var x := int(p.x / TAILLE.x * _masque.get_width())
	var y := int(p.y / TAILLE.y * _masque.get_height())
	return _masque.get_pixel(x, y).r > 0.5
