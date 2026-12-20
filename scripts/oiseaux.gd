extends Node2D
## Quelques oiseaux de mer qui planent lentement (petits dessins, très peu coûteux).

var oiseaux := []
var couleur := Color(0.20, 0.14, 0.12, 0.8)


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 4:
		oiseaux.append({"p": Vector2(rng.randf_range(0, 1280), rng.randf_range(40, 200)), "v": rng.randf_range(10, 22), "ph": rng.randf() * TAU, "t": rng.randf_range(0.7, 1.1)})


func _process(delta: float) -> void:
	for o in oiseaux:
		o.p.x += o.v * delta
		o.p.y += sin(o.ph * 0.3) * delta * 3.0
		o.ph += delta * 4.0
		if o.p.x > 1320:
			o.p.x = -40
	queue_redraw()


func _draw() -> void:
	for o in oiseaux:
		var w: float = 9.0 * o.t
		var batt: float = sin(o.ph) * 4.0 * o.t
		var p: Vector2 = o.p
		draw_polyline(PackedVector2Array([p + Vector2(-w, -batt), p + Vector2(-w * 0.4, -2), p, p + Vector2(w * 0.4, -2), p + Vector2(w, -batt)]), couleur, 1.6, true)
