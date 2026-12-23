extends SceneTree
# Construire des indices de distance en conservant les sommets du 26.
func _initialize():
 var o=load("res://atelier.glb").instantiate()
 var original=o.find_child("Bas",true,false).mesh.surface_get_arrays(0)
 var m=load("res://bas26.res")
 var a=m.surface_get_arrays(0)
 var v=a[0]
 var bottes={}
 var anneaux={}
 var cible=int(OS.get_cmdline_user_args()[0])
 var tissu={}
 var guide=[]
 for i in v.size():
  if original[0][i].y>.2:continue
  var s=signi(roundi(v[i].x*1000.))
  var y=roundi(original[0][i].y*1000.)
  if y in [3,14,19,22,36,50,60,70,92,112,122,130,157]:
   bottes[i]=true
   if not anneaux.has(s*y):anneaux[s*y]=[]
   anneaux[s*y].append(i)
  elif y==153:guide.append(i)
  elif y==cible:
   if not tissu.has(s):tissu[s]=[]
   tissu[s].append(i)
 var correspondance={}
 for i in v.size():
  if v[i].y*1000.>=cible-.5 or bottes.has(i):continue
  var s=signi(roundi(v[i].x*1000.))
  var d=INF
  for k in tissu[s]:
   if v[i].distance_squared_to(v[k])<d:
    correspondance[i]=k
    d=v[i].distance_squared_to(v[k])
 var lods={}
 var rang=0
 for niveau in RenderingServer.mesh_get_surface(m.get_rid(),0).lods:
  rang+=1
  var brut=niveau.index_data
  var indices=PackedInt32Array()
  for k in range(0,brut.size(),6):
   var tri=[]
   for b in 3:
    var i=brut.decode_u16(k+2*b)
    tri.append(correspondance.get(i,i))
   if tri[0]==tri[1] or tri[1]==tri[2] or tri[0]==tri[2]:continue
   if OS.get_cmdline_user_args().size()==1 or bottes.has(tri[0]):
    indices.append_array(PackedInt32Array(tri))
    continue
   # Recouper les grandes faces traversant le haut de la bottine.
   var bas=[]
   var haut=[]
   for j in 3:
    var i=tri[j]
    var z=tri[(j+1)%3]
    if v[i].y<.154:bas.append(i)
    if v[i].y>.153:haut.append(i)
    if minf(v[i].y,v[z].y)>.15 or maxf(v[i].y,v[z].y)<.155:continue
    var p=v[i].lerp(v[z],inverse_lerp(v[i].y,v[z].y,.153158))
    var d=INF
    var id=-1
    for g in guide:
     var dist=v[g].distance_squared_to(p)
     if dist<d:
      d=dist
      id=g
    bas.append(id)
    haut.append(id)
   for poly in [bas,haut]:
    for j in range(1,poly.size()-1):
     if poly[0]!=poly[j] and poly[j]!=poly[j+1] and poly[0]!=poly[j+1]:
      indices.append_array(PackedInt32Array([poly[0],poly[j],poly[j+1]]))
  lods[niveau.edge_length]=indices
 var bas=ArrayMesh.new()
 bas.add_blend_shape("Fort")
 bas.blend_shape_mode=m.blend_shape_mode
 bas.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,m.surface_get_blend_shape_arrays(0),lods)
 var code=ResourceSaver.save(bas,OS.get_environment("DEST")+"/bas.res",ResourceSaver.FLAG_COMPRESS)
 o.free()
 quit(code)
