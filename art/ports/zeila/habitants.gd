extends RefCounted
const Personnage=preload("res://art/bibliotheque/personnages/personnage.gd")
const Objet=preload("res://art/bibliotheque/objets/objet.gd")
const DISTANCE=38.
const VIVANT=preload("res://art/bibliotheque/personnages/vivant.gd")
# Debout et sculptés d'après leur portrait : ils respirent et suivent le capitaine des yeux.
const VIVANTS:Array[String]=["Abdi","Abban","Agent","Aine","Cadet","Gouverneur","Houmed","Garde","Chamelier"]

# Chaque modèle conserve son visage complet, sa tenue et ses niveaux de détail.
const MODELES:Dictionary[String,String]={
 "Abdi":"res://art/ports/zeila/abdi.res",
 "Houmed":"res://art/ports/zeila/houmed.res",
 "Abban":"res://art/ports/zeila/abban.res",
 "Tolosa":"res://art/ports/zeila/tolosa.res",
 "Gouverneur":"res://art/ports/zeila/gouverneur.res",
 "Agent":"res://art/ports/zeila/agent.res",
 "Aine":"res://art/ports/zeila/aine.res",
 "Cadet":"res://art/ports/zeila/cadet.res",
 "Garde":"res://art/ports/zeila/garde.res",
 "Indigo":"res://art/ports/zeila/indigo.res",
 "Jarreiere":"res://art/ports/zeila/jarreiere.res",
 "Chamelier":"res://art/ports/zeila/chamelier.res",
 "Enfant":"res://art/ports/zeila/enfant.res",
}

static func installer(port:Node3D):
 var mat=Objet.matiere(preload("res://art/ports/zeila/personne.gdshader"),{
  "grain":load("res://art/ports/zeila/grain.res"),
  "portraits":load("res://art/ports/zeila/portraits.res")
 })
 placer(port,mat,"Abdi",Vector3(8.54,1.42,-34),-1.57)
 placer(port,mat,"Houmed",Vector3(6.65,1.42,-32),2.45)
 placer(port,mat,"Abban",Vector3(-26.55,1.34,-68.5),-0.28)
 placer(port,mat,"Tolosa",Vector3(-21.6,1.34,-75.93),-1.57)
 placer(port,mat,"Gouverneur",Vector3(0,1.67,-75.30),0.12)
 placer(port,mat,"Agent",Vector3(-2.62,1.67,-73.66),1.57)
 placer(port,mat,"Aine",Vector3(-1.96,1.67,-74.60),0.75)
 placer(port,mat,"Cadet",Vector3(-1.10,1.67,-74.74),0.55)
 placer(port,mat,"Garde",Vector3(1.86,1.335,-58.02),-0.3)
 placer(port,mat,"Indigo",Vector3(-2,1.333,-31),2.63)
 placer(port,mat,"Jarreiere",Vector3(-2,1.333,-32.5),0.65)
 placer(port,mat,"Chamelier",Vector3(1.07,1.333,-36),3.04)
 placer(port,mat,"Enfant",Vector3(-2.7,1.333,-41),0.4)
 # Chèvre Mawri de la Tihama : la race des ports et des villes (Gwendal, 23/12).
 var robe=Objet.matiere(preload("res://art/bibliotheque/animaux/chevre.gdshader"),{"poil":load("res://art/ports/aden/t3.png")})
 var chevre=Objet.placer(port,"Chevre",load("res://art/bibliotheque/animaux/chevre_mawri.res"),
                         Vector3(-1.66,1.34,-40.7),2.95,robe,DISTANCE)

static func placer(port:Node3D, surface:Material, nom:String, ancre:Vector3, cap:float) -> MeshInstance3D:
 var acteur=Personnage.figurant(port,nom,load(MODELES[nom]),ancre,cap,surface,DISTANCE)
 if VIVANTS.has(nom):
  acteur.set_script(VIVANT)
  acteur.set_process(true)
 return acteur
