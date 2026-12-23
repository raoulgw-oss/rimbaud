extends SceneTree
# Construire hors jeu la pièce Bas avec les deux morphologies du socle.
const ANNEAUX=[3,14,19,22,36,50,60,70,92,112,122,130,157]
func former(v:Vector3,f:float)->Vector3:
 var p=v*1000.
 var cote=signf(p.x)
 var x=absf(p.x)-181.
 var z=p.z
 var y=p.y
 var rang=ANNEAUX.find(roundi(y))
 if y>201.:return v
 if rang==-1:
  # Le bas du pantalon rentre à l'intérieur de la tige.
  var poids=1.-smoothstep(136.,198.,y)
  return v.lerp(Vector3(cote*(181.+.71*x),y,24.+.68*(z-24.))*.001,poids)
 var avant=smoothstep(52.,151.,z)
 var bout=smoothstep(140.,194.,z)
 var voute=smoothstep(18.,33.,z)*(1.-smoothstep(44.,108.,z))
 var talon=1.-smoothstep(22.,43.,z)
 var taille=exp(-pow((z-54.)/39.,2.))
 var flanc=clampf(absf(x)/48.,0.,1.)
 var forme=1.-.19*taille-.09*talon+.07*avant+.12*bout
 var tige=smoothstep(66.,111.,y)
 var bombage=smoothstep(19.,48.,y)
 var largeur=lerpf(forme*(1.-bombage*(.07+.10*avant)),.92,tige)
 var dx=lerpf(2.6*taille-5.*bout,0.,tige)
 var souplesse=1.-smoothstep(19.,58.,y)
 var h=y
 if rang<=3:
  var niveau=[0.,.61,.84,1.][rang]
  var bas=3.+voute*9.
  var haut=14.+6.*talon+2.7*voute-2.*avant+1.5*bout
  h=lerpf(bas,haut,niveau)
 elif rang<=8:
  h-=lerpf(3.,9.,avant)*souplesse+avant*(9.+1.*bout)*bombage
  h-=flanc*flanc*avant*3.*bombage
  h+=voute*2.*souplesse
 if rang>=4 and rang<=8:
  z-=bout*minf(8.,(y-22.)*.22)
  h-=4.*smoothstep(80.,145.,z)*(1.-bout)*bombage
 if rang>=9:
  z=25.+(z-25.)*.94
  if rang==12:h=146.+.04*(z-25.)
 return v.lerp(Vector3(cote*(181.+x*largeur+dx),h,z)*.001,f)
func transformer(a:Array,indices:PackedInt32Array,f:float):
 var pos:PackedVector3Array=a[0]
 var normales:PackedVector3Array=a[1]
 var tangentes:PackedFloat32Array=a[2]
 var acc=PackedVector3Array()
 acc.resize(pos.size())
 for i in pos.size():pos[i]=former(pos[i],f)
 for j in range(0,indices.size(),3):
  var i=indices[j]
  var k=indices[j+1]
  var l=indices[j+2]
  if pos[i].y>.215:continue
  var n=(pos[l]-pos[i]).cross(pos[k]-pos[i]).normalized()
  for id in [i,k,l]:acc[id]+=n
 for i in pos.size():
  if pos[i].y>.201:continue
  var n=acc[i].normalized()
  if n.dot(normales[i])<0.:n=-n
  normales[i]=n
  var t=Vector3(tangentes[4*i],tangentes[4*i+1],tangentes[4*i+2]).slide(n).normalized()
  for j in 3:tangentes[4*i+j]=t[j]
 a[0]=pos
 a[1]=normales
 a[2]=tangentes
func raccorder(a:Array):
 # Attacher le tissu caché au pied, puis transférer progressivement au mollet.
 var os:PackedInt32Array=a[Mesh.ARRAY_BONES]
 var poids:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
 var pieds={}
 for i in a[0].size():
  var p=a[0][i]
  if p.y<.004:pieds[signf(p.x)]=os[i*4]
 for i in a[0].size():
  var p=a[0][i]
  var pied=pieds[signf(p.x)] if absf(p.x)>.01 else -1
  if p.y>.198 or pied<0 or os[i*4]==pied:continue
  assert(poids[i*4]==1.)
  os[i*4+1]=pied
  poids[i*4]=smoothstep(.143,.198,p.y)
  poids[i*4+1]=1.-poids[i*4]
 a[Mesh.ARRAY_BONES]=os
 a[Mesh.ARRAY_WEIGHTS]=poids

func fermer(a:Array):
 # Relier les deux rives de la semelle par bandes pour suivre la voûte.
 var pos=a[0]
 var idx=a[Mesh.ARRAY_INDEX]
 for cote in [-1,1]:
  var bord=[]
  for i in pos.size():
   if pos[i].y<.004 and pos[i].x*cote>0.:bord.append(i)
  assert(bord.size()==44)
  bord.sort_custom(func(i,j):return atan2(pos[i].x*cote-.181,pos[i].z-.0776)<atan2(pos[j].x*cote-.181,pos[j].z-.0776))
  var debut=0
  for j in 44:
   if pos[bord[j]].z<pos[bord[debut]].z:debut=j
  for j in 21:
   var u=bord[(debut+j)%44]
   var v=bord[(debut-j+44)%44]
   var w=bord[(debut+j+1)%44]
   var x=bord[(debut-j+43)%44]
   for tri in [[u,v,w],[w,v,x]]:
    if tri[0]==tri[1] or tri[0]==tri[2]:continue
    if (pos[tri[1]]-pos[tri[0]]).cross(pos[tri[2]]-pos[tri[0]]).y<0.:tri.reverse()
    idx.append_array(PackedInt32Array(tri))
  idx.append_array(PackedInt32Array([bord[(debut+21)%44],bord[(debut+22)%44],bord[(debut+23)%44]] if cote==1 else [bord[(debut+23)%44],bord[(debut+22)%44],bord[(debut+21)%44]]))
 a[Mesh.ARRAY_INDEX]=idx

func _initialize():
 var o=load("res://atelier.glb").instantiate()
 var m=o.find_child("Bas",true,false).mesh
 var a=m.surface_get_arrays(0)
 var b=m.surface_get_blend_shape_arrays(0)
 var f=float(OS.get_cmdline_user_args()[0])
 raccorder(a)
 fermer(a)
 transformer(a,a[Mesh.ARRAY_INDEX],f)
 transformer(b[0],a[Mesh.ARRAY_INDEX],f)
 var im=ImporterMesh.new()
 im.add_blend_shape("Fort")
 im.set_blend_shape_mode(m.get_blend_shape_mode())
 im.add_surface(Mesh.PRIMITIVE_TRIANGLES,a,b)
 im.generate_lods(60.,25.,[])
 var bas=im.get_mesh()
 print("niveaux ",im.get_surface_lod_count(0)," sommets ",bas.surface_get_array_len(0))
 var err=ResourceSaver.save(bas,OS.get_environment("DEST")+"/bas26.res",ResourceSaver.FLAG_COMPRESS)
 o.free()
 quit(err)
