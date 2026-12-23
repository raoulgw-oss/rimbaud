extends SceneTree
# Relâchement juste après la pose du pied avant. L'autre pied est encore au sol.
func _initialize():go.call_deferred()
func go():
 var p=load("res://clavier.tscn").instantiate()
 root.add_child(p)
 p.set_physics_process(false)
 var h=p.humain
 var sk=h.squelette
 var bassin=sk.find_bone("pelvis")
 var tete=sk.find_bone("head")
 var semelles={1:[],-1:[]}
 var f=FileAccess.open(OS.get_environment("DEST")+"/arrets.csv",FileAccess.WRITE)
 f.store_line("volume,allure,pas,phase,distance_mm,delai_ms,recul_mm,sol_min_mm,derive_mm,hauteur_max_mm_s,variation_max_mm_s")
 for q in 2:
  h.ajuster(float(q))
  semelles={1:[],-1:[]}
  for m in h.morceaux:
   if m.name!="Bas":continue
   var xyz=m.mesh.surface_get_arrays(0)[0] if q==0 else m.mesh.surface_get_blend_shape_arrays(0)[m.find_blend_shape_by_name("Fort")][0]
   for v in xyz:
    if v.y<.005:semelles[signi(int(v.x*1000))].append(v)
  for vitesse in [.45,p.BASE,1.25]:
   for n in [3,4]:
    for retard in [0.,.001,.025,.05,.08,.10,.12,.125,.25,.5]:
     p.cadre.transform=Transform3D.IDENTITY
     p.origine=0.
     p.cible=vitesse
     p.vitesse=vitesse
     var t=(n+retard)*.46/vitesse
     p.avancer(t-.005,Vector2.DOWN)
     var y=(sk.global_transform*sk.get_bone_global_pose(tete)).origin.y
     p.avancer(.005,Vector2.DOWN)
     var z=h.global_position.z
     var avant=z
     var dy=((sk.global_transform*sk.get_bone_global_pose(tete)).origin.y-y)/.005
     y+=dy*.005
     var hauteur=0.
     var cassure=0.
     var recul=0.
     var sol=1.
     var derive=0.
     var ancre={}
     var phase=n
     var i=0
     while p.actif and i<500:
      p.avancer(.005,Vector2.ZERO)
      i+=1
      var yy=(sk.global_transform*sk.get_bone_global_pose(tete)).origin.y
      var v=(yy-y)/.005
      hauteur=maxf(hauteur,absf(v))
      cassure=maxf(cassure,absf(v-dy))
      dy=v
      y=yy
      recul=maxf(recul,avant-h.global_position.z)
      avant=h.global_position.z
      var u=floori(p.temps/.54)
      if u!=phase and p.actif:ancre.clear()
      phase=u
      var ecarts=[]
      for s in [1,-1]:
       var id=sk.find_bone("foot_l" if s==1 else "foot_r")
       var b=sk.global_transform*sk.get_bone_global_pose(id)*sk.get_bone_global_rest(id).affine_inverse()
       if not ancre.has(s):ancre[s]=b
       var e=0.
       for vtx in semelles[s]:
        sol=minf(sol,(b*vtx).y)
        e=maxf(e,(b*vtx).distance_to(ancre[s]*vtx))
       ecarts.append(e)
      derive=maxf(derive,minf(ecarts[0],ecarts[1]))
     f.store_line("%d,%.5f,%d,%.3f,%.4f,%d,%.6f,%.6f,%.6f,%.4f,%.4f"%[q,vitesse,n,retard,1000.*(avant-z),i*5,1000.*recul,1000.*sol,1000.*derive,1000.*hauteur,1000.*cassure])
     if p.actif:quit(1);return
   f.flush()
 f.close()
 quit()
