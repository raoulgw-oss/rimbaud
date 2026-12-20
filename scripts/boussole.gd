extends Control
## La boussole : d'où vient le vent, et les trois zones (face au vent, lent, il file).

var vent_de := 70.0   # degrés
var cap := 225.0      # cap du boutre
var cap_vise := 225.0
const R := 74.0

const C_ARRET := Color(0.72, 0.20, 0.15, 0.85)
const C_LENT := Color(0.90, 0.68, 0.22, 0.85)
const C_FILE := Color(0.30, 0.58, 0.35, 0.85)


func _ready() -> void:
	custom_minimum_size = Vector2(R * 2 + 40, R * 2 + 40)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


static func dir(bearing: float) -> Vector2:
	var r := deg_to_rad(bearing)
	return Vector2(sin(r), -cos(r))


func _secteur(c: Vector2, a0: float, a1: float, r0: float, r1: float, col: Color) -> void:
	var pts := PackedVector2Array()
	var n := 18
	for i in n + 1:
		pts.append(c + dir(lerpf(a0, a1, float(i) / n)) * r1)
	for i in n + 1:
		pts.append(c + dir(lerpf(a1, a0, float(i) / n)) * r0)
	draw_colored_polygon(pts, col)


func _voile(p: Vector2, sorte: int) -> void:
	# Petit dessin de voile : 2 = gonflée, 1 = molle, 0 = barrée
	var e := Style.ENCRE
	var mat_b := p + Vector2(-5, 8)
	var mat_h := p + Vector2(-5, -9)
	draw_line(mat_b, mat_h, e, 2.0)
	if sorte == 2:
		var pts := PackedVector2Array([mat_h, p + Vector2(4, -6), p + Vector2(8, 0), p + Vector2(5, 5), mat_b + Vector2(0, -1)])
		draw_colored_polygon(pts, Style.PARCHEMIN)
		draw_polyline(pts, e, 1.5)
	elif sorte == 1:
		var pts := PackedVector2Array([mat_h, p + Vector2(0, -4), p + Vector2(-2, 0), p + Vector2(1, 4), mat_b + Vector2(0, -1)])
		draw_polyline(pts, e, 1.5)
	else:
		var pts := PackedVector2Array([mat_h, p + Vector2(3, -1), mat_b + Vector2(0, -1)])
		draw_polyline(pts, e, 1.5)
		draw_line(p + Vector2(-9, -8), p + Vector2(7, 8), C_ARRET.darkened(0.3), 2.5)
		draw_line(p + Vector2(7, -8), p + Vector2(-9, 8), C_ARRET.darkened(0.3), 2.5)


func _draw() -> void:
	var c := size * 0.5
	var cadran := Style.texture_ui("boussole")
	if cadran:
		# Cadran peint par Codex (#25), centré en (90, 90)
		draw_texture_rect(cadran, Rect2(c - Vector2(90, 90), Vector2(180, 180)), false)
	else:
		draw_circle(c, R + 14, Color(Style.PARCHEMIN, 0.95))
		draw_arc(c, R + 14, 0, TAU, 64, Style.ENCRE_DOUCE, 2.0, true)
	# Les trois zones autour du vent
	var fa := Reglages.ANGLE_FACE_AU_VENT
	var le := Reglages.ANGLE_LENT
	_secteur(c, vent_de - fa, vent_de + fa, R * 0.55, R, C_ARRET)
	_secteur(c, vent_de + fa, vent_de + le, R * 0.55, R, C_LENT)
	_secteur(c, vent_de - le, vent_de - fa, R * 0.55, R, C_LENT)
	_secteur(c, vent_de + le, vent_de + 360 - le, R * 0.55, R, C_FILE)
	# Petits dessins de voile dans chaque zone
	_voile(c + dir(vent_de) * R * 0.78, 0)
	_voile(c + dir(vent_de + (fa + le) * 0.5) * R * 0.78, 1)
	_voile(c + dir(vent_de - (fa + le) * 0.5) * R * 0.78, 1)
	_voile(c + dir(vent_de + 180) * R * 0.78, 2)
	# Points cardinaux
	var f := Style.police_titre()
	for i in 4:
		var t: String = ["N", "E", "S", "O"][i]
		var p := c + dir(i * 90.0) * (R + 7) + Vector2(-5, 6)
		draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Style.ENCRE)
	# Flèche du vent (vient de l'extérieur vers le centre)
	var vd := dir(vent_de)
	var tail := c + vd * (R * 0.50)
	var head := c + vd * (R * 0.12)
	draw_line(tail, head, Color(0.15, 0.30, 0.55), 4.0)
	var side := Vector2(-vd.y, vd.x)
	draw_colored_polygon(PackedVector2Array([head - vd * 2, head + vd * 10 + side * 7, head + vd * 10 - side * 7]), Color(0.15, 0.30, 0.55))
	# Cap visé (pointillé) et cap du boutre
	draw_dashed_line(c, c + dir(cap_vise) * R * 0.95, Color(Style.ENCRE, 0.6), 2.0, 5.0)
	var cd := dir(cap)
	draw_line(c, c + cd * R * 0.98, Style.ROUGE, 3.5)
	draw_circle(c, 5, Style.ENCRE)
