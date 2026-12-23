extends SceneTree
func _initialize():go.call_deferred()
func go():
 var pilote=load("res://clavier.tscn").instantiate()
 root.add_child(pilote)
 pilote.set_physics_process(false)
 var sk=pilote.humain.squelette
 var tete=sk.find_bone("head")
 for q in [0.,1.]:
  pilote.humain.ajuster(q)
  var ref=[]
  for hz in [120,60,30]:
   pilote.cadre.transform=Transform3D.IDENTITY
   pilote.origine=0.
   pilote.vitesse=pilote.BASE
   pilote.cible=.45
   var erreur=0.
   var hauteur=0.
   var pos=0.
   for i in range(8*hz):
    if i==hz*2:pilote.cible=1.25
    if i==hz*4:pilote.cible=.45
    if i==hz*5:pilote.cible=.95
    pilote.avancer(1./hz,Vector2.DOWN if i<6*hz else Vector2.ZERO)
    if (i+1)%(hz/30)!=0:continue
    var p=sk.global_transform*sk.get_bone_global_pose(tete)
    if hz==120:ref.append([p.origin,pilote.humain.global_position])
    else:
     var base=ref[(i+1)/(hz/30)-1]
     erreur=maxf(erreur,p.origin.distance_to(base[0]))
     hauteur=maxf(hauteur,absf(p.origin.y-base[0].y))
     pos=maxf(pos,pilote.humain.global_position.distance_to(base[1]))
   print("volume ",q," Hz ",hz," fin ",pilote.humain.global_position.z," corps mm ",pos*1000.," tete mm ",erreur*1000.," vertical mm ",hauteur*1000.)
   if pilote.actif or erreur>.00001 or pos>.00001:quit(1);return
 quit()
