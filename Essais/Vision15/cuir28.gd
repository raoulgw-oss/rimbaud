extends SceneTree
# Faire fléchir le haut de la bottine et le tissu caché autour du même axe.
func _initialize():
 var o=load("res://atelier.glb").instantiate()
 var instance=o.find_child("Bas",true,false)
 var m=load("res://bas27.res")
 var a=m.surface_get_arrays(0)
 var v=instance.mesh.surface_get_arrays(0)[0]
 var poids=a[Mesh.ARRAY_WEIGHTS]
 var os=a[Mesh.ARRAY_BONES]
 var f=float(OS.get_cmdline_user_args()[0])
 var jambes={}
 for i in instance.skin.get_bind_count():
  jambes[String(instance.skin.get_bind_name(i))]=i
 for i in v.size():
  if v[i].y<.079 or v[i].y>=.198:continue
  var suffixe="_l" if v[i].x>0. else "_r"
  var jambe=jambes["calf"+suffixe]
  var pied=jambes["foot"+suffixe]
  var ancien=poids[i*4] if os[i*4]==jambe else 0.
  var facteur=lerpf(ancien,smoothstep(.082,.186,a[0][i].y if OS.get_cmdline_user_args().size()>1 else v[i].y),f)
  os[i*4]=jambe
  os[i*4+1]=pied
  poids[i*4]=facteur
  poids[i*4+1]=1.-facteur
 a[Mesh.ARRAY_BONES]=os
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
 var code=ResourceSaver.save(final,OS.get_environment("DEST")+"/bas28.res",ResourceSaver.FLAG_COMPRESS)
 o.free()
 quit(code)
