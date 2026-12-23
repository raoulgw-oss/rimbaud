extends SceneTree
## Range les visages dans les cases libres de l'atlas de Zeila : pas d'image ni de matière en plus.
## godot --headless -s atlas.gd -- dossier   (les teintes suivent galerie.py)
const CASES := {"abdi": [0, 2, .80], "abban": [1, 2, .74], "commis": [2, 2, .86], "aine": [2, 1, .78], "cadet": [3, 1, .82], "pacha": [1, 3, .92], "houmed": [1, 0, .86], "garde": [2, 3, .84], "chamelier": [3, 3, .74]}
const ATLAS := "res://art/ports/zeila/portraits.res"


func _initialize() -> void:
	var t = load(ATLAS)
	var im: Image = t.get_image()
	print("ATLAS ", t.get_class(), " ", im.get_size(), " ", im.get_format())
	var fmt := im.get_format()
	im.clear_mipmaps()
	for nom in CASES:
		if not FileAccess.file_exists("%s/%s.png" % [OS.get_cmdline_user_args()[0], nom]):
			continue   # visage inchangé : sa case reste telle quelle
		var v := Image.load_from_file("%s/%s.png" % [OS.get_cmdline_user_args()[0], nom])
		v.convert(Image.FORMAT_RGB8)
		var c: Array = CASES[nom]
		v.adjust_bcs(1.0, 1.0, 1.0)
		for y in 256:
			for x in 256:
				var q := v.get_pixel(x, y)
				v.set_pixel(x, y, Color(q.r * c[2], q.g * c[2], q.b * c[2]))
		im.blit_rect(v, Rect2i(0, 0, 256, 256), Vector2i(c[0], c[1]) * 256)
	im.convert(fmt)
	im.generate_mipmaps()
	ResourceSaver.save(ImageTexture.create_from_image(im), ATLAS, ResourceSaver.FLAG_COMPRESS)
	quit()
