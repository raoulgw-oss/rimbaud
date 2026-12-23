extends SceneTree
# Semelles réellement pondérées, gabarits extrêmes du générique.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var m=h.morceaux.filter(func(x):return x.name=="Bas")[0]
 var skin=m.skin
 var a=m.mesh.surface_get_arrays(0)
 var os=a[Mesh.ARRAY_BONES]
 var poids=a[Mesh.ARRAY_WEIGHTS]
 var ids=[]
 for i in skin.get_bind_count():ids.append(sk.find_bone(skin.get_bind_name(i)))
 var pire=0.
 for q in [0.,1.]:
  h.ajuster(q)
  var xyz=a[0] if not q else m.mesh.surface_get_blend_shape_arrays(0)[m.find_blend_shape_by_name("Fort")][0]
  var semelles=[]
  for i in xyz.size():
   if xyz[i].y<.015:semelles.append(i)
  assert(not semelles.is_empty())
  var mini=1.
  var maxi=-1.
  var derive=0.
  for cas in [[1.84,90.],[2.30,-90.],[1.84,180.],[1.38,0.],[.07,0.]]:
   var r=load("res://foulee.gd").new(cas[0],deg_to_rad(cas[1]))
   h.trajet=r
   for pivot in [false,true]:
    var n=r.tours if pivot else r.pas
    if not n:continue
    for k in range(n+1):
     var debut={}
     var ecarts={1:0.,-1:0.}
     for j in 31:
      h.sequence((r.debut_pivot if pivot else 0.)+(k+j/30.)*(.32 if pivot else .54))
      var matrices=[]
      for b in ids.size():matrices.append(sk.global_transform*sk.get_bone_global_pose(ids[b])*skin.get_bind_pose(b))
      var sol=1.
      for i in semelles:
       var p=Vector3.ZERO
       var s=1 if xyz[i].x>0 else -1
       for u in range(4*i,4*i+4):
        if poids[u]>0.:p+=(matrices[os[u]]*xyz[i])*poids[u]
       sol=minf(sol,p.y)
       if not j:debut[i]=p
       ecarts[s]=maxf(ecarts[s],p.distance_to(debut[i]))
      mini=minf(mini,sol)
      maxi=maxf(maxi,sol)
     derive=maxf(derive,minf(ecarts[1],ecarts[-1]))
  print("volume ",q," sommets ",semelles.size()," sol min/max mm ",mini*1000.," ",maxi*1000.," derive mm ",derive*1000.)
  pire=maxf(pire,maxf(maxf(absf(mini),absf(maxi)),derive))
 quit(int(pire>.001))
