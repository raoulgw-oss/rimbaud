extends Node2D
## Berbera en novembre 1880, en attendant les calques de Codex (#53) : la foire d'hiver.
## Collines du Golis au loin, bâtiments égyptiens blanchis, minaret, centaines de huttes
## de nattes des marchands somalis, parcs à moutons, chameaux couchés. Fin d'après-midi,
## soleil à gauche (ouest).

const SOL := 292.0

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1875
	# Le Golis, très loin, bleuté par la brume
	var golis := PackedVector2Array([Vector2(-40, SOL), Vector2(-40, 214)])
	for i in 15:
		golis.append(Vector2(i * 95.0, 205.0 + 22.0 * sin(i * 1.7) + rng.randf_range(-8, 8)))
	golis.append(Vector2(1340, 210))
	golis.append(Vector2(1340, SOL))
	draw_colored_polygon(golis, Color(0.60, 0.52, 0.56))
	var plaine := PackedVector2Array([Vector2(-40, SOL), Vector2(-40, 252), Vector2(400, 246), Vector2(900, 256), Vector2(1340, 248), Vector2(1340, SOL)])
	draw_colored_polygon(plaine, Color(0.80, 0.64, 0.48))
	# La ville égyptienne : quelques grands bâtiments blancs à toit plat, un minaret
	for b in [[700.0, 46.0, 30.0], [760.0, 70.0, 38.0], [842.0, 40.0, 26.0], [930.0, 58.0, 34.0]]:
		var x: float = b[0]
		var w: float = b[1]
		var h: float = b[2]
		draw_rect(Rect2(x, SOL - h, w, h), Color(0.95, 0.88, 0.76))
		draw_rect(Rect2(x + w * 0.65, SOL - h, w * 0.35, h), Color(0.78, 0.64, 0.56))   # ombre à droite (soleil à gauche)
		for k in int(w / 12.0):
			draw_rect(Rect2(x + 4 + k * 12, SOL - h + 8, 4, 6), Color(0.35, 0.25, 0.22))
	draw_rect(Rect2(895, SOL - 64, 9, 64), Color(0.95, 0.88, 0.78))
	draw_rect(Rect2(900, SOL - 64, 4, 64), Color(0.76, 0.62, 0.55))
	draw_circle(Vector2(899.5, SOL - 66), 6.0, Color(0.95, 0.88, 0.78))
	# Le drapeau égyptien (rouge, croissant et étoiles blancs) sur le bâtiment du gouverneur
	draw_line(Vector2(780, SOL - 38), Vector2(780, SOL - 66), Color(0.25, 0.18, 0.12), 1.5)
	draw_rect(Rect2(781, SOL - 66, 16, 10), Color(0.80, 0.12, 0.10))
	draw_circle(Vector2(788, SOL - 61), 2.4, Color(1, 1, 1))
	draw_circle(Vector2(789, SOL - 61), 2.0, Color(0.80, 0.12, 0.10))
	# Les huttes de nattes de la foire, par centaines, de part et d'autre
	for i in 120:
		var x := rng.randf_range(80, 1260)
		if x > 690 and x < 1000 and rng.randf() < 0.7:
			continue
		var y := SOL - rng.randf_range(-2, 10)
		var r := rng.randf_range(7, 13)
		var c := Color(0.62, 0.48, 0.34).lerp(Color(0.80, 0.68, 0.50), rng.randf())
		draw_circle(Vector2(x, y), r, c)
		draw_rect(Rect2(x - r, y, r * 2, 3), c.darkened(0.25))
		draw_circle(Vector2(x + r * 0.35, y - r * 0.2), r * 0.55, c.darkened(0.12))   # ombre du côté droit
	# Parcs à moutons : enclos d'épineux et troupeaux (moutons blancs à tête noire)
	for parc: Vector2 in [Vector2(200, SOL + 2), Vector2(470, SOL + 4), Vector2(1110, SOL + 2)]:
		draw_arc(parc, 34.0, PI, TAU, 18, Color(0.45, 0.33, 0.22), 3.0)
		for k in 22:
			var p := parc + Vector2(rng.randf_range(-28, 28), rng.randf_range(-8, 2))
			draw_circle(p, 2.6, Color(0.95, 0.93, 0.86))
			draw_circle(p + Vector2(2.4, -0.8), 1.2, Color(0.10, 0.08, 0.07))
	# Chameaux couchés près des huttes
	for x in [320.0, 360.0, 600.0, 1180.0]:
		draw_circle(Vector2(x, SOL - 3), 5.0, Color(0.58, 0.44, 0.30))
		draw_line(Vector2(x + 4, SOL - 4), Vector2(x + 10, SOL - 12), Color(0.58, 0.44, 0.30), 2.5)
	# La jetée de pierre construite par les Égyptiens
	draw_rect(Rect2(560, SOL - 2, 150, 8), Color(0.70, 0.60, 0.50))
	draw_rect(Rect2(560, SOL + 6, 150, 3), Color(0.30, 0.25, 0.22, 0.6))
