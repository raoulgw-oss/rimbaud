extends SceneTree
## Images d'Aden rangées au plus juste, sans rien changer à l'écran.
## godot --headless -s docs/atelier/memoire/reduire.gd -- jour       après ombres_sol.py
## godot --headless -s docs/atelier/memoire/reduire.gd -- reliefs    deux couches au lieu de quatre
## godot --headless -s docs/atelier/memoire/reduire.gd -- moitie contact_piste sol
const PORT := "res://art/ports/aden/"


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	match a[0]:
		"jour":
			_ranger("jour_sol", Image.create_from_data(2048, 1024, true, Image.FORMAT_L8, FileAccess.get_file_as_bytes("/tmp/jour_sol.bin")))
		"reliefs":   # la matière ne lit que les deux pentes, jamais la troisième couche
			for n in ["damaged_plaster_nor_gl", "dirt_floor_nor_gl"]:
				var image: Image = load(PORT + n + ".jpg").get_image()
				image.convert(Image.FORMAT_RG8)
				_ranger(n, image)
		"moitie":    # taches floues : un point sur deux suffit (écart moyen 0,04 sur 255)
			for n in a.slice(1):
				var image: Image = load(PORT + n + ".res").get_image()
				var niveaux := image.has_mipmaps()
				image.clear_mipmaps()
				image.resize(image.get_width() / 2, image.get_height() / 2, Image.INTERPOLATE_BILINEAR)
				if niveaux:
					image.generate_mipmaps()
				_ranger(n, image)
	quit()


func _ranger(nom: String, image: Image) -> void:
	print(nom, " ", image.get_size(), " ", image.get_data().size() / 1048576.0, " Mo : ",
		ResourceSaver.save(ImageTexture.create_from_image(image), PORT + nom + ".res", ResourceSaver.FLAG_COMPRESS))
