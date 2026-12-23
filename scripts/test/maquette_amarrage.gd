extends SceneTree
## MAQUETTE (rien d'intégré au jeu) : le sambouk amarré le long du ponton, avec une passerelle.
## Idée de Gwendal, 23 déc. Sorties : /tmp/cap/amarrage-*.png
const X := 4.95          # axe du bateau : ponton 1,6 m + eau 0,6 m + demi-coque avec défenses
const Z := 13.1          # arrière carré du bateau à 1,3 m du mur du quai
const PZ := 16.25         # passerelle, entre deux pieux
func _initialize() -> void:
	_go.call_deferred()
func _images(n: int) -> void:
	for i in n:
		await process_frame
func _photo(nom: String) -> void:
	await _images(4)
	root.get_texture().get_image().save_png("/tmp/cap/amarrage-%s.png" % nom)
func _percer(m: MeshInstance3D, boite: AABB) -> void:
	# Ouverture provisoire : on cache ce qui se trouve dans la boîte (la vraie sera modelée)
	var mat := m.material_override as ShaderMaterial
	if mat == null:
		print("pas de matière à percer : ", m.name)
		return
	mat = mat.duplicate()
	var sh := Shader.new()
	var c: String = mat.shader.code
	var rv := RegEx.create_from_string("void\\s+vertex\\s*\\(\\s*\\)\\s*\\{")
	var rf := RegEx.create_from_string("void\\s+fragment\\s*\\(\\s*\\)\\s*\\{")
	c = rv.sub(c, "varying vec3 monde_perce;\nvoid vertex(){\n monde_perce=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;\n")
	var a := boite.position
	var b := boite.end
	c = rf.sub(c, "void fragment(){\n if(all(greaterThan(monde_perce,vec3(%f,%f,%f)))&&all(lessThan(monde_perce,vec3(%f,%f,%f))))discard;\n" % [a.x, a.y, a.z, b.x, b.y, b.z])
	sh.code = c
	mat.shader = sh
	m.material_override = mat
func _go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/cap")
	var s = load("res://art/ports/aden/aden.tscn").instantiate()
	root.add_child(s)
	await _images(6)
	s.profil(false)
	s.auto_resolution = false
	root.scaling_3d_scale = 1.0
	s.aller_a("arrivee_bateau")
	await _images(5)
	for n in s.find_children("*", "CanvasLayer", true, false):
		n.visible = false
	var g: Node3D = s.groupes[4]
	var pieux := {}
	for nom in ["Chanvre", "Cercles"]:
		var m: MeshInstance3D = s.get_node(nom)
		for v in m.mesh.surface_get_arrays(0)[0]:
			if v.y > 0.7 and v.x > 0:
				pieux[snappedf(v.z, 0.25)] = true
	print("pieux z : ", pieux.keys())
	# Le capitaine sur le pont, vue V, dans la nouvelle disposition
	s.epaule = true
	for pose in [["pont", Vector2(X + 0.75, PZ + 0.75), 0.86], ["ponton", Vector2(0, 13.2), PI - 0.45], ["passerelle", Vector2(-0.6, PZ - 1.3), -PI * 0.5 - 0.45]]:
		s.set_process(true)
		s.position_sol = pose[1]
		s.angle = pose[2]
		s.direction_vue = pose[2]
		s.inclinaison = -0.1
		await _images(14)
		s.set_process(false)
		g.position = Vector3(X, 0, Z)
		if pose[0] == "pont":
			var trou := AABB(Vector3(X - 3.2, 0.015, PZ - 0.6), Vector3(1.75, 2.0, 1.2))
			for m in g.find_children("*", "MeshInstance3D", true, false):
				if String(m.name) in ["Carene", "Detail", "Ferrures"]:
					_percer(m, trou)
			for m in s.find_children("*", "MeshInstance3D", true, false):
				if g.is_ancestor_of(m) or m.mesh == null or m.material_override == null:
					continue
				if String(m.name) in ["Chanvre", "Cercles", "AmarresLointaines"]:
					_percer(m, AABB(Vector3(1.2, 0.05, PZ - 0.6), Vector3(0.7, 1.5, 1.2)))
			_passerelle(s)
		await _photo(pose[0])
	# Du quai, et de haut
	s.capitaine.hide()
	s.cam.fov = 60
	for v in [["quai", Vector3(-3.6, 2.0, 8.6), Vector3(2.9, 0.5, 16)], ["bord", Vector3(-1.1, 1.9, 13.2), Vector3(2.5, 0.35, PZ + 0.2)], ["haut", Vector3(2.5, 15, 17.01), Vector3(2.5, 0, 17)]]:
		s.cam.global_position = v[1]
		s.cam.look_at(v[2], Vector3.UP if v[0] != "haut" else Vector3(0, 0, -1))
		await _photo(v[0])
	for m in g.find_children("*", "MeshInstance3D", true, false):
		if String(m.name) in ["Toile", "Mat", "Flamme", "Greement", "Carene", "Detail"]:
			print("ENCOMBREMENT ", m.name, " ", m.global_transform * m.get_aabb())
	print("FINI")
	quit()
func _passerelle(s: Node3D) -> void:
	var bois := ShaderMaterial.new()
	bois.shader = Shader.new()
	bois.shader.code = """shader_type spatial;
render_mode unshaded;
uniform sampler2D motif:source_color,repeat_enable,filter_linear_mipmap;
varying vec3 p;varying float l;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;l=dot(NORMAL,normalize(vec3(.6,.75,.25)));}
void fragment(){ALBEDO=texture(motif,p.xz*vec2(.45,.9)+p.y).rgb*vec3(1.05,.86,.68)*(.62+.5*max(l,0.));}"""
	bois.set_shader_parameter("motif", load("res://art/ports/aden/weathered_planks_diff_1k.jpg"))
	var x0 := 1.15
	var x1 := X - 2.05
	var poser := func(taille: Vector3, ou: Vector3):
		var b := BoxMesh.new()
		b.size = taille
		var m := MeshInstance3D.new()
		m.mesh = b
		m.material_override = bois
		m.position = ou
		s.add_child(m)
	for i in 4:
		poser.call(Vector3(x1 - x0, 0.05, 0.235), Vector3((x0 + x1) * 0.5, 0.05, PZ - 0.36 + i * 0.24))
	for i in 6:
		poser.call(Vector3(0.05, 0.035, 0.94), Vector3(lerpf(x0 + 0.12, x1 - 0.12, i / 5.0), 0.09, PZ))
