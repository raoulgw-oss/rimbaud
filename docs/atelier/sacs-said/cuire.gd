extends SceneTree
func _initialize():
 var f=FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.READ)
 var n=f.get_32()
 var nf=f.get_32()
 var a=[]
 a.resize(Mesh.ARRAY_MAX)
 a[Mesh.ARRAY_VERTEX]=f.get_buffer(12*n).to_vector3_array()
 a[Mesh.ARRAY_NORMAL]=f.get_buffer(12*n).to_vector3_array()
 var couleurs=PackedColorArray()
 for v in f.get_buffer(12*n).to_vector3_array():couleurs.append(Color(v.x,v.y,v.z))
 a[Mesh.ARRAY_COLOR]=couleurs
 a[Mesh.ARRAY_TEX_UV]=f.get_buffer(8*n).to_vector2_array()
 a[Mesh.ARRAY_INDEX]=f.get_buffer(12*nf).to_int32_array()
 var image=Image.create_from_data(256,256,false,Image.FORMAT_L8,FileAccess.get_file_as_bytes(OS.get_cmdline_user_args()[0].get_base_dir()+"/fil.bin"))
 image.generate_mipmaps()
 var filtres=ImageTexture.create_from_image(image)
 assert(ResourceSaver.save(filtres,"res://art/ports/aden/fil.res",ResourceSaver.FLAG_COMPRESS)==OK)
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
 print(n," ",nf," ",mesh.get_aabb())
 quit(ResourceSaver.save(mesh,"res://art/ports/aden/jute.res",ResourceSaver.FLAG_COMPRESS))
