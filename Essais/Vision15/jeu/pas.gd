extends "res://humain_v3.gd"
# Parcours témoin en mètres, avant local +Z. Un pas par demi-cycle.
var trajet=preload("res://foulee.gd").new(1.84,PI)
func sequence(t:float,origine_repos:float=0.):
 var p=trajet.phase(t)
 var intensite=minf(1.,trajet.amplitude/.32)*smoothstep(0.,1.,p)*(1.-smoothstep(trajet.pas,trajet.pas+1.,p))
 if intensite<1.:echantillon(&"repos",t+origine_repos)
 if intensite>0.:
  var base=[]
  if intensite<1.:
   for i in squelette.get_bone_count():base.append(squelette.get_bone_pose(i))
  echantillon(&"marche",(.1+p*.5)*lecteur.get_animation("marche").length)
  for i in base.size():squelette.set_bone_pose(i,base[i].interpolate_with(squelette.get_bone_pose(i),intensite))
  # Avancer le thorax au-dessus des hanches, sans entraîner le regard.
  # Le pas module la flexion. Le départ et le freinage utilisent le fondu du clip.
  var flexion=intensite*(3.2-.55*cos(TAU*p))
  incliner("spine_01",Vector3.RIGHT,flexion)
  incliner("neck_01",Vector3.RIGHT,-flexion)
  for cote in ["_l","_r"]:
   incliner("upperarm"+cote,Vector3.RIGHT,-.5*flexion)
 trajet.appliquer(self,t,largeur)
