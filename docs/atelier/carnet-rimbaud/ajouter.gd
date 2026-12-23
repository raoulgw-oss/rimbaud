extends SceneTree
## Glisse un carnet de cuir sous le bras droit de Rimbaud, dans le maillage existant : ni dessin ni matière en plus.
## godot --headless -s docs/atelier/carnet-rimbaud/ajouter.gd   (une seule fois : le modèle est réécrit)
const SCENE := "res://art/ports/aden/arthur_aden.scn"
const CUIR := Color(.36, .15, .10)
const PAPIER := Color(.80, .72, .57)
const TAILLE := Vector3(.030, .215, .160)   # épaisseur, hauteur, largeur

var _p := PackedVector3Array()
var _n := PackedVector3Array()
var _c := PackedColorArray()
var _i := PackedInt32Array()


func _initialize() -> void:
	var s: Node = load(SCENE).instantiate()
	var m: MeshInstance3D = s.find_child("MeshQuai", true, false)
	var pose := Transform3D(Basis.from_euler(Vector3(-.20, .16, -.05)), Vector3(-.200, 1.115, .080))
	var d := TAILLE * .5
	_bloc(pose, Vector3(-d.x, -d.y, -d.z), Vector3(-d.x + .003, d.y, d.z), CUIR)
	_bloc(pose, Vector3(d.x - .003, -d.y, -d.z), Vector3(d.x, d.y, d.z), CUIR)
	_bloc(pose, Vector3(-d.x, -d.y, -d.z - .003), Vector3(d.x, d.y, -d.z + .002), CUIR * .85)
	_bloc(pose, Vector3(-d.x + .003, -d.y + .004, -d.z), Vector3(d.x - .003, d.y - .004, d.z - .005), PAPIER)
	# Lanière qui ferme le carnet
	_bloc(pose, Vector3(-d.x - .001, -.004, -d.z - .004), Vector3(d.x + .001, .004, d.z + .0015), CUIR * .6)
	var a := m.mesh.surface_get_arrays(0)
	var n: int = a[0].size()
	for k in _i.size():
		_i[k] += n
	a[0].append_array(_p)
	a[1].append_array(_n)
	for v in _n:
		var t := v.cross(Vector3.UP if absf(v.y) < .9 else Vector3.RIGHT).normalized()
		a[Mesh.ARRAY_TANGENT].append_array(PackedFloat32Array([t.x, t.y, t.z, 1]))
		a[Mesh.ARRAY_TEX_UV].append(Vector2.ZERO)
		a[Mesh.ARRAY_TEX_UV2].append(Vector2(.92, 0))
	a[Mesh.ARRAY_COLOR].append_array(_c)
	var plein: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	plein.append_array(_i)
	a[Mesh.ARRAY_INDEX] = plein
	var niveaux := {}
	for l in RenderingServer.mesh_get_surface(m.mesh.get_rid(), 0).get("lods", []):
		var x := PackedInt32Array()
		if n > 65536:
			x = l.index_data.to_int32_array()
		else:
			for k in l.index_data.size() / 2:
				x.append(l.index_data.decode_u16(k * 2))
		x.append_array(_i)
		niveaux[l.edge_length] = x
	var neuf := ArrayMesh.new()
	neuf.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], niveaux, m.mesh.surface_get_format(0) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	neuf.surface_set_material(0, m.mesh.surface_get_material(0))
	m.mesh = neuf
	var p := PackedScene.new()
	p.pack(s)
	print("CARNET ", _p.size(), " points, ", ResourceSaver.save(p, SCENE, ResourceSaver.FLAG_COMPRESS))
	quit()


func _bloc(pose: Transform3D, a: Vector3, b: Vector3, teinte: Color) -> void:
	teinte.a = 1.0
	for f in [[Vector3.RIGHT, 1], [Vector3.LEFT, 0], [Vector3.UP, 1], [Vector3.DOWN, 0], [Vector3.BACK, 1], [Vector3.FORWARD, 0]]:
		var n: Vector3 = f[0]
		var u := Vector3(n.y, n.z, n.x).abs()
		var v := Vector3(n.z, n.x, n.y).abs()
		var base := _p.size()
		for q in [[0, 0], [1, 0], [1, 1], [0, 1]]:
			var o := Vector3.ZERO
			for e in 3:
				var t: float = f[1] if absf(n[e]) > .5 else (q[0] if u[e] > .5 else q[1])
				o[e] = lerpf(a[e], b[e], t)
			_p.append(pose * o)
			_n.append(pose.basis * n)
			_c.append(teinte)
		var direct := u.cross(v).dot(n) > 0.0
		_i.append_array(PackedInt32Array([base, base + 2, base + 1, base, base + 3, base + 2] if direct else [base, base + 1, base + 2, base, base + 2, base + 3]))
