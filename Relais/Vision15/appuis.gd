extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://humain_v3.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var semelles={1:[],-1:[]}
 for m in h.morceaux:
  if m.name=="Bas":
   for v in m.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
    if v.y<.005:semelles[signi(int(v.x*1000))].append(v)
 print("Sommets de semelle ",semelles[1].size()," ",semelles[-1].size())
 for q in [0.,.5,1.]:
  h.ajuster(q)
  var mini=1.
  var maxi=-1.
  var derive=0.
  var refs={}
  for i in 200:
   var p=i/200.
   h.echantillon(&"marche",p*h.lecteur.get_animation("marche").length)
   for s in [1,-1]:
    var id=sk.find_bone("foot_l" if s==1 else "foot_r")
    var b=sk.get_bone_global_pose(id)*sk.get_bone_global_rest(id).affine_inverse()
    var u=fposmod(p+(.5 if s<0 else 0.),1.)
    var talon=b*Vector3(.173*s,.003,-.03888)
    var bout=b*Vector3(.189*s,.003,.19408)
    var bas=INF
    for v in semelles[s]:bas=minf(bas,(b*v).y)
    mini=minf(mini,bas)
    if u<.5999:
     maxi=maxf(maxi,bas)
     var k=s*(1 if u<.4 else 2)
     var pt=(talon if u<.4 else bout)+Vector3.BACK*1.08*u
     if not refs.has(k):refs[k]=pt
     derive=maxf(derive,pt.distance_to(refs[k]))
  print("Gabarit ",q," mm min ",mini*1000," max en appui ",maxi*1000," dérive ",derive*1000)
 quit()
