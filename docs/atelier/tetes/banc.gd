extends SceneTree
# Banc des visages, avec le moteur du jeu en mode compatible. TETE = ressource, SORTIE = dossier, VUES = liste « lumière:angle:cadre ».
const LUM := {
	"aden": {"soleil_vers": Vector3(.772, .390, .502), "soleil": Vector3(1.24, .955, .635), "ciel": Vector3(.215, .196, .226), "sol": Vector3(.235, .165, .105), "contre": Vector3.ZERO, "fond": Color(.60, .56, .52)},
	"zeila": {"soleil_vers": Vector3(-.558, .754, .347), "soleil": Vector3(.78, .72, .62), "ciel": Vector3(.215, .228, .250), "sol": Vector3(.230, .200, .155), "contre": Vector3.ZERO, "fond": Color(.42, .43, .44)},
	"atelier": {"soleil_vers": Vector3(-.62, .52, .59), "soleil": Vector3(1.00, .93, .84), "ciel": Vector3(.085, .088, .095), "sol": Vector3(.055, .048, .042), "contre": Vector3(.30, .31, .34), "contre_vers": Vector3(.75, .30, -.59), "fond": Color(.17, .16, .15)},
	"soir": {"soleil_vers": Vector3(-.93, .16, .33), "soleil": Vector3(1.10, .66, .36), "ciel": Vector3(.130, .150, .215), "sol": Vector3(.085, .065, .060), "contre": Vector3.ZERO, "fond": Color(.45, .38, .40)},
	"photo": {"soleil_vers": Vector3(.0, .342, .940), "soleil": Vector3(.64, .64, .64), "ciel": Vector3(.06, .06, .06), "sol": Vector3(.11, .11, .11), "contre": Vector3(.86, .86, .86), "contre_vers": Vector3(.853, -.174, .492), "fond": Color(.55, .54, .52)}}
const CADRE := {"dessus": [Vector3(0, 1.62, -.01), 1.3, 13.], "tete": [Vector3(0, 1.565, .022), 1.7, 11.5], "meches": [Vector3(.02, 1.625, .03), 1.2, 7.], "profil": [Vector3(0, 1.553, .045), 1.7, 12.4], "buste": [Vector3(0, 1.545, .04), 1.55, 14.6], "visage": [Vector3(0, 1.535, .06), 1.25, 11.], "yeux": [Vector3(0, 1.545, .10), .85, 7.0], "carjat": [Vector3(0, 1.5, 0), 2.4, 10.32], "parole": [Vector3(0, 1.50, .0), 1.6, 26.]}

func _initialize() -> void:
	await process_frame
	var i0 := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)
	var m: Mesh = load(OS.get_environment("TETE")); print("vidéo : %.2f Mo" % ((RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) - i0) / 1048576.)); var o := MeshInstance3D.new(); o.mesh = m; var r := SubViewport.new(); root.add_child(r); r.own_world_3d = true; r.render_target_update_mode = SubViewport.UPDATE_ALWAYS; r.add_child(o); r.msaa_3d = Viewport.MSAA_DISABLED if OS.get_environment("MSAA") == "0" else Viewport.MSAA_4X
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; r.add_child(e); var c := Camera3D.new(); r.add_child(c); c.near = .05
	var t := OS.get_environment("TAILLE").split("x"); r.size = Vector2i(int(t[0]), int(t[1])) if t.size() == 2 else Vector2i(640, 800)
	for v in OS.get_environment("VUES").split(","):
		var p := v.split(":"); var l: Dictionary = LUM[p[0]]; var k: Array = CADRE[p[2]]; var a := deg_to_rad(float(p[1]))
		var ms: Array[ShaderMaterial] = []
		for i in m.get_surface_count(): ms.append(m.surface_get_material(i)); if ms[-1].next_pass: ms.append(ms[-1].next_pass)
		var q0 := OS.get_environment("COULEUR").split("/")   # foncé/clair des cheveux
		for s in ms:
			for u in l: if u != "fond": s.set_shader_parameter(u, l[u])
			s.set_shader_parameter("regard", Vector2(clampf(a, -.35, .35), 0.) if p.size() > 3 else Vector2(-.12, .13) if p[2] == "carjat" else Vector2(0., .085))
			if q0.size() == 2: s.set_shader_parameter("fonce", Vector3(Color(q0[0]).r, Color(q0[0]).g, Color(q0[0]).b)); s.set_shader_parameter("clair", Vector3(Color(q0[1]).r, Color(q0[1]).g, Color(q0[1]).b))
		e.environment.background_color = l["fond"]; c.fov = k[2]
		var port := deg_to_rad(float(OS.get_environment("PORT")) if p[2] != "carjat" else 0.)   # port de tête, autour de la nuque
		var nuque := Vector3(0, 1.49, .01); o.transform = Transform3D(Basis(Vector3.RIGHT, port), nuque - Basis(Vector3.RIGHT, port) * nuque)
		if p.size() > 3 and p[3] == "tourne": o.rotation.y = -a; c.position = k[0] + Vector3(0, 0, k[1])
		else: c.position = k[0] + Vector3(sin(a), 0, cos(a)) * k[1]
		if p[2] == "dessus": c.position = k[0] + Vector3(sin(a) * .5, .86, cos(a) * .5).normalized() * k[1]
		c.look_at_from_position(c.position, k[0])
		if p[2] == "carjat":   # même appareil, même place que le portrait
			var q := FileAccess.get_file_as_string(OS.get_environment("SORTIE") + "/photo.txt").split_floats(" "); c.transform = Transform3D(Basis(Vector3(q[3], q[4], q[5]), Vector3(q[6], q[7], q[8]), Vector3(q[9], q[10], q[11])), Vector3(q[0], q[1], q[2])); c.fov = 10.32; r.size = Vector2i(1328, 1748)
		await process_frame; await process_frame; await RenderingServer.frame_post_draw
		r.get_texture().get_image().save_png("%s/b_%s.png" % [OS.get_environment("SORTIE"), v.replace(":", "_")])
	print("triangles ", m.surface_get_array_index_len(0) / 3, " ", m.surface_get_array_index_len(1) / 3, " ", m.surface_get_array_index_len(2) / 3); quit()
