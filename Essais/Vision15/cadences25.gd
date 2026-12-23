extends SceneTree
# Mêmes instants de relâchement, découpés à différentes fréquences.
func _initialize():go.call_deferred()
func go():
 var p=load("res://clavier.tscn").instantiate()
 root.add_child(p)
 p.set_physics_process(false)
 var erreurs=0
 for hz in [30,60,120,144]:
  var pire=0.
  var cas=0
  for vitesse in [.45,p.BASE,1.25]:
   for n in [1,2,3,4]:
    for retard in [.001,.08,.12,.121]:
     p.cadre.transform=Transform3D.IDENTITY
     p.origine=0.
     p.cible=vitesse
     p.vitesse=vitesse
     var reste=(n+retard)*.46/vitesse
     while reste>1.e-9:
      p.avancer(minf(reste,1./hz),Vector2.DOWN)
      reste-=1./hz
     for j in 3*hz:
      if not p.actif:break
      p.avancer(1./hz,Vector2.ZERO)
     var attendu=(n+int(retard>.12))*.46
     var ecart=absf(p.humain.global_position.z-attendu)*1000.
     pire=maxf(pire,ecart)
     cas+=1
     if p.actif or ecart>.01:
      erreurs+=1
      print("échec ",vitesse," pas ",n," phase ",retard," écart mm ",ecart)
  print(hz," Hz, ",cas," arrêts, erreur maximale mm ",pire)
 quit(int(erreurs>0))
