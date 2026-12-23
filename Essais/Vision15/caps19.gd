extends SceneTree
# Contrôler les huit directions depuis chacune des huit orientations.
func _initialize():go.call_deferred()
func go():
 var p=load("res://clavier.tscn").instantiate()
 root.add_child(p)
 p.set_physics_process(false)
 var erreurs=0
 for a in 8:
  for b in 8:
   var angle=b*PI/4.
   var dir=Vector2(sin(angle),cos(angle)).round()
   p.cadre.transform=Transform3D(Basis(Vector3.UP,a*PI/4.),Vector3.ZERO)
   p.actif=false
   p.temps=0.
   p.origine=0.
   p.sortie_marche=true
   p.avancer(.01,dir)
   var attendu=ceili(mini(absi(a-b),8-absi(a-b))*1.5)
   var r=p.humain.trajet
   if r.tours!=attendu:
    erreurs+=1
    print("cap ",a," vers ",b," obtenu ",r.tours," attendu ",attendu)
   if attendu:
    p.avancer(r.duree-.01,dir)
    if absf(angle_difference(p.cadre.rotation.y,angle))>.00001:erreurs+=1
 print("64 couples, erreurs ",erreurs)
 quit(int(erreurs>0))
