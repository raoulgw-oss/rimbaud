extends MeshInstance3D
## Personnage debout sans squelette : il respire et tourne la tête vers qui s'approche.
## La carte ne recalcule aucun os : deux nombres par image suffisent.
const PORTEE:=5.5
const LIMITE:=.95
var temps:=randf()*20.
var tete:=0.
var regard:Variant
var en_parole:=false

## Point du monde à regarder, ou null pour suivre le joueur quand il est là.
func regarder(point:Variant):
 regard=point

func parler(oui:bool):
 en_parole=oui

func _process(dt:float):
 if not is_visible_in_tree():return
 var camera:=get_viewport().get_camera_3d()
 if camera==null:return
 temps+=dt
 var but:Vector3=regard if regard is Vector3 else camera.global_position
 var v:=global_transform.affine_inverse()*but
 var voulu:=0.
 if regard is Vector3 or Vector2(v.x,v.z).length()<PORTEE:
  var cap:=atan2(v.x,v.z)
  # Quelqu'un derrière lui : il ne se tord pas le cou.
  if absf(cap)<2.1:voulu=clampf(cap,-LIMITE,LIMITE)
 else:
  voulu=.18*sin(temps*.23)*smoothstep(.2,.9,sin(temps*.11+1.))
 tete=lerpf(tete,voulu,1.-exp(-3.2*dt))
 set_instance_shader_parameter("tete",tete+(.035*sin(temps*4.3)*sin(temps*1.1) if en_parole else 0.))
 set_instance_shader_parameter("souffle",sin(temps*1.5))
