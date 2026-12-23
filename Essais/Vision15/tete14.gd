extends SceneTree
func _initialize():go.call_deferred()
func go():
 var h=load("res://pas.gd").new()
 h.lecture=false
 root.add_child(h)
 var sk=h.squelette
 for q in [0.,.5,1.]:
  h.ajuster(q)
  var y=[]
  var v=0.
  var a=0.
  for i in range(301):
   h.sequence(i*.009)
   y.append(sk.get_bone_global_pose(sk.find_bone("head")).origin.y*1000.)
   if i>0:v=maxf(v,absf(y[i]-y[i-1]))
   if i>1:a=maxf(a,absf(y[i]-2*y[i-1]+y[i-2]))
  print("volume ",q," plage mm ",y.max()-y.min()," delta max mm ",v," delta seconde max mm ",a)
 quit()
