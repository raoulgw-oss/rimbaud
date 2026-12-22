extends "res://humain_v3.gd"
# Parcours témoin en mètres, avant local +Z. Un pas par demi-cycle.
var trajet=preload("res://foulee.gd").new(1.84,PI)
func sequence(t:float):
 var p=trajet.phase(t)
 var intensite=minf(1.,trajet.amplitude/.32)*smoothstep(0.,1.,p)*(1.-smoothstep(trajet.pas,trajet.pas+1.,p))
 if intensite<1.:echantillon(&"repos",t)
 if intensite>0.:
  var base=[]
  if intensite<1.:
   for i in squelette.get_bone_count():base.append(squelette.get_bone_pose(i))
  echantillon(&"marche",(.1+p*.5)*lecteur.get_animation("marche").length)
  for i in base.size():squelette.set_bone_pose(i,base[i].interpolate_with(squelette.get_bone_pose(i),intensite))
 trajet.appliquer(self,t,largeur)
