extends SceneTree
## Ajoute à jour_sol.res l'ombre au soleil des murets et des bancs des deux bouts d'Aden.
## À lancer une fois après pieces.gd (relancer ne change rien) :
## godot --headless --path . -s docs/atelier/memoire/ombre_murets.gd
## La carte dit la distance au bord de l'ombre : 0,5 au bord, un quart par point de 3 cm.
const Pieces := preload("res://docs/atelier/memoire/pieces.gd")
const COIN := Vector2(-64, -40)
const SOLEIL := Vector2(-1.97872, -1.29787)   # déplacement au sol par mètre de haut
const HAUT := .86


func _initialize() -> void:
	var image: Image = load("res://art/ports/aden/jour_sol.res").get_image()
	var l := image.get_width()
	var h := image.get_height()
	var octets := image.get_data()
	var parm := l / 128.   # points par mètre
	var zones: Array[Rect2i] = []
	for m in _murs():
		var coins := PackedVector2Array()
		for c in [m.position, m.position + Vector2(m.size.x, 0), m.end, m.position + Vector2(0, m.size.y)]:
			coins.append(c)
			coins.append(c + SOLEIL * HAUT)
		var forme := Geometry2D.convex_hull(coins)   # fermée : le premier point revient à la fin
		var r := Rect2(forme[0], Vector2.ZERO)
		for c in forme:
			r = r.expand(c)
		var z := Rect2i(Rect2((r.position - COIN) * parm, r.size * parm).grow(3)).intersection(Rect2i(0, 0, l, h))
		zones.append(z)
		for y in range(z.position.y, z.end.y):
			for x in range(z.position.x, z.end.x):
				var p := COIN + Vector2(x + .5, y + .5) / parm
				var d := INF
				for k in forme.size() - 1:
					d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, forme[k], forme[k + 1])))
				if Geometry2D.is_point_in_polygon(p, forme):
					d = -d
				var v := clampi(roundi((.5 + d * 32. / 4.) * 255.), 0, 255)
				octets[y * l + x] = mini(octets[y * l + x], v)
	# Niveaux réduits : la part de soleil, serrée de la même façon
	var debut := 0
	for n in range(1, image.get_mipmap_count() + 1):
		var la := maxi(l >> (n - 1), 1)
		var ha := maxi(h >> (n - 1), 1)
		var ln := maxi(l >> n, 1)
		var hn := maxi(h >> n, 1)
		var suite := debut + la * ha
		for z in zones:
			for y in range(z.position.y >> n, mini((z.end.y >> n) + 1, hn)):
				for x in range(z.position.x >> n, mini((z.end.x >> n) + 1, ln)):
					var part := 0.
					for q in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
						part += clampf(octets[debut + mini(y * 2 + q.y, ha - 1) * la + mini(x * 2 + q.x, la - 1)] / 255. * 4. - 1.5, 0., 1.) * .25
					octets[suite + y * ln + x] = roundi((.5 + (part - .5) / 4.) * 255.)
		debut = suite
	var sortie := Image.create_from_data(l, h, true, Image.FORMAT_L8, octets)
	print("OMBRES ", zones.size(), " murs : ", ResourceSaver.save(ImageTexture.create_from_image(sortie), "res://art/ports/aden/jour_sol.res", ResourceSaver.FLAG_COMPRESS))
	quit()


## Emprise au sol des murets et des bancs (pièces 74 et 75)
func _murs() -> Array[Rect2]:
	var murs: Array[Rect2] = []
	for piece in load("res://art/ports/aden/pieces.res").get_meta("pieces"):
		if not piece[0] in [74, 75] or piece[1] != 0:
			continue
		var a: Array = piece[4].surface_get_arrays(0)
		for bloc in Pieces.blocs(a[Mesh.ARRAY_VERTEX], a[Mesh.ARRAY_INDEX]):
			var b: AABB = bloc[0]
			if b.position.y < 0. and b.end.y > .7 and b.end.y < .76:
				murs.append(Rect2(b.position.x - .06, b.position.z, b.size.x + .12, b.size.z))
	return murs
