extends SceneTree
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(1280,720)
 var s=load("res://art/ports/aden/aden.tscn").instantiate()
 root.add_child(s)
 s.set_process(false)
 s.set_physics_process(false)
 s.aller_a("vue_bout_du_quai")
 s.aide=false
 s.stats.hide()
 s.message.hide()
 s.qualite="detail"
 s.epaule=true
 s.cam.make_current()
 s.direction_vue=s.angle
 s.recul=1.
 s.suivre(.033,s.position_sol)
 s.capitaine.hide()
 var erreurs=0
 for n in range(11):
  s.montrer_a_bord("moutons",10)
  s.debarquer_moutons(n,false)
  var pont=s.cargaison.nombres.get("moutons",0)
  var descente=s.troupeau!=null and not s.troupeau.arrive
  if pont!=0 or descente!=(n>0):erreurs+=1
  print(n," pont ",pont," descente ",descente)
  if n==0:
   if s.troupeau!=null or s.cargaison.objets["moutons"].visible:erreurs+=1
   continue
  var lot=s.troupeau
  s.debarquer_moutons(n,true)
  if not lot.arrive or not lot.porte.visible or s.troupeau!=lot or lot.nombre!=n:erreurs+=1
 for n in range(1,11):
  s.montrer_a_bord("moutons",n)
  s.debarquer_moutons(n,false)
  var marche=s.troupeau
  for k in 800:marche.avancer(.05,k*.05)
  var poses=[]
  for i in n:poses.append(marche.betes.get_instance_transform(i))
  if not marche.arrive:erreurs+=1
  s.debarquer_moutons(0)
  s.debarquer_moutons(n,true)
  var retour=s.troupeau
  if not retour.arrive or not retour.porte.visible or not retour.barriere.visible or s.cargaison.objets["moutons"].visible:erreurs+=1
  for i in n:
   if not poses[i].is_equal_approx(retour.betes.get_instance_transform(i)):erreurs+=1
  s.debarquer_moutons(n,true)
  if retour!=s.troupeau:erreurs+=1
 print("écarts cumulés pertes et retour ",erreurs)
 var points=[Vector2(0,12),Vector2(0,3.7),Vector2(-5,3.7),Vector2(-5,-2.8),Vector2(-5,3.7),Vector2(0,3.7),Vector2(0,12)]
 s.position_sol=points[0]
 for cible in points.slice(1):
  var delta=cible-s.position_sol
  var nb=ceili(delta.length()/.08)
  for i in nb:s.avancer(delta/nb)
  print(cible," -> ",s.position_sol)
  if s.position_sol.distance_to(cible)>.005:erreurs+=1
 print("erreurs totales ",erreurs)
 quit(erreurs)
