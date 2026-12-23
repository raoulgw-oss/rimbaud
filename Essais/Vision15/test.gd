extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var semelles={1:[],-1:[]}
 for m in h.morceaux:
  if m.name=="Bas":
   for v in m.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
    if v.y<.005:semelles[signi(int(v.x*1000))].append(v)
 var parcours=[[1.84,180.],[0.,-180.],[.07,0.],[.92,-45.],[2.52,85.],[0.,0.]]
 if "--pivots" in OS.get_cmdline_user_args():
  parcours=[[1.84,90.],[1.84,-90.],[2.30,45.],[2.30,-45.],[.07,15.],[.07,-15.],[0.,90.],[1.84,180.]]
 if "--global" in OS.get_cmdline_user_args():
  parcours=load(get_script().resource_path.get_base_dir().path_join("parcours09.gd")).PARCOURS
 for q in [0.,.5,1.]:
  h.ajuster(q)
  var mini=1.
  var cumul=0.
  var final=0.
  for cas in parcours:
   var r=load("res://foulee.gd").new(cas[0],deg_to_rad(cas[1]))
   h.trajet=r
   for pivot in [false,true]:
    var n=r.tours if pivot else r.pas
    if !n:continue
    for k in range(n+1):
     var ancre={}
     var ecarts={1:0.,-1:0.}
     for i in 31:
      h.sequence((r.debut_pivot if pivot else 0.)+(k+i/30.)*(.32 if pivot else .54))
      for s in [1,-1]:
       var id=sk.find_bone("foot_l" if s==1 else "foot_r")
       var b=h.transform*sk.get_bone_global_pose(id)*sk.get_bone_global_rest(id).affine_inverse()
       if i==0:ancre[s]=b
       for v in semelles[s]:
        var pt=b*v
        mini=minf(mini,pt.y)
        ecarts[s]=maxf(ecarts[s],pt.distance_to(ancre[s]*v))
     cumul=maxf(cumul,minf(ecarts[1],ecarts[-1]))
   h.sequence(r.duree+.2)
   final=maxf(final,absf(h.position.z-cas[0])+absf(angle_difference(h.rotation.y,deg_to_rad(cas[1]))))
  print(q," min mm ",mini*1000," dérive mm ",cumul*1000," écart final ",final)
  if mini<-.001 or cumul>.001 or final>.0001:quit(1);return
 quit()
