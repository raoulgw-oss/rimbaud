extends SceneTree
## Fond les teintes d'un modèle en une seule matière : une couleur par sommet au lieu d'une
## surface par couleur. La carte dessinait 47 fois la façade d'Aden, elle la dessine 3 fois.
## Rien ne change à l'image : mêmes points, mêmes niveaux de détail, mêmes teintes.
##
## COLOR.rgb = la teinte, COLOR.a = 1 - genre/255. Le genre dit au programme ce qu'est la matière
## (peinte, peau, métal…). Sans couleur dans le modèle, le moteur donne 1 partout : genre 0.
## Usage : bash docs/atelier/fusion/fondre.sh [nom…]
const LIMITE := 65535   # au-delà, les indices passent de 2 à 4 octets
const NIVEAUX := 24
const PAS := .66   # un niveau n'est gardé que s'il retire plus d'un tiers des triangles : les indices pèsent aussi
const PEAUX_SAID := ["Tissu995833", "Tissub27961"]
const OR_SAID := ["Tissuca9345", "Tissud19551", "Tissuc6954d", "Tissue2ad62"]
const PEAUX_BARDEY := ["Tissube815e", "Tissuda9f86"]
const OR_BARDEY := ["Tissuca9345", "Tissue5b866"]
const PLUME_BARDEY := ["Acier", "Tissu49251b", "Tissuca9345", "Tissube815e", "Tissuda9f86"]
const POUDRES := ["@Said", "f8ca77", "cd9145", "91461e"]
const BOTTES := ["493e3a", "211919", "54352a", "432b23", "593625", "372021", "39241c"]
const BRAS := ["cdb791", "c78a64", "ce906d"]
const CEINTURE := ["693c25", "9c6238", "c59750", "d6ad70", "533021", "64361e", "c48a57", "bb875f", "824b2e", "442316", "4c291e"]

var _octets := 0


func _initialize() -> void:
	for nom in OS.get_cmdline_user_args():
		var racine: Node = load("res://art/ports/aden/%s.glb" % nom).instantiate()
		var avant := 0
		var apres := 0
		for piece: MeshInstance3D in racine.find_children("*", "MeshInstance3D", true, false):
			avant += piece.mesh.get_surface_count()
			piece.mesh = _fondre(nom, piece)
			apres += piece.mesh.get_surface_count()
		racine.scene_file_path = ""
		var paquet := PackedScene.new()
		paquet.pack(racine)
		ResourceSaver.save(paquet, "res://sortie/%s.scn" % nom, ResourceSaver.FLAG_COMPRESS)
		print("%s : %d surfaces -> %d, indices %.2f Mo" % [nom, avant, apres, _octets / 1048576.0])
		_octets = 0
	quit()


## Ce que le programme doit savoir d'une surface, selon le modèle
func _genre(nom: String, piece: MeshInstance3D, m: Material) -> int:
	var c := m.resource_name
	var peinte := int(m.albedo_texture != null)
	match nom:
		"facade":
			return peinte + 2 * int(c == "604127")
		"maison_aden":
			return peinte
		"echoppe_aden":
			return peinte + 2 * int(c in POUDRES)
		"arthur_aden":
			var partie := 0
			if String(piece.get_parent().name) in ["Quai", "Corps"]:
				partie = 1 if c in BOTTES else 2 if c in BRAS else 3 if c == "e0cea8" else 4 if c in CEINTURE else 0
			return peinte + 2 * int(c == "c78a64") + 4 * partie
		"said_assis", "said_quai":
			return int(c in PEAUX_SAID) + 2 * int(c in OR_SAID)
		"bardey_assis":
			return int(c in PEAUX_BARDEY) + 2 * int(c in OR_BARDEY) + 4 * int(c == "Tissuda9f86") + 8 * int(c == "Acier") + 16 * int(piece.name == "Manche" and c in PLUME_BARDEY)
		"trieuses":
			return int(c in ["a66143", "77402c"]) + 2 * int(c == "dca958")
		"righas":
			return int(c == "b87854") + 2 * int(c == "35231e") + 4 * int(c == "bd8545")
	return 0


func _fondre(nom: String, piece: MeshInstance3D) -> ArrayMesh:
	var source: ArrayMesh = piece.mesh
	var par_uv := nom in ["trieuses", "righas"]   # leur COLOR.a code déjà les yeux et le grain
	# Les groupes : les surfaces qui portent la même image (ou aucune) se fondent ensemble
	var images := {}
	for i in source.get_surface_count():
		var t: Texture2D = source.surface_get_material(i).albedo_texture
		if t != null:
			images[t] = true
	var groupes: Array[Dictionary] = []
	for i in source.get_surface_count():
		var m: Material = source.surface_get_material(i)
		var n := source.surface_get_array_len(i)
		var place: Dictionary = {}
		for g in groupes:
			if g.points + n <= LIMITE and (m.albedo_texture == null or g.image == null or g.image == m.albedo_texture):
				place = g
				break
		if place.is_empty():
			place = {"image": null, "points": 0, "surfaces": []}
			groupes.append(place)
		if m.albedo_texture != null:
			place.image = m.albedo_texture
		place.points += n
		place.surfaces.append(i)
	var fondu := ArrayMesh.new()
	fondu.resource_name = source.resource_name
	for g in groupes:
		_ajouter(fondu, source, g, nom, piece, par_uv)
	return fondu


