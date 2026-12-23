extends SceneTree
## Le premier niveau de détail d'un personnage devient son modèle de près : moitié moins de
## triangles, et moins de points à recalculer quand le squelette bouge. Les petites pièces du
## regard (yeux, paupières, sourcils) gardent leur dessin complet : allégées, elles perdaient la
## pupille.
## godot --headless -s docs/atelier/memoire/premier_niveau.gd -- modele.scn arête x,y,z,x,y,z
## arête : écart maximal accepté de près (m). 0,0004 ne se voit à aucune distance du jeu.
## Les six nombres : boîte du regard, au repos ; « 0,0,0,0,0,0 » s'il n'y en a pas.
const REGARD_LOIN := .012   # au-delà de cet écart, le regard s'allège aussi


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var arete := float(a[1])
	var b := a[2].split_floats(",")
	var boite := AABB(Vector3(b[0], b[1], b[2]), Vector3(b[3] - b[0], b[4] - b[1], b[5] - b[2]))
	var paquet: PackedScene = load(a[0])
	var racine := paquet.instantiate()
	for piece: MeshInstance3D in racine.find_children("*", "MeshInstance3D", true, false):
		if piece.mesh.get_blend_shape_count() > 0:
			print("FORMES gardées : ", piece.name)
			continue
		var neuf := ArrayMesh.new()
		for k in piece.mesh.get_surface_count():
			_surface(piece.mesh, k, arete, boite, neuf)
		neuf.resource_name = piece.mesh.resource_name
		piece.mesh = neuf
	var sortie := PackedScene.new()
	sortie.pack(racine)
	ResourceSaver.save(sortie, a[0], ResourceSaver.FLAG_COMPRESS)
	quit()


func _surface(m: Mesh, k: int, arete: float, boite: AABB, neuf: ArrayMesh) -> void:
	var t := m.surface_get_arrays(k)
	var n: int = t[Mesh.ARRAY_VERTEX].size()
	var niveaux := [[0.0, t[Mesh.ARRAY_INDEX]]]
	for l in RenderingServer.mesh_get_surface(m.get_rid(), k).get("lods", []):
		niveaux.append([l.edge_length, _lire(l.index_data, n)])
	var regard := _regard(t[Mesh.ARRAY_VERTEX], t[Mesh.ARRAY_INDEX], boite)
	var fin: PackedInt32Array = _trier(niveaux[0][1], regard, true)
	var base := 0
	for i in niveaux.size():
		if niveaux[i][0] <= arete:
			base = i
	var suite := []
	for i in range(base, niveaux.size()):
		var ind: PackedInt32Array = niveaux[i][1]
		if niveaux[i][0] <= REGARD_LOIN:
			ind = _trier(ind, regard, false)
			ind.append_array(fin)
		suite.append([niveaux[i][0], ind])
	# Ne garder que les points utiles
	var rang := PackedInt32Array()
	rang.resize(n)
	rang.fill(-1)
	var gardes := PackedInt32Array()
	for s in suite:
		for i in s[1].size():
			if rang[s[1][i]] < 0:
				rang[s[1][i]] = gardes.size()
				gardes.append(s[1][i])
			s[1][i] = rang[s[1][i]]
	for c in Mesh.ARRAY_INDEX:
		if t[c] == null:
			continue
		var pas: int = t[c].size() / n
		var source = t[c]
		var pris = source.duplicate()
		pris.resize(gardes.size() * pas)
		for i in gardes.size():
			for j in pas:
				pris[i * pas + j] = source[gardes[i] * pas + j]
		t[c] = pris
	var avant: int = t[Mesh.ARRAY_INDEX].size() / 3
	t[Mesh.ARRAY_INDEX] = suite[0][1]
	var lods := {}
	for i in range(1, suite.size()):
		lods[suite[i][0]] = suite[i][1]
	# Mêmes données par point : canaux libres, huit os, points serrés
	var forme: int = m.surface_get_format(k) & ((1 << 25) - (1 << 13) | Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	neuf.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t, [], lods, forme)
	neuf.surface_set_material(k, m.surface_get_material(k))
	neuf.surface_set_name(k, m.surface_get_name(k))
	print("SURFACE %s %d : %d triangles -> %d (regard %d), %d points -> %d" % [m.resource_name, k, avant, suite[0][1].size() / 3, fin.size() / 3, n, gardes.size()])


func _lire(d: PackedByteArray, n: int) -> PackedInt32Array:
	if n > 65535:
		return d.to_int32_array()
	var r := PackedInt32Array()
	r.resize(d.size() / 2)
	for i in r.size():
		r[i] = d.decode_u16(i * 2)
	return r


## Points des pièces détachées qui tiennent tout entières dans la boîte du regard
func _regard(v: PackedVector3Array, ind: PackedInt32Array, boite: AABB) -> PackedByteArray:
	var chef := PackedInt32Array()
	chef.resize(v.size())
	var vus := {}
	for i in v.size():
		var c := Vector3i(v[i] * 20000.0)
		if not vus.has(c):
			vus[c] = i
		chef[i] = vus[c]
	var tete := func(x: int) -> int:
		while chef[x] != x:
			chef[x] = chef[chef[x]]
			x = chef[x]
		return x
	for i in range(0, ind.size(), 3):
		var r: int = tete.call(ind[i])
		for j in [1, 2]:
			var q: int = tete.call(ind[i + j])
			if q != r:
				chef[q] = r
	var dehors := {}
	for i in v.size():
		if not boite.has_point(v[i]):
			dehors[tete.call(i)] = true
	var r := PackedByteArray()
	r.resize(v.size())
	for i in v.size():
		r[i] = 0 if dehors.has(tete.call(i)) else 1
	return r


func _trier(ind: PackedInt32Array, regard: PackedByteArray, dedans: bool) -> PackedInt32Array:
	var r := PackedInt32Array()
	for i in range(0, ind.size(), 3):
		if (regard[ind[i]] == 1) == dedans:
			r.append_array(ind.slice(i, i + 3))
	return r
