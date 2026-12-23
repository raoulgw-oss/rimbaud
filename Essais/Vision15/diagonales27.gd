extends SceneTree
# Format binaire du banc surfaces22. Tunique désigne ici le cuir, Humain_001 le tissu.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var m=h.morceaux.filter(func(x):return x.name=="Bas")[0]
 var o=load("res://atelier.glb").instantiate()
 var original=o.find_child("Bas",true,false).mesh
 var base=original.surface_get_arrays(0)
 var noms=[]
 for i in m.skin.get_bind_count():noms.append(m.skin.get_bind_name(i))
 var d=OS.get_environment("DEST")
 for mesh in [original,m.mesh]:
  var a=mesh.surface_get_arrays(0)
  var forme=mesh.surface_get_blend_shape_arrays(0)[0][0]
  var dir=d+("/25/" if mesh==original else "/26/")
  var idx=a[Mesh.ARRAY_INDEX]
  for cuir in [false,true]:
   var triangles=PackedInt32Array()
   var tissu=PackedInt32Array()
   for i in a[0].size():
    var botte=String(noms[base[Mesh.ARRAY_BONES][4*i]]).begins_with("foot")
    tissu.append(int(not botte and base[0][i].y<.255))
   for j in range(0,idx.size(),3):
    var i=idx[j]
    if base[0][i].y>.25 or bool(tissu[i])==cuir:continue
    for k in 3:triangles.append(idx[j+k])
   var f=FileAccess.open(dir+("Tunique" if cuir else "Humain_001")+".bin",FileAccess.WRITE)
   f.store_32(a[0].size())
   f.store_32(triangles.size())
   for t in [a[0],forme,a[Mesh.ARRAY_BONES],a[Mesh.ARRAY_WEIGHTS],tissu,triangles]:f.store_buffer(t.to_byte_array())
   f.close()
 var poses=FileAccess.open(d+"/Bas.poses",FileAccess.WRITE)
 var n=0
 for cas in [[.07,45.],[.09,-45.],[.27,135.],[.46,-135.],[1.84,-180.]]:
  h.trajet=load("res://foulee.gd").new(cas[0],deg_to_rad(cas[1]))
  for j in range(ceili(h.trajet.duree*120.)):
   for q in 2:
    h.ajuster(float(q))
    h.sequence(j/120.)
    var mat=PackedVector3Array()
    for b in noms.size():
     var tr=h.squelette.get_bone_global_pose(h.squelette.find_bone(noms[b]))*m.skin.get_bind_pose(b)
     mat.append_array(PackedVector3Array([tr.basis.x,tr.basis.y,tr.basis.z,tr.origin]))
    poses.store_buffer(mat.to_byte_array())
   n+=1
 poses.close()
 print(n," poses par gabarit")
 o.free()
 quit()
