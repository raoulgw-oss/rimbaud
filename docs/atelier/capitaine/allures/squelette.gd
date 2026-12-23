extends SceneTree
## Écrit le squelette commun au repos, et la pose des doigts, pour allures.py.
func _init():
 var sortie=OS.get_cmdline_user_args()[0]
 var s:Skeleton3D=load("res://art/ports/aden/humain_v2.glb").instantiate().find_children("*","Skeleton3D",true,false)[0]
 var repos=load("res://art/bibliotheque/personnages/repos_v3.res")
 var os=[]
 for i in s.get_bone_count():
  var t=s.get_bone_rest(i)
  var q=t.basis.get_rotation_quaternion()
  os.append({"nom":s.get_bone_name(i),"parent":s.get_bone_parent(i),"position":[t.origin.x,t.origin.y,t.origin.z],"rotation":[q.x,q.y,q.z,q.w]})
 var doigts={}
 for p in repos.get_track_count():
  var nom=String(repos.track_get_path(p).get_concatenated_subnames())
  if repos.track_get_type(p)==Animation.TYPE_ROTATION_3D and nom.get_slice("_",0) in ["index","middle","ring","pinky","thumb"]:
   var q=repos.rotation_track_interpolate(p,0.)
   doigts[nom]=[q.x,q.y,q.z,q.w]
 FileAccess.open(sortie,FileAccess.WRITE).store_string(JSON.stringify(os))
 FileAccess.open(sortie.replace(".json","-doigts.json"),FileAccess.WRITE).store_string(JSON.stringify(doigts))
 quit()
