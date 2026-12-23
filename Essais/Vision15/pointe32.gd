extends SceneTree
# Trajectoire de trois points de la semelle, à 250 Hz.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var m=h.morceaux.filter(func(x):return x.name=="Bas")[0]
 var a=m.mesh.surface_get_arrays(0)
 var os=a[Mesh.ARRAY_BONES]
 var f=FileAccess.open(OS.get_environment("DEST")+"/trajectoires.csv",FileAccess.WRITE)
 f.store_line("volume,cap,transfert,ms,point,x,y,z")
 for q in 2:
  h.ajuster(float(q))
  var xyz=a[0] if not q else m.mesh.surface_get_blend_shape_arrays(0)[0][0]
  var bouts={1:[],-1:[]}
  for s in [-1,1]:
   for z in [.194,.116,-.08]:
    var distance=INF
    var best=-1
    for i in xyz.size():
     if xyz[i].y>.0031 or xyz[i].x*s<0:continue
     var dist=absf(xyz[i].z-z)+.1*absf(absf(xyz[i].x)-.181)
     if dist<distance:
      best=i
      distance=dist
    bouts[s].append(best)
  for angle in [45.,-45.,135.,-135.]:
   var r=load(OS.get_cmdline_user_args()[0]).new(1.84,deg_to_rad(angle))
   h.trajet=r
   for k in range(r.tours+1):
    var mobile=(1 if k%2==0 else -1)*signi(int(angle))
    var b=os[4*bouts[mobile][0]]
    var id=sk.find_bone(m.skin.get_bind_name(b))
    for j in range(-2,83):
     h.sequence(r.debut_pivot+(k+j/80.)*.32)
     var tr=sk.global_transform*sk.get_bone_global_pose(id)*m.skin.get_bind_pose(b)
     for l in 3:
      var p=(tr*xyz[bouts[mobile][l]])*1000.
      f.store_line("%d,%.0f,%d,%d,%d,%.5f,%.5f,%.5f"%[q,angle,k,4*j,l,p.x,p.y,p.z])
 f.close()
 quit()
