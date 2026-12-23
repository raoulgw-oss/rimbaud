extends SceneTree
# Tour sur place et tour après la marche. Le témoin est le dossier p10.
func _initialize():go.call_deferred()
func go():
 var ancien=OS.get_cmdline_user_args()[0]
 var duo=[]
 for chemin in [ancien+"/pas.gd","res://pas.gd"]:
  var h=load(chemin).new()
  h.lecture=false
  root.add_child(h)
  duo.append(h)
 var a=duo[0].squelette
 var b=duo[1].squelette
 var haut=[]
 var pieds=[]
 for i in a.get_bone_count():
  var nom=String(a.get_bone_name(i))
  if nom.begins_with("foot"):pieds.append(i)
  elif not nom.begins_with("thigh") and not nom.begins_with("calf"):haut.append(i)
 var f=FileAccess.open(OS.get_environment("DEST")+"/raccord.csv",FileAccess.WRITE)
 f.store_line("volume,distance,cap,poses,ecart_haut_mm,ecart_pieds_mm,ecart_axes_pied,ecart_raccord_mm")
 var erreurs=0
 for q in [0.,.25,.75,1.]:
  for h in duo:h.ajuster(q)
  for distance in [0.,1.84]:
   for deg in [-180.,-135.,-90.,-60.,-45.,-30.,-15.,-1.,1.,15.,30.,45.,60.,90.,135.,180.]:
    duo[0].trajet=load(ancien+"/foulee.gd").new(distance,deg_to_rad(deg))
    duo[1].trajet=load("res://foulee.gd").new(distance,deg_to_rad(deg))
    var r=duo[1].trajet
    var tete=0.
    var pied=0.
    var axe=0.
    var raccord=0.
    var n=ceili((r.duree-r.debut_pivot)*60.)
    for j in range(n+1):
     var t=minf(r.duree,r.debut_pivot+j/60.)
     for h in duo:h.sequence(t)
     for i in haut:
      tete=maxf(tete,a.get_bone_global_pose(i).origin.distance_to(b.get_bone_global_pose(i).origin)*1000.)
     for i in pieds:
      var p=a.get_bone_global_pose(i)
      var u=b.get_bone_global_pose(i)
      pied=maxf(pied,p.origin.distance_to(u.origin)*1000.)
      for k in 3:axe=maxf(axe,p.basis[k].distance_to(u.basis[k]))
     if j==0 or j==n:
      for i in a.get_bone_count():
       raccord=maxf(raccord,a.get_bone_global_pose(i).origin.distance_to(b.get_bone_global_pose(i).origin)*1000.)
    f.store_line("%.2f,%.2f,%.1f,%d,%.7f,%.7f,%.9f,%.7f"%[q,distance,deg,n+1,tete,pied,axe,raccord])
    if tete>.001 or pied>.002 or axe>.00001 or raccord>.001:erreurs+=1
 f.close()
 print("écarts au-delà des seuils ",erreurs)
 quit(int(erreurs>0))
