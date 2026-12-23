extends SceneTree
## Les chemins automatiques du plan M : longueur, détour, et comparaison avec une grille fine
class Faux:
	extends RefCounted
	var scene
	func libre(p): return scene.libre(p)
func _initialize() -> void:
	_go.call_deferred()
func _long(d: Vector2, c: Array) -> float:
	var l := 0.0
	for p in c:
		l += d.distance_to(p); d = p
	return l
func _go() -> void:
	for port in [["zeila", "res://art/ports/zeila/zeila.tscn", ["arrivee_bateau", "porte_abdi", "porte_caravanserail", "porte_gouverneur", "pnj_abban", "pnj_pacha"]],
			["aden", "res://art/ports/aden/aden.tscn", ["embarquer", "pied_passerelle", "porte_said", "porte_bardey", "pnj_cowasjee"]]]:
		if not ResourceLoader.exists(port[1]): continue
		var s = load(port[1]).instantiate()
		root.add_child(s)
		for i in 5: await process_frame
		var plan = load("res://scripts/plan_port.gd").new()
		plan.scene = s
		var reps := {}
		for r in port[2]:
			var n = s.get_node_or_null("Reperes/" + r)
			if n: reps[r] = Vector2(n.global_position.x, n.global_position.z)
		if port[0] == "aden":
			reps["marche"] = Vector2(0, -11); reps["douane"] = Vector2(23, 1.6)
		for a in reps:
			for b in reps:
				if a == b: continue
				var de: Vector2 = reps[a]
				if not s.libre(de):
					var t := false
					for r in 20:
						for k in 16:
							var q = de + Vector2.RIGHT.rotated(k * TAU / 16) * r * 0.15
							if s.libre(q): de = q; t = true; break
						if t: break
				var c: Array = plan.chemin(de, reps[b], 1.0)
				var l := _long(de, c)
				if a in ["arrivee_bateau", "embarquer"] or l > 1.5 * de.distance_to(reps[b]) or c.is_empty():
					print("CHEMIN ", port[0], " ", a, " → ", b, " : ", snappedf(l, 0.1), " m, à vol d'oiseau ", snappedf(de.distance_to(reps[b]), 0.1), "  ", c.map(func(p): return p.snappedf(0.1)))
		if port[0] == "zeila":
			var d0: Vector2 = reps["arrivee_bateau"]
			for via in [Vector2(-28, -24), Vector2(0, -24), Vector2(0, -56)]:
				var c1: Array = plan.chemin(d0, via, 0.5)
				var c2: Array = plan.chemin(c1[-1] if c1 else d0, reps["porte_caravanserail"], 1.0)
				print("VIA ", via, " : ", snappedf(_long(d0, c1) + _long(c1[-1] if c1 else d0, c2), 0.1), " ", (c1 + c2).map(func(p): return p.snappedf(0.1)))
		plan.free()
		s.queue_free()
		await process_frame
	quit()
