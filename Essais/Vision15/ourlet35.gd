extends SceneTree
func _initialize():
 var o=load("res://atelier.glb").instantiate()
 var instance=o.find_child("Tunique",true,false)
 var m=instance.mesh
 var a=m.surface_get_arrays(0)
 var poids=a[Mesh.ARRAY_WEIGHTS]
 var os=a[Mesh.ARRAY_BONES]
 # Les variantes partagent les mêmes os et les mêmes sommets.
 var v=int(OS.get_cmdline_user_args()[0])
 assert(v>=100 and v<=111)
 var rayon=[.055,.055,.055,.075,.095,.115,.135][v-100] if v<=106 else .115
 var reduction=[.12,.22,.32,.45,.60][v-107] if v>=107 else 0.
 var jambes={}
 for i in instance.skin.get_bind_count():jambes[String(instance.skin.get_bind_name(i))]=i
 var total=0
 for i in a[0].size():
  var p=a[0][i]
  var w=(1.-smoothstep(.74,.87,p.y))*smoothstep(.02,.09,p.z)*smoothstep(.0,rayon,absf(p.x))
  if v==100:w=(1.-smoothstep(.72,.86,p.y))*smoothstep(.03,.11,p.z)*smoothstep(.0,.055,absf(p.x))
  if v==102:w=(1.-smoothstep(.76,.88,p.y))*smoothstep(.01,.07,p.z)*smoothstep(.0,.055,absf(p.x))
  w*=1.-reduction*smoothstep(.15,.202,absf(p.x))
  if w<=0.:continue
  var cuisse=jambes["thigh_l" if p.x>0 else "thigh_r"]
  var id=-1
  for k in range(i*4,i*4+4):
   if os[k]==cuisse:id=k
  if id<0:continue
  for k in range(i*4,i*4+4):
   if k==id:continue
   poids[id]+=poids[k]*w
   poids[k]*=1.-w
  total+=1
 print(total)
 a[Mesh.ARRAY_WEIGHTS]=poids
 var temp=ArrayMesh.new()
 temp.add_blend_shape("Fort")
 temp.blend_shape_mode=m.blend_shape_mode
 temp.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,m.surface_get_blend_shape_arrays(0))
 var surfaces=m.get("_surfaces")
 surfaces[0].skin_data=temp.get("_surfaces")[0].skin_data
 surfaces[0].bone_aabbs=temp.get("_surfaces")[0].bone_aabbs
 var final=ArrayMesh.new()
 final.add_blend_shape("Fort")
 final.blend_shape_mode=m.blend_shape_mode
 final.set("_surfaces",surfaces)
 var code=ResourceSaver.save(final,OS.get_environment("DEST")+"/tunique.res",ResourceSaver.FLAG_COMPRESS)
 o.free()
 quit(code)
