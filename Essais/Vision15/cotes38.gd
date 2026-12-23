extends SceneTree
# Deux appuis opposés, même matériau partagé. Isoler les deux composantes du pli.
func _initialize():go.call_deferred()
func go():
 var c=Camera3D.new()
 root.add_child(c)
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 root.size=Vector2i(1280,480)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.358
 c.position=Vector3(0.,.205,1.)
 c.look_at(Vector3(0.,.115,0.))
 var duo=[]
 var d=OS.get_environment("DEST")
 for q in 2:
  var h=load("res://pas.gd").new()
  h.lecture=false
  var parent=Node3D.new()
  root.add_child(parent)
  parent.add_child(h)
  h.ajuster(float(q))
  h.trajet=load("res://foulee.gd").new(1.84,PI*.25)
  duo.append(h)
 var mat=duo[0].bottines.material_override
 var avant=ShaderMaterial.new()
 avant.shader=load("res://cuir36.gdshader")
 var f=FileAccess.open(d+"/cotes.csv",FileAccess.WRITE)
 f.store_line("cas,volume,t,gauche,droite")
 var temps=[.52,1.06,0.,3.18,.89,1.43]
 for j in temps.size():
  for q in 2:
   var h=duo[q]
   var t=temps[(j+q)%temps.size()]
   h.sequence(t)
   h.get_parent().position=Vector3((q-.5)*c.size*640./480.,0.,-h.position.z)
  var valeurs=[]
  for q in 2:
   var m=duo[q].bottines
   var valeur=m.get_instance_shader_parameter("compression")
   valeurs.append(valeur)
   f.store_line("%d,%d,%.2f,%.6f,%.6f"%[j,q,temps[(j+q)%temps.size()],valeur.x,valeur.y])
  for mode in ["actif","gauche","droite","zero","avant"]:
   for q in 2:
    var m=duo[q].bottines
    if mode=="avant":
     m.mesh=load("res://bas36.res")
     m.material_override=avant
     duo[q].ajuster(float(q))
    else:
     var masque={"actif":Vector2.ONE,"gauche":Vector2.RIGHT,"droite":Vector2.DOWN,"zero":Vector2.ZERO}
     m.set_instance_shader_parameter("compression",valeurs[q]*masque[mode])
   await process_frame
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(d+"/%d_%s.png"%[j,mode])
  for q in 2:
   var m=duo[q].bottines
   m.mesh=load("res://bas38.res")
   m.material_override=mat
   duo[q].ajuster(float(q))
 f.close()
 quit()
