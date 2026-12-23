extends SceneTree
# Les deux joncs sont des ellipsoïdes aplatis à seize secteurs.
func modifier(a:Array,mode:int):
 var positions=a[0]
 var total=0
 var normales=a[1]
 for i in positions.size():
  var p=positions[i]*1000.
  var s=signf(p.x)
  var y=p.y
  if y<185. or y>252.:continue
  var jonc=false
  for milieu in [208.,221.]:
   var u=Vector2((absf(p.x)-173.)/62.,(p.z-23.)/70.)
   if absf(y-milieu)>9.01 or absf(u.length_squared()+pow((y-milieu)/9.,2.)-1.)>.0001:continue
   jonc=true
   total+=1
   var rayon=1.02 if mode==3 and milieu>215. else 1.
   if mode>=4:
    var h=(y-milieu)/9.
    var rang=roundi(acos(clampf(u.length(),0.,1.))*10./PI)
    var profil=[1.,.988,.940,.79,.43,.0013] if mode==4 else [.975,.969,.928,.79,.43,.0013]
    u=u.normalized()*profil[rang]
    p.y=milieu+signf(h)*[0.,3.2,5.1,5.8,6.,6.05][rang]
    if rang<=2:
     var direction=Vector3(s*u.x/62.,0.,u.y/70.).normalized()
     var angle=deg_to_rad([0.,26.,68.][rang])*signf(h)
     normales[i]=direction*cos(angle)+Vector3.UP*sin(angle)
   p.x=s*(168.+62.*rayon*u.x)
   p.z=(20. if milieu<215. else 21.)+70.*rayon*u.y
   break
  if not jonc:
   if mode==1:continue
   var poids=smoothstep(189.,207.,y)*(1.-smoothstep(223.,247.,y))
   var centre=Vector2(168.,lerpf(20.,21.,smoothstep(208.,221.,y)))
   var delta=Vector2(absf(p.x),p.z)-centre
   var r=(delta/Vector2(62.,70.)).length()
   var limite=.89 if mode==2 else (.915 if mode>=4 else .91)
   if r>limite:
    delta*=lerpf(1.,limite/r,poids)
    p.x=s*(centre.x+delta.x)
    p.z=centre.y+delta.y
   else:continue
  positions[i]=p*.001
 print("sommets des galons ",total)
 assert(total==704)
 a[0]=positions
 a[1]=normales
func _initialize():
 var m=load("res://bas28.res")
 var a=m.surface_get_arrays(0)
 var b=m.surface_get_blend_shape_arrays(0)
 var mode=int(OS.get_cmdline_user_args()[0])
 var initiales=a[1].duplicate()
 modifier(a,mode)
 modifier(b[0],mode)
 var temp=ArrayMesh.new()
 temp.add_blend_shape("Fort")
 temp.blend_shape_mode=m.blend_shape_mode
 temp.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,b)
 var surfaces=m.get("_surfaces")
 var copie=temp.get("_surfaces")[0]
 # Préserver les normales quantifiées hors des bords remodelés et toutes les tangentes.
 var taille=a[0].size()*12
 for cle in ["vertex_data","blend_shapes"]:
  var octets=copie[cle].slice(0,taille)
  var reste=surfaces[0][cle].slice(taille)
  if mode>=4:
   for i in a[0].size():
    if a[0][i].y<.198 or a[0][i].y>.231:continue
    if a[1][i]==initiales[i]:continue
    var pas_octets=(copie[cle].size()-taille)/a[0].size()
    assert(pas_octets==8)
    for j in 4:reste[pas_octets*i+j]=copie[cle][taille+pas_octets*i+j]
  octets.append_array(reste)
  surfaces[0][cle]=octets
 surfaces[0].bone_aabbs=copie.bone_aabbs
 var final=ArrayMesh.new()
 final.add_blend_shape("Fort")
 final.blend_shape_mode=m.blend_shape_mode
 final.set("_surfaces",surfaces)
 var code=ResourceSaver.save(final,OS.get_environment("DEST")+"/bas30.res",ResourceSaver.FLAG_COMPRESS)
 quit(code)
