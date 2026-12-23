extends RefCounted
# Export des deux surfaces en coordonnées locales, après déformation.
var objets=[]
var dest:String
func _init(h,dossier):
 dest=dossier
 for m in h.morceaux:
  if m.name not in ["Humain_001","Tunique"]:continue
  var a=m.mesh.surface_get_arrays(0)
  var forme=m.mesh.surface_get_blend_shape_arrays(0)[m.find_blend_shape_by_name("Fort")][0]
  assert(m.mesh.get_blend_shape_mode()==Mesh.BLEND_SHAPE_MODE_NORMALIZED)
  var f=FileAccess.open(dest+"/"+m.name+".bin",FileAccess.WRITE)
  f.store_32(a[0].size())
  f.store_32(a[Mesh.ARRAY_INDEX].size())
  var noms=[]
  var os=[]
  for j in m.skin.get_bind_count():
   var nom=m.skin.get_bind_name(j)
   os.append(h.squelette.find_bone(nom))
   noms.append(nom)
  assert(noms.size()==53)
  var mains=PackedInt32Array()
  for i in a[0].size():
   var poids=0.
   for j in range(i*4,i*4+4):
    var nom=String(noms[a[Mesh.ARRAY_BONES][j]]).get_slice("_",0)
    if nom in ["hand","index","middle","ring","pinky","thumb"]:poids+=a[Mesh.ARRAY_WEIGHTS][j]
   mains.append(int(poids>=.5))
  for t in [a[0],forme,a[Mesh.ARRAY_BONES],a[Mesh.ARRAY_WEIGHTS],mains,a[Mesh.ARRAY_INDEX]]:f.store_buffer(t.to_byte_array())
  f.close()
  objets.append([m.skin,os,FileAccess.open(dest+"/"+m.name+".poses",FileAccess.WRITE)])
func ecrire(h):
 for objet in objets:
  var mat=PackedVector3Array()
  for j in objet[1].size():
   var tr=h.squelette.get_bone_global_pose(objet[1][j])*objet[0].get_bind_pose(j)
   mat.append_array(PackedVector3Array([tr.basis.x,tr.basis.y,tr.basis.z,tr.origin]))
  objet[2].store_buffer(mat.to_byte_array())
func fermer():
 for objet in objets:objet[2].close()
