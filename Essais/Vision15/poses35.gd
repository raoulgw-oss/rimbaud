extends SceneTree
# Témoin pas.gd du 34, même trajectoire. Comparer les transformations locales.
func _initialize():go.call_deferred()
func go():
 var paire=[]
 var temoin=OS.get_cmdline_user_args()[0]
 # Les corrections de marche du générique dépendent du chemin du script.
 var foulee=GDScript.new()
 foulee.source_code=FileAccess.get_file_as_string("res://foulee.gd").replace("res://pas.gd",temoin)
 assert(foulee.reload()==OK)
 for source in [OS.get_cmdline_user_args()[0],"res://pas.gd"]:
  var h=load(source).new()
  h.lecture=false
  root.add_child(h)
  paire.append(h)
 var a=paire[0].squelette
 var b=paire[1].squelette
 var bras=a.find_bone("upperarm_l")
 var n=0
 var erreurs=0
 var changements=0
 var arrondi=0.
 var nb_arrondis=0
 var angle=0.
 for q in [0.,.25,.75,1.]:
  for cas in [[1.84,45.],[.18,-135.],[0.,180.]]:
   for h in paire:
    h.ajuster(q)
    h.trajet=(foulee if h==paire[0] else load("res://foulee.gd")).new(cas[0],deg_to_rad(cas[1]))
   for j in range(ceili(paire[0].trajet.duree*60.)):
    var t=j/60.
    for h in paire:h.sequence(t)
    var p=paire[0].trajet.phase(t)
    for i in a.get_bone_count():
     if a.get_bone_pose(i)==b.get_bone_pose(i):continue
     if i==bras and (p<=.15 or p>=.82 or q==1. or cas[0]==0.):
      var ecart=(a.get_bone_pose_rotation(i)-b.get_bone_pose_rotation(i)).length()
      arrondi=maxf(arrondi,ecart)
      nb_arrondis+=1
      if ecart<.000001:continue
     if i!=bras or p<=.15 or p>=.82 or q==1. or cas[0]==0.:
      erreurs+=1
      continue
     changements+=1
     angle=maxf(angle,rad_to_deg(a.get_bone_pose_rotation(i).angle_to(b.get_bone_pose_rotation(i))))
    n+=1
 print("écarts numériques du bras hors correction ",nb_arrondis," norme max quaternion ",arrondi)
 print("poses ",n," os ",a.get_bone_count()," changements bras gauche ",changements," degrés max ",angle," autres changements ",erreurs)
 quit(int(erreurs>0 or angle>.81 or changements==0))
