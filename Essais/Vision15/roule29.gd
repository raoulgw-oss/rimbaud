extends SceneTree
# Suivre les extrémités de la semelle rigide sur le dernier pas.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 var m=h.morceaux.filter(func(x):return x.name=="Bas")[0]
 var f=FileAccess.open(OS.get_environment("DEST")+"/roule.csv",FileAccess.WRITE)
 f.store_line("volume,distance,ms,pointe_y,talon_y,pointe_z,talon_z,flexion")
 for q in 2:
  h.ajuster(float(q))
  var v=m.mesh.surface_get_arrays(0)[0] if not q else m.mesh.surface_get_blend_shape_arrays(0)[0][0]
  for distance in [.07,.18,.32,1.38,1.84]:
   h.trajet=load("res://foulee.gd").new(distance,PI*.25)
   var s=1 if h.trajet.pas%2==0 else -1
   var cote="_l" if s==1 else "_r"
   var pied=sk.find_bone("foot"+cote)
   var tibia=sk.find_bone("calf"+cote)
   var pointe=Vector3.ZERO
   var talon=Vector3.ZERO
   for p in v:
    if p.x*s<=0. or p.y>.0031:continue
    if p.z>pointe.z:pointe=p
    if p.z<talon.z:talon=p
   for j in 271:
    h.sequence(h.trajet.pas*.54+j*.002)
    var tr=sk.get_bone_global_pose(pied)*sk.get_bone_global_rest(pied).affine_inverse()
    var mat=sk.global_transform*tr
    var a=mat*pointe
    var b=mat*talon
    var haut=tr.basis.inverse()*sk.get_bone_global_pose(tibia).basis*sk.get_bone_global_rest(tibia).basis.inverse()*Vector3.UP
    f.store_line("%d,%.2f,%d,%.6f,%.6f,%.6f,%.6f,%.5f"%[q,distance,j*2,a.y*1000.,b.y*1000.,a.z*1000.,b.z*1000.,rad_to_deg(atan2(haut.z,haut.y))])
 f.close()
 quit()
