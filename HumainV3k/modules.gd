extends SceneTree
func _initialize():tester.call_deferred()
func tester():
 var a=preload("res://humain_v3.gd").new()
 var b=preload("res://humain_v3.gd").new()
 for h in [a,b]:
  h.lecture=false
  root.add_child(h)
 for q in [0.,.5,1.]:
  a.ajuster(q)
  b.ajuster(1.-q)
  for coiffure in [false,true]:
   for moustache in [false,true]:
    a.configurer_pilosite(coiffure,moustache)
    b.configurer_pilosite(not coiffure,not moustache)
    for i in a.morceaux.size():
     var m=a.morceaux[i]
     var n=b.morceaux[i]
     assert(m.mesh==n.mesh and m.material_override==n.material_override)
     assert(is_equal_approx(m.get_blend_shape_value(0),q))
     if m.name=="Cheveux":assert(m.visible==coiffure and n.visible!=coiffure)
     elif m.name=="Moustache":assert(m.visible==moustache and n.visible!=moustache)
     else:assert(m.visible and n.visible)
    print("OK modules ",q," ",coiffure," ",moustache)
 a.choisir_peau(Color("785043"))
 b.visage_b(true)
 for i in a.morceaux.size():
  var m=a.morceaux[i]
  var n=b.morceaux[i]
  assert(m.mesh==n.mesh)
  assert((m.material_override!=n.material_override)==m.name.begins_with("Humain"))
  var k=m.find_blend_shape_by_name("VisageB")
  if k>=0:assert(m.get_blend_shape_value(k)==0. and n.get_blend_shape_value(k)==1.)
 b.choisir_peau(Color("785043"))
 for i in a.morceaux.size():assert(a.morceaux[i].material_override==b.morceaux[i].material_override)
 print("Teinte et identité indépendantes OK")
 a.free()
 b.free()
 quit()
