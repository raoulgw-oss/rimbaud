extends Node3D
## Repère local de calcul uniquement. Le parent visuel est piloté par son port.
const Foulee=preload("res://art/bibliotheque/personnages/foulee.gd")
var squelette: Skeleton3D
var acteur: Node3D
var origine: Transform3D
var pivot
var marche
var temps := 0.
var duree := 0.
var pose: Array[Transform3D]=[]
var canne := false
var phase := 0.
var trajet

func configurer(h:Node3D,sk:Skeleton3D,but:Vector3,avec_canne:bool,sur_place:=false):
 acteur=h
 squelette=sk
 canne=avec_canne
 origine=h.global_transform
 var v=h.to_local(but)
 v.y=0.
 pivot=Foulee.new(0.,atan2(v.x,v.z) if v.length()>.001 else 0.)
 if sur_place:v=Vector3.ZERO
 marche=Foulee.new(v.length(),0.)
 if canne:
  pivot.avec_canne=true
  marche.avec_canne=true
  marche.pas=ceili(v.length()/.285)
  marche.amplitude=v.length()/maxi(1,marche.pas)
  marche.debut_pivot=(marche.pas+1)*marche.TEMPS_PAS if marche.pas else 0.
  marche.duree=marche.debut_pivot
 duree=pivot.duree+marche.duree
 for i in sk.get_bone_count():pose.append(sk.get_bone_pose(i))

func avancer(dt:float) -> bool:
 temps=minf(duree,temps+dt)
 var tourne=temps<pivot.duree
 trajet=pivot if tourne else marche
 var t=temps if tourne else temps-pivot.duree
 phase=t/trajet.TEMPS_PIVOT if tourne else trajet.phase(t)
 for i in squelette.get_bone_count():squelette.set_bone_pose(i,pose[i])
 transform=Transform3D.IDENTITY
 var repere=origine
 if not tourne:repere=origine*Transform3D(Basis(Vector3.UP,pivot.angle),Vector3.ZERO)
 if temps<duree:
  trajet.appliquer(self,t,.6)
  if canne:appui_canne(tourne)
  # Raccorder la pose validée aux deux extrémités du trajet.
  var poids=smoothstep(0.,.16,minf(temps,duree-temps))
  if poids<1.:
   for i in squelette.get_bone_count():
    squelette.set_bone_pose(i,pose[i].interpolate_with(squelette.get_bone_pose(i),poids))
 else:position.z=marche.longueur
 var cible=repere*transform
 var parent=acteur.get_parent()
 if parent is Marker3D and parent.name.begins_with("pnj_"):
  parent.global_position=cible.origin
 acteur.global_transform=cible
 return temps>=duree

func incliner(nom:String,axe:Vector3,degres:float):
 var id=squelette.find_bone(nom)
 var tr=squelette.get_bone_global_pose(id)
 tr.basis=Basis(axe,deg_to_rad(degres))*tr.basis
 squelette.set_bone_global_pose(id,tr)

func appui_canne(tourne:bool):
 # Au sol entre deux transferts, embout levé seulement pendant le balancement.
 var id=squelette.find_bone("pelvis")
 var bassin=squelette.get_bone_global_pose(id)
 var haut=squelette.find_bone("spine_01")
 var buste=squelette.get_bone_global_pose(haut)
 var u=fposmod(phase,1.)
 var k=floori(phase)
 var w=smoothstep(.23,.77,u)
 var pointe=Vector3(0,0,.325)
 if tourne:
  pointe=Basis(Vector3.UP,lerpf(trajet.orientation(k),trajet.orientation(k+1.),w))*pointe
 else:
  pointe.z+=lerpf(trajet.avance(k),trajet.avance(k+1.),w)
 pointe=transform.affine_inverse()*pointe
 pointe.y=.024*sin(PI*w)
 var prise=Vector3(.65*bassin.origin.x,0.,.325)
 var axe=prise-pointe
 axe.y=sqrt(maxf(0.,.888**2-axe.x**2-axe.z**2))
 prise=pointe+axe
 # Poignée et poignets restent solidaires, la canne pivote autour de la prise.
 var racine=squelette.find_bone("Root")
 var rot=Basis(Quaternion(Vector3.UP,axe.normalized()))
 var lien=Transform3D(rot,pointe-rot*Vector3(0,0,.325))
 squelette.set_bone_global_pose(racine,lien*squelette.get_bone_global_rest(racine))
 squelette.set_bone_global_pose(id,bassin)
 buste.origin=squelette.get_bone_global_rest(haut).origin+prise-Vector3(0,.888,.325)
 squelette.set_bone_global_pose(haut,buste)

func placer_pied(s:int,cible:Vector3,rot:Basis):
 var suffixe="_l" if s==1 else "_r"
 var hanche=squelette.find_bone("thigh"+suffixe)
 var genou=squelette.find_bone("calf"+suffixe)
 var pied=squelette.find_bone("foot"+suffixe)
 var repos=squelette.get_bone_global_rest(pied)
 var a=squelette.get_bone_global_pose(hanche).origin
 var l1=squelette.get_bone_rest(genou).origin.length()
 var l2=squelette.get_bone_rest(pied).origin.length()
 var d=clampf(a.distance_to(cible),.1,l1+l2-.001)
 var dir=(cible-a).normalized()
 var avance=(l1*l1-l2*l2+d*d)/(2.*d)
 var pli=Vector3(s*.10,0,1).slide(dir).normalized()
 var b=a+dir*avance+pli*sqrt(maxf(0,l1*l1-avance*avance))
 orienter(hanche,genou,b-a)
 orienter(genou,pied,cible-b)
 var f=squelette.get_bone_global_pose(pied)
 f.basis=rot*repos.basis
 squelette.set_bone_global_pose(pied,f)

func orienter(id:int,enfant:int,axe:Vector3):
 var t=squelette.get_bone_global_pose(id)
 var initial=squelette.get_bone_global_rest(id).basis
 var v=initial*squelette.get_bone_rest(enfant).origin
 t.basis=Basis(Quaternion(v.normalized(),axe.normalized()))*initial
 squelette.set_bone_global_pose(id,t)
