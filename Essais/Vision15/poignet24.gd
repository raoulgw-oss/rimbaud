extends SceneTree
# Le témoin est une copie locale du script du 23, même scène et même modèle.
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(600,720)
 var c=Camera3D.new()
 root.add_child(c)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=1.17
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 var d=OS.get_environment("DEST")
 for nom in ["temoin24","pas"]:
  var h=load("res://"+nom+".gd").new()
  h.lecture=false
  root.add_child(h)
  for q in 2:
   h.ajuster(float(q))
   for i in range(3):
    h.sequence(1.204+.04*(i-1))
    var cible=h.position+Vector3.UP*1.036
    c.position=cible+Vector3(-3,.1,.9)
    c.look_at(cible)
    await process_frame
    await RenderingServer.frame_post_draw
    if root.get_texture().get_image().save_png(d+"/%s_%d_%d.png"%[nom,q,i])!=OK:quit(1);return
  h.hide()
 quit()
