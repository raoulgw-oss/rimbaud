extends SceneTree
# Choisir le jeu d’indices par son nombre de triangles réellement rendu.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var args=OS.get_cmdline_user_args()
 var temoin=load("res://atelier.glb").instantiate()
 for m in h.morceaux:
  if m.name not in ["Tunique","Bas"]:continue
  var source=m.mesh
  if m.name=="Tunique" and args.has("avant"):source=temoin.find_child("Tunique",true,false).mesh
  var taille=int(args[1] if m.name=="Tunique" else args[2])
  var a=source.surface_get_arrays(0)
  for niveau in RenderingServer.mesh_get_surface(source.get_rid(),0).lods:
   var brut=niveau.index_data
   if brut.size()!=6*taille:continue
   var idx=PackedInt32Array()
   for k in range(0,brut.size(),2):idx.append(brut.decode_u16(k))
   a[Mesh.ARRAY_INDEX]=idx
  assert(a[Mesh.ARRAY_INDEX].size()==3*taille)
  var copie=ArrayMesh.new()
  copie.add_blend_shape("Fort")
  copie.blend_shape_mode=source.blend_shape_mode
  copie.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,source.surface_get_blend_shape_arrays(0))
  m.mesh=copie
 var banc=load(args[0]).new(h,OS.get_environment("DEST"))
 h.trajet=load("res://foulee.gd").new(1.84,PI*.25)
 for j in 71:
  for q in 2:
   h.ajuster(float(q))
   h.sequence(j*.04)
   banc.ecrire(h)
 banc.fermer()
 temoin.free()
 quit()
