extends SceneTree
# Vérifier le périmètre de la nouvelle pondération de la tunique.
func _initialize():
 var o=load("res://atelier.glb").instantiate()
 var instance=o.find_child("Tunique",true,false)
 var m=instance.mesh
 var a=m.surface_get_arrays(0)
 var orig=m.get("_surfaces")[0]
 var n=load(OS.get_cmdline_user_args()[0])
 var b=n.surface_get_arrays(0)
 var cible=n.get("_surfaces")[0]
 var erreurs=0
 if OS.get_cmdline_user_args().size()>1:
  var test=load(OS.get_cmdline_user_args()[1])
  for cle in cible:
   if cle=="material":
    # Deux instances locales. Comparer les paramètres enregistrés.
    var mat=cible[cle]
    var autre=test.get("_surfaces")[0][cle]
    for prop in mat.get_property_list():
     if prop.usage&PROPERTY_USAGE_STORAGE and mat.get(prop.name)!=autre.get(prop.name):
      print("paramètre différent ",prop.name)
      erreurs+=1
    continue
   if cible[cle]!=test.get("_surfaces")[0][cle]:
    print("régénération différente ",cle)
    erreurs+=1
 for cle in ["vertex_data","blend_shapes","attribute_data","index_data","lods","vertex_count","index_count","format"]:
  if orig[cle]!=cible[cle]:
   print("différence ",cle)
   erreurs+=1
 var modif=0
 var min_y=1.
 var max_y=0.
 var z=1.
 var maxi=0.
 var ecart=0.
 for i in a[0].size():
  var p=a[0][i]
  var delta=0.
  var somme=0.
  for j in range(i*4,i*4+4):
   delta=maxf(delta,absf(a[Mesh.ARRAY_WEIGHTS][j]-b[Mesh.ARRAY_WEIGHTS][j]))
   somme+=b[Mesh.ARRAY_WEIGHTS][j]
   if a[Mesh.ARRAY_BONES][j]!=b[Mesh.ARRAY_BONES][j]:erreurs+=1
  if delta==0.:continue
  modif+=1
  maxi=maxf(maxi,delta)
  ecart=maxf(ecart,absf(1.-somme))
  min_y=minf(min_y,p.y)
  max_y=maxf(max_y,p.y)
  z=minf(z,p.z)
  if p.y>.87 or p.z<.02:erreurs+=1
 print("pondérations changées ",modif," sur ",a[0].size()," y ",min_y," à ",max_y," z min ",z," variation maximale ",maxi," erreur somme ",ecart)
 print("triangles ",a[Mesh.ARRAY_INDEX].size()/3)
 for l in RenderingServer.mesh_get_surface(n.get_rid(),0).lods:print(l.index_data.size()/6)
 print("erreurs ",erreurs)
 o.free()
 quit(int(erreurs>0))
