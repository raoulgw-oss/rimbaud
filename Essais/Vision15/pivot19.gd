extends SceneTree
func _initialize():go.call_deferred()
func go():
 var pilote=load("res://clavier.tscn").instantiate()
 root.add_child(pilote)
 pilote.set_physics_process(false)
 var h=pilote.humain
 var temoin=load("res://pas.gd").new()
 temoin.lecture=false
 root.add_child(temoin)
 var sk=h.squelette
 var bassin=sk.find_bone("pelvis")
 var sortie=FileAccess.open(OS.get_environment("DEST")+"/bassin.csv",FileAccess.WRITE)
 sortie.store_line("volume,angle,t_ms,reference_mm,clavier_mm,ecart_os_mm")
 var pire=0.
 for q in [0.,1.]:
  h.ajuster(q)
  temoin.ajuster(q)
  for deg in [-90.,90.,180.]:
   var angle=deg_to_rad(deg)
   var dir=Vector2(signf(deg),0.) if absf(deg)<170. else Vector2.UP
   # Le demi-tour exact est signé selon angle_difference dans la commande.
   if deg==180.:angle=angle_difference(0.,atan2(dir.x,dir.y))
   var r=load("res://foulee.gd").new(1.84,angle)
   temoin.trajet=r
   pilote.cadre.transform=Transform3D.IDENTITY
   pilote.origine=0.
   for k in 216:pilote.avancer(.01,Vector2.DOWN)
   for k in 54:pilote.avancer(.01,dir)
   var erreur=0.
   var debut=0.
   var vitesse=0.
   var avant=0.
   for k in range(1,roundi((r.duree-r.debut_pivot)/.004)+1):
    pilote.avancer(.004,dir)
    temoin.sequence(r.debut_pivot+k*.004)
    var ecart=0.
    for j in sk.get_bone_count():
     var a=sk.global_transform*sk.get_bone_global_pose(j)
     var b=temoin.squelette.global_transform*temoin.squelette.get_bone_global_pose(j)
     ecart=maxf(ecart,a.origin.distance_to(b.origin)*1000.)
    var x=sk.get_bone_global_pose(bassin).origin.x*1000.
    if k==1:debut=absf(x)/.004
    vitesse=maxf(vitesse,absf(x-avant)/.004)
    avant=x
    sortie.store_line("%.0f,%.0f,%d,%.5f,%.5f,%.6f"%[q,deg,k*4,1000.*temoin.squelette.get_bone_global_pose(bassin).origin.x,x,ecart])
    erreur=maxf(erreur,ecart)
   print("volume ",q," angle ",deg," debut mm/s ",debut," pic mm/s ",vitesse," erreur mm ",erreur)
   pire=maxf(pire,erreur)
   if pilote.actif:print("mouvement inacheve");quit(2);return
 sortie.close()
 quit(1 if pire>.01 else 0)
