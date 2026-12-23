extends SceneTree
## Versions lointaines d'une tête (tete.res). Le gros plan ne change pas d'un point.
## Peau et yeux : allégés par Godot. Cheveux : on regarde la tête de partout, on compte ce que chaque
## mèche montre vraiment, et chaque palier garde les mèches les plus vues. Les autres laissent voir la
## suivante ou le cuir chevelu, déjà de la bonne couleur.
## xvfb-run godot --rendering-method gl_compatibility -s docs/atelier/tetes/loin.gd -- res://…/tete.res [sortie.res]
## NETTOYER=1 retire aussi du gros plan les mèches que personne ne voit jamais.
const POIL := "poil"
## [part des mèches vues que l'on garde, part des poils fins (sourcils, cils), écart toléré en mètres].
## Les poils fins comptent à part : ils couvrent peu de points, mais sans sourcils on ne le reconnaît plus.
const PALIERS := [[.93, .98, .0016], [.78, .88, .0045], [.55, .70, .012], [.30, .50, .030]]
const TAILLE := 900


func _initialize() -> void:
	_faire.call_deferred()


func _faire() -> void:
	var a := OS.get_cmdline_user_args()
	var source: ArrayMesh = load(a[0])
	var sortie := ArrayMesh.new()
	for s in source.get_surface_count():
		var t := source.surface_get_arrays(s)
		var perso := 0
		for k in range(Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT, Mesh.ARRAY_FORMAT_CUSTOM3_SHIFT + 1, Mesh.ARRAY_FORMAT_CUSTOM_BITS):
			perso |= source.surface_get_format(s) & (Mesh.ARRAY_FORMAT_CUSTOM_MASK << k)
		var paliers := {}
		if source.surface_get_name(s) == POIL:
			paliers = await _cheveux(source, s, t)
		else:
			paliers = _peau(source, s, t, perso)
		sortie.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t, [], paliers, perso)
		sortie.surface_set_material(s, source.surface_get_material(s))
		sortie.surface_set_name(s, source.surface_get_name(s))
		var dits: PackedStringArray = []
		for k in paliers:
			dits.append("%.1f mm : %d" % [k * 1000.0, paliers[k].size() / 3])
		print("LOIN ", source.surface_get_name(s), " : ", t[Mesh.ARRAY_INDEX].size() / 3, " triangles de près, puis ", ", ".join(dits))
	print("LOIN rangé : ", ResourceSaver.save(sortie, a[1] if a.size() > 1 else a[0], ResourceSaver.FLAG_COMPRESS))
	quit()


func _peau(source: ArrayMesh, s: int, t: Array, perso: int) -> Dictionary:
	var moule := ImporterMesh.new()
	moule.add_surface(Mesh.PRIMITIVE_TRIANGLES, t, [], {}, null, "", perso)
	moule.generate_lods(60.0, 25.0, [])
	var paliers := {}
	for k in moule.get_surface_lod_count(0):
		var n := moule.get_surface_lod_indices(0, k)
		# Sous 1 000 triangles, un visage perd son nez : on s'arrête avant (300 pour les yeux)
		if n.size() / 3 >= (1000 if t[Mesh.ARRAY_INDEX].size() / 3 > 8000 else 300):
			paliers[maxf(moule.get_surface_lod_size(0, k), .0002 * (k + 1))] = n
	return paliers


func _cheveux(source: ArrayMesh, s: int, t: Array) -> Dictionary:
	var idx: PackedInt32Array = t[Mesh.ARRAY_INDEX]
	var meches := _meches(t[Mesh.ARRAY_VERTEX].size(), idx)      # à chaque triangle, sa mèche
	var nb: int = meches[1]
	var vues: PackedFloat32Array = await _regarder(source, s, t, meches[0], nb)
	var ordre := range(nb)
	ordre.sort_custom(func(x, y): return vues[x] > vues[y])
	var fine := PackedByteArray()      # COLOR.a : 1 = bande de cheveux, moins de 0,4 = poil fin
	fine.resize(nb)
	for f in idx.size() / 3:
		fine[meches[0][f]] = 1 if (t[Mesh.ARRAY_COLOR][idx[3 * f]] as Color).a < 0.4 else 0
	var total := [0.0, 0.0]
	var muettes := 0
	for m in nb:
		total[fine[m]] += vues[m]
		muettes += 1 if vues[m] == 0.0 else 0
	print("LOIN cheveux : ", nb, " mèches, dont ", muettes, " que l'on ne voit d'aucun côté")
	var paliers := {}
	for p in PALIERS:
		var garde := PackedByteArray()
		garde.resize(nb)
		var somme := [0.0, 0.0]
		for m in ordre:
			var k := fine[m]
			if vues[m] > 0.0 and somme[k] < total[k] * p[k]:
				somme[k] += vues[m]
				garde[m] = 1
		paliers[p[2]] = _garder(idx, meches[0], garde)
	if OS.get_environment("NETTOYER") != "":
		var garde := PackedByteArray()
		garde.resize(nb)
		for m in nb:
			garde[m] = 1 if vues[m] > 0.0 else 0
		t[Mesh.ARRAY_INDEX] = _garder(idx, meches[0], garde)
	return paliers


func _garder(idx: PackedInt32Array, de: PackedInt32Array, garde: PackedByteArray) -> PackedInt32Array:
	var r := PackedInt32Array()
	for f in de.size():
		if garde[de[f]]:
			r.append_array(idx.slice(3 * f, 3 * f + 3))
	return r


