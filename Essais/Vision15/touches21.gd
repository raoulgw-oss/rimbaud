extends SceneTree
func _initialize():go.call_deferred()
func touche(code,etat=true):
 var e=InputEventKey.new()
 e.keycode=code
 e.pressed=etat
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func go():
 var p=load("res://clavier.tscn").instantiate()
 root.add_child(p)
 p.set_physics_process(false)
 for i in 6:
  touche(KEY_MINUS)
  touche(KEY_MINUS,false)
 if p.vitesse!=.45:quit(1);return
 for q in 2:
  p.humain.ajuster(q)
  for hz in [30,60,120]:
   p.cadre.transform=Transform3D.IDENTITY
   p.origine=0.
   touche(KEY_DOWN)
   for i in hz/10:p._physics_process(1./hz)
   touche(KEY_DOWN,false)
   for i in hz:p._physics_process(1./hz)
   print("volume ",q," frequence ",hz," pas mm ",p.cadre.position.z*1000.)
   if p.actif or absf(p.cadre.position.z-.0910854)>.00001:quit(2);return
   touche(KEY_DOWN)
   for i in hz/10:p._physics_process(1./hz)
   touche(KEY_DOWN,false)
   touche(KEY_RIGHT)
   for i in 3*hz:p._physics_process(1./hz)
   touche(KEY_RIGHT,false)
   for i in 3*hz:p._physics_process(1./hz)
   print("changement de cap ",p.cadre.position," deg ",p.cadre.rotation_degrees.y)
   if p.actif or absf(p.cadre.position.z-.18217)>.00001 or p.cadre.position.x<=0.:quit(3);return
 quit()
