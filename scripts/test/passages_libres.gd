extends SceneTree
## Rien au sol là où l'on marche (Gwendal, 23 déc. : « un problème encore de rocher au milieu de la rue »).
## Lancer : godot --headless --path . -s res://scripts/test/passages_libres.gd
## Pose une grille de 10 cm sur Aden et compare deux choses : les cases où le capitaine peut marcher
## (scene.libre) et les cases où un décor dépasse du sol de 5 cm à 1,70 m. Une case des deux côtés
## = le capitaine passe à travers un objet. Écrit la liste par objet et par endroit, et une carte.
const PAS := .1
const ORIGINE := Vector2(-61, -22)
const TAILLE := Vector2i(1220, 330)
const BAS := .05
const HAUT := 1.7
## Ce qui bouge, ce qu'on enjambe sans gêne, ou ce qui est retiré du chemin par le jeu lui-même
const IGNORES := ["Marcheur", "Passant", "Capitaine", "Sterne", "Mouton", "Chevre", "OmbreQuai", "Navire", "Sambouk"]


func _initialize() -> void:
	faire.call_deferred()


func faire() -> void:
	var s = load("res://art/ports/aden/aden.tscn").instantiate()
	root.add_child(s)
	for i in 3:
		await process_frame
	s.aller_a("pied_passerelle")
	await process_frame
	var libres := PackedByteArray()
	libres.resize(TAILLE.x * TAILLE.y)
	for j in TAILLE.y:
		for i in TAILLE.x:
			libres[j * TAILLE.x + i] = 1 if s.libre(ORIGINE + Vector2(i + .5, j + .5) * PAS, false, true) else 0
	var image := Image.create(TAILLE.x, TAILLE.y, false, Image.FORMAT_RGB8)
	for j in TAILLE.y:
		for i in TAILLE.x:
			image.set_pixel(i, j, Color(.85, .8, .7) if libres[j * TAILLE.x + i] else Color(.25, .25, .28))
	var total := 0
	var liste := []
	for o in s.find_children("*", "GeometryInstance3D", true, false):
		if not o.is_visible_in_tree() and not o.has_meta("loin"):
			continue
		var chemin := String(s.get_path_to(o))
		if IGNORES.any(func(mot): return chemin.contains(mot)):
			continue
		var poses := []
		var forme: Mesh = null
		if o is MeshInstance3D:
			forme = o.mesh
			poses = [o.global_transform]
		elif o is MultiMeshInstance3D and o.multimesh:
			forme = o.multimesh.mesh
			var n: int = o.multimesh.visible_instance_count if o.multimesh.visible_instance_count >= 0 else o.multimesh.instance_count
			for k in n:
				poses.append(o.global_transform * o.multimesh.get_instance_transform(k))
		if forme == null:
			continue
		var cases := {}
		for su in forme.get_surface_count():
			var a := forme.surface_get_arrays(su)
			if a.is_empty() or a[Mesh.ARRAY_VERTEX] == null:
				continue
			var pts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			if idx.is_empty():
				idx.resize(pts.size())
				for k in pts.size():
					idx[k] = k
			for pose in poses:
				for t in range(0, idx.size() - 2, 3):
					_case(cases, libres, pose * pts[idx[t]], pose * pts[idx[t + 1]], pose * pts[idx[t + 2]])
		if cases.is_empty():
			continue
		total += cases.size()
		var genre := "?"
		if o.material_override is ShaderMaterial or o.material_override == null:
			genre = str(o.get_meta("genre", ""))
		for g in _grouper(cases):
			liste.append([g[1], "%s %s (%d cases, x %.1f à %.1f, z %.1f à %.1f, haut %.2f)" % [chemin, genre, g[1], g[0].position.x, g[0].end.x, g[0].position.y, g[0].end.y, g[2]]])
		for c in cases:
			image.set_pixel(c.x, c.y, Color(.9, .1, .1))
	liste.sort_custom(func(a, b): return a[0] > b[0])
	for l in liste:
		print("SUR LE CHEMIN ", l[1])
	image.save_png("/tmp/passages.png")
	print("PASSAGES ", total, " cases encombrées sur ", libres.count(1))
	quit()


## Le triangle dépasse-t-il du sol sur une case où l'on marche ? On échantillonne tous les 5 cm.
func _case(cases: Dictionary, libres: PackedByteArray, a: Vector3, b: Vector3, c: Vector3) -> void:
	if maxf(a.y, maxf(b.y, c.y)) < BAS or minf(a.y, minf(b.y, c.y)) > HAUT:
		return
	var pas := clampi(ceili(maxf(a.distance_to(b), maxf(b.distance_to(c), c.distance_to(a))) / .05), 1, 400)
	for i in pas + 1:
		for j in pas + 1 - i:
			var p := a + (b - a) * (float(i) / pas) + (c - a) * (float(j) / pas)
			if p.y < BAS or p.y > HAUT:
				continue
			var q := Vector2i(((Vector2(p.x, p.z) - ORIGINE) / PAS).floor())
			if q.x < 0 or q.y < 0 or q.x >= TAILLE.x or q.y >= TAILLE.y or libres[q.y * TAILLE.x + q.x] == 0:
				continue
			cases[q] = maxf(cases.get(q, 0.), p.y)


## Cases voisines réunies : [emprise au sol, nombre, hauteur]
func _grouper(cases: Dictionary) -> Array:
	var reste := cases.duplicate()
	var groupes := []
	while not reste.is_empty():
		var file: Array = [reste.keys()[0]]
		var coin: Vector2i = file[0]
		var fin: Vector2i = file[0]
		var haut := 0.
		var n := 0
		reste.erase(file[0])
		while not file.is_empty():
			var q: Vector2i = file.pop_back()
			n += 1
			haut = maxf(haut, cases[q])
			coin = Vector2i(mini(coin.x, q.x), mini(coin.y, q.y))
			fin = Vector2i(maxi(fin.x, q.x), maxi(fin.y, q.y))
			for dx in range(-2, 3):
				for dy in range(-2, 3):
					var v := q + Vector2i(dx, dy)
					if reste.has(v):
						reste.erase(v)
						file.append(v)
		groupes.append([Rect2(ORIGINE + Vector2(coin) * PAS, Vector2(fin - coin + Vector2i.ONE) * PAS), n, haut])
	return groupes
