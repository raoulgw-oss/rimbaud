extends SceneTree
# Préserver les anneaux qui accompagnent la flexion, uniquement à distance.
func _initialize():
 var o=load("res://atelier.glb").instantiate()
 var original=o.find_child("Bas",true,false).mesh.surface_get_arrays(0)
 var m=load("res://bas26.res")
 var a=m.surface_get_arrays(0)
 var idx=a[Mesh.ARRAY_INDEX]
 var v=original[0]
 var bottes={}
 var haut=float(OS.get_cmdline_user_args()[0])*.001
 var bas=float(OS.get_cmdline_user_args()[1])*.001
 for i in v.size():
  if v[i].y<.16 and roundi(v[i].y*1000.) in [3,14,19,22,36,50,60,70,92,112,122,130,157]:bottes[i]=true
 var libres=PackedInt32Array()
 var tige=PackedInt32Array()
 for k in range(0,idx.size(),3):
  var i=idx[k]
  var y=minf(v[i].y,minf(v[idx[k+1]].y,v[idx[k+2]].y))
  if bottes.has(i) or y>=haut:libres.append_array(idx.slice(k,k+3))
  elif y>=bas:tige.append_array(idx.slice(k,k+3))
 var temp=a.duplicate()
 temp[Mesh.ARRAY_INDEX]=libres
 var im=ImporterMesh.new()
 im.add_blend_shape("Fort")
 im.set_blend_shape_mode(m.blend_shape_mode)
 im.add_surface(Mesh.PRIMITIVE_TRIANGLES,temp,m.surface_get_blend_shape_arrays(0))
 im.generate_lods(60.,25.,[])
 var limite=int(OS.get_cmdline_user_args()[2]) if OS.get_cmdline_user_args().size()>2 else 6
 var pieds=PackedInt32Array()
 var lods={}
 for j in im.get_surface_lod_count(0):
  var liste=im.get_surface_lod_indices(0,j)
  if j+1>=limite:
   var reste=PackedInt32Array()
   for k in range(0,liste.size(),3):
    if not bottes.has(liste[k]):reste.append_array(liste.slice(k,k+3))
    elif j+1==limite:pieds.append_array(liste.slice(k,k+3))
   liste=reste
   liste.append_array(pieds)
  liste.append_array(tige)
  lods[im.get_surface_lod_size(0,j)]=liste
 print("tige ",tige.size()/3," niveaux ",lods.size())
 var resultat=ArrayMesh.new()
 resultat.add_blend_shape("Fort")
 resultat.blend_shape_mode=m.blend_shape_mode
 resultat.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,m.surface_get_blend_shape_arrays(0),lods)
 # Conserver les octets d’origine, y compris les normales compactées du 26.
 var surfaces=m.get("_surfaces")
 surfaces[0].lods=resultat.get("_surfaces")[0].lods
 var final=ArrayMesh.new()
 final.add_blend_shape("Fort")
 final.blend_shape_mode=m.blend_shape_mode
 final.set("_surfaces",surfaces)
 var code=ResourceSaver.save(final,OS.get_environment("DEST")+"/bas.res",ResourceSaver.FLAG_COMPRESS)
 o.free()
 quit(code)
