extends SceneTree
# Range la tête fabriquée par jeu.py dans une ressource du jeu : peau, yeux, cheveux, chacun avec sa matière.
# TRAVAIL=/tmp/rb2 VERS=res://art/bibliotheque/personnages/rimbaud/tete.res godot --headless -s docs/atelier/tetes/poser.gd
const FONCE := Vector3(.228, .159, .115)   # châtain clair aux reflets roux, choisi par Gwendal le 23/12
const CLAIR := Vector3(.580, .445, .322)
const V := "res://art/bibliotheque/personnages/visage/"
var t: Dictionary
var f: PackedByteArray

func n(k: String) -> PackedFloat32Array:
	return f.slice(int(t[k][0]), int(t[k][0]) + 4 * int(t[k][1])).to_float32_array()

func trois(k: String) -> PackedVector3Array:
	var a := n(k); var r := PackedVector3Array(); r.resize(a.size() / 3)
	for i in r.size(): r[i] = Vector3(a[3 * i], a[3 * i + 1], a[3 * i + 2])
	return r

func image(nom: String, format := -1) -> ImageTexture:
	var i := Image.load_from_file(V + nom); if format >= 0: i.convert(format)
	i.generate_mipmaps(); return ImageTexture.create_from_image(i)

func surface(m: ArrayMesh, k: String, mat: Material) -> void:
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = trois(k + "_v"); a[Mesh.ARRAY_NORMAL] = trois(k + "_n"); var nb: int = a[0].size()
	var idx := f.slice(int(t[k + "_f"][0]), int(t[k + "_f"][0]) + 4 * int(t[k + "_f"][1])).to_int32_array()
	for i in range(0, idx.size(), 3): var s := idx[i + 1]; idx[i + 1] = idx[i + 2]; idx[i + 2] = s
	a[Mesh.ARRAY_INDEX] = idx
	if k != "yeux":
		var c := n(k + "_c"); var p := c.size() / nb; var o := PackedColorArray(); o.resize(nb); var s := n("peau_s") if k == "peau" else PackedFloat32Array()
		for i in nb: o[i] = Color(c[p * i], c[p * i + 1], c[p * i + 2], s[i] if k == "peau" else c[p * i + 3])
		a[Mesh.ARRAY_COLOR] = o
	if k == "peau":
		var b := n("peau_uv"); var w := PackedVector2Array(); w.resize(nb)
		for i in nb: w[i] = Vector2(b[2 * i], b[2 * i + 1])
		a[Mesh.ARRAY_TEX_UV] = w
	if k == "poil":
		var u := n("poil_uv"); var w := PackedVector2Array(); w.resize(nb); var d := n("poil_d"); var g := PackedFloat32Array(); g.resize(4 * nb)
		for i in nb:
			w[i] = Vector2(u[2 * i], u[2 * i + 1])
			for j in 3: g[4 * i + j] = d[3 * i + j]
			g[4 * i + 3] = 1.
		a[Mesh.ARRAY_TEX_UV] = w; a[Mesh.ARRAY_TANGENT] = g
	# ce que voit le point : demi-précision pour la peau et les yeux, 8 bits pour les cheveux
	var l := n(k + "_t"); var drap := 0
	for q in 4:
		var b := PackedByteArray(); var fin: bool = k != "poil"; b.resize(nb * (8 if fin else 4))
		for i in nb:
			for j in 4:
				var x := l[16 * i + 4 * q + j]
				if fin: b.encode_half(8 * i + 2 * j, x)
				else: b.encode_s8(4 * i + j, clampi(roundi(x * 127. / .35), -127, 127))
		a[Mesh.ARRAY_CUSTOM0 + q] = b; drap |= (Mesh.ARRAY_CUSTOM_RGBA_HALF if fin else Mesh.ARRAY_CUSTOM_RGBA8_SNORM) << (Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT + q * Mesh.ARRAY_FORMAT_CUSTOM_BITS)
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, drap); m.surface_set_material(m.get_surface_count() - 1, mat); m.surface_set_name(m.get_surface_count() - 1, k)

func matiere(s: String, p: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load(V + s)
	for k in p: m.set_shader_parameter(k, p[k])
	return m

func _init() -> void:
	var d := OS.get_environment("TRAVAIL"); t = JSON.parse_string(FileAccess.get_file_as_string(d + "/tete_jeu.json")); f = FileAccess.get_file_as_bytes(d + "/tete_jeu.bin")
	var m := ArrayMesh.new()
	surface(m, "peau", matiere("peau.gdshader", {"grain": image("grain.png"), "fonce": FONCE.lerp(CLAIR, .16), "teinte": image("../rimbaud/teinte.png"), "force_teinte": 1., "duvet": image("../rimbaud/duvet.png")}))
	surface(m, "yeux", matiere("oeil.gdshader", {"iris": image("iris_bleu.png"), "rayon": n("rayon")[0] * 1000.}))
	var brins := image("brins.png", Image.FORMAT_RG8); var poil := matiere("cheveux.gdshader", {"brins": brins, "fonce": FONCE, "clair": CLAIR}); poil.next_pass = matiere("cheveux_frange.gdshader", {"brins": brins, "fonce": FONCE, "clair": CLAIR}); surface(m, "poil", poil)
	var v := OS.get_environment("VERS"); DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(v.get_base_dir())); print(ResourceSaver.save(m, v, ResourceSaver.FLAG_COMPRESS)); quit()
