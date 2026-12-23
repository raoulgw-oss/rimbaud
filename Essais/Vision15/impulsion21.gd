extends SceneTree
func _initialize():go.call_deferred()
func go():
 var p=load("res://clavier.tscn").instantiate()
 root.add_child(p)
 p.set_physics_process(false)
 var h=p.humain
 var sk=h.squelette
 var tete=sk.find_bone("head")
 var semelles={1:[],-1:[]}
 var sortie=FileAccess.open(OS.get_environment("DEST")+"/pas.csv",FileAccess.WRITE)
 sortie.store_line("volume,vitesse,hz,appui_ms,longueur_mm,arret_ms,recul_mm,sol_mm,derive_mm,tete_ms,retour_pied_mm")
 for q in [0.,1.]:
  h.ajuster(q)
  semelles={1:[],-1:[]}
  for m in h.morceaux:
   if m.name!="Bas":continue
   var xyz=m.mesh.surface_get_arrays(0)[0] if q==0 else m.mesh.surface_get_blend_shape_arrays(0)[m.find_blend_shape_by_name("Fort")][0]
   for v in xyz:
    if v.y<.005:semelles[signi(int(v.x*1000))].append(v)
  for vitesse in [.45,p.BASE,1.25]:
   for hz in [30,120]:
    for duree in [1,2,3,4,5,6,8,10,12]:
     p.cadre.transform=Transform3D.IDENTITY
     p.vitesse=vitesse
     p.cible=vitesse
     p.origine=0.
     h.sequence(0.)
     var precedent=0.
     var hauteur=(sk.global_transform*sk.get_bone_global_pose(tete)).origin.y
     var maxi=0.
     var recul=0.
     var sol=1.
     var derive=0.
     var arret=-1.
     var ancres={}
     var pas=-1
     var retour=0.
     var positions={}
     for k in range(4*hz):
      p.avancer(1./hz,Vector2.DOWN if k<duree*hz/30 else Vector2.ZERO)
      var z=h.global_position.z
      recul=maxf(recul,precedent-z)
      precedent=z
      var y=(sk.global_transform*sk.get_bone_global_pose(tete)).origin.y
      maxi=maxf(maxi,absf(y-hauteur)*hz)
      hauteur=y
      var phase=floori(p.temps/.54)
      if phase!=pas:ancres.clear()
      pas=phase
      var ecarts=[]
      for s in [1,-1]:
       var id=sk.find_bone("foot_l" if s==1 else "foot_r")
       var b=sk.global_transform*sk.get_bone_global_pose(id)*sk.get_bone_global_rest(id).affine_inverse()
       if not ancres.has(s):ancres[s]=b
       if positions.has(s):retour=maxf(retour,positions[s]-b.origin.z)
       positions[s]=b.origin.z
       var e=0.
       for v in semelles[s]:
        var pt=b*v
        sol=minf(sol,pt.y)
        e=maxf(e,pt.distance_to(ancres[s]*v))
       ecarts.append(e)
      derive=maxf(derive,minf(ecarts[0],ecarts[1]))
      if not p.actif:
       arret=(k+1.)/hz-duree/30.
       break
     sortie.store_line("%.0f,%.5f,%d,%.3f,%.4f,%.3f,%.6f,%.6f,%.6f,%.4f,%.6f"%[q,vitesse,hz,1000.*duree/30.,1000.*precedent,1000.*arret,1000.*recul,1000.*sol,1000.*derive,maxi,1000.*retour])
     if arret<0:quit(1);return
   sortie.flush()
 sortie.close()
 quit()
