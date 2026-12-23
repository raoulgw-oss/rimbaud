extends SceneTree
## Images 2D du même mouton : icône (64 × 64) et rangées sur le pont (120 × 40, pieds en 60,37).
## xvfb-run godot --rendering-method gl_compatibility -s docs/atelier/mouton/2d.gd
const Aden=preload("res://art/ports/aden/cargaison.gd")
func _initialize():go.call_deferred()
func go():
 var s=load("res://art/ports/aden/aden.tscn").instantiate();root.add_child(s)
 await process_frame
 var matiere=s.cargaison.animaux.duplicate()
 s.free()
 var brume=preload("res://art/ports/aden/programmes.gd")
 brume.couper_brume(true)
 for cas in [["res://art/icones/mouton.png",Vector2i(64,64),1.34,1,.60],["res://art/navires/moutons_pont.png",Vector2i(120,40),1.9333,10,.70]]:
  var v=SubViewport.new();v.size=cas[1]*4;v.transparent_bg=true;v.own_world_3d=true;v.msaa_3d=Viewport.MSAA_4X
  v.render_target_update_mode=SubViewport.UPDATE_ALWAYS
  root.add_child(v)
  var cam=Camera3D.new();cam.projection=Camera3D.PROJECTION_ORTHOGONAL;cam.size=cas[2]
  v.add_child(cam)
  cam.look_at_from_position(Vector3(-6,1.4+cas[4],0),Vector3(0,cas[4],0))
  if cas[3]==1:cam.look_at_from_position(Vector3(-6,1.2,1.6),Vector3(0,.40,.04))
  var m=MultiMesh.new();m.transform_format=MultiMesh.TRANSFORM_3D;m.mesh=load("res://art/bibliotheque/animaux/mouton.res");m.instance_count=cas[3]
  for i in cas[3]:
   m.set_instance_transform(i,Transform3D.IDENTITY if cas[3]==1 else Transform3D(Basis(Vector3.UP,(0. if i%3 else PI)+.2*sin(i*2.)),Vector3(.5 if i%2 else -.5,0,-2.18+floorf(i*.5)*.98+(.45 if i%2 else 0.))))
  var lot=MultiMeshInstance3D.new();lot.multimesh=m;lot.material_override=matiere;v.add_child(lot)
  for k in 3:await process_frame
  var im=v.get_texture().get_image();im.convert(Image.FORMAT_RGBA8)
  im.resize(cas[1].x,cas[1].y,Image.INTERPOLATE_LANCZOS)
  im.save_png(cas[0]);v.free()
 quit()
