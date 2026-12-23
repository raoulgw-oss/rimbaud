extends SceneTree
# Patron en millimètres, dans la pose de référence du cuir.
func _initialize():
 var o=load("res://atelier.glb").instantiate()
 var origine=o.find_child("Bas",true,false).mesh.surface_get_arrays(0)[0]
 var m=load("res://bas31.res")
 var a=m.surface_get_arrays(0)
 var uv=PackedVector2Array()
 var n=0
 for i in a[0].size():
  var p=a[0][i]*1000.
  var cuir=roundi(origine[i].y*1000.) in [3,14,19,22,36,50,60,70,92,112,122,130,157]
  if cuir:n+=1
  uv.append(Vector2(p.z,p.y*signf(p.x)) if cuir else Vector2.ZERO)
 print(n)
 a[Mesh.ARRAY_TEX_UV]=uv
 var temp=ArrayMesh.new()
 temp.add_blend_shape("Fort")
 temp.blend_shape_mode=m.blend_shape_mode
 temp.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,m.surface_get_blend_shape_arrays(0))
 var surfaces=m.get("_surfaces")
 var copie=temp.get("_surfaces")[0]
 var avant=surfaces[0].attribute_data
 var apres=copie.attribute_data
 for i in a[0].size():
  for j in 4:apres[i*12+j]=avant[i*4+j]
 surfaces[0].attribute_data=apres
 surfaces[0].format=copie.format
 var final=ArrayMesh.new()
 final.add_blend_shape("Fort")
 final.blend_shape_mode=m.blend_shape_mode
 final.set("_surfaces",surfaces)
 var code=ResourceSaver.save(final,OS.get_environment("DEST")+"/bas38.res",ResourceSaver.FLAG_COMPRESS)
 o.free()
 quit(code)