func _ajouter(fondu: ArrayMesh, source: ArrayMesh, g: Dictionary, nom: String, piece: MeshInstance3D, par_uv: bool) -> void:
	var tout := []
	tout.resize(Mesh.ARRAY_MAX)
	var format := 0
	for i in g.surfaces:
		format |= source.surface_get_format(i)
	var lots := []   # par surface : [décalage, [[seuil, indices], …]]
	var decalage := 0
	var seuils := {}
	var colore := false
	for i in g.surfaces:
		var a := source.surface_get_arrays(i)
		var n: int = a[Mesh.ARRAY_VERTEX].size()
		var m: Material = source.surface_get_material(i)
		var genre := _genre(nom, piece, m)
		if par_uv:
			var uv := PackedVector2Array()
			uv.resize(n)
			uv.fill(Vector2(genre, 0))
			a[Mesh.ARRAY_TEX_UV] = uv
			format |= Mesh.ARRAY_FORMAT_TEX_UV
		else:
			var teinte: Color = m.albedo_color
			if piece.name == "Fibres":
				teinte = teinte.lerp(Color("675145") if nom == "said_assis" else Color("794425"), .49)
			teinte.a = 1.0 - genre / 255.0
			colore = colore or teinte != Color.WHITE
			var c := PackedColorArray()
			c.resize(n)
			c.fill(teinte)
			a[Mesh.ARRAY_COLOR] = c
		for k in Mesh.ARRAY_MAX:
			if k == Mesh.ARRAY_INDEX:
				continue
			if a[k] == null:
				if format & (1 << k) and k in [Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]:
					var vide := PackedVector2Array()
					vide.resize(n)
					a[k] = vide
				elif format & (1 << k):
					push_error("%s/%s : attribut %d absent d'une surface" % [nom, piece.name, k])
					continue
				else:
					continue
			if tout[k] == null:
				tout[k] = a[k]
			else:
				tout[k].append_array(a[k])
		var brut: Dictionary = RenderingServer.mesh_get_surface(source.get_rid(), i)
		var echelle := [[0.0, a[Mesh.ARRAY_INDEX]]]
		for l in brut.get("lods", []):
			echelle.append([l.edge_length, _lire(l.index_data, n)])
			seuils[l.edge_length] = true
		lots.append([decalage, echelle])
		decalage += n
	if not par_uv and not colore:
		tout[Mesh.ARRAY_COLOR] = null
	tout[Mesh.ARRAY_INDEX] = _indices(lots, 0.0)
	# Chaque niveau prend, pour chaque teinte, le niveau d'origine qui servait à ce seuil
	var niveaux := {}
	if not seuils.is_empty():
		var s: Array = seuils.keys()
		s.sort()
		var choisis := {}
		for j in NIVEAUX:
			var vise: float = s[0] * pow(s[-1] / s[0], j / float(NIVEAUX - 1)) if s[0] > 0 else s[int(j * (s.size() - 1) / float(NIVEAUX - 1))]
			var meilleur: float = s[0]
			for x in s:
				if x <= vise * 1.0001:
					meilleur = x
			choisis[meilleur] = true
		var dernier: int = tout[Mesh.ARRAY_INDEX].size()
		for x in choisis:
			var ind := _indices(lots, x)
			if ind.size() < dernier * PAS:
				niveaux[x] = ind
				dernier = ind.size()
	_octets += tout[Mesh.ARRAY_INDEX].size() * 2
	for x in niveaux:
		_octets += niveaux[x].size() * 2
	var drapeaux := format & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES
	fondu.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tout, [], niveaux, drapeaux)
	var matiere := StandardMaterial3D.new()
	matiere.resource_name = "Teintes" if g.surfaces.size() > 1 else source.surface_get_material(g.surfaces[0]).resource_name
	matiere.albedo_texture = g.image
	fondu.surface_set_material(fondu.get_surface_count() - 1, matiere)


func _indices(lots: Array, seuil: float) -> PackedInt32Array:
	var r := PackedInt32Array()
	for lot in lots:
		var pris: PackedInt32Array = lot[1][0][1]
		for niveau in lot[1]:
			if niveau[0] <= seuil:
				pris = niveau[1]
		var d: int = lot[0]
		var debut := r.size()
		r.append_array(pris)
		if d > 0:
			for k in range(debut, r.size()):
				r[k] += d
	return r


func _lire(octets: PackedByteArray, points: int) -> PackedInt32Array:
	if points > 65536:
		return octets.to_int32_array()
	var r := PackedInt32Array()
	r.resize(octets.size() / 2)
	for k in r.size():
		r[k] = octets.decode_u16(k * 2)
	return r
