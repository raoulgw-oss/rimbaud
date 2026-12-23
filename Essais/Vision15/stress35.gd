extends SceneTree
# Contacts en marche, en pivot, au freinage et sur les pas courts.
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var args=OS.get_cmdline_user_args()
 var m=h.morceaux.filter(func(x):return x.name=="Tunique")[0]
 if args[1]!="actuel":m.mesh=load(args[1])
 var d=OS.get_environment("DEST")
 var banc=load(args[0]).new(h,d)
 var f=FileAccess.open(d+"/index.csv",FileAccess.WRITE)
 f.store_line("image,distance,cap,temps")
 var n=0
 for cas in [[1.84,135.],[.07,-45.],[.23,0.],[0.,-180.]]:
  h.trajet=load("res://foulee.gd").new(cas[0],deg_to_rad(cas[1]))
  for j in range(ceili(h.trajet.duree*60.)+1):
   var t=minf(j/60.,h.trajet.duree)
   for q in 2:
    h.ajuster(.25+q*.5 if args.has("intermediaire") else float(q))
    h.sequence(t)
    banc.ecrire(h)
   f.store_line("%d,%.2f,%.0f,%.5f"%[n,cas[0],cas[1],t])
   n+=1
 banc.fermer()
 f.close()
 print(n)
 quit()
