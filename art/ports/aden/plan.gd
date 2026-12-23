extends Control
var port
var font=preload("res://art/ports/aden/texte.ttf")
func _draw():
 var o=size*.5-Vector2(0,27)
 var k=minf((size.x-110)/125.,(size.y-205)/65.)
 draw_rect(Rect2(Vector2.ZERO,size),Color("0e1e24f9"))
 var fiche=Rect2(o-Vector2(63,32)*k,Vector2(126,72)*k)
 draw_rect(fiche,Color("236275"))
 var r=PackedVector2Array([o+Vector2(-62,-31)*k,o+Vector2(62,-31)*k])
 for x in range(62,-63,-1):r.append(o+Vector2(x,port.rive(x))*k)
 draw_colored_polygon(r,Color("eed4a7"))
 draw_polyline(r,Color("fff1c9"),2.)
 for b in port.murs:
  if b[2]<3:continue
  draw_rect(Rect2(o+Vector2(b[0]-b[2]*.5,b[1]-b[3]*.5)*k,Vector2(b[2],b[3])*k),Color("9b6144"))
 draw_rect(Rect2(o+Vector2(-10,-8)*k,Vector2(20,8)*k),Color("aa6945"))
 draw_rect(Rect2(o+Vector2(-1.5,10)*k,Vector2(3,11)*k),Color("cd9c69"))
 var boat=21+port.distance_mer
 draw_rect(Rect2(o+Vector2(-2,boat)*k,Vector2(4,minf(11.,39.-boat))*k),Color("824624"))
 for m in [["Saïd",-5,-1,-10,-2],["Bardey",5,-1,2,-2],["Douane",23,-.5,-4,-4],["Marché",0,-14,-5,-3],["Passerelle",0,15,2,1],["Sambouk",0,boat+2,3,1],["Bout du quai",55,19,-13,9]]:
  if m[0] in ["Saïd","Bardey","Sambouk"] and not port.marques.is_empty():continue
  var p=o+Vector2(m[1],m[2])*k
  var q=p+Vector2(m[3],m[4])*k
  var w=font.get_string_size(m[0],HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
  draw_line(p,q,Color("563b26"),1.8)
  draw_circle(p,4,Color("6d351c"))
  draw_rect(Rect2(q-Vector2(5,18),Vector2(w+10,24)),Color("193337"))
  draw_string(font,q,m[0],HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("fff3d4"))
 var decalages={"porte_said":Vector2(-24,-5),"porte_bardey":Vector2(1,-8),"embarquer":Vector2(-24,10),"pnj_rimbaud":Vector2(14,5),"pnj_righas":Vector2(17,11),"pnj_commis_parsi":Vector2(-32,5)}
 for nom in port.marques:
  var ancre=port.get_node("Reperes/"+nom).position
  var p=o+Vector2(ancre.x,ancre.z)*k
  var q=p+decalages.get(nom,Vector2(3,3))*k
  var nature=port.marques[nom][0]
  var texte=port.marques[nom][1]
  var tint=Color("f9ba47") if nature=="quete" else (Color("8ee6e3") if nature=="bateau" else Color("fff3d4"))
  var w=font.get_string_size(texte,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
  draw_line(p,q,Color("583427"),1.7)
  draw_circle(p,9,Color("17323a"))
  if nature=="quete":
   draw_colored_polygon(PackedVector2Array([p+Vector2(0,-8),p+Vector2(6,0),p+Vector2(0,8),p+Vector2(-6,0)]),tint)
  else:draw_circle(p,5,tint)
  draw_rect(Rect2(q-Vector2(5,18),Vector2(w+10,24)),Color("193337"))
  draw_string(font,q,texte,HORIZONTAL_ALIGNMENT_LEFT,-1,18,tint)
 var pt=o+(port.position_sol+Vector2(0,port.distance_mer))*k
 var arrow=PackedVector2Array()
 for v in [Vector2(0,-16),Vector2(10,9),Vector2(0,5),Vector2(-10,9)]:arrow.append(pt+v.rotated(-port.angle))
 draw_circle(pt,16,Color("fff4db"))
 draw_colored_polygon(arrow,Color("bd3d23"))
 draw_string(preload("res://art/ports/aden/titre.ttf"),Vector2(fiche.position.x,fiche.position.y-14),"ADEN    /    Steamer Point    ·    1880",-1,-1,27,Color("ffe1af"))
 draw_string(font,Vector2(fiche.position.x,fiche.end.y+32),"La flèche rouge indique votre regard.      M   Fermer le plan",-1,-1,20,Color.WHITE)
