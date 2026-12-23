extends SceneTree
## Netteté des textes : même tableau, plusieurs réglages de police, à la taille réelle de la fenêtre.
## TAILLE=1600x900 ; images /tmp/tx/<taille>-<réglage>.png ; comparées à un navigateur.
const Style := preload("res://scripts/style.gd")


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var t := OS.get_environment("TAILLE").split("x")
	root.size = Vector2i(int(t[0]), int(t[1]))
	root.content_scale_size = Vector2i(1280, 720)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	for r in [["avant", 3, 4, 1, true], ["actuel", 3, 4, 1, false], ["retenu", 1, 3, 1, false], ["retenu-moitie", 1, 2, 1, false]]:
		root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT if r[4] else Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
		for p in [Style.police_titre(), Style.police_texte()]:
			p.hinting = r[1]
			p.subpixel_positioning = r[2]
			p.antialiasing = r[3]
		var fond := ColorRect.new()
		fond.color = Color("17262a")
		fond.size = Vector2(1280, 720)
		root.add_child(fond)
		var y := 20.0
		for l in [["Jour 3 · 3 novembre 1880", 20, true], ["À faire : Rencontrer Saïd à Aden (dattes) ou Abdi à Zeila (café) pour commercer", 17, false], ["218 thalers", 19, true], ["Cale 0 / 20 : vide", 17, false], ["« Des dattes d'Oman et de Bassora, les meilleures d'Aden. »", 18, false]]:
			var n := Style.label(l[0], l[1], l[2], Color("fff0cc"))
			n.position = Vector2(20, y)
			fond.add_child(n)
			y += 32 + (1 if OS.get_environment("DECALE") == "1" else 0)
		for i in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/tx/%s-%s.png" % [OS.get_environment("TAILLE") + OS.get_environment("DECALE"), r[0]])
		fond.free()
	quit()
