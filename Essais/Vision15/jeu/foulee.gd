extends RefCounted
## Trajectoire locale +Z, en mètres. La scène choisit le départ et la cible.
## Déplacement rectiligne, puis pivot signé. Échantillonnage indépendant des i/s.
const PAS_MAX := 0.46
const TEMPS_PAS := 0.54
const TEMPS_PIVOT := 0.32
var avec_canne := false
var apres_marche := false
var retard_frein := 0.
var longueur: float
var angle: float
var pas: int
var tours: int
var amplitude: float
var debut_pivot: float
var duree: float

func _init(distance: float, radians: float):
 longueur = maxf(0.,distance)
 angle = clampf(radians,-PI,PI)
 pas = ceili(longueur/PAS_MAX)
 tours = ceili(absf(angle)/deg_to_rad(30.))
 amplitude = longueur/maxi(1,pas)
 debut_pivot = (pas+1)*TEMPS_PAS if pas else 0.
 duree = debut_pivot + ((tours+1)*TEMPS_PIVOT if tours else 0.)

func rassembler(t:float):
 # Tant que la semelle arrière roule encore sur sa pointe,
 # le pied peut rejoindre celui qui vient de se poser.
 var retard := phase(t)-(pas-1)
 if pas<2 or retard<=1.e-7 or retard>.12+1.e-8:return
 retard_frein=retard
 pas-=1
 longueur=pas*amplitude
 debut_pivot=(pas+1)*TEMPS_PAS
 duree=debut_pivot

func raccord_frein(p:float) -> float:
 if retard_frein==0.:return 1.
 return smoothstep(retard_frein,.34,p-pas)

func phase(t:float) -> float:
 return clampf(t/TEMPS_PAS,0.,pas+1) if pas else 0.

func avance(p:float) -> float:
 if not pas: return 0.
 if p<1.: return amplitude*.5*p*p
 if p>pas:
  if retard_frein>0.:
   # Partir de la distance et de la vitesse courantes, finir à vitesse nulle.
   var restant := .5-retard_frein
   var duree_phase := 1.-retard_frein
   var ratio := maxf(0.,(pas+1.-p)/duree_phase)
   return longueur-amplitude*restant*pow(ratio,duree_phase/restant)
  return longueur-amplitude*.5*(pas+1-p)**2
 return amplitude*(p-.5)

func cap(i:int) -> float:
 return angle*clampf((i-1.)/maxi(1,tours),0.,1.)

# Vitesse continue entre les pas, accélération et freinage sur un pas.
func orientation(p:float) -> float:
 if tours==0: return 0.
 var phase_tour := clampf(p,0.,tours+1.)
 var progression := phase_tour-.5
 if phase_tour<1.: progression = .5*phase_tour*phase_tour
 if phase_tour>tours: progression = tours-.5*(tours+1.-phase_tour)**2
 return angle*progression/tours

