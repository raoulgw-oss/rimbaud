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
 var mesh=m.mesh
 if OS.get_cmdline_user_args().size():mesh=load(OS.get_cmdline_user_args()[0])
 var niveaux=RenderingServer.mesh_get_surface(mesh.get_rid(),0).lods
 for niveau in range(1+niveaux.size()):
  var a=mesh.surface_get_arrays(0)
  var forme=mesh.surface_get_blend_shape_arrays(0)[0][0]
  var dir=d+"/"+str(niveau)+"/"
  DirAccess.make_dir_recursive_absolute(dir)
  var idx=a[Mesh.ARRAY_INDEX]
  if niveau:
   var brut=niveaux[niveau-1].index_data
   idx=PackedInt32Array()
   for k in range(0,brut.size(),2):idx.append(brut.decode_u16(k))
  print(niveau," ",idx.size()/3)
  for cuir in [false,true]:
   var triangles=PackedInt32Array()
   var tissu=PackedInt32Array()
   for i in a[0].size():
    var botte=String(noms[base[Mesh.ARRAY_BONES][4*i]]).begins_with("foot")
    tissu.append(int(not botte and base[0][i].y<.35))
   for j in range(0,idx.size(),3):
    var i=idx[j]
    if bool(tissu[i])==cuir or base[0][i].y>.31:continue
    for k in 3:triangles.append(idx[j+k])
   var f=FileAccess.open(dir+("Tunique" if cuir else "Humain_001")+".bin",FileAccess.WRITE)
   f.store_32(a[0].size())
   f.store_32(triangles.size())
   for t in [a[0],forme,a[Mesh.ARRAY_BONES],a[Mesh.ARRAY_WEIGHTS],tissu,triangles]:f.store_buffer(t.to_byte_array())
   f.close()
 o.free()
 quit()
