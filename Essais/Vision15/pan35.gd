extends RefCounted
# Export des deux surfaces en coordonnées locales, après déformation.
var objets=[]
var dest:String
func _init(h,dossier):
 dest=dossier
 for m in h.morceaux:
  if m.name not in ["Bas","Tunique"]:continue
  var a=m.mesh.surface_get_arrays(0)
  var forme=m.mesh.surface_get_blend_shape_arrays(0)[m.find_blend_shape_by_name("Fort")][0]
  assert(m.mesh.get_blend_shape_mode()==Mesh.BLEND_SHAPE_MODE_NORMALIZED)
  var f=FileAccess.open(dest+"/"+("Humain_001" if m.name=="Bas" else "Tunique")+".bin",FileAccess.WRITE)
  f.store_32(a[0].size())
  var idx=a[Mesh.ARRAY_INDEX]
  var faces=PackedInt32Array()
  for i in range(0,idx.size(),3):
   var p=a[0][idx[i]]
   if p.y<.56 or p.y>.86:continue
   if m.name=="Tunique" and (absf(p.x)>.30 or p.y>.85):continue
   faces.append_array(idx.slice(i,i+3))
  f.store_32(faces.size())
  var noms=[]
  var os=[]
  for j in m.skin.get_bind_count():
   var nom=m.skin.get_bind_name(j)
   os.append(h.squelette.find_bone(nom))
   noms.append(nom)
  assert(noms.size()==53)
  var mains=PackedInt32Array()
  for i in a[0].size():
   mains.append(1)
  for t in [a[0],forme,a[Mesh.ARRAY_BONES],a[Mesh.ARRAY_WEIGHTS],mains,faces]:f.store_buffer(t.to_byte_array())
  f.close()
  objets.append([m.skin,os,FileAccess.open(dest+"/"+("Humain_001" if m.name=="Bas" else "Tunique")+".poses",FileAccess.WRITE)])
func ecrire(h):
 for objet in objets:
  var mat=PackedVector3Array()
  for j in objet[1].size():
   var tr=h.squelette.get_bone_global_pose(objet[1][j])*objet[0].get_bind_pose(j)
   mat.append_array(PackedVector3Array([tr.basis.x,tr.basis.y,tr.basis.z,tr.origin]))
  objet[2].store_buffer(mat.to_byte_array())
func fermer():
 for objet in objets:objet[2].close()
