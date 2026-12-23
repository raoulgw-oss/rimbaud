extends RefCounted
# Chaîne hanche-genou-cheville. Les cibles des pieds restent fixes en appui.
var acteur:Node3D
var tete:Node3D
var membres:Array[MeshInstance3D]=[]
var pas_gauche=0.
var pas_droit=0.

func installer(racine:Node3D):
 acteur=racine
 tete=acteur.find_child("Tete",true,false)
 for obj in acteur.find_children("*","MeshInstance3D",true,false):
  if obj.get_parent().name not in ["Quai","Corps"]:continue
  obj.extra_cull_margin=.75
  membres.append(obj)
  # Les surfaces du maître identifient les bottes, les jambes et les bras.
  for i in obj.mesh.get_surface_count():
   var mat=obj.get_surface_override_material(i)
   var nom=obj.mesh.surface_get_material(i).resource_name
   var partie=0
   if nom in ["493e3a","211919","54352a","432b23","593625","372021","39241c"]:partie=1
   elif nom in ["cdb791","c78a64","ce906d"]:partie=2
   elif nom=="e0cea8":partie=3
   elif nom in ["693c25","9c6238","c59750","d6ad70","533021","64361e","c48a57","bb875f","824b2e","442316","4c291e"]:partie=4
   mat.set_shader_parameter("partie",partie)

# La botte est rigide. Recaler son bord porteur après le transfert V2.
# Profil de la semelle 211919 mesuré tous les 0,08 rad autour de la cheville.
const SEMELLE=[-.00346,-.00632,-.00736,-.005,.00128,.01088,.02221,.03299,.04446,.05502,.06452,.07290]
func cible(p:Vector3, poids:float, phase:float)->Vector3:
 var angle=clampf(-p.z,-.24,.64)*poids
 var u=clampf(angle/.08+3.,0.,11.)
 var i=mini(int(u),10)
 var hauteur=lerpf(SEMELLE[i],SEMELLE[i+1],u-i)
 var t=fposmod(phase,1.)
 var amplitude=smoothstep(.61,.71,t)*(1.-smoothstep(.88,1.,t))
 var lever=maxf(.021,p.y-hauteur-.005)*amplitude
 return Vector3(p.x*poids,hauteur+lever*poids,angle)

func jambe(p:Vector3,bas:float,recul:float)->Vector3:
 var d=Vector2(.8-bas-p.y,p.x+recul)
 var l=clampf(d.length(),.05,.8)
 var angle=atan2(d.y,d.x)
 var a=angle+acos(clampf((l*l+.42*.42-.38*.38)/(.84*l),-1.,1.))
 var b=angle-acos(clampf((l*l+.38*.38-.42*.42)/(.76*l),-1.,1.))
 return Vector3(-a,-b,p.x)

func pose(distance:float,poids:float,assis:float,temps:float):
 var v2=acteur.humain
 var cycle=fposmod(distance/v2.CYCLE,1.)
 v2.echantillon(cycle)
 var flex=sin(PI*assis)
 var recul=.39*assis-.069*flex
 var bas=.388*assis+poids*clampf(.879-v2.bassin.y,.01,.085)
 var g=cible(v2.bottes[0],poids,cycle+.5)
 var d=cible(v2.bottes[1],poids,cycle)
 for p in [g,d]:
  bas=maxf(bas,.8-p.y-sqrt(maxf(.001,.64-pow(p.x+recul,2))))
 var gauche=jambe(g,bas,recul)
 var droite=jambe(d,bas,recul)
 pas_gauche=gauche.z
 pas_droit=droite.z
 var souffle=sin(temps*1.72)
 var penche=.035+.084*assis+.40*flex+.042*poids+.009*souffle
 var roulis=v2.bassin.x*poids+.009*sin(.83*temps)*(1.-assis)*(1.-poids)
 var torsion=-.075*cos(TAU*cycle-.28)*poids+.022*sin(temps*.85)*(1.-poids)
 var geste=Vector4(g.z,d.z,torsion,flex)
 var bras=(v2.haut[1]-v2.haut[0])*.43*poids+.021*sin(temps*1.21)
 v2.ajuster(bras,penche,torsion,poids,assis,flex)
 acteur.position=Vector3(roulis,-bas,-recul)
 tete.position=Vector3(0,.91,.01)+Vector3(0,.625,0).rotated(Vector3.RIGHT,penche)
 for obj in membres:
  obj.set_instance_shader_parameter("geste",geste)
  obj.set_instance_shader_parameter("jambes",Vector4(gauche.x,gauche.y,droite.x,droite.y))
  obj.set_instance_shader_parameter("allure",Vector4(penche,bras,assis,poids))