func appliquer(h:Node3D,t:float,largeur:float):
 var pivot := t>=debut_pivot and tours>0
 var n := tours if pivot else pas
 var p := clampf((t-debut_pivot)/TEMPS_PIVOT,0.,n+1) if pivot else phase(t)
 var k := mini(n,floori(p))
 var u := p-k
 var actif := 1 if k%2==0 else -1
 if pivot and angle<0.: actif = -actif
 h.position.z = longueur if pivot else avance(p)
 h.rotation.y = orientation(p) if pivot else 0.
 var sk:Skeleton3D = h.squelette
 var id := sk.find_bone("pelvis")
 var tr := sk.get_bone_global_pose(id)
 var poids := smoothstep(0.,1.,p)*(1.-smoothstep(n,n+1.,p)*raccord_frein(p)) if not pivot else 0.
 var force := minf(1., absf(angle)/deg_to_rad(25.) if pivot else amplitude/.32)
 var transfert := sin(PI*u)*force if n else 0.
 poids *= force
 # Le pivot sur place demande moins de déplacement latéral que la marche.
 var amplitude_x := .021 if pivot else .033
 tr.origin = Vector3(-actif*amplitude_x*transfert,lerpf(.871,.836,poids)+.014*poids*transfert**2,0.)
 # Depuis le repos ou après le freinage, amorcer le premier pas de pivot
 # sans saut de vitesse. Rejoindre la courbe initiale au pas suivant.
 if pivot and (pas>0 or apres_marche or h.get_script().resource_path=="res://pas.gd") and not avec_canne and k==0:
  var amorce := 1.-(1.-u)**3
  tr.origin.x *= amorce*amorce
 # Depuis le repos, transférer progressivement le poids sur le pied porteur.
 if not pivot and k==0 and not avec_canne and h.get_script().resource_path=="res://pas.gd":
  var amorce := 1.-(1.-u)**2.4
  tr.origin.x *= amorce*amorce
 # Recentrer progressivement le bassin sur le dernier pas du pivot.
 if pivot and not avec_canne and k==tours:
  var retour_centre := 1.-u**3
  tr.origin.x *= retour_centre*retour_centre
 # Dernier pas de rassemblement : garder la vitesse latérale à l’entrée,
 # puis ramener le bassin au centre avec vitesse et accélération nulles.
 if not pivot and not avec_canne and k==pas:
  var frein := 1.-u*u
  tr.origin.x *= lerpf(1.,frein*frein,raccord_frein(p))
 # Redresser la jambe porteuse au passage, sans tendre la jambe arrière au décollage.
 var passage := smoothstep(0.,.42,u)*(1.-smoothstep(.46,.88,u))
 if not pivot and k>0:
  var appui := 1. if k<pas else 1.-raccord_frein(p)
  tr.origin.y += .019*force*force*force*passage*appui
 if avec_canne:
  tr.origin=Vector3(-actif*.018*transfert,.868-.016*poids+.005*transfert,.013217)
 sk.set_bone_global_pose(id,tr)
 if pivot:
  # Le regard devance la rotation du bassin, puis le corps le rejoint.
  var avance_tete := .62*smoothstep(0.,1.6,p)
  var regard := rad_to_deg(orientation(p+avance_tete)-h.rotation.y)
  if not avec_canne:h.incliner("spine_03",Vector3.UP,.35*regard)
  h.incliner("head",Vector3.UP,.65*regard)
  if not avec_canne and p>0. and p<tours+1.:accompagner_pivot(h,p)
 var inv := h.transform.affine_inverse()
 for s in [1,-1]:
  var a := k if s==actif else k+1
  var b := k+2 if s==actif else a
  var w := smoothstep(.08,.92,u)
  var lift := sin(PI*w)*force if s==actif and n else 0.
  if pivot and s==actif and not avec_canne and h.get_script().resource_path=="res://pas.gd":
   # Lever le pied avant de le tourner, finir la rotation avant la pose.
   w=progression_pivot(u)
   var phase_vol:=clampf((u-.04)/.92,0.,1.)
   lift=pow(maxf(0.,sin(PI*phase_vol)),2.68)*force*.91
  var repos := sk.get_bone_global_rest(sk.find_bone("foot_l" if s==1 else "foot_r"))
  var centre := point(a,s,largeur,pivot).lerp(point(b,s,largeur,pivot),w)
  var yaw := lerpf(cap(a),cap(b),w)-h.rotation.y if pivot else 0.
  if avec_canne:lift *= .51
  var rot := Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,lift*(.29-.6*w)*(.28 if pivot else 1.))
  var cible := inv*centre+rot*Vector3(0,repos.origin.y-.003,0)
  if avec_canne:cible=inv*centre+rot*Vector3(0,repos.origin.y,repos.origin.z)
  cible.y += (.036 if pivot else .078)*lift
  # Semelle V3, extrémité avant mesurée depuis la cheville en pose de repos.
  # Au départ du pied arrière, rouler sur la pointe avant de la libérer.
  if not pivot and not avec_canne and s==actif and k>0 and u<.5:
   var pointe := Vector3(0.,0.,.171637)
   var retour := smoothstep(.20,.50,u)
   var bascule := deg_to_rad(13.)*force*smoothstep(0.,.22,u)
   rot = Basis(Vector3.RIGHT,lerpf(bascule,lift*(.29-.6*w),retour))
   var progression := lerpf(smoothstep(.12,.92,u),w,retour)
   var sol := point(a,s,largeur,false).lerp(point(b,s,largeur,false),progression)
   var degagement := lerpf(.078*sin(PI*progression)*force,.078*lift,retour)
   cible = inv*sol+rot*Vector3(0.,repos.origin.y-.003,0.)
   cible += (pointe-rot*pointe)*(1.-retour)
   cible.y += degagement
  # Réception sur le bord arrière de la semelle V3, puis pose à plat.
  if not pivot and not avec_canne and s==actif and k<pas and u>.50:
   var entree := smoothstep(.50,.83,u)
   var talon := Vector3(0.,0.,-.061323)
   var angle_sol := -deg_to_rad(12.)*force*(1.-smoothstep(.84,1.,u))
   rot = Basis(Vector3.RIGHT,lerpf(lift*(.29-.6*w),angle_sol,entree))
   var progression := lerpf(w,smoothstep(.08,.90,u),entree)
   var sol := point(a,s,largeur,false).lerp(point(b,s,largeur,false),progression)
   cible = inv*sol+rot*Vector3(0.,repos.origin.y-.003,0.)
   cible += (talon-rot*talon)*entree
   cible.y += .078*force*sin(PI*progression)
  # Pendant le rassemblement, laisser descendre le bout du pied en vol.
  if not pivot and k==pas and s==actif and not avec_canne and h.get_script().resource_path=="res://pas.gd":
   var relache := smoothstep(.20,.55,u)*(1.-smoothstep(.55,1.,u))
   rot=Basis(Vector3.RIGHT,deg_to_rad(18.)*relache*force)*rot
   # Au retour, ramener la pointe au-dessus de son appui.
   # La progression horizontale et la hauteur s’annulent à 92 %.
   if u>.5:
    var bout := Vector3(0.,.003-repos.origin.y,.171637)
    var decalage := cible+rot*bout-inv*centre-Vector3(0.,0.,bout.z)
    var raccord := smoothstep(.5,.92,u)
    cible.z-=decalage.z*raccord
    cible.y+=smoothstep(.5,.75,u)*(.040*lift-decalage.y)
  if pivot and not avec_canne and h.get_script().resource_path=="res://pas.gd":
   # Entrer et sortir du guidage sur un peu plus d’un transfert.
   var guidage:=smoothstep(0.,1.15,p)*smoothstep(0.,1.15,n+1.-p)*force
   h.placer_pied(s,cible,rot,guidage)
  else:h.placer_pied(s,cible,rot)

