extends SceneTree
# Suivre le pied attendu au sol, sans choisir le pied le plus immobile après mesure.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var m=h.morceaux.filter(func(x):return x.name=="Bas")[0]
 var a=m.mesh.surface_get_arrays(0)
 var os=a[Mesh.ARRAY_BONES]
 var poids=a[Mesh.ARRAY_WEIGHTS]
 var ids=[]
 for i in m.skin.get_bind_count():ids.append(sk.find_bone(m.skin.get_bind_name(i)))
 print("volume,cap_deg,transfert,pied_mobile,derive_porteur_mm,hauteur_porteur_abs_mm,sol_mobile_min_mm,levee_mobile_mm,vitesse_lacet_max_deg_s,acceleration_lacet_max_deg_s2")
 var erreurs=0
 for q in 2:
  h.ajuster(float(q))
  var xyz=a[0] if not q else m.mesh.surface_get_blend_shape_arrays(0)[0][0]
  var semelles={1:[],-1:[]}
  for i in xyz.size():
   if xyz[i].y>=.015:continue
   var s=signi(roundi(xyz[i].x*1000.))
   assert(poids[4*i]==1.)
   semelles[s].append(i)
  for angle in [45.,-45.,135.,-135.]:
   var r=load("res://foulee.gd").new(1.84,deg_to_rad(angle))
   h.trajet=r
   for k in range(r.tours+1):
    var mobile=(1 if k%2==0 else -1)*signi(int(angle))
    var debut={}
    var derive=0.
    var hauteur=0.
    var minimum=INF
    var levee=0.
    var vitesse=0.
    var acceleration=0.
    var precedent=0.
    var vitesse_avant=0.
    for j in 81:
     h.sequence(r.debut_pivot+(k+j/80.)*.32)
     for s in [mobile,-mobile]:
      var b=os[4*semelles[s][0]]
      var tr=sk.global_transform*sk.get_bone_global_pose(ids[b])*m.skin.get_bind_pose(b)
      var sol=INF
      for i in semelles[s]:
       assert(os[4*i]==b)
       var p=tr*xyz[i]
       sol=minf(sol,p.y)
       if s!=mobile:
        if j==0:debut[i]=p
        derive=maxf(derive,p.distance_to(debut[i]))
      if s!=mobile:
       hauteur=maxf(hauteur,absf(sol))
      else:
       minimum=minf(minimum,sol)
       levee=maxf(levee,sol)
       var lacet=atan2(tr.basis.z.x,tr.basis.z.z)
       if j>0:
        var v=rad_to_deg(angle_difference(precedent,lacet))/.004
        vitesse=maxf(vitesse,absf(v))
        acceleration=maxf(acceleration,absf(v-vitesse_avant)/.004)
        vitesse_avant=v
       precedent=lacet
    print("%d,%.0f,%d,%s,%.6f,%.6f,%.6f,%.3f,%.2f,%.1f"%[q,angle,k,"g" if mobile==1 else "d",derive*1000.,hauteur*1000.,minimum*1000.,levee*1000.,vitesse,acceleration])
    if derive>.000001 or hauteur>.000001 or minimum<-.000001:erreurs+=1
 quit(int(erreurs>0))
