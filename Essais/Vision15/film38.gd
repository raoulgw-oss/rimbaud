extends SceneTree
# Suivre la même cheville avec deux caméras successives de focale identique.
func _initialize():go.call_deferred()
func go():
 var c=Camera3D.new()
 root.add_child(c)
 c.environment=Environment.new()
 c.environment.background_mode=Environment.BG_COLOR
 c.environment.background_color=Color("dfd2bd")
 root.size=Vector2i(640,450)
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=.244
 var d=OS.get_environment("DEST")
 var n=0
 for chemin in OS.get_cmdline_user_args():
  var prefixe="res://" if chemin=="actuel" else chemin+"/"
  var h=load(prefixe+"pas.gd").new()
  h.lecture=false
  root.add_child(h)
  var sk=h.squelette
  for q in 2:
   h.ajuster(float(q))
   h.trajet=load(prefixe+"foulee.gd").new(1.84,PI*.25)
   var s=1 if q else -1
   var id=sk.find_bone("foot_l" if q else "foot_r")
   for j in 80:
    var t=(.79 if q else .25)+.012*j
    h.sequence(t)
    var tr=sk.global_transform*sk.get_bone_global_pose(id)*sk.get_bone_global_rest(id).affine_inverse()
    var centre=tr*Vector3(.181*s,.082,.084)
    c.position=centre+Vector3(s,.16 if q else .06,.57 if q else .08)
    c.look_at(centre)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(d+"/%04d.png"%n)
    n+=1
  root.remove_child(h)
  h.free()
 quit()
