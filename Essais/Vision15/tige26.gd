extends SceneTree
# Estimation de la place du tissu dans la tige.
# Distance radiale par rapport à une ellipse de référence à hauteur de cheville.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var m=h.morceaux.filter(func(x):return x.name=="Bas")[0]
 var o=load("res://atelier.glb").instantiate()
 var original=o.find_child("Bas",true,false).mesh
 var ids=[]
 for i in m.skin.get_bind_count():ids.append(sk.find_bone(m.skin.get_bind_name(i)))
 for mesh in [original,m.mesh]:
  var a=mesh.surface_get_arrays(0)
  var os=a[Mesh.ARRAY_BONES]
  var poids=a[Mesh.ARRAY_WEIGHTS]
  var pieds={}
  for i in a[0].size():
   if a[0][i].y<.004:pieds[signf(a[0][i].x)]=os[4*i]
  for q in 2:
   h.ajuster(float(q))
   var v=a[0] if not q else mesh.surface_get_blend_shape_arrays(0)[0][0]
   var tissu=[]
   for i in v.size():
    if v[i].y<.143 and os[4*i]!=pieds[signf(v[i].x)]:tissu.append(i)
   var depasse=0
   var pire=0.
   var poses=0
   for cas in [[1.84,90.],[2.30,-90.],[1.84,180.],[.07,0.]]:
    h.trajet=load("res://foulee.gd").new(cas[0],deg_to_rad(cas[1]))
    for j in range(ceili(h.trajet.duree*30.)):
     h.sequence(j/30.)
     var matrices=[]
     for b in ids.size():matrices.append(sk.get_bone_global_pose(ids[b])*m.skin.get_bind_pose(b))
     var inv={}
     for s in pieds:inv[s]=matrices[pieds[s]].affine_inverse()
     var maximum=0.
     for i in tissu:
      var p=Vector3.ZERO
      var s=signf(v[i].x)
      for u in range(4*i,4*i+4):
       if poids[u]>0.:p+=(matrices[os[u]]*v[i])*poids[u]
      p=inv[s]*p
      if p.y<.103 or p.y>.143:continue
      maximum=maxf(maximum,Vector2((p.x*s-.181)/.040,(p.z-.025)/.051).length())
     poses+=1
     if maximum>1.:depasse+=1
     pire=maxf(pire,maximum)
   print("version ",25 if mesh==original else 26," volume ",q," poses ",poses," hors ellipse ",depasse," rayon relatif ",pire)
 o.free()
 quit()
