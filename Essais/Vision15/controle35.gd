extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var args=OS.get_cmdline_user_args()
 var banc=load(args[0]).new(h,OS.get_environment("DEST"))
 h.trajet=load(args[1]).new(1.84,PI*.25)
 for j in 71:
  for q in 2:
   h.ajuster(float(q))
   h.sequence(j*.04)
   banc.ecrire(h)
 banc.fermer()
 quit()
