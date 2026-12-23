extends RefCounted

# Sol praticable en mètres. Les limites intègrent le recul du regard.
const PASSAGES=[
 Rect2(-17,-14,35,14.18),Rect2(-15.9,-22.12,33.2,9.12),
 Rect2(-30.6,-13,15,7),Rect2(-30.6,-22,4.2,10),
 Rect2(-1.06,-26,2.12,5),Rect2(-29.37,-26,1.74,5),
 Rect2(-3.02,-36.92,6.74,11.38),Rect2(-3.95,-53.8,7.77,17.4),
 Rect2(-5.03,-57.96,9.72,4.98),
 Rect2(3.21,-34.04,2.16,.52),Rect2(4.96,-36.46,2.13,4.98),
 Rect2(-.61,-63.32,1.22,6.46),Rect2(-4.42,-68.39,10.64,5.48),
 Rect2(-1.38,-71.7,2.76,4),Rect2(-2.51,-74.76,5.02,3.26),
 Rect2(-29.96,-64.23,2.93,38.89),Rect2(-30,-66.55,3,3.1),
 Rect2(-36.4,-78.62,13.35,12.79),Rect2(-23.56,-76.25,1.05,.64),
 Rect2(-28.84,-56.94,24.5,1.93)]
const OBSTACLES=[
 Rect2(1.38,-58.5,.96,.98),   # le garde du pacha
 Rect2(-11.14,-5.27,4.82,2.77),
 Rect2(-5.1,-5.7,4.1,3.95),Rect2(3.93,-5.54,3.93,2.58),Rect2(6.23,-13,2.77,2.78),
 Rect2(-13.2,-8,2.42,2.1),Rect2(12.89,-7.2,4.6,3.4),
 Rect2(-.88,-74.91,1.76,1.78),Rect2(-2.34,-75.5,1.04,1.23),
 Rect2(-33.34,-74.94,3.39,2.02),Rect2(-34.81,-71.2,2.74,4.07),
 Rect2(-35.97,-77.61,3.45,3.14),Rect2(-25.42,-75.42,1.24,1.14),
 Rect2(-24.4,-75.55,1.69,1.22),Rect2(-24.06,-72.6,1.26,1.45)]
static func libre(v:Vector2)->bool:
 for zone in PASSAGES:
  if zone.has_point(v):
   for obstacle in OBSTACLES:
    if obstacle.has_point(v):return false
   return true
 return false

static func hauteur(v:Vector2)->float:
 if v.y<=-57.96 and v.x>-7.0:
  return 1.34+.34*smoothstep(57.96,59.15,-v.y)
 if v.x>3.74 and v.y< -30 and v.y> -38:
  return 1.34+.08*smoothstep(3.74,4.4,v.x)
 # Le sable monte jusqu'au dallage des rues, sans marche.
 if v.y< -23.:return 1.34
 return clampf(.067*(.78*sin(v.x*.32)+.94*sin(v.x*.11)-v.y)+.06*smoothstep(18.6,20.4,-v.y),0.,1.34)
