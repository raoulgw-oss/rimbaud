extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var args=OS.get_cmdline_user_args()
 var banc=load(args[0]).new(h,OS.get_environment("DEST"))
 var n=0
 for angle in [45.,-45.,90.,-90.,135.,-135.]:
  h.trajet=load(args[1]).new(0.,deg_to_rad(angle))
  for j in 41:
   for q in 2:
    h.ajuster(float(q))
    h.sequence(j*.008)
    banc.ecrire(h)
   n+=1
 banc.fermer()
 print(n)
 quit()
