extends SceneTree
# Vues fixes pour comparer les matières d'Aden avant et après. DEST = préfixe.
# CHRONO=1 mesure aussi chaque vue (médiane de 15 images, llvmpipe).
const VUES=[["f10",Vector3(1,2.2,12),Vector3(-.3,-.2,-.93)],["paves",Vector3(3,1.5,6),Vector3(-.5,-.75,-.4)],["marche",Vector3(2,1.7,-6),Vector3(-.2,-.25,-.95)],["quai_long",Vector3(4,1.7,5),Vector3(1,-.1,-.1)],["facade",Vector3(-3,1.7,3.2),Vector3(-.3,.05,-1)],["large",Vector3(0,3,3),Vector3(.1,-.12,1)]]
func _initialize():go.call_deferred()
func go():
 root.size=Vector2i(1280,720)
 var s=load("res://art/ports/aden/aden.tscn").instantiate()
 root.add_child(s)
 s.aller_a("pied_passerelle")
 s.aide=false
 s.stats.hide()
 s.message.hide()
 s.qualite="detail"
 await process_frame
 s.set_process(false)
 s.set_physics_process(false)
 Engine.max_fps=0
 Engine.time_scale=0.
 for v in VUES:
  s.cam.global_position=v[1]
  s.cam.look_at(v[1]+v[2])
  for i in 3:await process_frame
  root.get_texture().get_image().save_png(OS.get_environment("DEST")+v[0]+".png")
  if OS.get_environment("CHRONO")!="":
   var t=[]
   for i in 15:
    var a=Time.get_ticks_usec()
    await process_frame
    t.append((Time.get_ticks_usec()-a)/1000.)
   t.sort()
   print("MS ",v[0]," ",t[7])
 quit()
