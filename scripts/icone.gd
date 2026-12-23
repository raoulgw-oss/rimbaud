extends Control
## Petites icônes stylisées dessinées par le jeu (dattes, café, thaler).
## Si Codex livre art/icones/<sorte>.png, l'image peinte est utilisée à la place.

var sorte := "dattes"
var tex: Texture2D

const ENCRE := Color(0.24, 0.15, 0.08)


static func creer(s: String, taille: float = 40.0) -> Control:
	var i := new()
	i.sorte = s
	i.custom_minimum_size = Vector2(taille, taille)
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var chemin := "res://art/icones/%s.png" % s
	if ResourceLoader.exists(chemin):
		i.tex = load(chemin)
	elif ResourceLoader.exists("res://donnees/icones/%s.png" % s):
		i.tex = load("res://donnees/icones/%s.png" % s)   # icône provisoire, en attendant Codex
	return i


func _draw() -> void:
	var s := minf(size.x, size.y)
	if tex:
		draw_texture_rect(tex, Rect2(Vector2.ZERO, Vector2(s, s)), false)
		return
	var k := s / 64.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(k, k))
	match sorte:
		"thaler":
			_thaler()
		"dattes", "cafe", "sel":
			_sac(sorte == "cafe")
	draw_set_transform(Vector2.ZERO)


func _sac(cafe: bool) -> void:
	var toile := Color(0.80, 0.66, 0.44) if not cafe else Color(0.72, 0.64, 0.50)
	var ombre := toile.darkened(0.3)
	var sac := PackedVector2Array([
		Vector2(20, 14), Vector2(44, 14), Vector2(48, 22), Vector2(54, 40), Vector2(52, 54),
		Vector2(44, 60), Vector2(20, 60), Vector2(12, 54), Vector2(10, 40), Vector2(16, 22)])
	draw_colored_polygon(sac, toile)
	draw_colored_polygon(PackedVector2Array([Vector2(40, 16), Vector2(44, 14), Vector2(48, 22), Vector2(54, 40), Vector2(52, 54), Vector2(44, 60), Vector2(38, 60), Vector2(46, 44)]), ombre)
	# Col noué
	draw_colored_polygon(PackedVector2Array([Vector2(22, 4), Vector2(42, 4), Vector2(40, 14), Vector2(24, 14)]), toile.darkened(0.1))
	draw_line(Vector2(21, 14), Vector2(43, 14), ENCRE, 3.0)
	draw_polyline(sac + PackedVector2Array([sac[0]]), ENCRE, 2.0, true)
	# Trame de la toile
	for y in [28, 38, 48]:
		draw_line(Vector2(15, y), Vector2(49, y + 1), Color(ombre, 0.5), 1.0)
	if cafe:
		# Grains de café
		for p in [Vector2(26, 38), Vector2(37, 34), Vector2(32, 47)]:
			_grain(p)
	else:
		# Grappe de dattes
		draw_line(Vector2(32, 24), Vector2(32, 32), Color(0.35, 0.45, 0.15), 2.0)
		for p in [Vector2(25, 36), Vector2(32, 34), Vector2(39, 36), Vector2(28, 45), Vector2(36, 45), Vector2(32, 53)]:
			_datte(p)


func _datte(p: Vector2) -> void:
	var pts := PackedVector2Array()
	for i in 16:
		var a := TAU * i / 16.0
		pts.append(p + Vector2(cos(a) * 3.6, sin(a) * 5.4))
	draw_colored_polygon(pts, Color(0.48, 0.20, 0.08))
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.25, 0.09, 0.03), 1.2, true)
	draw_line(p + Vector2(-1, -3), p + Vector2(-1, 1), Color(1, 0.8, 0.6, 0.5), 1.0)


func _grain(p: Vector2) -> void:
	var pts := PackedVector2Array()
	for i in 16:
		var a := TAU * i / 16.0
		pts.append(p + Vector2(cos(a) * 6.0, sin(a) * 4.2).rotated(0.5))
	draw_colored_polygon(pts, Color(0.32, 0.18, 0.09))
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.15, 0.08, 0.03), 1.2, true)
	draw_line(p + Vector2(-5, -2).rotated(0.5), p + Vector2(5, 2).rotated(0.5), Color(0.12, 0.06, 0.02), 1.4)


func _thaler() -> void:
	var c := Vector2(32, 32)
	draw_circle(c + Vector2(2, 3), 26, Color(0, 0, 0, 0.25))
	draw_circle(c, 26, Color(0.80, 0.80, 0.84))
	draw_circle(c, 21, Color(0.90, 0.90, 0.93))
	draw_arc(c, 26, 0, TAU, 40, Color(0.42, 0.42, 0.48), 2.5, true)
	draw_arc(c, 21, 0, TAU, 40, Color(0.55, 0.55, 0.60), 1.2, true)
	# Grènetis
	for i in 24:
		var a := TAU * i / 24.0
		draw_circle(c + Vector2(cos(a), sin(a)) * 23.5, 0.9, Color(0.5, 0.5, 0.56))
	# Profil stylisé de l'impératrice
	var profil := PackedVector2Array([Vector2(28, 16), Vector2(36, 18), Vector2(40, 26), Vector2(38, 30), Vector2(41, 34), Vector2(37, 36), Vector2(38, 42), Vector2(32, 46), Vector2(26, 46), Vector2(24, 34), Vector2(23, 24)])
	draw_colored_polygon(profil, Color(0.70, 0.70, 0.76))
	draw_polyline(profil, Color(0.45, 0.45, 0.52), 1.2, true)
	draw_circle(Vector2(26, 22), 5, Color(0.66, 0.66, 0.72))
