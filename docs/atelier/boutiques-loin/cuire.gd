extends SceneTree
## Peint l'intérieur des deux boutiques d'Aden vu du ponton, pour la vue de loin.
## Le plan proche de la caméra est posé sur le seuil : tout ce qui est devant disparaît.
## xvfb-run godot --rendering-method gl_compatibility -s docs/atelier/boutiques-loin/cuire.gd
const Loin=preload("res://art/ports/aden/boutique_loin.gd")

func _initialize():go.call_deferred()
func go():
 var s=load("res://art/ports/aden/aden.tscn").instantiate()
 root.add_child(s)
 root.msaa_3d=Viewport.MSAA_4X
 s.aide=false
 s.position_sol=Vector2(0,2.8)
 s.angle=0.
 s.epaule=false
 for i in 4:await process_frame
 s.set_process(false)
 s.get_script().get_script_constant_map()["Programmes"].couper_brume(true)
 s.message.hide()
 s.stats.hide()
 root.size=Vector2i(Loin.LARGEUR/Loin.HAUTEUR*1240,1240)
 for j in 2:
  for n in [s.fond[0],s.fond[1],s.groupes[1],s.groupes[2]]:
   n.show()
   for m in n.find_children("*","MeshInstance3D",true,false):
    m.visibility_range_end=0.
    m.lod_bias=16.
  s.fond_loin[j].hide()
  var centre=Vector3(-5.+10.*j,Loin.BAS+Loin.HAUTEUR*.5,Loin.PLAN)
  s.cam.position=Loin.OEIL
  s.cam.rotation=Vector3.ZERO
  s.cam.set_frustum(Loin.HAUTEUR,Vector2(centre.x-Loin.OEIL.x,centre.y-Loin.OEIL.y),Loin.OEIL.z-Loin.PLAN,60.)
  for i in 4:await process_frame
  var im=root.get_texture().get_image()
  im.convert(Image.FORMAT_RGB8)
  im.resize(im.get_width()/2,im.get_height()/2,Image.INTERPOLATE_LANCZOS)
  im.save_webp("res://art/ports/aden/boutique_loin%d.webp"%j,true,.93)
 quit()
