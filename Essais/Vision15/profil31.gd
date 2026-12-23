extends SceneTree
# Ligne de profil projetée sur le plan sagittal, sommet le plus avancé de chaque rang.
func _initialize():
 var o=load("res://atelier.glb").instantiate()
 var origine=o.find_child("Bas",true,false).mesh.surface_get_arrays(0)[0]
 var rangs=[22,36,50,60,70,92]
 print("version,volume,cote,angle_22_36,angle_36_50,angle_50_60,angle_60_70,angle_70_92,rupture_60,rupture_70")
 for chemin in OS.get_cmdline_user_args():
  var m=load(chemin)
  var nom="30" if chemin.begins_with("res://") else chemin.get_base_dir().get_file()
  for q in 2:
   var p=m.surface_get_arrays(0)[0] if not q else m.surface_get_blend_shape_arrays(0)[0][0]
   for s in [-1,1]:
    var profil=[]
    for y in rangs:
     var point=Vector2(-1,0)
     for i in p.size():
      if p[i].x*s<=0. or roundi(origine[i].y*1000.)!=y:continue
      if p[i].z>point.x:point=Vector2(p[i].z,p[i].y)
     profil.append(point)
    var a=[]
    for i in 5:
     var u=profil[i+1]-profil[i]
     a.append(rad_to_deg(atan2(u.y,-u.x)))
    print("%s,%d,%d,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f"%[nom,q,s,a[0],a[1],a[2],a[3],a[4],absf(a[2]-a[3]),absf(a[3]-a[4])])
 o.free()
 quit()
