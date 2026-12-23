extends SceneTree
# Export de la géométrie nécessaire au contrôle main-tunique.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var d=OS.get_environment("DEST")+"/"
 for m in h.morceaux:
  if m.name not in ["Humain_001","PeauArthur","Tunique"]:continue
  var a=m.mesh.surface_get_arrays(0)
  var forme=m.mesh.surface_get_blend_shape_arrays(0)[m.find_blend_shape_by_name("Fort")][0]
  assert(m.mesh.get_blend_shape_mode()==Mesh.BLEND_SHAPE_MODE_NORMALIZED)
  var f=FileAccess.open(d+m.name+".bin",FileAccess.WRITE)
  for t in [a[0],forme,a[Mesh.ARRAY_BONES],a[Mesh.ARRAY_WEIGHTS]]:f.store_buffer(t.to_byte_array())
  f.close()
  var os=[]
  for j in m.skin.get_bind_count():os.append(sk.find_bone(m.skin.get_bind_name(j)))
  f=FileAccess.open(d+m.name+".poses",FileAccess.WRITE)
  for q in [0.,1.]:
   h.ajuster(q)
   for angle in [90.,-90.]:
    h.trajet=load("res://foulee.gd").new(1.84,deg_to_rad(angle))
    for k in 33:
     h.sequence(h.trajet.debut_pivot+k*.04)
     for j in os.size():
      var tr=sk.get_bone_global_pose(os[j])*m.skin.get_bind_pose(j)
      f.store_buffer(PackedVector3Array([tr.basis.x,tr.basis.y,tr.basis.z,tr.origin]).to_byte_array())
  f.close()
 quit()