func point(i:int,s:int,largeur:float,pivot:bool) -> Vector3:
 var x := s*(.087+.017*largeur)
 if avec_canne:
  x = s*(.180973 if pivot or i<=1 or i>pas else .117)
 if pivot: return Vector3(0,0,longueur)+Basis(Vector3.UP,cap(i))*Vector3(x,0,0)
 return Vector3(x,0,amplitude*clampi(i-1,0,pas))

# Le thorax entraîne les bras au démarrage. À la décélération, les mains
# poursuivent brièvement le mouvement. Les impulsions restent liées au temps.
func accompagner_pivot(h:Node3D,p:float):
 var sens := clampf(angle/deg_to_rad(55.),-1.,1.)
 var fin := tours+1.
 var elan := smoothstep(0.,.86,p)*(1.-smoothstep(.86,2.1,p))
 var retour := smoothstep(0.,.68,fin-p)*(1.-smoothstep(.68,1.8,fin-p))
 var soutien := smoothstep(0.,.8,p)*smoothstep(0.,.8,fin-p)
 var pas_bras := sin(PI*(p-.15))*soutien
 for cote in [-1,1]:
  var suffixe := "_l" if cote==1 else "_r"
  var balancement:float = cote*sens*(3.6*elan-2.4*retour+.85*pas_bras)
  h.incliner("upperarm"+suffixe,Vector3.RIGHT,-balancement)
  # Dégager la paume du pan de tunique pendant le retard du bras.
  var ecart:float = .65*maxf(0.,-cote*sens)*elan*(1.-h.largeur)
  h.incliner("upperarm"+suffixe,Vector3.FORWARD,-cote*(2.7*absf(sens)*soutien+ecart))
  h.incliner("lowerarm"+suffixe,Vector3.RIGHT,-.38*balancement+.9*absf(sens)*soutien)
  h.incliner("hand"+suffixe,Vector3.RIGHT,.22*balancement)

# Accélération progressive, palier de vitesse puis freinage symétrique.
func progression_pivot(u:float)->float:
 var attente:=.055
 var rampe:=.31
 var arrondi:=.06
 var x:=clampf((minf(u,1.-u)-attente)/(1.-2.*attente),0.,.5)
 var vmax:=1./(1.-rampe)
 var a:=vmax/(rampe-arrondi)
 var d:=vmax*(x-rampe*.5)
 if x<arrondi:
  d=a*x*x*x/(6.*arrondi)
 elif x<rampe-arrondi:
  d=a*(x*x*.5-x*arrondi*.5+arrondi*arrondi/6.)
 elif x<rampe:
  d+=a*pow(rampe-x,3.)/(6.*arrondi)
 return d if u<=.5 else 1.-d