func _meches(points: int, idx: PackedInt32Array) -> Array:
	## Deux triangles qui partagent un point sont de la même mèche
	var pere := PackedInt32Array(range(points))
	var racine := func(i: int) -> int:
		while pere[i] != i:
			pere[i] = pere[pere[i]]
			i = pere[i]
		return i
	for f in range(0, idx.size(), 3):
		var r: int = racine.call(idx[f])
		pere[racine.call(idx[f + 1])] = r
		pere[racine.call(idx[f + 2])] = r
	var numero := {}
	var de := PackedInt32Array()
	de.resize(idx.size() / 3)
	for f in de.size():
		var r: int = racine.call(idx[3 * f])
		if not numero.has(r):
			numero[r] = numero.size()
		de[f] = numero[r]
	return [de, numero.size()]


func _regarder(source: ArrayMesh, s: int, t: Array, de: PackedInt32Array, nb: int) -> PackedFloat32Array:
	## Chaque mèche porte son numéro en couleur ; on la compte dans vingt-six vues, visage et cou compris.
	## Trois chiffres de 0 à 31, bien espacés et jamais sombres : la vue arrondit les couleurs très sombres.
	assert(nb < 32767, "trop de mèches pour trois chiffres")
	var idx: PackedInt32Array = t[Mesh.ARRAY_INDEX]
	var numero := PackedColorArray()
	numero.resize(t[Mesh.ARRAY_VERTEX].size())
	for f in de.size():
		var n := de[f] + 1
		for k in 3:
			numero[idx[3 * f + k]] = Color8((n & 31) * 7 + 30, ((n >> 5) & 31) * 7 + 30, (n >> 10) * 7 + 30, 255)
	var u := []
	u.resize(Mesh.ARRAY_MAX)
	u[Mesh.ARRAY_VERTEX] = t[Mesh.ARRAY_VERTEX]
	u[Mesh.ARRAY_INDEX] = idx
	u[Mesh.ARRAY_COLOR] = numero
	u[Mesh.ARRAY_TEX_UV] = t[Mesh.ARRAY_TEX_UV]
	var plein := PackedFloat32Array()   # la même transparence que la vraie matière
	for c: Color in t[Mesh.ARRAY_COLOR]:
		plein.append_array([c.a, 0.0])
	u[Mesh.ARRAY_TEX_UV2] = _paires(plein)
	var maille := ArrayMesh.new()
	maille.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, u)
	var vue := SubViewport.new()
	vue.size = Vector2i(TAILLE, TAILLE)
	vue.own_world_3d = true
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
	var fond := WorldEnvironment.new()
	fond.environment = Environment.new()
	fond.environment.background_mode = Environment.BG_COLOR
	fond.environment.background_color = Color.BLACK
	vue.add_child(fond)
	var poil := MeshInstance3D.new()
	poil.mesh = maille
	var vraie := source.surface_get_material(s) as ShaderMaterial
	poil.material_override = _matiere("cull_disabled", "vec2 t=texture(brins,UV).rg; if(mix(clamp(UV2.x*12.5,0.,1.),t.g,step(.4,UV2.x))<.5)discard; ALBEDO=COLOR.rgb;", vraie.get_shader_parameter("brins"))
	vue.add_child(poil)
	for k in source.get_surface_count():
		if k != s:
			var autre := MeshInstance3D.new()
			var m := ArrayMesh.new()
			var x := source.surface_get_arrays(k)
			var y := []
			y.resize(Mesh.ARRAY_MAX)
			y[Mesh.ARRAY_VERTEX] = x[Mesh.ARRAY_VERTEX]
			y[Mesh.ARRAY_INDEX] = x[Mesh.ARRAY_INDEX]
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, y)
			autre.mesh = m
			autre.material_override = _matiere("cull_disabled", "ALBEDO=vec3(0.);", null)
			vue.add_child(autre)
	var boite := maille.get_aabb()
	var centre := boite.get_center()
	var oeil := Camera3D.new()
	oeil.projection = Camera3D.PROJECTION_ORTHOGONAL
	oeil.size = boite.size.length() * 0.85
	oeil.near = 0.01
	vue.add_child(oeil)
	oeil.make_current()
	var compte := PackedFloat32Array()
	compte.resize(nb)
	for haut in [-20.0, 8.0, 40.0, 80.0]:
		for tour in (8 if haut < 60.0 else 2):
			var h := deg_to_rad(haut)
			var c := TAU * tour / 8.0
			oeil.look_at_from_position(centre + Vector3(sin(c) * cos(h), sin(h), cos(c) * cos(h)) * 0.8, centre)
			await process_frame
			await RenderingServer.frame_post_draw
			var image := vue.get_texture().get_image()
			image.convert(Image.FORMAT_RGB8)
			var o := image.get_data()
			# On voit surtout les gens à hauteur d'yeux : ces vues comptent double
			var poids := 2.0 if haut == 8.0 else 1.0
			for i in range(0, o.size(), 3):
				if o[i] > 20:      # sinon c'est le fond
					var n := ((o[i] - 27) / 7) + ((o[i + 1] - 27) / 7 << 5) + ((o[i + 2] - 27) / 7 << 10) - 1
					if n >= 0 and n < nb:
						compte[n] += poids
	vue.queue_free()
	return compte


func _paires(x: PackedFloat32Array) -> PackedVector2Array:
	var r := PackedVector2Array()
	r.resize(x.size() / 2)
	for i in r.size():
		r[i] = Vector2(x[2 * i], x[2 * i + 1])
	return r


func _matiere(faces: String, corps: String, image: Texture2D) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type spatial;render_mode unshaded,%s;uniform sampler2D brins:hint_default_white,repeat_enable,filter_linear_mipmap;\nvoid fragment(){%s}" % [faces, corps]
	if image:
		m.set_shader_parameter("brins", image)
	return m
