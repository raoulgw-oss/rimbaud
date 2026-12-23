extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var args=OS.get_cmdline_user_args()
 var banc=load(args[0]).new(h,OS.get_environment("DEST"))
 var n=0
 for longueur in [1.84,.23,.07]:
  h.trajet=load(args[1]).new(longueur,0.)
  for j in 55:
   for q in 2:
    h.ajuster(float(q))
    h.sequence(j*.010)
    banc.ecrire(h)
   n+=1
 banc.fermer()
 print(n)
 quit()
