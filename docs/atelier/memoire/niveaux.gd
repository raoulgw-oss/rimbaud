extends SceneTree
## Donne des versions lointaines (moins de triangles) à un décor qui n'en a pas. De près, le modèle ne change pas.
## godot --headless -s niveaux.gd -- res://…res [res://…res …]


func _initialize() -> void:
	for chemin in OS.get_cmdline_user_args():
		var source: ArrayMesh = load(chemin)
		var moule := ImporterMesh.new()
		for s in source.get_surface_count():
			var a := source.surface_get_arrays(s)
			if a[Mesh.ARRAY_INDEX] == null:
				a[Mesh.ARRAY_INDEX] = PackedInt32Array(range(a[Mesh.ARRAY_VERTEX].size()))
			var perso := 0
			for k in range(Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT, Mesh.ARRAY_FORMAT_CUSTOM3_SHIFT + 1, Mesh.ARRAY_FORMAT_CUSTOM_BITS):
				perso |= source.surface_get_format(s) & (Mesh.ARRAY_FORMAT_CUSTOM_MASK << k)
			var drapeaux := source.surface_get_format(s) & (Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES | Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
			moule.add_surface(source.surface_get_primitive_type(s), a, [], {}, source.surface_get_material(s), source.surface_get_name(s), perso | drapeaux)
		moule.generate_lods(60.0, 25.0, [])
		var sortie := moule.get_mesh()
		sortie.custom_aabb = source.custom_aabb
		sortie.resource_name = source.resource_name
		for s in sortie.get_surface_count():
			var d := RenderingServer.mesh_get_surface(sortie.get_rid(), s)
			var n := []
			for l in d.get("lods", []):
				n.append([snappedf(l.edge_length, .001), l.index_data.size() / (2 if d.vertex_count < 65536 else 4) / 3])
			print("NIVEAUX ", chemin.get_file(), " ", d.index_count / 3, " ", n)
		if OS.get_environment("ESSAI") == "":
			ResourceSaver.save(sortie, chemin, ResourceSaver.FLAG_COMPRESS)
	quit()
