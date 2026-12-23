extends SceneTree
## Cuit les personnages posés : un maillage fixe, une matière partagée, des niveaux de détail.
## godot --headless -s cuire.gd -- dossier destination nom…
## Le visage garde tous ses points ; le reste s'allège de ce qu'on ne peut pas voir (ARETES, en mètres).
const ARETES := {"Peau": .0012, "Regard": 0.0, "Etoffe": .0032, "Tunique": .0030, "Cheveux": .0022, "Coiffe": .0026, "Livre": 0.0, "Cuir": .0022, "Fer": .0010, "Bois": .0015}
const PAS := .66


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	for nom in a.slice(2):
		_cuire("%s/%s.bin" % [a[0], nom], "%s/%s.res" % [a[1], nom])
	quit()


func _cuire(source: String, sortie: String) -> void:
	var f := FileAccess.open(source, FileAccess.READ)
	var tout := []
	tout.resize(Mesh.ARRAY_MAX)
	tout[0] = PackedVector3Array()
	tout[1] = PackedVector3Array()
	tout[Mesh.ARRAY_COLOR] = PackedColorArray()
	tout[Mesh.ARRAY_TEX_UV] = PackedVector2Array()
	var lots := []
	var seuils := {}
	for i in f.get_32():
		var nom := f.get_buffer(f.get_32()).get_string_from_utf8()
		var n := f.get_32()
		var m := f.get_32()
		var ar := []
		ar.resize(Mesh.ARRAY_MAX)
		ar[0] = f.get_buffer(n * 12).to_vector3_array()
		ar[1] = f.get_buffer(n * 12).to_vector3_array()
		ar[Mesh.ARRAY_COLOR] = f.get_buffer(n * 16).to_color_array()
		ar[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array()
		ar[Mesh.ARRAY_INDEX] = f.get_buffer(m * 4).to_int32_array()
		_ajouter(nom, ar, tout, lots, seuils)
	tout[Mesh.ARRAY_INDEX] = _indices(lots, 0.0)
	var niveaux := {}
	var s: Array = seuils.keys()
	s.sort()
	var dernier: int = tout[Mesh.ARRAY_INDEX].size()
	for x in s:
		var ind := _indices(lots, x)
		if ind.size() < dernier * PAS:
			niveaux[x] = ind
			dernier = ind.size()
	var maille := ArrayMesh.new()
	maille.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tout, [], niveaux, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	ResourceSaver.save(maille, sortie, ResourceSaver.FLAG_COMPRESS)
	var d := RenderingServer.mesh_get_surface(maille.get_rid(), 0)
	var poids: int = d.vertex_data.size() + d.attribute_data.size() + d.index_data.size()
	for l in d.get("lods", []):
		poids += l.index_data.size()
	print("CUIT %s : %d triangles, %d points, %.2f Mo, niveaux %s" % [sortie.get_file(), tout[Mesh.ARRAY_INDEX].size() / 3, tout[0].size(), poids / 1048576.0, niveaux.values().map(func(v): return v.size() / 3)])


func _ajouter(nom: String, a: Array, tout: Array, lots: Array, seuils: Dictionary) -> void:
	var n: int = a[0].size()
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a)
	im.generate_lods(60.0, 25.0, [])
	var echelle := [[0.0, a[Mesh.ARRAY_INDEX]]]
	for k in im.get_surface_lod_count(0):
		echelle.append([im.get_surface_lod_size(0, k), im.get_surface_lod_indices(0, k)])
	var base := 0
	for i in echelle.size():
		if echelle[i][0] <= ARETES.get(nom, .003):
			base = i
	echelle = echelle.slice(base)
	echelle[0][0] = 0.0
	var neuf := PackedInt32Array()
	neuf.resize(n)
	neuf.fill(-1)
	var gardes := PackedInt32Array()
	for e in echelle:
		var ind: PackedInt32Array = e[1]
		for k in ind.size():
			if neuf[ind[k]] < 0:
				neuf[ind[k]] = gardes.size()
				gardes.append(ind[k])
			ind[k] = neuf[ind[k]]
		e[1] = ind
		if e[0] > 0.0:
			seuils[e[0]] = true
	lots.append([tout[0].size(), echelle])
	for k in [0, 1, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV]:
		for i in gardes:
			tout[k].append(a[k][i])
	print("  %-9s %6d -> %6d triangles (arête %.4f)" % [nom, a[Mesh.ARRAY_INDEX].size() / 3, echelle[0][1].size() / 3, im.get_surface_lod_size(0, base - 1) if base else 0.0])


func _indices(lots: Array, seuil: float) -> PackedInt32Array:
	var r := PackedInt32Array()
	for lot in lots:
		var pris: PackedInt32Array = lot[1][0][1]
		for niveau in lot[1]:
			if niveau[0] <= seuil:
				pris = niveau[1]
		for k in pris:
			r.append(k + lot[0])
	return r
