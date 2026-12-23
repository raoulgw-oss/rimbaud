extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://identites/capitaine.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var skin=h.costume.skin
 var ids=[]
 for i in skin.get_bind_count():ids.append(sk.find_bone(skin.get_bind_name(i)))
 for mesh in [h.FACE,h.DOS]:
  var a=mesh.surface_get_arrays(0)
  var xyz=a[Mesh.ARRAY_VERTEX]
  var os=a[Mesh.ARRAY_BONES]
  var poids=a[Mesh.ARRAY_WEIGHTS]
  var semelles=[]
  for i in xyz.size():
   if xyz[i].y<.035:semelles.append(i)
  var mini=1.
  var maxi=-1.
  var derive=0.
  for cas in [[1.84,90.],[1.84,-90.],[.07,180.],[1.91,0.]]:
   var r=load("res://foulee.gd").new(cas[0],deg_to_rad(cas[1]))
   h.trajet=r
   for pivot in [false,true]:
    var n=r.tours if pivot else r.pas
    if not n:continue
    for k in range(n+1):
     var debut={}
     var ecarts={1:0.,-1:0.}
     for j in 25:
      h.sequence((r.debut_pivot if pivot else 0.)+(k+j/24.)*(.32 if pivot else .54))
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
  print(mesh.resource_path," sommets ",semelles.size()," sol min/max mm ",mini*1000.," ",maxi*1000.," derive mm ",derive*1000.)
 quit()
