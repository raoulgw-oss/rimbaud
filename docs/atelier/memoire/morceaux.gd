extends SceneTree
## Les peintures de référence d'Aden (façades, échoppe de Saïd, agence, Rimbaud) font 8 Mo chacune
## sur la carte, et le décor n'en montre que 3 à 13 %. Ce programme et morceaux.py ne gardent que
## les morceaux montrés, au même point près : même image, cinq fois moins de mémoire.
## godot --headless -s docs/atelier/memoire/morceaux.gd -- lire /tmp/mor
## python3 docs/atelier/memoire/morceaux.py /tmp/mor
## godot --headless --import
## godot --headless -s docs/atelier/memoire/morceaux.gd -- ecrire /tmp/mor
const PORT := "res://art/ports/aden/"
const SCENES := {"echoppe_aden": "boutiques", "maison_aden": "boutiques", "facade": "facades", "arthur_aden": "arthur"}


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	for nom: String in SCENES:
		var paquet: PackedScene = load(PORT + nom + ".scn")
		var racine := paquet.instantiate()
		for piece: MeshInstance3D in racine.find_children("*", "MeshInstance3D", true, false):
			if a[0] == "lire":
				_lire(piece, a[1] + "/" + nom)
			else:
				_ecrire(piece, a[1] + "/" + nom, SCENES[nom])
		if a[0] == "ecrire":
			var sortie := PackedScene.new()
			sortie.pack(racine)
			ResourceSaver.save(sortie, PORT + nom + ".scn", ResourceSaver.FLAG_COMPRESS)
	quit()


func _lire(piece: MeshInstance3D, base: String) -> void:
	for k in piece.mesh.get_surface_count():
		var image: Texture2D = piece.mesh.surface_get_material(k).albedo_texture
		if image == null:
			continue
		var nom := image.resource_path.get_file().get_basename()
		image.get_image().save_png(base.get_base_dir() + "/" + nom + ".png")
		var t := piece.mesh.surface_get_arrays(k)
		var f := FileAccess.open("%s-%s-%d-%s.bin" % [base, piece.name, k, nom], FileAccess.WRITE)
		f.store_32(t[Mesh.ARRAY_VERTEX].size())
		f.store_32(t[Mesh.ARRAY_INDEX].size())
		for c in [Mesh.ARRAY_TEX_UV, Mesh.ARRAY_INDEX, Mesh.ARRAY_VERTEX, Mesh.ARRAY_COLOR]:
			f.store_buffer(t[c].to_byte_array())


func _ecrire(piece: MeshInstance3D, base: String, planche: String) -> void:
	var neuf := ArrayMesh.new()
	for k in piece.mesh.get_surface_count():
		var t := piece.mesh.surface_get_arrays(k)
		var matiere: StandardMaterial3D = piece.mesh.surface_get_material(k)
		if matiere.albedo_texture:
			var nom := matiere.albedo_texture.resource_path.get_file().get_basename()
			var uv := FileAccess.get_file_as_bytes("%s-%s-%d-%s.uv" % [base, piece.name, k, nom]).to_vector2_array()
			assert(uv.size() == t[Mesh.ARRAY_TEX_UV].size())
			t[Mesh.ARRAY_TEX_UV] = uv
			matiere.albedo_texture = load(PORT + "morceaux_" + planche + ".png")
		var niveaux := {}
		var n: int = t[Mesh.ARRAY_VERTEX].size()
		for l in RenderingServer.mesh_get_surface(piece.mesh.get_rid(), k).get("lods", []):
			var i := PackedInt32Array()
			if n > 65535:
				i = l.index_data.to_int32_array()
			else:
				i.resize(l.index_data.size() / 2)
				for j in i.size():
					i[j] = l.index_data.decode_u16(j * 2)
			niveaux[l.edge_length] = i
		# Points serrés : au pire 0,1 mm d'écart sur la plus grande pièce. Sans tangentes : elles ne
		# servent à aucune matière, et une tangente de travers fausse les normales serrées.
		t[Mesh.ARRAY_TANGENT] = null
		neuf.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t, [], niveaux, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		neuf.surface_set_material(k, matiere)
		neuf.surface_set_name(k, piece.mesh.surface_get_name(k))
	neuf.resource_name = piece.mesh.resource_name
	piece.mesh = neuf
