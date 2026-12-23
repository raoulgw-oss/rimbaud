extends SceneTree
## Tailles des personnages d'Aden dans le jeu, et balancement du capitaine en marchant
func _initialize() -> void:
	_go.call_deferred()
func _attendre(n: int) -> void:
	for i in n:
		await process_frame
func _haut(n: Node) -> float:
	var y := -INF
	for m in n.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null or not m.visible or str(m.name).begins_with("Ombre"):
			continue
		var me: Mesh = m.mesh
		if m.skin != null and m.get_node_or_null(m.skeleton) is Skeleton3D:
			me = m.bake_mesh_from_current_skeleton_pose()
		for su in me.get_surface_count():
			for v in me.surface_get_arrays(su)[0]:
				y = maxf(y, (m.global_transform * v).y)
	return y
func _os(n: Node, noms: Array) -> String:
	var t := ""
	for sk in n.find_children("*", "Skeleton3D", true, false):
		for nom in noms:
			var i: int = sk.find_bone(nom)
			if i >= 0:
				t += " %s %.3f" % [nom, (sk.global_transform * sk.get_bone_global_pose(i)).origin.y]
		t += " | larg. épaules %.3f" % _ecart(sk, "upperarm_l", "upperarm_r")
	return t
func _ecart(sk: Skeleton3D, a: String, b: String) -> float:
	var i := sk.find_bone(a)
	var j := sk.find_bone(b)
	return (sk.global_transform * sk.get_bone_global_pose(i).origin).distance_to(sk.global_transform * sk.get_bone_global_pose(j).origin) if i >= 0 and j >= 0 else 0.0
func _go() -> void:
	var jeu: Node = load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	while jeu.port.etat != "a_quai":
		await process_frame
	if jeu.port.quai_couche == null:
		jeu.port.descendre_a_terre()
	await _attendre(60)
	var s = jeu.port.quai_couche.scene
	s.aller_a("arrivee_bateau")
	s.epaule = true
	await _attendre(20)
	var noms := ["head", "eye_l", "neck_01", "upperarm_l", "pelvis", "thigh_l"]
	print("TAILLE capitaine sommet %.3f" % (_haut(s.nakhoda) - s.nakhoda.global_position.y), " échelle ", s.nakhoda.global_basis.get_scale(), _os(s.nakhoda, noms))
	var c = s.get_meta("acteurs_du_jeu").cowasjee
	print("TAILLE cowasjee sommet %.3f" % _haut(c), " échelle ", c.global_basis.get_scale(), _os(c, noms))
	for nom in ["rimbaud", "righas", "commis_parsi"]:
		var p = s.personnages[nom]
		print("TAILLE ", nom, " sommet %.3f" % _haut(p.get_parent() if p.find_children("*", "MeshInstance3D", true, false).is_empty() else p), _os(p, noms))
	# Balancement sur un cycle
	s.set_process(false)
	var n = s.nakhoda
	var sk: Skeleton3D = n.squelette
	var b := {}
	var inv: Transform3D = n.global_transform.affine_inverse() * sk.global_transform
	var rep := {}
	for k in 48:
		n.avancer(TAU * k / 48.0, 1.0, null)
		for nom in ["pelvis", "spine_01", "spine_03", "head", "foot_l", "foot_r", "hand_l"]:
			var tr: Transform3D = inv * sk.get_bone_global_pose(sk.find_bone(nom))
			if k == 0:
				rep[nom] = tr.basis.orthonormalized()
			var e: Vector3 = (tr.basis.orthonormalized() * rep[nom].inverse()).get_euler()
			if not b.has(nom):
				b[nom] = []
			b[nom].append([tr.origin, Vector3(rad_to_deg(e.x), rad_to_deg(e.y), rad_to_deg(e.z))])
	for nom in b:
		var lo := Vector3.INF
		var hi := -Vector3.INF
		var rl := Vector3.INF
		var rh := -Vector3.INF
		for x in b[nom]:
			lo = lo.min(x[0]); hi = hi.max(x[0]); rl = rl.min(x[1]); rh = rh.max(x[1])
		print("MARCHE ", nom, " déplacement cm (côté, haut, avant) ", ((hi - lo) * 100).snappedf(0.1), "  rotation ° (tangage, lacet, roulis) ", (rh - rl).snappedf(0.1))
	# Vitesse du pied posé, à comparer à la foulée du jeu (1,08 m par cycle)
	for nom in ["foot_l", "foot_r"]:
		var v := []
		var bas := INF
		for x in b[nom]: bas = minf(bas, x[0].y)
		for k in 48:
			var a = b[nom][k][0]; var q = b[nom][(k + 1) % 48][0]
			if a.y < bas + 0.015 and q.y < bas + 0.015: v.append((q.z - a.z) * 48.0)
		v.sort()
		print("APPUI ", nom, " images posées ", v.size(), " foulée équivalente m/cycle min %.2f méd %.2f max %.2f" % [v[0], v[v.size() / 2], v[-1]] if v else " aucune")
	quit()
