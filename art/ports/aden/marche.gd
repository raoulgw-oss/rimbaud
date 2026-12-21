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

func jambe(phase:float,poids:float,bas:float,recul:float)->Vector3:
 var t=fposmod(phase,1.)
 var u=clampf((t-.5)*2.,0.,1.)
 var z=(.304-1.216*t if t<.5 else -.304+.608*(u-sin(TAU*u)/TAU)-.608*sin(TAU*u)/TAU)*poids
 var y=.099*pow(sin(PI*u),2)*poids
 var d=Vector2(.8-bas-y,z+recul)
 var l=clampf(d.length(),.05,.8)
 var angle=atan2(d.y,d.x)
 var a=angle+acos(clampf((l*l+.42*.42-.38*.38)/(.84*l),-1.,1.))
 var b=angle-acos(clampf((l*l+.38*.38-.42*.42)/(.76*l),-1.,1.))
 return Vector3(-a,-b,z)

func pointe(t:float)->float:
 var u=clampf((fposmod(t,1.)-.5)*2.,0.,1.)
 return sin(PI*u)*(.09+.26*cos(PI*u))

func pose(distance:float,poids:float,assis:float,temps:float):
 var cycle=distance/1.216
 var flex=sin(PI*assis)
 var recul=.39*assis-.069*flex
 var bas=.388*assis+poids*(.039+.029*cos(TAU*2.*cycle))
 var gauche=jambe(cycle,poids,bas,recul)
 var droite=jambe(cycle+.5,poids,bas,recul)
 pas_gauche=gauche.z
 pas_droit=droite.z
 var souffle=sin(temps*1.72)
 var penche=.035+.084*assis+.40*flex+.042*poids+.009*souffle
 var roulis=-.026*sin(TAU*cycle)*poids+.009*sin(.83*temps)*(1.-assis)*(1.-poids)
 var torsion=-.075*cos(TAU*cycle-.28)*poids+.022*sin(temps*.85)*(1.-poids)
 var geste=Vector4(pointe(cycle)*poids,pointe(cycle+.5)*poids,torsion,flex)
 var bras=-.32*cos(TAU*cycle-.32)*poids+.021*sin(temps*1.21)
 acteur.position=Vector3(roulis,-bas,-recul)
 tete.position=Vector3(0,.91,.01)+Vector3(0,.625,0).rotated(Vector3.RIGHT,penche)
 for obj in membres:
  obj.set_instance_shader_parameter("geste",geste)
  obj.set_instance_shader_parameter("jambes",Vector4(gauche.x,gauche.y,droite.x,droite.y))
  obj.set_instance_shader_parameter("allure",Vector4(penche,bras,assis,poids))
