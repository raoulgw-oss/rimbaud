extends SceneTree
## MAQUETTE (rien d'intégré au jeu) : le sambouk amarré le long du ponton, avec une passerelle.
## Idée de Gwendal, 23 déc. Sorties : /tmp/cap/amarrage-*.png
## 2e version (Gwendal, 23 déc.) : ponton allongé, bateau plus loin du quai, passerelle à l'arrière.
const X := 4.95          # axe du bateau : ponton 1,6 m + eau 0,6 m + demi-coque avec défenses
const Z := 20.3          # origine du bateau ; son arrière carré est à z = 19,0, le mur du quai à 10,1
const RALLONGE := 8.5    # le ponton est recopié plus loin : ses pieux tombent sur les mêmes pas
const BOUT := 21.03      # bout du ponton d'aujourd'hui
var _n := 0
const PZ := 21.4         # passerelle, entre deux pieux
func _initialize() -> void:
	_go.call_deferred()
func _images(n: int) -> void:
	for i in n:
		await process_frame
func _photo(nom: String) -> void:
	await _images(4)
	root.get_texture().get_image().save_png("/tmp/cap/amarrage-%s.png" % nom)
func _percer(m: MeshInstance3D, boite: AABB) -> void:
	_n += 1
	var nom := "monde_perce%d" % _n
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
	c = rv.sub(c, "varying vec3 %s;\nvoid vertex(){\n %s=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;\n" % [nom, nom])
	var a := boite.position
	var b := boite.end
	c = rf.sub(c, "void fragment(){\n if(all(greaterThan(%s,vec3(%f,%f,%f)))&&all(lessThan(%s,vec3(%f,%f,%f))))discard;\n" % [nom, a.x, a.y, a.z, nom, b.x, b.y, b.z])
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
	for pose in [["pont", Vector2(X + 1.35, PZ + 1.0), 0.98], ["ponton", Vector2(-0.3, 16.4), PI - 0.5], ["passerelle", Vector2(-0.6, PZ - 1.3), -PI * 0.5 - 0.45]]:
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
			_allonger(s, g)
			_passerelle(s)
		await _photo(pose[0])
	# Du quai, et de haut
	s.capitaine.hide()
	s.cam.fov = 60
	for v in [["quai", Vector3(-4.6, 2.2, 8.4), Vector3(2.6, 0.7, 19)], ["bord", Vector3(-1.1, 1.9, PZ - 3.4), Vector3(2.4, 0.35, PZ + 0.1)], ["haut", Vector3(3.2, 26, 21.01), Vector3(3.2, 0, 21)]]:
		s.cam.global_position = v[1]
		s.cam.look_at(v[2], Vector3.UP if v[0] != "haut" else Vector3(0, 0, -1))
		await _photo(v[0])
	# Carte de la manœuvre : vue droite d'en haut, 60 m de haut d'image, centrée sur x=12, z=34
	s.cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	s.cam.size = 60.0
	s.cam.global_position = Vector3(12, 70, 34)
	s.cam.rotation = Vector3(-PI * 0.5, 0, 0)
	await _photo("plan")
	for m in g.find_children("*", "MeshInstance3D", true, false):
		if String(m.name) in ["Toile", "Mat", "Flamme", "Greement", "Carene", "Detail"]:
			print("ENCOMBREMENT ", m.name, " ", m.global_transform * m.get_aabb())
	print("FINI")
	quit()
func _allonger(s: Node3D, g: Node3D) -> void:
	for m in s.find_children("*", "MeshInstance3D", true, false):
		if g.is_ancestor_of(m) or m.mesh == null or not m.is_visible_in_tree() or not m.material_override is ShaderMaterial:
			continue
		var sur_ponton := false
		for su in m.mesh.get_surface_count():
			for v in m.mesh.surface_get_arrays(su)[0]:
				var p: Vector3 = m.global_transform * v
				if absf(p.x) < 1.75 and p.z > 12.5 and p.z < BOUT + 0.05 and p.y > -1.75 and p.y < 1.2:
					sur_ponton = true
					break
		if not sur_ponton:
			continue
		var c: MeshInstance3D = m.duplicate(0)
		s.add_child(c)
		c.global_transform = m.global_transform.translated(Vector3(0, 0, RALLONGE))
		print("rallonge : ", m.name)
		_percer(c, AABB(Vector3(-200, -20, -200), Vector3(400, 60, 200 + BOUT)))
		if m.get_parent() == s:   # cordes et cercles des pieux : on ouvre devant la passerelle
			_percer(c, AABB(Vector3(1.2, 0.03, PZ - 0.72), Vector3(0.8, 1.5, 1.44)))
			_percer(m, AABB(Vector3(1.2, 0.03, PZ - 0.72), Vector3(0.8, 1.5, 1.44)))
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
