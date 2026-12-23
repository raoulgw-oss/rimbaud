extends SceneTree
func _init():
 # Sommets, poids et triangles du mouton pour silhouettes.py
 var m=load("res://art/bibliotheque/animaux/mouton.res")
 var a=m.surface_get_arrays(0)
 var f=FileAccess.open("/tmp/mouton.bin",FileAccess.WRITE)
 var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX];var u:PackedVector2Array=a[Mesh.ARRAY_TEX_UV];var i:PackedInt32Array=a[Mesh.ARRAY_INDEX]
 f.store_32(v.size());f.store_32(i.size())
 f.store_buffer(v.to_byte_array());f.store_buffer(u.to_byte_array());f.store_buffer(i.to_byte_array())
 quit()
