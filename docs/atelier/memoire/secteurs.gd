extends SceneTree
## Coupe un modèle long (récifs, ballots, rue…) en secteurs : seuls ceux qu'on regarde sont dessinés, et leur
## ombre calculée. Même points, même image. Le premier secteur garde le fichier ; les autres sont dans sa
## donnée « suite », que piece() (art/ports/zeila/zeila.gd) pose avec lui.
## godot --headless -s secteurs.gd -- res://…res largeur profondeur [res://…res largeur profondeur …]


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	for i in range(0, args.size(), 3):
		couper(args[i], float(args[i + 1]), float(args[i + 2]))
	quit()


func couper(chemin: String, large: float, long: float) -> void:
	var source: ArrayMesh = load(chemin)
	if source.has_meta("suite"):
		print("SECTEURS ", chemin.get_file(), " : déjà coupé, repartir du modèle entier (git)")
		return
	var a := source.surface_get_arrays(0)
	var pts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix = a[Mesh.ARRAY_INDEX]
	if ix == null:
		ix = PackedInt32Array(range(pts.size()))
	var paquets := {}
	for j in range(0, ix.size(), 3):
		var p := pts[ix[j]]
		var q := pts[ix[j + 1]]
		var r := pts[ix[j + 2]]
		var c := (p + q + r) / 3.0
		# Les très grands triangles (le sol jusqu'à l'horizon) restent ensemble
		var cle := Vector2i(9999, 9999)
		if maxf(p.distance_to(q), maxf(q.distance_to(r), r.distance_to(p))) < 15.0:
			cle = Vector2i(floori(c.x / large), floori(c.z / long))
		if not paquets.has(cle):
			paquets[cle] = []
		paquets[cle].append(j)
	var cles := paquets.keys()
	cles.sort()
	var parts := []
	for cle in cles:
		parts.append(_secteur(a, ix, paquets[cle], source))
	var tete: ArrayMesh = parts.pop_front()
	tete.set_meta("suite", parts)
	print("SECTEURS ", chemin.get_file(), " : ", ([tete] + parts).map(func(m): return m.surface_get_array_index_len(0) / 3))
	if OS.get_environment("ESSAI") == "":
		ResourceSaver.save(tete, chemin, ResourceSaver.FLAG_COMPRESS)


## Les points d'un paquet de triangles, avec les mêmes versions de loin que niveaux.gd.
func _secteur(a: Array, ix: PackedInt32Array, triangles: Array, source: ArrayMesh) -> ArrayMesh:
	var rang := {}
	var gardes := PackedInt32Array()
	var neufs := PackedInt32Array()
	for j in triangles:
		for k in 3:
			var v := ix[j + k]
			if not rang.has(v):
				rang[v] = gardes.size()
				gardes.append(v)
			neufs.append(rang[v])
	var n: int = a[Mesh.ARRAY_VERTEX].size()
	var b := []
	b.resize(Mesh.ARRAY_MAX)
	for canal in Mesh.ARRAY_INDEX:
		if a[canal] == null:
			continue
		var par: int = a[canal].size() / n
		var pris = a[canal].duplicate()
		pris.resize(gardes.size() * par)
		for g in gardes.size():
			for k in par:
				pris[g * par + k] = a[canal][gardes[g] * par + k]
		b[canal] = pris
	b[Mesh.ARRAY_INDEX] = neufs
	var moule := ImporterMesh.new()
	moule.add_surface(source.surface_get_primitive_type(0), b, [], {}, source.surface_get_material(0), source.surface_get_name(0),
		source.surface_get_format(0) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	moule.generate_lods(60.0, 25.0, [])
	return moule.get_mesh()
