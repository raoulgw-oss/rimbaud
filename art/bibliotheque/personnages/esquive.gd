extends RefCounted
## Personne ne traverse personne (Gwendal, 23 déc.). Un seul calcul pour tous les ports :
## - un passant qui croise quelqu'un fait un pas de côté, s'arrête s'il n'a pas la place, puis
##   reprend sa ligne. Avant, il disparaissait à 60 cm du capitaine et reparaissait derrière lui ;
## - une personne qui marche vers sa place contourne le capitaine, ou l'attend ;
## - le capitaine glisse autour de qui lui barre le chemin.

const LARGEUR=.88    # d'axe en axe, quand on se croise
const DEVANT=2.6     # un passant commence à s'écarter à cette distance
const DERRIERE=-1.   # et reprend sa ligne une fois passé
const CONTACT=.52    # en dessous, le capitaine ne peut plus s'approcher

## Où est le capitaine, et où le sol est libre (murs, eau, caisses), donnés par le port affiché.
static var joueur:=Vector2.INF
static var sol:Callable

var cote:=PackedFloat32Array()     # pas de côté du moment, en mètres
var glisse:=PackedFloat32Array()   # vitesse de ce pas de côté
var elan:=PackedFloat32Array()     # 1 il marche, 0 il attend
var retard:=PackedFloat32Array()   # chemin qu'il n'a pas fait en attendant
var sens:=PackedFloat32Array()     # le côté choisi, gardé tant qu'il croise quelqu'un
var axe:=PackedVector2Array()
var places:=PackedVector2Array()   # où sont les passants

func _init(nombre:int):
 cote.resize(nombre)
 glisse.resize(nombre)
 elan.resize(nombre)
 elan.fill(1.)
 retard.resize(nombre)
 sens.resize(nombre)
 axe.resize(nombre)
 places.resize(nombre)
 places.fill(Vector2.INF)

## Place du passant i, dont la ligne passe en `pos` vers `av` ; `gens` : ceux qu'il doit éviter.
## `allure` : vitesse sur sa ligne.
func croiser(i:int,pos:Vector2,av:Vector2,gens:PackedVector2Array,dt:float,allure:float)->Vector2:
 # Demi-tour en bout de ligne : sa droite devient sa gauche.
 if axe[i].dot(av)<-.2:
  cote[i]=-cote[i]
  glisse[i]=-glisse[i]
  sens[i]=0.
 axe[i]=av
 var droite=av.orthogonal()
 var devant=INF
 var lateral=0.
 var passants=places.size()
 for j in passants+gens.size():
  if j==i:continue
  var e:Vector2=(places[j] if j<passants else gens[j-passants])-pos
  if absf(e.x)>DEVANT or absf(e.y)>DEVANT:continue
  var s=e.dot(av)
  if s<DERRIERE or s>DEVANT or absf(s)>absf(devant):continue
  var c=e.dot(droite)
  if absf(c)>LARGEUR:continue
  devant=s
  lateral=c
 var voulu=0.
 var barre=false
 if devant!=INF:
  # Déjà décalé d'un côté : il ne repasse pas devant l'autre pour changer d'avis.
  if devant<1.3 and absf(cote[i]-lateral)>.12:sens[i]=signf(cote[i]-lateral)
  if sens[i]==0.:
   sens[i]=1. if lateral<.04 else -1.
   var la=pos+av*maxf(devant,0.)
   if not _libre(la+droite*(lateral+sens[i]*LARGEUR)):
    sens[i]=-sens[i]
    if not _libre(la+droite*(lateral+sens[i]*LARGEUR)):sens[i]=0.
  if sens[i]!=0.:
   voulu=lateral+sens[i]*LARGEUR
   voulu=maxf(voulu,0.) if sens[i]>0. else minf(voulu,0.)
  barre=devant>.0 and devant<.85 and absf(cote[i]-lateral)<.6
 else:sens[i]=0.
 glisse[i]=move_toward(glisse[i],clampf((voulu-cote[i])*3.2,-1.,1.),dt*4.)
 cote[i]+=glisse[i]*dt
 elan[i]=move_toward(elan[i],0. if barre else 1.,dt*4.)
 retard[i]+=(1.-elan[i])*allure*dt
 var ici=places[i]
 var la=pos+droite*cote[i]
 if ici==Vector2.INF or not heurte(ici,la,gens):return la
 # Au contact : plus un pas en avant, et le pas de côté seulement s'il éloigne.
 retard[i]+=elan[i]*allure*dt
 elan[i]=0.
 la-=av*allure*dt
 if not heurte(ici,la,gens):return la
 cote[i]-=glisse[i]*dt
 glisse[i]=0.
 return pos-av*allure*dt+droite*cote[i]

## Cap du passant, tourné vers son pas de côté.
func cap(i:int,rot:float,allure:float)->float:
 if absf(glisse[i])<.01:return rot
 return rot-atan2(glisse[i],maxf(.5,allure*elan[i]))*.8

static func _libre(p:Vector2)->bool:
 return not sol.is_valid() or sol.call(p)

## Vrai si le pas mène au contact de quelqu'un. S'en éloigner reste toujours possible.
static func heurte(ici:Vector2,la:Vector2,gens:PackedVector2Array)->bool:
 for g in gens:
  var d=la.distance_squared_to(g)
  if d<CONTACT*CONTACT and d<ici.distance_squared_to(g):return true
 return false

## Face à quelqu'un, on passe à côté à petits pas au lieu de rester collé.
static func contourner(ici:Vector2,pas:Vector2,gens:PackedVector2Array,passe:Callable)->Vector2:
 var qui=Vector2.INF
 for g in gens:
  if (g-ici).dot(pas)>0. and ici.distance_squared_to(g)<minf(1.3,ici.distance_squared_to(qui)):qui=g
 if qui==Vector2.INF:return ici
 var bord=pas.orthogonal()*.62
 if (ici-qui).dot(bord)<0.:bord=-bord
 for b in [bord,-bord]:
  if passe.call(ici+b):return ici+b
 return ici

## La première étape de `de` vers `vers` : `vers`, ou un point à côté du capitaine s'il est au milieu.
static func detour(de:Vector3,vers:Vector3)->Vector3:
 if joueur==Vector2.INF:return vers
 var a=Vector2(de.x,de.z)
 var b=Vector2(vers.x,vers.z)
 var proche=Geometry2D.get_closest_point_to_segment(joueur,a,b)
 if proche.distance_to(joueur)>.9 or b.distance_to(joueur)<.9 or a.distance_to(b)<.5:return vers
 var bord=(b-a).normalized().orthogonal()*1.1
 if (proche-joueur).dot(bord)<0.:bord=-bord
 for c in [bord,-bord]:
  if _libre(joueur+c):return Vector3(joueur.x+c.x,de.y,joueur.y+c.y)
 return vers

## Le capitaine est juste devant qui marche vers `av`.
static func barre(ici:Vector3,av:Vector3)->bool:
 if joueur==Vector2.INF:return false
 var e=joueur-Vector2(ici.x,ici.z)
 return e.length()<.92 and e.dot(Vector2(av.x,av.z).normalized())>.4*e.length()
