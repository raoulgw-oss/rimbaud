extends SceneTree
## Donne des niveaux de détail aux modèles .res qui n'en ont pas : de près rien ne change,
## de loin la carte trace moins de triangles. Écrit sur place.
## Usage : godot --headless --path . -s docs/atelier/fusion/alleger.gd -- res://art/…/a.res …


func _initialize() -> void:
	for chemin in OS.get_cmdline_user_args():
		var m := load(chemin) as ArrayMesh
		if m == null:
			continue
		var lods := 0
		for i in m.get_surface_count():
			lods += RenderingServer.mesh_get_surface(m.get_rid(), i).get("lods", []).size()
		if lods > 0 or m.get_blend_shape_count() > 0:
			print("%s : déjà %d niveaux" % [chemin.get_file(), lods])
			continue
		var im := ImporterMesh.new()
		for i in m.get_surface_count():
			var a := m.surface_get_arrays(i)
			if a[Mesh.ARRAY_INDEX] == null:
				var st := SurfaceTool.new()
				st.create_from_arrays(a)
				st.index()
				a = st.commit_to_arrays()
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, m.surface_get_material(i), m.surface_get_name(i), m.surface_get_format(i) & (Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES | Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS | 0x1FFE000))
		im.generate_lods(60, 25, [])
		var n := im.get_mesh()
		n.custom_aabb = m.custom_aabb
		n.resource_name = m.resource_name
		var suite := []
		for i in n.get_surface_count():
			var d: Dictionary = RenderingServer.mesh_get_surface(n.get_rid(), i)
			var ligne := [n.surface_get_array_index_len(i) / 3]
			for l in d.get("lods", []):
				ligne.append("%d à %.3f" % [l.index_data.size() / (6 if n.surface_get_array_len(i) <= 65536 else 12), l.edge_length])
			suite.append(ligne)
		print(chemin.get_file(), " points ", m.surface_get_array_len(0), " -> ", n.surface_get_array_len(0), " ", suite)
		if OS.get_environment("ESSAI") == "":
			ResourceSaver.save(n, chemin, ResourceSaver.FLAG_COMPRESS)
	quit()
