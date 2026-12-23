extends SceneTree
## Rend un personnage habillé léger pour le jeu, sans perte visible.
## 1. Le premier niveau de détail devient le modèle de près : ses arêtes font 3 mm au plus, soit
##    un point de l'écran à 2 m. Au-delà de cette distance la carte l'affichait déjà.
## 2. Les points qui ne servent plus sont retirés : ce sont eux que la carte recalcule à chaque
##    image quand le squelette bouge.
## 3. Toutes les pièces deviennent un seul maillage : un dessin, un recalcul.
## COLOR.a garde ce qui distingue une pièce (voir MARQUES).
##
## bash docs/atelier/humain/alleger.sh nom…
const ARETE := .0042
## Pièces où l'on regarde de tout près : le visage garde tous ses points
const ARETES := {"Portrait": 0.0, "Peau": .0013, "Humain2": .002, "Poils": 0.0, "Metal": .001, "Casque": .003, "Humain_001": .002, "Moustache": 0.0, "Cheveux": .0045}
const MARQUES := {"Dagli": .5, "Metal": 0.0, "Cuir": .78}
const PAS := .7

var _somme := [0, 0]


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var racine: Node = load(a[0]).instantiate()
	var formes := {}   # nom de forme : poids figé dans le modèle, « Fort:0.3,VisageB:1 »
	if a.size() > 2:
		for f in a[2].split(","):
			formes[f.get_slice(":", 0)] = float(f.get_slice(":", 1))
	var squelette: Skeleton3D = racine.find_children("*", "Skeleton3D", true, false)[0]
	var pieces: Array = squelette.find_children("*", "MeshInstance3D", true, false)
	var peau := Skin.new()
	var tout := []
	tout.resize(Mesh.ARRAY_MAX)
	var lots := []
	var seuils := {}
	for p: MeshInstance3D in pieces:
		_ajouter(p, peau, formes, tout, lots, seuils)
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
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tout, [], niveaux)   # un squelette ne lit pas les points serrés
	for p in pieces:
		p.get_parent().remove_child(p)
		p.free()
	var corps := MeshInstance3D.new()
	corps.name = "Corps"
	corps.mesh = m
	corps.skin = peau
	squelette.add_child(corps)
	corps.owner = racine
	corps.skeleton = NodePath("..")
	racine.scene_file_path = ""
	var paquet := PackedScene.new()
	paquet.pack(racine)
	ResourceSaver.save(paquet, a[1], ResourceSaver.FLAG_COMPRESS)
	var suite := []
	for x in niveaux:
		suite.append("%d à %.4f" % [niveaux[x].size() / 3, x])
	print("  attaches ", peau.get_bind_count())
	print("%s : %d triangles -> %d, %d points -> %d, niveaux %s" % [a[1].get_file(), _somme[0], tout[Mesh.ARRAY_INDEX].size() / 3, _somme[1], tout[Mesh.ARRAY_VERTEX].size(), suite])
	quit()


