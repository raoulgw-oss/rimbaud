extends SceneTree
## Captures des deux ports sans le marché : godot --path . -s res://scripts/test/captures_port.gd

func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	for id in ["aden", "zeila", "tadjourah", "berbera"]:
		var p: Node2D = load("res://scripts/port.gd").new()
		root.add_child(p)
		p.construire(id)
		for i in 420:
			await process_frame
		var img := root.get_texture().get_image()
		img.save_png("/tmp/cap/port-%s.png" % id)
		p.queue_free()
		await process_frame
	quit()
