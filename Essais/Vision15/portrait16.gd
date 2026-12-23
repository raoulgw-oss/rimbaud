extends SceneTree
# Témoin optionnel dans la copie d'essai, voir Revues/16.
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(720,720)
 var c=Camera3D.new()
 root.add_child(c)
 c.fov=45.
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 var acteurs=[]
 for fichier in ["art/bibliotheque/personnages/capitaine.gd","identites/capitaine.gd","pas.gd"]:
  if not ResourceLoader.exists("res://"+fichier):continue
  var h=load("res://"+fichier).new()
  if fichier.begins_with("art/"):h.rotation.y=PI
  else:h.lecture=false
  root.add_child(h)
  h.hide()
  acteurs.append(h)
 var nouveau=acteurs[-2]
 if acteurs.size()==3:
  var s=acteurs[0].corps.skin
  var b=nouveau.costume.skin
  var erreur=0.
  for i in s.get_bind_count():
   if s.get_bind_name(i)!=b.get_bind_name(i):print("nom différent ",i);quit(1);return
   var a=s.get_bind_pose(i)
   var u=b.get_bind_pose(i)
   erreur=maxf(erreur,a.origin.distance_to(u.origin))
   for j in 3:erreur=maxf(erreur,a.basis[j].distance_to(u.basis[j]))
  print("liaisons ",s.get_bind_count()," ecart ",erreur)
  if erreur>.0001:quit(2);return
 var d=OS.get_environment("DEST")
 for h in acteurs:
  h.show()
  var nom=["temoin","capitaine","generique"][acteurs.find(h)+3-acteurs.size()]
  for i in 8:
   var t=[0.,0.,0.,.81,.81,1.35,1.35,.81][i]
   var centre=Vector3.UP*[1.525,1.525,1.53,.85,.86,.86,.86,.86][i]
   var vue=[Vector3(0,0,.62),Vector3(.38,0,.49),Vector3(0,0,1.5),Vector3(0,.1,2.55),Vector3(-2.55,0,0),Vector3(0,.1,-2.55),Vector3(0,.1,-5.),Vector3(0,.1,5.)][i]
   if nom=="temoin":h.avancer(t/.54*PI,1. if t else 0.,c)
   else:
    h.sequence(t)
    centre+=h.position
   c.position=centre+vue
   c.look_at(centre)
   if nom=="capitaine":
    h.regler_detail(c)
    print(i," triangles ",h.costume.mesh.surface_get_array_index_len(0)/3)
    if (h.costume.mesh==h.DOS)!=(i==6):quit(3);return
   await process_frame
   await RenderingServer.frame_post_draw
   if root.get_texture().get_image().save_png(d+"/"+nom+str(i)+".png")!=OK:quit(4);return
  h.hide()
 quit()
