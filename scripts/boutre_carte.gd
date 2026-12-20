extends Node2D
## Le sambouk du joueur vu de dessus (dessin provisoire, en attendant l'image de Codex).
## Voile écrue barrée de rouge : c'est le joueur.

var voile_cote := 1.0   # 1 = voile à droite, -1 = voile à gauche
var voile_molle := false

const L := 56.0
const W := 16.0


func _draw() -> void:
	# Ombre portée sur l'eau
	var ombre := _coque(Vector2(3, 4))
	draw_colored_polygon(ombre, Color(0, 0, 0, 0.25))
	var coque := _coque(Vector2.ZERO)
	draw_colored_polygon(coque, Color(0.45, 0.28, 0.16))
	draw_polyline(coque + PackedVector2Array([coque[0]]), Color(0.20, 0.11, 0.06), 2.0)
	# Pont
	draw_colored_polygon(_coque(Vector2.ZERO, 0.72), Color(0.66, 0.48, 0.30))
	# Mât
	var mat := Vector2(6, 0)
	draw_circle(mat, 2.5, Color(0.25, 0.14, 0.08))
	# Voile latine : une vergue en biais et la toile gonflée du côté sous le vent
	var s := voile_cote
	var avant := mat + Vector2(22, -s * 3)
	var arriere := mat + Vector2(-26, s * 9)
	if voile_molle:
		var pts := PackedVector2Array([avant, mat + Vector2(-2, s * 2), arriere])
		draw_polyline(pts, Color(0.93, 0.88, 0.76), 4.0)
		draw_line(avant, arriere, Color(0.30, 0.18, 0.10), 1.5)
		return
	var ventre := mat + Vector2(-4, s * 20)
	var toile := PackedVector2Array([avant, ventre + Vector2(10, -s * 4), ventre, ventre + Vector2(-12, -s * 2), arriere])
	draw_colored_polygon(toile, Color(0.95, 0.90, 0.78))
	# Bande rouge
	var b1 := avant.lerp(ventre, 0.45)
	var b2 := arriere.lerp(ventre, 0.45)
	draw_line(b1, b2, Style.ROUGE, 3.0)
	draw_polyline(toile + PackedVector2Array([toile[0]]), Color(0.55, 0.45, 0.32), 1.2)
	draw_line(avant, arriere, Color(0.30, 0.18, 0.10), 2.0)


func _coque(decalage: Vector2, k: float = 1.0) -> PackedVector2Array:
	var l := L * 0.5 * k
	var w := W * 0.5 * k
	var pts := PackedVector2Array([
		Vector2(l, 0), Vector2(l * 0.55, -w * 0.9), Vector2(-l * 0.2, -w), Vector2(-l * 0.85, -w * 0.8),
		Vector2(-l, 0), Vector2(-l * 0.85, w * 0.8), Vector2(-l * 0.2, w), Vector2(l * 0.55, w * 0.9)])
	for i in pts.size():
		pts[i] += decalage
	return pts
