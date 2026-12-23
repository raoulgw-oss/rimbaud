extends SceneTree
## Range les allures calculées par allures.py dans allures.res.
## godot --headless -s docs/atelier/capitaine/allures/fabriquer.gd -- allures.json
func _init():
 var donnees=JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]))
 var livre=AnimationLibrary.new()
 for nom in donnees:
  var d=donnees[nom]
  var clip=Animation.new()
  clip.length=1.
  clip.loop_mode=Animation.LOOP_LINEAR
  for os in d.rotations:
   var cles=d.rotations[os]
   var q=[]
   for c in cles:
    var r=Quaternion(c[0],c[1],c[2],c[3]).normalized()
    if q and q[-1].dot(r)<0.:r=-r
    q.append(r)
   var fixe=q.all(func(r):return r.angle_to(q[0])<.0005)
   var piste=clip.add_track(Animation.TYPE_ROTATION_3D)
   clip.track_set_path(piste,NodePath("Humain/Skeleton3D:"+os))
   for i in 1 if fixe else q.size():clip.rotation_track_insert_key(piste,i/float(q.size()),q[i])
  var bassin=clip.add_track(Animation.TYPE_POSITION_3D)
  clip.track_set_path(bassin,NodePath("Humain/Skeleton3D:pelvis"))
  for i in d.bassin.size():clip.position_track_insert_key(bassin,i/float(d.bassin.size()),Vector3(d.bassin[i][0],d.bassin[i][1],d.bassin[i][2]))
  # Longueur au sol d'un cycle, deux pas, pour un corps à l'échelle 1.
  clip.set_meta("foulee",d.foulee)
  livre.add_animation(nom,clip)
 print("allures ",ResourceSaver.save(livre,"res://art/bibliotheque/personnages/allures.res",ResourceSaver.FLAG_COMPRESS))
 quit()