func _ajouter(p: MeshInstance3D, peau: Skin, formes: Dictionary, tout: Array, lots: Array, seuils: Dictionary) -> void:
	var a := p.mesh.surface_get_arrays(0)
	var n: int = a[Mesh.ARRAY_VERTEX].size()
	_somme[0] += a[Mesh.ARRAY_INDEX].size() / 3
	_somme[1] += n
	# Les formes (corpulence, visage) sont figées : plus de recalcul en jeu
	var bs := p.mesh.surface_get_blend_shape_arrays(0)
	for i in p.mesh.get_blend_shape_count():
		var poids: float = formes.get(String(p.mesh.get_blend_shape_name(i)), 0.0)
		if poids == 0.0:
			continue
		for k in n:
			var ecart: Vector3 = bs[i][0][k] - (a[0][k] if p.mesh.blend_shape_mode == Mesh.BLEND_SHAPE_MODE_NORMALIZED else Vector3.ZERO)
			a[0][k] += ecart * poids
	# Une seule attache pour toutes les pièces : deux pièces posées autrement gardent chacune la leur
	var os := {}
	for i in p.skin.get_bind_count():
		var nom := p.skin.get_bind_name(i)
		var pose := p.skin.get_bind_pose(i)
		for j in peau.get_bind_count():
			if peau.get_bind_name(j) == nom and peau.get_bind_bone(j) == p.skin.get_bind_bone(i) and peau.get_bind_pose(j).is_equal_approx(pose):
				os[i] = j
		if not os.has(i):
			os[i] = peau.get_bind_count()
			if nom != "":
				peau.add_named_bind(nom, pose)
			else:
				peau.add_bind(p.skin.get_bind_bone(i), pose)
	var echelle := [[0.0, a[Mesh.ARRAY_INDEX]]]
	for l in RenderingServer.mesh_get_surface(p.mesh.get_rid(), 0).get("lods", []):
		echelle.append([l.edge_length, _lire(l.index_data, n)])
	if echelle.size() < 4:
		echelle = _grouper(a, echelle[0][1])
	var arete: float = ARETES.get(String(p.name), ARETE)
	var base := 0
	for i in echelle.size():
		if echelle[i][0] <= arete:
			base = i
	echelle = echelle.slice(base)
	echelle[0][0] = 0.0
	# Ne garder que les points utiles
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
	var par := {Mesh.ARRAY_VERTEX: 1, Mesh.ARRAY_NORMAL: 1, Mesh.ARRAY_COLOR: 1, Mesh.ARRAY_BONES: 4, Mesh.ARRAY_WEIGHTS: 4}
	var decalage: int = tout[0].size() if tout[0] != null else 0
	for k in par:
		var source = a[k]
		if source == null and k == Mesh.ARRAY_COLOR:
			source = PackedColorArray()
			source.resize(n)
			source.fill(Color.WHITE)
		var pris = source.duplicate()
		pris.resize(gardes.size() * par[k])
		for i in gardes.size():
			for c in par[k]:
				var v = source[gardes[i] * par[k] + c]
				if k == Mesh.ARRAY_BONES:
					v = os.get(v, 0)
				if k == Mesh.ARRAY_COLOR and MARQUES.has(String(p.name)):
					v.a = MARQUES[String(p.name)]
				pris[i * par[k] + c] = v
		if tout[k] == null:
			tout[k] = pris
		else:
			tout[k].append_array(pris)
	lots.append([decalage, echelle])
	print("  ", p.name, " ", n, " -> ", gardes.size(), " points, ", echelle[0][1].size() / 3, " triangles")


## Des yeux faits de cent petits morceaux ne se simplifient pas tout seuls : on réunit les points
## d'une même couleur qui tiennent dans une case, de plus en plus grande.
func _grouper(a: Array, ind: PackedInt32Array) -> Array:
	var r := [[0.0, ind]]
	for case in [.003, .006, .012, .024, .05]:
		var tete := {}
		var vers := PackedInt32Array()
		vers.resize(a[0].size())
		for i in a[0].size():
			var c: Color = a[Mesh.ARRAY_COLOR][i]
			var cle := [Vector3i((a[0][i] / case).floor()), roundi(c.get_luminance() * 6.0)]
			if not tete.has(cle):
				tete[cle] = i
			vers[i] = tete[cle]
		var garde := PackedInt32Array()
		var vus := {}
		for i in range(0, ind.size(), 3):
			var x := vers[ind[i]]
			var y := vers[ind[i + 1]]
			var z := vers[ind[i + 2]]
			if x == y or y == z or x == z:
				continue
			var trio := [x, y, z]
			trio.sort()
			if vus.has(trio):
				continue
			vus[trio] = true
			garde.append_array(PackedInt32Array([x, y, z]))
		r.append([case, garde])
	return r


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


func _lire(octets: PackedByteArray, points: int) -> PackedInt32Array:
	if points > 65536:
		return octets.to_int32_array()
	var r := PackedInt32Array()
	r.resize(octets.size() / 2)
	for k in r.size():
		r[k] = octets.decode_u16(k * 2)
	return r
