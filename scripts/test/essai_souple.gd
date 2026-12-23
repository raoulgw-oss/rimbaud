extends SceneTree
## Les corps déformés pendant le dessin (souple.gd) donnent la même image qu'avec le calcul de Godot.
## Vrai dessin nécessaire (pas de GALLIUM_NOOP). PHOTOS=dossier garde les images.
const Personnage := "res://art/bibliotheque/personnages/personnage.gd"
var rates := 0


func _initialize() -> void:
	_go.call_deferred()


func _image() -> Image:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func _go() -> void:
	Engine.time_scale = 0.0
	var monde := Node3D.new()
	root.add_child(monde)
	var cam := Camera3D.new()
	cam.fov = 40.0
	monde.add_child(cam)
	cam.current = true
	var photos := OS.get_environment("PHOTOS")
	var P = load(Personnage)
	for nom in ["cowasjee", "officier", "righas"]:
		var qui: Node3D
		match nom:
			"cowasjee": qui = load("res://art/bibliotheque/personnages/cowasjee/cowasjee.tscn").instantiate()
			"officier": qui = load("res://art/bibliotheque/personnages/officier_residence/officier_residence.tscn").instantiate()
			"righas": qui = P.righas(monde)
		if qui.get_parent() == null:
			monde.add_child(qui)
		await process_frame
		qui.process_mode = Node.PROCESS_MODE_DISABLED
		qui.set_process(false)
		var souples := qui.find_children("Souple", "", true, false)
		if souples.is_empty():
			print("ÉCHEC  %s : corps non repris" % nom); rates += 1
			qui.free()
			continue
		var s: Node = souples[0]
		var os: Skeleton3D = s.squelette
		var corps: Array = []
		for c in os.find_children("*", "MeshInstance3D", true, false):
			if c.custom_aabb.has_volume():
				corps.append(c)
		var tete: Vector3 = os.global_transform * os.get_bone_global_pose(os.find_bone("head")).origin
		for vue in ["pied", "visage", "marche"]:
			if vue == "marche":
				# Une pose bien pliée, comme en pleine foulée
				for paire in [["thigh_l", 0.7], ["calf_l", 0.9], ["thigh_r", -0.4], ["upperarm_l", 0.5], ["lowerarm_r", 0.8], ["spine_02", 0.2], ["head", 0.3]]:
					var o := os.find_bone(paire[0])
					if o >= 0:
						os.set_bone_pose_rotation(o, os.get_bone_pose_rotation(o) * Quaternion(Vector3(0.6, 0.5, 0.62).normalized(), paire[1]))
			var but := tete + Vector3(0, 0.05, 0) if vue == "visage" else tete - Vector3(0, tete.y * 0.45, 0)
			cam.look_at_from_position(but + Vector3(0.3, 0.05, 0.75 if vue == "visage" else 3.0), but)
			var neuf: Image = await _image()
			for c in corps:
				c.skeleton = c.get_path_to(os)
			for m in s.matieres:
				m.set_shader_parameter("souple", false)
			var ancien: Image = await _image()
			for c in corps:
				c.skeleton = NodePath()
			for m in s.matieres:
				m.set_shader_parameter("souple", true)
			var pire := 0.0
			var points := 0
			var vus := 0
			for y in range(0, neuf.get_height(), 2):
				for x in range(0, neuf.get_width(), 2):
					var a := neuf.get_pixel(x, y)
					var b := ancien.get_pixel(x, y)
					var e := maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b)))
					pire = maxf(pire, e)
					if e > 0.03:
						points += 1
					if a.r + a.g + a.b > 0.35:
						vus += 1
			var bon := vus > 2000 and points < vus / 400
			if not bon:
				rates += 1
			print("%s %s, %s : %d points regardés, %d différents de plus de 3 %%, écart le plus grand %.3f" % ["OK    " if bon else "ÉCHEC ", nom, vue, vus, points, pire])
			if photos != "":
				neuf.save_png("%s/souple-%s-%s-neuf.png" % [photos, nom, vue])
				ancien.save_png("%s/souple-%s-%s-ancien.png" % [photos, nom, vue])
		qui.free()
	print("RÉSULTAT : ", "tout est OK" if rates == 0 else "%d échec(s)" % rates)
	quit()
