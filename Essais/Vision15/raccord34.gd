extends SceneTree
# Vérifier le retour au mouvement commun et les directions des pieds.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var pieds=[sk.find_bone("foot_l"),sk.find_bone("foot_r")]
 var erreurs=0
 var n=0
 for q in 2:
  h.ajuster(float(q))
  var distance=0.
  var rotation=0.
  var apres=0.
  var orientation=0.
  for longueur in [1.84,.23,.07]:
   var trajets=[]
   for fichier in OS.get_cmdline_user_args():trajets.append(load(fichier).new(longueur,PI*.25))
   for j in range(ceili(trajets[0].duree/.004)+1):
    var temps=minf(trajets[0].duree,j*.004)
    var base={}
    for r in 2:
     h.trajet=trajets[r]
     h.sequence(temps)
     for id in sk.get_bone_count():
      if temps<.54 and id not in pieds:continue
      var a=sk.global_transform*sk.get_bone_global_pose(id)
      if not r:
       base[id]=a
       continue
      n+=1
      var b=base[id]
      var delta=a.origin.distance_to(b.origin)*1000.
      var angle=0.
      for c in 3:angle=maxf(angle,rad_to_deg(a.basis[c].angle_to(b.basis[c])))
      if temps<.54:
       distance=maxf(distance,delta)
       rotation=maxf(rotation,angle)
      else:
       apres=maxf(apres,delta)
       orientation=maxf(orientation,angle)
  print("volume ",q," pieds mm ",distance," axes degrés ",rotation," à partir de 540 ms tous os mm ",apres," axes degrés ",orientation)
  if distance>.001 or rotation>.001 or apres>.001 or orientation>.001:erreurs+=1
 print(n," comparaisons")
 quit(int(erreurs>0))
