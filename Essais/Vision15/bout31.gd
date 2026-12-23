extends SceneTree
# Corriger seulement le dessus du cuir entre la trépointe et le cou-de-pied.
func former(a:Array,v,idx,mode:int):
 var p=a[0]
 var normales=a[1]
 var modif={}
 for i in p.size():
  if p[i].z<.100 or p[i].y>.09:continue
  var j=[36,50,60,70].find(roundi(v[i].y*1000.))
  if j==-1:continue
  var w=smoothstep(.100,.158,p[i].z)
  var dy=[[0.,-2.,-5.,0.],[1.,-2.,-6.,2.],[0.,-4.,-8.,0.],[0.,-3.,-6.,1.],[1.,-4.,-6.,-3.],[1.,-4.,-6.,-5.],[1.,-4.,-7.,-7.],[.5,-4.,-6.,-6.],[1.,-3.,-4.,-2.],[1.,-3.,-5.,-3.]][mode-1][j]
  var dz=[[1.,0.,-2.,0.],[1.5,1.,-1.,1.],[1.,.5,-1.,.5],[1.,.5,-1.,.5],[1.7,0.,-3.,0.],[1.7,0.,-6.,-4.],[1.7,1.,-6.,-3.],[1.5,-.5,-4.,0.],[1.7,-.5,-2.,0.],[2.,0.,-2.,1.]][mode-1][j]
  p[i]+=Vector3(0.,dy,dz)*w*.001
  modif[i]=Vector3.ZERO
 for t in range(0,idx.size(),3):
  var i=idx[t]
  var j=idx[t+1]
  var k=idx[t+2]
  if not (i in modif or j in modif or k in modif):continue
  var n=(p[k]-p[i]).cross(p[j]-p[i]).normalized()
  for id in [i,j,k]:
   if id in modif:modif[id]+=n
 for i in modif:
  var n=modif[i].normalized()
  normales[i]=n if n.dot(normales[i])>0. else -n
 a[0]=p
 a[1]=normales
 return modif
func _initialize():
 var o=load("res://atelier.glb").instantiate()
 var v=o.find_child("Bas",true,false).mesh.surface_get_arrays(0)[0]
 var m=load("res://bas30.res")
 var a=m.surface_get_arrays(0)
 var b=m.surface_get_blend_shape_arrays(0)
 var mode=int(OS.get_cmdline_user_args()[0])
 var modif=former(a,v,a[Mesh.ARRAY_INDEX],mode)
 var autre=former(b[0],v,a[Mesh.ARRAY_INDEX],mode)
 assert(modif.keys()==autre.keys())
 var temp=ArrayMesh.new()
 temp.add_blend_shape("Fort")
 temp.blend_shape_mode=m.blend_shape_mode
 temp.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,b)
 var surfaces=m.get("_surfaces")
 var copie=temp.get("_surfaces")[0]
 var taille=a[0].size()*12
 for cle in ["vertex_data","blend_shapes"]:
  var octets=surfaces[0][cle]
  assert(octets.size()==taille+a[0].size()*8)
  for i in modif:
   for j in 12:octets[i*12+j]=copie[cle][i*12+j]
   for j in 4:octets[taille+i*8+j]=copie[cle][taille+i*8+j]
  surfaces[0][cle]=octets
 surfaces[0].bone_aabbs=copie.bone_aabbs
 var final=ArrayMesh.new()
 final.add_blend_shape("Fort")
 final.blend_shape_mode=m.blend_shape_mode
 final.set("_surfaces",surfaces)
 var code=ResourceSaver.save(final,OS.get_environment("DEST")+"/bas31.res",ResourceSaver.FLAG_COMPRESS)
 o.free()
 quit(code)
