extends Node2D
## Tadjourah en attendant les calques de Codex (#36) : montagnes du Goda, maisons basses
## blanchies à la chaux et petites mosquées, dans la lumière rose de l'aube.

func _draw() -> void:
	# Montagnes du Goda
	var mont := PackedVector2Array([Vector2(-60, 290), Vector2(80, 196), Vector2(210, 232), Vector2(360, 160),
		Vector2(520, 214), Vector2(690, 150), Vector2(860, 206), Vector2(1020, 170), Vector2(1180, 220), Vector2(1340, 190), Vector2(1340, 290)])
	draw_colored_polygon(mont, Color(0.55, 0.42, 0.46))
	var mont2 := PackedVector2Array([Vector2(-60, 290), Vector2(140, 236), Vector2(330, 252), Vector2(560, 228),
		Vector2(780, 250), Vector2(1000, 232), Vector2(1340, 256), Vector2(1340, 290)])
	draw_colored_polygon(mont2, Color(0.66, 0.50, 0.50))
	# Palmiers et maisons basses
	var rng := RandomNumberGenerator.new()
	rng.seed = 1880
	for i in 34:
		var x := 360.0 + i * 22.0 + rng.randf_range(-6, 6)
		var h := rng.randf_range(10, 22)
		var w := rng.randf_range(16, 26)
		draw_rect(Rect2(x, 290 - h, w, h), Color(0.96, 0.88, 0.84))
		draw_rect(Rect2(x + w * 0.6, 290 - h, w * 0.4, h), Color(0.84, 0.72, 0.72))
		if i % 5 == 2:
			draw_rect(Rect2(x + 4, 290 - h - 6, 3, 6), Color(0.30, 0.20, 0.18))
	for x in [520.0, 820.0, 1010.0]:
		# Petites mosquées : coupole et minaret trapu
		draw_rect(Rect2(x, 262, 40, 28), Color(0.97, 0.90, 0.86))
		draw_circle(Vector2(x + 20, 262), 13, Color(0.97, 0.90, 0.86))
		draw_rect(Rect2(x + 44, 240, 9, 50), Color(0.93, 0.85, 0.82))
	for x in [400.0, 470.0, 700.0, 940.0, 1100.0]:
		draw_line(Vector2(x, 292), Vector2(x + 4, 252), Color(0.32, 0.24, 0.20), 3.0)
		for a in 5:
			var ang := -PI * 0.5 + (a - 2) * 0.55
			draw_line(Vector2(x + 4, 252), Vector2(x + 4, 252) + Vector2(cos(ang), sin(ang) + 0.6) * 16, Color(0.24, 0.32, 0.22), 3.0)
