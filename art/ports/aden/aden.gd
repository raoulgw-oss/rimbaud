extends Node3D
const Amarrage=preload("res://art/ports/aden/amarrage.gd")
var amarrage=Amarrage.new()
const Programmes=preload("res://art/ports/aden/programmes.gd")
const Etal=preload("res://art/bibliotheque/objets/etal.gd")
const BoutiqueLoin=preload("res://art/ports/aden/boutique_loin.gd")
const Navire=preload("res://art/bibliotheque/objets/navire.gd")
const Objet=preload("res://art/bibliotheque/objets/objet.gd")
const Personnage=preload("res://art/bibliotheque/personnages/personnage.gd")
const Dromadaire=preload("res://art/bibliotheque/animaux/dromadaire/dromadaire.gd")

signal repere_atteint(nom: String)
signal sortie_demandee
signal accoste
signal parti
## Livraison des moutons : le dernier est entré, puis la barrière est close.
signal moutons_rentres
signal barriere_fermee

const DUREE_DEPART=3.0
var en_depart=false
var depart_ecoule=0.
const DECORS="res://art/ports/aden/decors.res"
var fps_avant:int
var msaa_avant:int
var gpu_dedie=false
var echelle_avant:float
var bloque=false
var zones:Array[Area3D]=[]
var personnages={}
var marques={}
const NOMS=["rimbaud","righas","commis_parsi"]

@onready var cargaison=preload("res://art/ports/aden/cargaison.gd").new()
var said_debout: RefCounted
var marchand_said:MeshInstance3D

# Inclinaison du visage, rotation, élévation de l’avant-bras, ouverture.
# Les répliques continuent quand le commerce bloque la marche.
var marchands={}
var gestes={}
const POSES={
 "salut": Vector4(.115,.06,.85,-.37),
 "propose": Vector4(.125,.23,.51,.43),
 "accord": Vector4(.196,.025,.17,.07),
 "refus": Vector4(-.04,.29,.31,.21),
 "adieu": Vector4(.08,.1,1.03,.04)
}

func pose_marchand(lieu:String,pose:String):
 if not marchands.has(lieu) or not POSES.has(pose):return
 if gestes.has(lieu):gestes[lieu].kill()
 var mat:ShaderMaterial=marchands[lieu]
 mat.set_meta("intention",pose)
 var cible_pose:Vector4=POSES[pose]
 # Bardey garde la plume au-dessus du registre.
 if lieu=="bardey":
  cible_pose.z*=.46
  cible_pose.w*=.52
  if pose=="salut":cible_pose.x=.19
 var geste=create_tween().set_trans(Tween.TRANS_SINE)
 gestes[lieu]=geste
 geste.tween_property(mat,"shader_parameter/replique",cible_pose,.32)
 if pose=="refus" or pose=="adieu":
  var revers=cible_pose
  if pose=="refus":revers.y=-.28
  else:revers.w=.45 if lieu=="said" else .18
  geste.tween_property(mat,"shader_parameter/replique",revers,.32)
 else:
  geste.tween_interval(.14 if pose=="accord" else .49)
 geste.tween_property(mat,"shader_parameter/replique",Vector4.ZERO,.46)

var demarche_arthur=preload("res://art/ports/aden/marche.gd").new()
var trajet:Curve3D
var parcouru=0.
var vitesse_pas=0.
var passager_attendu=false

func faire_partir(nom:String,destination:String):
 if personnages.has(nom) and personnages[nom].has_method("aller_vers"):
  aller_vers(nom,destination)
  return
 if nom!="rimbaud" or destination!="embarquer" or not personnages[nom].visible:
  montrer_pnj(nom,false)
  return
 if trajet!=null:return
 zones_actives.erase("pnj_rimbaud")
 trajet=Curve3D.new()
 trajet.bake_interval=.04
 trajet.add_point($Reperes/pnj_rimbaud.position,Vector3.ZERO,Vector3(0,0,1.4))
 trajet.add_point(Vector3(0,0,9.),Vector3(0,0,-3),Vector3(0,0,3))
 trajet.add_point(Vector3(0,0,20.55),Vector3(0,0,-2),Vector3(0,0,.52))
 trajet.add_point(Vector3(.85,0,Amarrage.AXE),Vector3(-.52,0,0))
 trajet.add_point($Reperes/embarquer.position)
 trajet.add_point(cargaison.passagers["rimbaud"].position+$Reperes/accostage.position)
 parcouru=0.
 vitesse_pas=0.

func fin_marche():
 trajet=null
 var corps=personnages["rimbaud"]
 corps.transform=Transform3D.IDENTITY
 corps.hide()
 demarche_arthur.pose(0.,0.,0.,temps)
 cargaison.montrer("rimbaud",passager_attendu)
 cargaison.assise=0.

func avancer_arthur(dt:float):
 if trajet==null:
  if personnages["rimbaud"].visible:demarche_arthur.pose(0.,0.,0.,temps)
  return
 var longueur=trajet.get_baked_length()
 var pas=minf(.12,dt)
 vitesse_pas=move_toward(vitesse_pas,minf(1.31,sqrt(3.2*(longueur-parcouru))),pas*2.35)
 parcouru=minf(longueur,parcouru+pas*vitesse_pas)
 if parcouru>=longueur:
  fin_marche()
  return
 var corps=personnages["rimbaud"]
 # Interpolation linéaire entre points espacés de 4 cm pour garder la vitesse des appuis.
 var ici=trajet.sample_baked(parcouru,false)
 var direction=trajet.sample_baked(minf(longueur,parcouru+.12),false)-ici
 ici.y+=Amarrage.hauteur(ici.x,ici.z)
 corps.position=ici-$Reperes/pnj_rimbaud.position
 corps.rotation.y=lerp_angle(atan2(direction.x,direction.z),cargaison.passagers["rimbaud"].rotation.y,smoothstep(longueur-.94,longueur,parcouru))
 demarche_arthur.pose(parcouru,smoothstep(0.,.4,parcouru)*smoothstep(0.,.47,longueur-parcouru),0.,temps)

const Troupeau=preload("res://art/ports/aden/troupeau.gd")
var troupeau

## Claude déclenche la livraison à quai. Au rechargement, sauter le trajet.
func debarquer_moutons(nombre:int, immediat:bool=false):
 var lot=cargaison.objets["moutons"]
 var n=clampi(nombre,0,lot.multimesh.instance_count)
 if troupeau!=null:
  if troupeau.nombre==n:
   if immediat:troupeau.terminer()
   return
  if n==0 or troupeau.nombre>=0:
   troupeau.free()
   troupeau=null
 if n==0:
  cargaison.montrer("moutons",0)
  return
 # La foire ne comptabilise les pertes en mer qu’à la livraison.
 # Les survivants peuvent partir des premières poses déjà sur le pont.
 if not immediat and cargaison.nombres.get("moutons",0)<n:
  immediat=true
 if troupeau==null:poser_troupeau()
 troupeau.installer(lot,n,immediat,cargaison.contacts)
 cargaison.montrer("moutons",0)

## Trois chèvres Mawri, la race des ports (Gwendal, 23/12), au pied des murs, hors du passage.
const CHEVRES=[Vector4(-28.3,1.75,2.1,.30),Vector4(-29.6,2.35,-.6,.72),Vector4(28.6,1.7,-2.2,.52)]
func poser_chevres():
 var robe=ShaderMaterial.new()
 robe.shader=preload("res://art/bibliotheque/animaux/chevre.gdshader")
 robe.set_shader_parameter("poil",load("res://art/ports/aden/t3.png"))
 var projetee=Programmes.matiere_ombre_quai(robe,robe.shader.code)
 for c in CHEVRES:
  var chevre=Objet.placer(self,"ChevreMawri",load("res://art/bibliotheque/animaux/chevre_mawri.res"),Vector3(c.x,.0,c.y),c.z,robe,38.)
  chevre.set_instance_shader_parameter("bete",c.w)
  chevre.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var ombre=Objet.forme(chevre.mesh,projetee,"Ombre")
  ombre.set_instance_shader_parameter("bete",c.w)
  ombre.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  ombre.extra_cull_margin=2.
  ombre.visibility_range_end=30.
  chevre.add_child(ombre)

func poser_troupeau():
 troupeau=Troupeau.new()
 troupeau.debut=temps
 troupeau.tous_rentres.connect(moutons_rentres.emit)
 troupeau.barriere_fermee.connect(barriere_fermee.emit)
 add_child(troupeau)

## Le battant pivote et claque. Sans effet tant qu'un mouton est encore dehors.
func fermer_barriere(immediat:bool=false):
 if troupeau!=null:troupeau.fermer(immediat)

## Point à saisir sur le battant, en coordonnées du monde. Il bouge avec lui.
func poignee_barriere()->Node3D:
 return troupeau.poignee if troupeau!=null else null

func montrer_a_bord(quoi:String,n):
 # Des moutons arrivent : leur enclos les attend déjà sur le quai, portillon ouvert.
 if quoi=="moutons":
  if troupeau!=null and (not n or troupeau.nombre>=0):
   troupeau.free()
   troupeau=null
  if n and troupeau==null:
   poser_troupeau()
   troupeau.dresser()
 if quoi=="rimbaud":
  passager_attendu=bool(n)
  if trajet!=null:return
 cargaison.montrer(quoi,n)

func montrer_pnj(nom:String,oui:bool):
 if not personnages.has(nom):return
 if nom=="rimbaud" and trajet!=null:
  if not oui:return
  passager_attendu=false
  fin_marche()
 personnages[nom].visible=oui
 if nom=="said_quai":marchand_said.visible=not oui
 if not oui:zones_actives.erase("pnj_"+nom)

func marquer(repere:String,sorte:String,texte:String):
 if not repere.is_valid_identifier() or not $Reperes.has_node(NodePath(repere)):return
 marques[repere]=[sorte,texte]
 plan.queue_redraw()

func effacer_marques():
 marques.clear()
 plan.queue_redraw()

var zones_actives={}
var sur_le_quai=false
var qualite:String:
 get:return "leger" if leger else "detail"
 set(valeur):profil(valeur in ["leger","léger"])

func bloquer_marche(oui:bool):
 bloque=oui
 cible=Vector2.INF
 if oui:
  plan.hide()
  message.hide()

var vue_boutre=false

func aller_a(nom:String)->bool:
 if not nom.is_valid_identifier():return false
 var point=$Reperes.get_node_or_null(NodePath(nom)) as Marker3D
 if point==null:return false
 var cible_sol=Vector2(point.position.x,point.position.z)
 if nom.begins_with("pnj_"):cible_sol.y+=.94
 if not libre(cible_sol):return false
 cible=Vector2.INF
 plan.hide()
 vue_boutre=nom=="vue_boutre"
 position_sol=cible_sol
 if nom=="embarquer":sur_le_quai=true
 if nom=="arrivee_bateau":sur_le_quai=false
 angle=point.rotation.y
 inclinaison=point.rotation.x
 temps=12.
 cam.fov=62.
 arrive=true
 distance_mer=0.
 groupes[4].transform=Transform3D(Basis.IDENTITY,$Reperes/accostage.position)
 amarrage.poser(1.)
 amarrage.toile.material_override.set_shader_parameter("ris",0.)
 remous.set_shader_parameter("vitesse",0.)
 cam.position=point.position if vue_boutre else regard_commerce(position_sol)
 if vue_boutre:cam.fov=23.
 cam.rotation=Vector3(inclinaison,angle,0)
 cadrage_bardey()
 direction_vue=angle
 recul=0.
 capitaine.hide()
 verifier_zones()
 return true

# Le marcheur est une caméra cinématique, sans corps physique.
func verifier_zones():
 if position_sol.y<9.5:sur_le_quai=true
 for zone in zones:
  var nom=String(zone.name).trim_prefix("zone_")
  if nom=="pnj_rimbaud" and trajet!=null:continue
  if nom.begins_with("pnj_") and not personnages[nom.trim_prefix("pnj_")].visible:continue
  if nom=="embarquer" and not sur_le_quai:continue
  var centre=Vector2(zone.position.x,zone.position.z)
  var rayon=zone.get_child(0).shape.radius
  if position_sol.distance_squared_to(centre)>rayon*rayon:
   zones_actives.erase(nom)
  elif not zones_actives.has(nom):
   zones_actives[nom]=true
   repere_atteint.emit(nom)
   return

@onready var cam=Camera3D.new()
@onready var soleil=DirectionalLight3D.new()
var groupes=[]
var murs=[]



@onready var fond=[Node3D.new(),Node3D.new()]
@onready var fond_loin=[Node3D.new(),Node3D.new()]
@onready var arriere_rue=Node3D.new()
var derriere_mur=[]
const DetailVue=preload("res://art/bibliotheque/personnages/detail.gd")
var claies:Array[MeshInstance3D]=[]
var angle=0.
var inclinaison=-.075
var temps=0.
var distance_mer=14.
var position_sol=Vector2.ZERO
@onready var message=Label.new()
@onready var stats=Label.new()
@onready var ambiance=AudioStreamPlayer.new()
var info=0.
var leger=false
var attente_rade=false
var auto_resolution=false
var intervalle=0.
var nb_images=0
var paliers=[1./3.,.44,.55,.67,.80,1.]
var indice=2
var aide=true
var font=preload("res://art/ports/aden/titre.ttf")
var arrive=false
var delai=0.
# Certains imports PNG du jeu ne contiennent que la définition d’origine.
# Filtrer les motifs au loin sans ajouter de traitement à chaque image.
# Ces images dépliées servent à chaque retour au port : les préparer une seule fois.
static var _images:Dictionary[String,Texture2D]={}

## Image rangée par le décor sous forme compressée, sans perte.
static func image_decor(cle:String,donnees:PackedByteArray,taille:Vector2i,format:Image.Format,reduites:=false)->Texture2D:
 if not _images.has(cle):
  var octets=taille.x*taille.y*(2 if format==Image.FORMAT_RG8 else 1)
  var image=Image.create_from_data(taille.x,taille.y,false,format,donnees.decompress(octets,FileAccess.COMPRESSION_DEFLATE))
  if reduites:image.generate_mipmaps()
  _images[cle]=ImageTexture.create_from_image(image)
 return _images[cle]

## À appeler quand on a quitté Aden pour rendre la mémoire de la carte graphique.
## Un script reste chargé jusqu'à la fin du jeu : il ne doit garder aucune image ni maillage.
## Les programmes de Programmes restent : ils ne pèsent rien et les refaire coûterait au retour.
static func vider():
 _images.clear()
 _pieces.clear()
 Personnage.vider()

# Maillages du décor : [identifiant, style, nombre de points, nombre d'indices, maillage].
static var _pieces:Array=[]

static func avec_mipmaps(texture:Texture2D)->Texture2D:
 var cle=texture.resource_path
 if not _images.has(cle):_images[cle]=_avec_mipmaps(texture)
 return _images[cle]

static func _avec_mipmaps(texture:Texture2D)->Texture2D:
 if texture.has_mipmaps():return texture
 var image=texture.get_image()
 if image.is_compressed() and image.decompress()!=OK:return texture
 if image.generate_mipmaps()!=OK:return texture
 return ImageTexture.create_from_image(image)

func materiau(code):
 var m=ShaderMaterial.new()
 m.shader=Programmes.obtenir(code)
 return m
## Déplie le décor du port une seule fois. Les retours au port reprennent ces maillages.
static func lire_pieces():
 var f=load(DECORS).port
 var taille=f.decode_u32(0)
 var tab=f.slice(4).decompress(taille,FileAccess.COMPRESSION_DEFLATE)
 var p=0
 while p<tab.size():
  var id=tab.decode_u32(p)
  var style=tab.decode_u32(p+4)
  var n=tab.decode_u32(p+8)
  var indices=tab.decode_u32(p+12)
  p+=16
  # Les quinze anciens secteurs du relief sont remplacés par un seul maillage.
  if id==3 and style==3:
   p+=48*n+4*indices
   continue
  var a=[]
  a.resize(Mesh.ARRAY_MAX)
  a[Mesh.ARRAY_VERTEX]=tab.slice(p,p+n*12).to_vector3_array()
  p+=12*n
  a[Mesh.ARRAY_NORMAL]=tab.slice(p,p+n*12).to_vector3_array()
  p+=12*n
  a[Mesh.ARRAY_COLOR]=tab.slice(p,p+n*16).to_color_array()
  p+=16*n
  a[Mesh.ARRAY_TEX_UV]=tab.slice(p,p+n*8).to_vector2_array()
  p+=8*n
  a[Mesh.ARRAY_INDEX]=tab.slice(p,p+4*indices).to_int32_array()
  p+=4*indices
  if id in [4,43,44,20,21,26,27] or (id in [1,2] and style==2):continue
  if id in [1,2] and style==1:
   var points:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
   var triangles:PackedInt32Array=a[Mesh.ARRAY_INDEX]
   var dedans=PackedInt32Array()
   for j in range(0,indices,3):
    if maxf(points[triangles[j]].z,maxf(points[triangles[j+1]].z,points[triangles[j+2]].z))<=.001:
     dedans.append(triangles[j])
     dedans.append(triangles[j+1])
     dedans.append(triangles[j+2])
   a[Mesh.ARRAY_INDEX]=dedans
  # Bureau de Bardey. Le flacon et le porte-plume sont maintenant une pièce unique.
  # Réserve de Bardey. Dépose des panneaux, des jarres et des poignées du décor initial.
  if id==10 and style==2:
   a[Mesh.ARRAY_INDEX]=a[Mesh.ARRAY_INDEX].slice(0,140*3)
  if id==9 and style==2 and n==6720:
   # Les dix sacs de la réserve sont remplacés par les cols noués.
   var interieur:PackedInt32Array=a[Mesh.ARRAY_INDEX]
   a[Mesh.ARRAY_INDEX]=interieur.slice(0,640*3)+interieur.slice(1600*3)
  if (id==9 and style==2 and n==6720) or (id==72 and style==1):
   # L'ancien tapis de Saïd, fait de rectangles unis, est remplacé par un tissage.
   var pts:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
   var ix_tapis:PackedInt32Array=a[Mesh.ARRAY_INDEX]
   var garde=PackedInt32Array()
   for j in range(0,ix_tapis.size(),3):
    var bas=pts[ix_tapis[j]].min(pts[ix_tapis[j+1]]).min(pts[ix_tapis[j+2]])
    var haut=pts[ix_tapis[j]].max(pts[ix_tapis[j+1]]).max(pts[ix_tapis[j+2]])
    if haut.y<.036 and bas.y>-.01 and bas.x>-7.71 and haut.x<-2.29 and bas.z>-3.74 and haut.z<-.58:continue
    garde.append_array(ix_tapis.slice(j,j+3))
   a[Mesh.ARRAY_INDEX]=garde
  if id==9 and style<2:
   # Deux potences en T sur le comptoir de Saïd, sans plateaux, à côté de la vraie balance.
   var pts_t:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
   var ix_t:PackedInt32Array=a[Mesh.ARRAY_INDEX]
   var garde_t=PackedInt32Array()
   var potences=AABB(Vector3(-7.9,1.095,-5.3),Vector3(5.8,.9,.5))
   for j in range(0,ix_t.size(),3):
    if potences.has_point(pts_t[ix_t[j]]) and potences.has_point(pts_t[ix_t[j+1]]) and potences.has_point(pts_t[ix_t[j+2]]):continue
    garde_t.append_array(ix_t.slice(j,j+3))
   a[Mesh.ARRAY_INDEX]=garde_t
  if id==96 and style==2:
   var reserve_initiale:PackedInt32Array=a[Mesh.ARRAY_INDEX]
   a[Mesh.ARRAY_INDEX]=reserve_initiale.slice(0,2460*3)+reserve_initiale.slice(3126*3,3522*3)+reserve_initiale.slice(4207*3,4487*3)
  if id==10 and style==0:
   a[Mesh.ARRAY_INDEX]=a[Mesh.ARRAY_INDEX].slice(144*3)
  if id==10 and style==1:
   # La pile de trois registres reliés remplace les boîtes planes.
   var livres:PackedInt32Array=a[Mesh.ARRAY_INDEX]
   a[Mesh.ARRAY_INDEX]=livres.slice(0,494*3)+livres.slice(830*3,888*3)+livres.slice(932*3)
  if id==70 and style==2:
   # Les bols et leur contenu suivent la vannerie fine de l’échoppe.
   var bols:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
   for j in bols.size():
    var v=bols[j]
    if v.x> -6.52 and v.x< -5.25 and v.z> -4.66 and v.z< -4.24 and v.y>1.084 and v.y<1.273:
     bols[j].x-=.30 if v.x< -6.115 else (.36 if v.x< -5.66 else .44)
   a[Mesh.ARRAY_VERTEX]=bols
  if id==71 and style==2:
   # Sceau, ombre du flacon et ancienne plume entre la réglure et les accessoires.
   var ecritoire:PackedInt32Array=a[Mesh.ARRAY_INDEX]
   a[Mesh.ARRAY_INDEX]=ecritoire.slice(48*3,734*3)+ecritoire.slice(942*3)
  # Le décor d’origine répartit les rouleaux et les jarres entre quatre lots de murs.
  # Chaque lot finit par neuf jarres ou quatre rouleaux, parfois divisés en deux. La rangée centrale est coupée en deux.
  if id==0 and style in [0,1]:
   var section=([3403,1918,1930,3371] if style==0 else [2171,2182,1670,1544]).find(n)
   if section>=0:
    var debut=([187,192,198,171] if style==0 else [975,1020,764,648])[section]*3
    var fin=([1483,840,846,1467] if style==0 else [1059,1062,806,732])[section]*3
    if indices==fin:
     var ix:PackedInt32Array=a[Mesh.ARRAY_INDEX]
     a[Mesh.ARRAY_INDEX]=ix.slice(0,debut)
  if id in [22,23,24]:
   # Conserver le bois et les tissus du dépliage, puis relayer les six paniers à 20 m.
   var table:PackedInt32Array=a[Mesh.ARRAY_INDEX]
   a[Mesh.ARRAY_INDEX]=table.slice(660*3,1008*3)
  if id==87:
   # Dans le lot de pesée, conserver le carnet, le meuble et la balance.
   # Les 28 triangles de la plume fixe du carnet doublent celle de la main.
   var pesee:PackedInt32Array=a[Mesh.ARRAY_INDEX].slice(7228*3)
   a[Mesh.ARRAY_INDEX]=pesee.slice(0,36*3)+pesee.slice(64*3)
  if id==100:
   # Sous la ceinture, la tunique longue et les sandales restent celles du quai.
   var bas_said:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
   var corps_quai=PackedInt32Array()
   var triangles=a[Mesh.ARRAY_INDEX]
   for j in range(0,triangles.size(),3):
    if minf(bas_said[triangles[j]].y,minf(bas_said[triangles[j+1]].y,bas_said[triangles[j+2]].y))<.785:
     corps_quai.append(triangles[j])
     corps_quai.append(triangles[j+1])
     corps_quai.append(triangles[j+2])
   a[Mesh.ARRAY_INDEX]=corps_quai
  if (id==0 and ((style==1 and n==3932) or style==6)) or id in [25,102,103,106]:
   Amarrage.adapter(a,false,id in [102,106])
  if id==0 and style==1:menuiserie(a)
  var mesh=ArrayMesh.new()
  if id!=88:mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
  _pieces.append([id,style,n,indices,mesh])

## Volets des ruelles et poignées des portes, faits à l'origine de gros pavés unis.
## Les pavés d'un volet se rejoignent et portent leur largeur dans COLOR.a : la matière
## y dessine deux battants à lamelles. Les poignées deviennent de fines barres de fer.
static func menuiserie(a:Array):
 var pts:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
 var normales:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
 var teintes:PackedColorArray=a[Mesh.ARRAY_COLOR]
 var ix:PackedInt32Array=a[Mesh.ARRAY_INDEX]
 var bleu=Color("276063")
 var laiton=Color("d7a24e")
 var volets=[]
 var j=0
 while j+30<=ix.size():
  var c=teintes[ix[j]]
  var est_bleu=c.is_equal_approx(bleu) or c.to_html(false)=="276063"
  if not est_bleu and c.to_html(false)!=laiton.to_html(false):
   j+=3
   continue
  var boite=AABB(pts[ix[j]],Vector3.ZERO)
  for k in range(j,j+30):boite=boite.expand(pts[ix[k]])
  var t=boite.size
  if est_bleu and absf(t.x-.39)<.02 and absf(t.y-.2)<.02 and t.z<1.4:
   volets.append([boite,ix.slice(j,j+30)])
   j+=30
  elif not est_bleu and absf(t.x-.055)<.01 and absf(t.y-.26)<.02 and absf(t.z-.09)<.02:
   var milieu=boite.get_center()
   var faits={}
   for k in range(j,j+30):faits[ix[k]]=true
   for k in faits:
    var v=pts[k]
    pts[k]=Vector3(milieu.x+(v.x-milieu.x)*.42,milieu.y+(v.y-milieu.y)*.72,milieu.z+(v.z-milieu.z)*.8)
    teintes[k]=Color("41362c")
   j+=30
  else:j+=3
 for volet in volets:
  var b:AABB=volet[0]
  var suivant=false
  for autre in volets:
   if absf(autre[0].position.y-b.end.y-.12)<.02 and autre[0].position.distance_to(b.position)<.4:suivant=true
  var faits={}
  for k in volet[1]:faits[k]=true
  for k in faits:
   if absf(normales[k].x)>.8:teintes[k].a=.9*(pts[k].z-b.position.z)/b.size.z
   if suivant and pts[k].y>b.get_center().y:pts[k].y+=.12
 a[Mesh.ARRAY_VERTEX]=pts
 a[Mesh.ARRAY_COLOR]=teintes

var ultra := RenderingServer.get_current_rendering_method()=="forward_plus"
func _ready():
 msaa_avant=get_viewport().msaa_3d
 fps_avant=Engine.max_fps
 echelle_avant=get_viewport().scaling_3d_scale
 Engine.max_fps=30
 murs=load(DECORS).murs
 for enfant in $Reperes.get_children():
  if enfant is Area3D:zones.append(enfant)
 for i in 5:
  var n=Node3D.new()
  add_child(n)
  groupes.append(n)
 for n in fond+fond_loin:add_child(n)
 add_child(arriere_rue)
 poser_chevres()
 var surfaces=[]
 var source_ch="""shader_type spatial;
 render_mode cull_disabled, specular_disabled;
 uniform sampler2D chaux : repeat_enable,filter_linear_mipmap_anisotropic;
 uniform sampler2D chaux_n : repeat_enable,filter_linear_mipmap_anisotropic;
 uniform sampler2D terre : source_color,repeat_enable,filter_linear_mipmap_anisotropic;
 uniform sampler2D bosses : repeat_enable,filter_linear_mipmap_anisotropic;
 uniform sampler2D sable : source_color,repeat_enable,filter_linear_mipmap_anisotropic;
 uniform sampler2D motif : source_color, repeat_enable, filter_linear_mipmap;
 uniform sampler2D atlas : repeat_disable, filter_nearest;
 uniform vec4 grille;
 uniform bool tablier=false;
 varying vec3 point;
 void vertex(){point=VERTEX;}
 void fragment(){
  #ifndef SOL_ADEN
  if(tablier){
   // 44 lames de 243 mm et 7 mm de jour. Décaler le fil à chaque joint.
   float rang=(point.z-10.035)*4.;
   float lame=floor(rang);
   float decal=fract(lame*.38197+lame*lame*.017);
   float travers=fract(rang);
   vec2 fibre=vec2((mod(lame*5.,9.)+.5)/9.+(travers-.5)*.092,point.x*.47+decal);
   vec3 bois=texture(motif,fibre).rgb;
   // motif est déjà linéarisé par Forward+. Patiner dans le même espace dans les deux modes.
   if(!OUTPUT_IS_SRGB)bois=1.055*pow(bois,vec3(1./2.4))-.055;
   bois=max(bois,vec3(0.));
   bois-=max(bois-vec3(.39),vec3(0.))*.57;
   float fil=dot(bois,vec3(.25,.62,.13));
   float bord=abs(point.x);
   float sel=smoothstep(.83,1.62,bord+fil*.31);
   float joint=smoothstep(.38,.49,abs(travers-.5));
   vec3 vieux=mix(bois*vec3(1.74,1.85,2.04),vec3(1.39,1.44,1.47)*fil,.46+.42*sel);
   float rampe=length(max(abs(point.xz-vec2(1.46,21.37))-vec2(.27,.58),vec2(0.)));
   vieux*=1.-.43*(1.-smoothstep(.0,.14,rampe));
   vieux*=.94+.19*decal-.36*joint;
   ALBEDO=OUTPUT_IS_SRGB?vieux:pow(vieux,vec3(1.97));
  }else
  #endif
  {
   ALBEDO=texture(motif,UV).rgb*COLOR.rgb;
   #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
   ALBEDO*=pow(max(COLOR.rgb,vec3(.001)),vec3(.96));
   #endif
  }
  #ifndef SOL_ADEN
  // Dessous du plancher chez Bardey : planches brunes entre les solives, et non un enduit clair
  // qui dessinait des trous blancs dans le plafond.
  if(point.y>3.66 && point.y<4.03 && point.z<-.25 && point.z>-8. && point.x>-.6 && point.x<11.){
   float planche=floor(point.z*5.2);
   float fil=texture(chaux,vec2(point.x*.21+planche*.37,point.z*2.3)).g;
   ALBEDO=vec3(.235,.145,.088)*(.55+.70*fil)*(.88+.24*fract(planche*.618))*(1.-.5*smoothstep(.45,.49,abs(fract(point.z*5.2)-.5)));
  }
  if(point.z< -4.458 && point.z> -4.70 && point.x>3.918 && point.x<4.589 && point.y>.803 && point.y<.929){
   vec2 feuille=point.xz-vec2(point.y>.92?4.0928:3.9194,-4.697);
   float ligne=floor(feuille.y*56.);
   float encre=sin(feuille.x*223.+sin(feuille.x*361.)+ligne*3.)+sin(feuille.x*801.);
   float texte=abs(fract(feuille.y*56.)-.47+.095*encre);
   if(point.y>.927 && ligne>=2. && ligne<11. && feuille.x>.024 && feuille.x<.245+.025*cos(ligne*8.)){
    ALBEDO*=1.-.59*(1.-smoothstep(.035,.145,texte))*smoothstep(-1.5,-.4,encre);
   }
   if(point.y>.927 && abs(feuille.y-.023)<.002 && abs(feuille.x-.15)<.127)ALBEDO*=.44;
   if(point.y>.927 && abs(feuille.x-.052)<.0011)ALBEDO*=vec3(.89,.59,.56);
   if(point.y<.926){
    ALBEDO*=.84+.13*sin(point.y*337.);
    if(point.y>.908 && point.y<.909 && abs(feuille.x-.049)<.0014)ALBEDO*=vec3(.74,.48,.41);
   }
   float rayon=length(feuille-vec2(.232,.193));
   if(rayon<.017 && point.y>.927)ALBEDO=vec3(.49,.073,.029)*(.65+.25*sin(1050.*rayon));
  }
  // Volets des ruelles : deux battants, montants, traverses et lamelles inclinées.
  if(COLOR.a<.95 && point.z> -8.7 && abs(point.x)<17.){
   float large=COLOR.a/.9;
   float milieu=abs(large-.5);
   float haut_volet=point.y-.82;
   float cadre=max(step(milieu,.055),step(.425,milieu));
   cadre=max(cadre,max(step(haut_volet,.085),max(step(1.715,haut_volet),step(abs(haut_volet-.86),.045))));
   float pas=haut_volet*15.6;
   float net=1.-smoothstep(.25,.8,fwidth(pas));
   float lame_volet=fract(pas);
   float relief_volet=mix(.72,mix(1.18,.62,lame_volet)*(1.-.72*smoothstep(.80,.93,lame_volet)),net);
   float fente=1.-.8*step(milieu,.007);
   float peinture=texture(chaux,vec2(point.z*.9,point.y*.23)).g;
   vec3 bois_nu=vec3(.23,.17,.12);
   ALBEDO=mix(ALBEDO,bois_nu,.75*smoothstep(.60,.78,peinture+.10*cadre))*(.72+.5*peinture);
   ALBEDO*=fente*mix(relief_volet,1.04,cadre);
  }
  // Mur du quai vu de la mer : grain de la pierre, coulures de sel, algues au ras de l'eau.
  float recul_quai=max(abs(point.x)-9.,0.);
  recul_quai*=.0052*recul_quai;
  if(point.y<-.03 && point.y>-2.2 && abs(point.z-10.1-recul_quai)<.7 && abs(point.x)>9.){
   vec2 parement=vec2(point.x+point.z*.7,-point.y);
   float grain_mur=texture(chaux,parement*.62).g;
   float coulure=texture(chaux,parement*vec2(.41,.06)+vec2(.3,.1)).g;
   float gris=dot(ALBEDO,vec3(.3,.59,.11));
   ALBEDO=mix(ALBEDO,gris*vec3(1.12,.98,.86),.6)*(.55+.72*grain_mur)*(.74+.44*coulure);
   float algue=1.-smoothstep(-1.12,-.66,point.y+.55*(coulure-.5));
   ALBEDO=mix(ALBEDO,vec3(.17,.20,.13)*(.5+grain_mur),.8*algue);
  }
  // Chants et longerons du ponton : bois gris de sel comme les lames, et non orange vif.
  if(point.z>9.9 && point.z<31.6 && abs(point.x)<1.8 && point.y<.06 && point.y>-.17){
   float sel_bois=dot(ALBEDO,vec3(.3,.59,.11));
   ALBEDO=mix(ALBEDO,sel_bois*vec3(1.07,.98,.86),.78)*(.62+.38*smoothstep(-.4,.0,point.y));
  }
  if(point.z>-.65 && point.z<1.6 && abs(point.x)>14.9 && abs(point.x)<31. && point.y>.018){
   float base=smoothstep(0.,1.02,point.y);
   float usure=texture(motif,point.xy*.33+point.z*.42).r;
   ALBEDO*=mix(vec3(.59,.52,.47),vec3(.96,.945,.94),base)*(.82+.26*usure);
   // Portes et volets bruns : planches inégales, fil du bois, bas blanchi par la poussière et le sel.
   float clarte=dot(ALBEDO,vec3(.3,.6,.1));
   float boiserie=(1.-smoothstep(.17,.24,clarte))*smoothstep(.02,.06,ALBEDO.r-ALBEDO.b)*step(-.42,point.z)*step(point.z,.2);
   if(boiserie>.01){
    float planche=floor(point.x*7.3);
    float cote=abs(fract(point.x*7.3)-.5);
    float sort=fract(sin(planche*12.99)*437.5);
    float fil=texture(chaux,vec2(point.x*2.7+sort,point.y*.16+sort*3.)).g;
    float vieilli=smoothstep(.42,.75,fil+.35*(1.-smoothstep(.1,1.1,point.y))+.12*(sort-.5));
    vec3 planches=ALBEDO*(.62+.35*sort+.75*fil)*(1.-.5*smoothstep(.462,.488,cote));
    planches=mix(planches,vec3(.40,.31,.24)*(.55+.6*fil),.55*vieilli);
    ALBEDO=mix(ALBEDO,planches,boiserie);
   }
   if(point.z<-.28 && point.y<3.65){
    vec2 joints=point.xy*vec2(1.8,4.4);
    joints.x+=.5*mod(floor(joints.y),2.);
    vec2 trait=abs(fract(joints)-.5);
    float marche=smoothstep(.464,.497,max(trait.x,trait.y));
    ALBEDO*=1.-marche*.18*(1.-smoothstep(.53,1.83,point.y+usure*.38));
   }
  }
  // Enduit à la chaux et soubassement des boutiques à hauteur d'œil.
  bool front_quai=abs(point.x)>14.9 && abs(point.x)<62. && point.z<3.5 && point.z>(abs(point.x)>30.9?-22.:-.9);
  if((front_quai || point.z< -7.6 || (point.z< -.5 && (abs(point.x-15.5)<.18 || abs(point.x+16.)<.18))) && point.z> -22.18 && (abs(point.x)<31. || front_quai) && point.y>.001 && point.y<(front_quai?13.:8.)){
   vec3 mur=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
   float paroi=1.-smoothstep(.28,.65,abs(mur.y));
   float proche=1.-smoothstep(11.,20.,distance(CAMERA_POSITION_WORLD,point));
   float blanc=(1.-smoothstep(.13,.3,abs(ALBEDO.r-ALBEDO.g)))*smoothstep(.17,.41,ALBEDO.g)*smoothstep(.04,.21,ALBEDO.b);
   float retour=min(abs(point.x-15.5),abs(point.x+16.));
   float facade=min(abs(point.z+10.55),abs(point.z+8.12));
   float pignon=1.-smoothstep(.06,.18,abs(mur.x)>.62?retour:facade);
   pignon*=smoothstep(.0,1.6,-.5-point.z)*smoothstep(0.,1.,31.-abs(point.x));
   // La rangée du marché est à z = -22, derrière la galerie en bois.
   bool galerie=abs(point.z+22.)<.045 && abs(mur.z)>.84;
   if(galerie){
    pignon=1.;
    proche=1.-smoothstep(16.,30.,distance(CAMERA_POSITION_WORLD,point));
   }
   if(front_quai){
    // Maisons du quai : l'enduit seulement, ni les bois sombres ni les volets verts.
    pignon=smoothstep(.27,.40,dot(ALBEDO,vec3(.3,.6,.1)))*smoothstep(.0,.05,ALBEDO.r-ALBEDO.b);
    proche=1.-smoothstep(18.,34.,distance(CAMERA_POSITION_WORLD,point));
   }
   blanc=max(blanc,.89*pignon);
   if(paroi*proche*blanc>.001){
    vec2 face=vec2(abs(mur.x)>.62?point.z:point.x,-point.y);
    vec2 enduit=face/1.85;
    vec3 eclats=texture(chaux,enduit).rgb;
    float lavis=texture(chaux,face*.155+vec2(.63,.21)).g;
    vec3 relief=texture(chaux_n,enduit).rgb*2.-1.;
    float pied=1.-smoothstep(.09,.85,point.y+.48*(lavis-.53));
    float degrade=clamp(.29+.61*pied+.48*(.57-lavis),.15,1.);
    float echelle=proche*paroi*blanc*max(pignon,smoothstep(0.,.53,-7.6-point.z));
    float valeur=dot(eclats,vec3(.24,.57,.19));
    float grain=clamp(1.+degrade*(valeur-.57)+.18*relief.y-.11*relief.x,.43,1.24);
    vec3 teinte=mix(vec3(1.),vec3(.69,.59,.46),pied);
    ALBEDO*=mix(vec3(1.),grain*teinte,echelle);
    // Enduit abrité du marché, au-dessus du socle en saillie de 13 cm.
    if(galerie && point.y<3.54){
     float rive=point.y-.62;
     float pied_mur=1.-smoothstep(.06,1.25,rive+.95*(lavis-.54)+.52*(valeur-.55));
     float perte=1.-smoothstep(.38,.515,valeur+.42*(lavis-.55)-.07*pied_mur);
     float bord_perte=4.*perte*(1.-perte);
     float axe=point.x< -16.?-22.:(point.x<0.?-10.:(point.x<16.?10.:23.));
     float sous_baie=1.-smoothstep(.45,.72,abs(abs(point.x-axe)-2.773));
     float coulee=sous_baie*(1.-smoothstep(.0,.49,abs(point.y-.945)))*smoothstep(.51,.635,lavis+.26*relief.y);
     vec3 usure=mix(vec3(1.),vec3(.52,.395,.30),perte);
     usure+=vec3(.16,.15,.13)*bord_perte;
     usure*=1.-.31*coulee-.31*exp(-abs(rive)*14.);
     float abri=1.-smoothstep(2.35,3.54,point.y);
     ALBEDO*=mix(vec3(1.),usure,(OUTPUT_IS_SRGB?.36:1.)*abri*(.32+.68*pied_mur)*(1.-smoothstep(12.,20.,distance(CAMERA_POSITION_WORLD,point))));
     // Chaux rompue au raccord du socle et aux angles des baies.
     // Le vieux badigeon reste clair, l’ocre apparaît dans les lacunes.
     float angle_baie=abs(abs(point.x-axe)-2.773);
     float tableau=min(abs(angle_baie-.56),abs(abs(point.x-axe)-.99));
     float frottement=1.-smoothstep(.025,.46,tableau);
     float bande_ocre=smoothstep(.013,.28,rive)*(1.-smoothstep(.32,1.47,rive));
     float aire=.46*lavis+.34*valeur+.20*texture(chaux,face*.373+vec2(.39,.63)).g;
     float rupture=aire-.071*frottement-.056*bande_ocre-.028*sous_baie;
     float nu=1.-smoothstep(.38,.424,rupture);
     float arete=1.-smoothstep(.009,.033,abs(rupture-.424));
     vec3 ocre_mur=mix(vec3(.41,.265,.17),vec3(.77,.57,.395),smoothstep(.32,.63,valeur));
     float bas=1.-smoothstep(1.65,2.79,point.y);
     float poids_ocre=bas*(OUTPUT_IS_SRGB?.56:.89)*(1.-smoothstep(14.,20.,distance(CAMERA_POSITION_WORLD,point)));
     vec3 sous_couche=mix(vec3(1.),ocre_mur,nu)+vec3(.17,.135,.08)*arete;
     float reprise=1.-smoothstep(.88,1.65,point.y+.9*(aire-.5)+.25*(lavis-.5));
     sous_couche*=mix(vec3(1.),vec3(.83,.70,.56),reprise);
     ALBEDO*=mix(vec3(1.),sous_couche,poids_ocre);
    }
    if(abs(point.z+21.87)<.008 && abs(mur.z)>.84 && point.y<.625){
     float ligne=point.y+.31*(lavis-.52)+.13*(valeur-.51);
     float poussiere=1.-smoothstep(.02,.285,ligne);
     float abrasion=smoothstep(.43,.69,valeur+.37*(lavis-.56));
     vec3 socle=mix(vec3(.79,.74,.67),vec3(1.055,1.04,1.02),abrasion);
     socle*=1.-.28*poussiere;
     ALBEDO*=mix(vec3(1.),socle,(OUTPUT_IS_SRGB?.43:1.)*proche);
    }
    if(pignon>.001){
     // Remontées capillaires et chaux détachée à la limite de séchage.
     float pluie=texture(chaux,face*vec2(.7,.087)+vec2(.21,.09)).r;
     float humidite=point.y-.95+1.36*(lavis-.54)+.51*(pluie-.53)+.27*(valeur-.5);
     float sel=1.-smoothstep(.025,.112,abs(humidite));
     float flaque=1.-smoothstep(-.11,.14,humidite);
     float ecaille=1.-smoothstep(.40,.49,.49*valeur+.32*lavis+.19*pluie-.045*flaque);
     vec3 patine=mix(vec3(1.),vec3(.81,.76,.70),flaque);
     patine+=vec3(.19,.175,.15)*sel;
     patine=mix(patine,vec3(.68,.52,.405)*(.97+.31*relief.y),ecaille*.52);
     ALBEDO*=mix(vec3(1.),patine,echelle*pignon*.79);
    }
    if(abs(point.x)<10. && point.z> -8.31 && point.z< -8.03){
     float distance_fen=abs(mod(abs(point.x)-.375,2.35)-1.175);
     float fen=1.-smoothstep(.88,1.1,distance_fen);
     float dessous=exp(-abs(point.y-.93)*6.8);
     ALBEDO*=1.-.49*fen*dessous*proche;
    }
    if(galerie){
     // Coulures sous la corniche, auréoles de chaux et reprises d’enduit.
     float filet=texture(chaux,face*vec2(.94,.092)).r;
     float eau=1.-smoothstep(.0,1.62,7.-point.y+1.48*(filet-.53));
     float corniche=exp(-abs(point.y-7.)*6.5);
     float plaques=smoothstep(.535,.684,.52*lavis+.33*valeur+.15*filet);
     vec3 badigeon=mix(vec3(.88,.855,.83),vec3(1.08,1.07,1.05),plaques);
     badigeon*=1.-.31*corniche-.28*eau;
     ALBEDO*=mix(vec3(1.),badigeon,proche);
    }
    vec3 tangente=abs(mur.x)>.62?vec3(0.,0.,1.):vec3(1.,0.,0.);
    NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*(tangente*relief.x+vec3(0.,relief.y,0.))*.51*echelle);
   }
   // Les pieds des poteaux perdent leur peinture au ras des dés en pierre.
   if(abs(point.z+20.14)<.13 && point.y<3.59 && point.y>.38 && proche>.001 && ALBEDO.g>ALBEDO.r*1.1){
    vec2 bois=vec2(point.x+point.z,point.y);
    float veinage=texture(chaux,bois*vec2(2.25,.215)).g;
    float base=1.-smoothstep(.38,.91,point.y+.75*(veinage-.52));
    float ecaille=smoothstep(.61,.73,veinage+.13*base);
    vec3 fut=ALBEDO*(.85+.63*(veinage-.5)-.24*base);
    fut=mix(fut,vec3(.43,.285,.17)*(OUTPUT_IS_SRGB?1.:.53),.72*ecaille);
    ALBEDO=mix(ALBEDO,fut,proche);
   }
   // Battants de la galerie, lames jointives et peinture délavée.
   if(abs(point.z+21.67)<.012 && abs(mur.z)>.85 && proche>.001){
    float u=point.x*7.;
    float largeur=clamp(fwidth(u),.015,.48);
    float joint=1.-smoothstep(.016,.04+largeur*.46,abs(fract(u)-.5));
    float planche=fract(sin(floor(u+.5)*13.45)*47.17);
    float fibre=texture(chaux,point.xy*vec2(2.14,.19)).r;
    float sel=texture(chaux,point.xy*.76).g;
    float usure=smoothstep(.625,.713,.62*sel+.38*fibre);
    float reprise=fract(floor(point.x*.36+.9)*.547+floor(point.y*.3)*.67);
    vec3 peinture=ALBEDO*(.56+.24*planche+.57*(fibre-.39));
    peinture*=mix(vec3(.65,.73,1.03),vec3(1.68,1.15,.65),reprise);
    peinture=mix(peinture,vec3(.39,.27,.16)*(OUTPUT_IS_SRGB?1.:.54),usure*.74);
    peinture*=1.-.57*joint*(1.-smoothstep(.12,.5,largeur));
    ALBEDO=mix(ALBEDO,peinture,proche);
   }
   // Retombée de la couverture et creux des bois sur les quatre galeries.
   if(point.z< -19.9 && point.y<6. && proche>.001){
    float centre=point.x< -16.?-22.:(point.x<0.?-10.:(point.x<16.?10.:23.));
    float dx=abs(point.x-centre);
    if(dx<4.98){
     float ombre=0.;
     if(point.z< -21.54){
      float abri=smoothstep(1.54,3.58,point.y)*(1.-smoothstep(3.54,3.59,point.y));
      ombre+=.29*abri;
      float baie=abs(dx-2.773);
      float dy=abs(point.y-1.85);
      if(point.y>3.86){
       dy=abs(point.y-4.95);
       baie=min(baie,dx);
      }
      float cadre=max(baie-.71,dy-.9);
      ombre+=.29*(1.-smoothstep(.0,.142,abs(cadre)))*smoothstep(21.73,21.95,-point.z);
      if(abs(point.z+21.605)<.012 && baie<.54 && dy<.73){
       float u=(point.y-(point.y>3.86?4.95:1.85));
       float lame=fract((u-.089)/.062);
       float filtre=1.-smoothstep(.007,.037,fwidth(u));
       ombre+=.37*filtre*smoothstep(.052,.081,u)*(1.-smoothstep(.64,.68,u))*smoothstep(.45,.84,lame);
      }
     }else if(abs(point.z+20.14)<.14 && point.y<3.6){
      ombre+=.23*smoothstep(2.36,3.48,point.y);
      ombre+=.24*(1.-smoothstep(.0,.1,abs(point.y-.62)));
     }
     ALBEDO*=1.-min(ombre,.65)*proche;
    }
   }
  }
  // Vannerie, céramique et étoffes sur les trois étals existants.
  if(point.z< -12.6 && point.z> -15.1 && point.y>.014 && point.y<2.94){
   float xc=point.x-(point.x>10.?20.:(point.x< -11.?-22.:0.));
   float proche=1.-smoothstep(10.,20.,distance(CAMERA_POSITION_WORLD,point));
   if(abs(xc)<3.55 && (proche>.001 || COLOR.a<.9)){
    float y=point.y;
    float usure=texture(chaux,point.xy*.94+point.z*.35).g;
    if(y>.918 && y<1.74 && abs(point.z+14.4)<.273 && COLOR.a>.3){
     float id_pot=round(xc/.74);
     vec2 rayon=vec2(xc-.74*id_pot,point.z+14.4);
     float bord=length(rayon);
     float py=y-.92;
     float phase=fract(.45*id_pot+.16);
     float bande=.146+.069*phase;
     float ocre=smoothstep(.057,.217,py);
     float lit=clamp(.64+.41*dot(normalize(rayon+vec2(.0001)),vec2(-.68,.72)),.37,1.);
     vec3 engobe=mix(vec3(.72,.35,.19),vec3(.135,.351,.36),step(.58,phase));
     float decale=py+.003*sin(xc*70.+phase*15.);
     float filet=1.-smoothstep(.003,.007,abs(abs(decale-bande)-.026));
     float frise=(1.-smoothstep(.002,.006,abs(decale-bande-.012*sin(xc*98.))))*step(.31,phase);
     vec3 ceramique=mix(engobe,vec3(.92,.695,.438),max(filet,frise)*.82);
     ceramique*=lit*(.59+.46*ocre)*(.8+.38*usure+.026*sin(py*302.+usure)*(1.-smoothstep(.003,.009,fwidth(py))));
     if(!OUTPUT_IS_SRGB)ceramique=pow(ceramique,vec3(1.9));
     ALBEDO=mix(ALBEDO,ceramique,.75*proche);
     if(COLOR.a<.65){
      ALBEDO=mix(ALBEDO,ceramique,.62);
      ALBEDO*=.64+.36*smoothstep(.0,.12,py);
     }
    }
    if(COLOR.a>.78 && COLOR.a<.82 && y>.93 && y<1.23){
     vec2 coupe=vec2(y-1.08,point.z+13.59);
     float x=abs(UV.x);
     vec3 coton=COLOR.rgb;
     if(x>.299){
      float tour=length(coupe)*71.-atan(coupe.y,coupe.x+.00001)*.15915;
      coton=mix(coton,vec3(.94,.74,.49),.32)*(.80+.16*sin(6.283*tour));
     }else{
      float lis=abs(x-.253);
      float lien=1.-smoothstep(.004,.006,abs(x-.211));
      float ligne=1.-smoothstep(.002,.005,abs(lis-.009));
      coton=mix(coton,vec3(.88,.67,.43),max(lien,.86*ligne));
     }
     coton*=(.73+.27*smoothstep(.949,1.05,y))*(.89+.23*usure);
     ALBEDO=OUTPUT_IS_SRGB?coton:pow(coton,vec3(1.93));
    }
    if(COLOR.a>.38 && COLOR.a<.42 && point.z> -13.12 && y>1.4){
     // Coton teint, lisières, double bande tissée et losanges du bas.
     float v=UV.y;
     float u=UV.x;
     float largeur=clamp(fwidth(v),.001,.02);
     float lisiere=min(u,.89-u);
     float galon=abs(v-.109);
     float chaine=sin(u*932.)*sin(v*771.);
     float losange=abs(fract(u*13.5)-.5)+abs(v-.109)*14.;
     float brode=1.-smoothstep(.028,.038+largeur*14.,abs(losange-.36));
     float bande=1.-smoothstep(.012,.013+largeur,abs(galon-.054));
     float lis=1.-smoothstep(.003,.004+largeur,abs(lisiere-.015));
     float ourlet=max(bande,max(.75*lis,brode*.92));
     vec3 coton=mix(COLOR.rgb,vec3(.95,.73,.41),ourlet);
     if(v<0.)coton=COLOR.rgb;
     float fibres=.97+.26*(usure-.52)+.07*chaine*(1.-smoothstep(.001,.005,largeur));
     coton*=fibres*(.79+.21*smoothstep(0.,.23,2.63-y));
     if(!OUTPUT_IS_SRGB)coton=pow(coton,vec3(1.94));
     ALBEDO=coton;
    }else if(point.z> -13.85 && (y<.87 || y>1.68)){
     float fil=sin(175.*xc+usure)*cos(151.*y);
     float ride=cos(25.*xc+1.6*usure+sin(y*1.4));
     float ombre_tissu=.78+.21*usure+.16*ride+.055*fil;
     ALBEDO*=mix(1.,ombre_tissu,proche);
    }
    if(y>=.9 && y<.952){
     float x_panier=abs(mod(xc+1.,2.)-1.)-.21;
     float ecart=length(vec2(x_panier,point.z+13.48));
     float sous_rouleau=(1.-smoothstep(.27,.37,abs(mod(xc,2.)-1.)))*(1.-smoothstep(.03,.19,abs(point.z+13.59)));
     ALBEDO*=1.-proche*max(.59*(1.-smoothstep(.14,.257,ecart)),.49*sous_rouleau);
    }
   }
  }
  #endif
  ROUGHNESS=1.;
 }
 float lecture(vec2 p,float h){
  return step(dot(textureLod(atlas,p,0.).rg,vec2(255.,65280.)),h);
 }
 void light(){
  float nl=max(dot(NORMAL,LIGHT),0.);
  if(nl>0.){
   float facteur=ATTENUATION;
   if(LIGHT_IS_DIRECTIONAL){
    vec2 sol=point.xz-point.y*vec2(.93,.61)/.47;
    if(abs(sol.x)<1.76 && sol.y>21.0315 && sol.y<29.54)sol.y-=8.5;
    vec2 p=(sol+grille.xy)*grille.z;
    vec2 taille=vec2(textureSize(atlas,0));
    if(all(greaterThanEqual(p,vec2(0.))) && all(lessThan(p,taille))){
     // Une façade traverse plusieurs hauteurs dans un seul point de la carte : sans cette
     // marge, elle se faisait de l'ombre à elle-même et se couvrait de rayures.
     float debout=1.-abs(dot(NORMAL,(VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz));
     float h=4096.+point.y*2000.+min(110.,15./nl)+95.*debout;
     vec2 e=1./taille;
     vec2 uv=(floor(p)+.5)*e;
     vec2 f=fract(p);
     facteur*=(1.+.18*clamp((0.55-nl)*6.,0.,1.))*mix(mix(lecture(uv,h),lecture(uv+vec2(e.x,0.),h),f.x),mix(lecture(uv+vec2(0.,e.y),h),lecture(uv+e,h),f.x),f.y);
    }
   }
   float lh=clamp(.5+.5*dot(LIGHT,VIEW),0.,1.);
   float fd=2.*lh-.5;
   float nv=max(0.,dot(NORMAL,VIEW));
   float a=1.-nv;
   float b=1.-nl;
   float rough=(1.+fd*a*a*a*a*a)*(1.+fd*b*b*b*b*b);
   DIFFUSE_LIGHT+=LIGHT_COLOR*(nl*rough/PI)*facteur;
  }
 }
 """
 var ch=decor_eclaire(source_ch) if RenderingServer.get_current_rendering_method()=="gl_compatibility" else Programmes.obtenir(source_ch)
 var motifs=[]
 for k in 4:
  motifs.append(avec_mipmaps(load("res://art/ports/aden/t%d.png"%k)))
 for j in 2:
  var w=4096 if j==0 else 1024
  var h=2048 if j==0 else 1024
  var atlas=image_decor("lumiere%d"%j,load(DECORS).lumiere[j],Vector2i(w,h),Image.FORMAT_RG8)
  for k in 4:
   var mat=ShaderMaterial.new()
   mat.shader=ch
   mat.set_shader_parameter("motif",motifs[k])
   mat.set_shader_parameter("atlas",atlas)
   mat.set_shader_parameter("grille",Vector4(64,40,32.,0) if j==0 else Vector4(28,18,32,0))
   mat.set_shader_parameter("chaux",load("res://art/ports/aden/damaged_plaster_Diffuse.jpg"))
   mat.set_shader_parameter("chaux_n",load("res://art/ports/aden/damaged_plaster_nor_gl.jpg"))
   surfaces.append(mat)
 # Un échantillonnage de matière par pixel comme sur le reste du décor.
 # Les niveaux réduits filtrent le grain fin en s'éloignant.
 var contacts=image_decor("contact",load(DECORS).contact,Vector2i(2048,768),Image.FORMAT_R8)
 # Sol 4 central à y = -0,011 m. Sol 5 à z >= 5,09 m.
 # Les reliefs 74, 75 et 78 sont hors des emprises des façades et des étals.
 var source_sol="#define SOL_ADEN\n"+source_ch
 source_sol=source_sol.replace("varying vec3 point;", "varying vec3 point; uniform sampler2D stores : repeat_disable,filter_linear; uniform sampler2D gres : repeat_enable,filter_linear_mipmap_anisotropic; uniform sampler2D appuis_piste : repeat_disable,filter_linear_mipmap; uniform sampler2D contact : repeat_disable, filter_linear;").replace("ROUGHNESS=1.;", """
  vec2 lieu=point.xz;
  float voisin=1.-smoothstep(8.,20.,distance(CAMERA_POSITION_WORLD,point));
  vec2 lit=lieu+vec2(.078*sin(lieu.y*1.1)+.019*sin(lieu.x*1.7),.047*sin(lieu.x*.85));
  vec2 uvp=lit/6.4;
  vec3 pave=texture(gres,uvp).rgb;
  float relief_joint=0.;
  // Le quai s'élargit aux deux bouts : les pavés suivent le bord, sans plage de sable nu.
  float courbe=max(abs(point.x)-9.,0.);
  courbe*=.0052*courbe;
  // Hors du quai, zone vaut zéro. Garder une marge pour le filtrage des joints.
  if(voisin>.001 && point.z>-.25 && point.z<10.25+courbe){
   vec2 pas=vec2(.00153,.00106);
   float cote=texture(gres,uvp+pas).r;
   float revers=texture(gres,uvp-pas).r;
   relief_joint=clamp((cote-revers)*.47,-.22,.19)*voisin;
  }
  float zone=smoothstep(.04,.74,point.z)*(1.-smoothstep(8.7,10.,point.z-courbe));
  vec3 calcaire=mix(vec3(.565,.528,.561),vec3(.803,.674,.576),pave.g);
  ALBEDO=mix(ALBEDO,calcaire*(.47+.78*pave.r),zone*.86);
  vec2 uvombre=(point.xz+vec2(12.,9.))/24.;
  float fonce=texture(stores,uvombre).r*2.6*smoothstep(.0,.38,point.z)*(1.-smoothstep(10.,12.,abs(point.x)));
  vec3 usure=texture(gres,point.zx*.059+vec2(.2,.3)).rgb;
  ALBEDO*=mix(vec3(1.),vec3(.23,.36,.52),fonce);
  ALBEDO*=1.+zone*((usure.b-.53)*.39+(pave.r-.59)*.21);
  // Traces plus claires sur les chemins des deux seuils.
  float sentier=abs(abs(lieu.x+.29*sin(lieu.y*1.65))-4.9+.43*lieu.y);
  float frottement=(1.-smoothstep(.12,1.43,sentier))*(1.-smoothstep(2.,8.,lieu.y));
  ALBEDO=mix(ALBEDO,vec3(.72,.582,.439),zone*frottement*(.13+.14*usure.b));
  float patine=texture(gres,lieu*.039+vec2(.8,.33)).b;
  float eclat=smoothstep(.42,.72,patine+.066*sin(lieu.x*1.3));
  ALBEDO*=1.+zone*(relief_joint+.13*(eclat-.5)-.14*voisin*(1.-smoothstep(.26,.47,pave.r)));
  ALBEDO=mix(ALBEDO,vec3(.57,.414,.32),zone*eclat*.125);
  // Poussière claire dans les creux, basalte et grès autour des seuils.
  if(zone>.001){
   float joint_sec=1.-smoothstep(.23,.49,pave.r);
   float oxyde=smoothstep(.34,.72,pave.g+.14*(patine-.5));
   vec3 patine_pierre=mix(vec3(.74,.78,.86),vec3(.94,.86,.81),oxyde);
   float proche_pierre=zone*voisin;
   if(!OUTPUT_IS_SRGB)patine_pierre*=vec3(.57,.591,.65);
   else patine_pierre=mix(patine_pierre,vec3(1.),.59);
   ALBEDO*=mix(vec3(1.),patine_pierre,zone);
   if(proche_pierre>.001){
    vec2 uv_roche=lieu*.742+lieu.yx*vec2(.094,-.094);
    vec3 sable_fin=texture(sable,uv_roche).rgb;
    float grains=dot(sable_fin,vec3(.3,.6,.1));
    float echelle=OUTPUT_IS_SRGB?.51:.25;
    float fines=clamp((grains-echelle)*.83,-.32,.21);
    ALBEDO*=1.+proche_pierre*(.61*fines-.17*joint_sec+.19*(pave.b-.5));
   }
  }
  // Terre battue du marché. Le sable entre les étals conserve la lumière du port.
  float marche_zone=(1.-smoothstep(-8.1,-7.25,lieu.y))*smoothstep(-24.,-19.,lieu.y)*(1.-smoothstep(26.,34.,abs(lieu.x)));
  if(marche_zone*voisin>.001){
   float poids=marche_zone*voisin;
   vec2 axe=vec2(lieu.x,lieu.y+.24*sin(lieu.x*.70)+.073*sin(lieu.x*2.8));
   float chemin=exp(-.43*pow(abs(axe.y+10.92),2.));
   vec2 local_uv=lieu/2.07;
   vec2 autre=vec2(.8*lieu.y+.6*lieu.x,.8*lieu.x-.6*lieu.y)/2.48;
   vec3 argile=texture(terre,local_uv).rgb;
   vec3 gravier=texture(sable,autre).rgb;
   vec3 grain_sol=texture(bosses,local_uv).rgb*2.-1.;
   float passage=abs(axe.y+10.92);
   float lisiere=smoothstep(.82,2.96,passage+.57*(patine-.5));
   float part=mix(.08,.67,lisiere)*(.62+.47*usure.b);
   float sec=dot(argile,vec3(.33,.52,.15));
   vec3 mineral=mix(argile,gravier,part);
   float occlusion=1.-.27*exp(-abs(lieu.y+8.14)*3.);
   // Empreinte des trois étals et de leurs montants de neuf centimètres.
   float etal=min(abs(lieu.x),min(abs(lieu.x+22.),abs(lieu.x-20.)));
   vec2 coin=max(vec2(etal-3.34,abs(lieu.y+13.56)-.35),vec2(0.));
   vec2 pied=max(abs(vec2(etal-3.8,lieu.y+12.91))-.045,vec2(0.));
   occlusion*=1.-.45*exp(-5.7*length(coin))-.52*exp(-12.*length(pied));
   // Contacts précalculés au même emplacement que les pierres et les amas.
   float creux=texture(appuis_piste,(lieu+vec2(16.,14.))/vec2(32.,6.)).r;
   occlusion*=1.-creux*(OUTPUT_IS_SRGB?.73:.91);
   float pous=(patine-.5)*.26;
   float rigole=abs(axe.y+10.9+pous);
   float cailloux=smoothstep(.7,1.85,rigole+.38*(usure.b-.5));
   mineral=mix(mineral,gravier,.28*cailloux);
   occlusion*=.97+.29*(usure.b-.5)*cailloux+.20*(patine-.5);
   float plinthe=abs(lieu.y+10.55);
   occlusion*=1.-.32*exp(-5.*plinthe)*smoothstep(15.2,15.7,abs(lieu.x));
   float flanc=min(abs(lieu.x+16.),abs(lieu.x-15.5));
   occlusion*=1.-.38*exp(-5.*flanc)*smoothstep(-10.85,-10.53,lieu.y);
   float roue=abs(passage-.74);
   float sillon=exp(-roue*roue*43.)*smoothstep(.51,.76,usure.b);
   float vent=.95+.10*smoothstep(.25,.76,patine)+.036*sin(axe.y*2.6+sin(axe.x*.72));
   vec3 pigment=mineral*vec3(.87,.94,1.05);
   if(!OUTPUT_IS_SRGB)pigment*=vec3(.74,.76,.8);
   ALBEDO=mix(ALBEDO,pigment*(1.32-.26*part),poids*(.51-.12*chemin));
   ALBEDO*=mix(1.,occlusion*vent*(1.-.12*sillon)*clamp(.86+.26*sec+.20*grain_sol.x-.095*grain_sol.y,.56,1.36),poids);
   // Deux traces tassées dont les bords s'effondrent dans le sable.
   float axe_roue=lieu.y+10.94+.123*sin(lieu.x*.42)+.029*sin(lieu.x*2.01);
   float trace=abs(axe_roue)-.72+.082*(patine-.55)+.031*(sec-.46);
   float crete=abs(trace);
   float tasse=1.-smoothstep(.029,.125,crete);
   float bourrelet=1.-smoothstep(.0,.065,abs(crete-.121));
   float empreinte=poids*clamp(.66+.64*(usure.b-.51)+.28*(sec-.56),.16,1.);
   float vent_sable=texture(sable,lieu*.36+vec2(.1,.37)).g;
   float trace_effacee=sin(lieu.x*1.78+.8*sin(lieu.x*2.4)+axe_roue*2.6);
   empreinte*=smoothstep(-.86,.37,trace_effacee*.49+1.62*(vent_sable-(OUTPUT_IS_SRGB?.4:.255))+.31*sin(lieu.x*.85));
   if(!OUTPUT_IS_SRGB)empreinte*=1.48;
   ALBEDO*=1.+empreinte*(.134*bourrelet-.28*tasse);
   vec3 perturbation=vec3(grain_sol.x,0.,-grain_sol.y);
   perturbation.z-=empreinte*sign(axe_roue*trace)*1.55*tasse*smoothstep(.0,.06,crete);

   NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*perturbation*.31*poids);
  }
  float ombre=texture(contact,point.xz/vec2(128.,48.)+.5).r;
  ALBEDO*=1.-ombre*vec3(.88,.97,1.);
  #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
  vec2 relief=vec2(dFdx(pave.r),dFdy(pave.r));
  NORMAL=normalize(NORMAL+vec3(-relief.x,relief.y,0.)*.72*zone);
  ROUGHNESS=.75+.21*pave.r;
  #else
  ROUGHNESS=1.;
  #endif
 """)
 var sol_mat=Programmes.obtenir(source_sol)
 # Les grands sols plats occupent près de la moitié de l'image : lumière calculée d'avance.
 var sol_plat=sol_eclaire(source_sol) if RenderingServer.get_current_rendering_method()=="gl_compatibility" else null
 var sols=[]
 for donnees_sol in load(DECORS).sols:
  if sols.size()==2:
   var bois_ponton=surfaces[3].duplicate()
   bois_ponton.set_shader_parameter("tablier",true)
   bois_ponton.set_shader_parameter("motif",load("res://art/ports/aden/weathered_planks_diff_1k.jpg"))
   sols.append(bois_ponton)
   continue
  var image=image_decor("sol%d"%sols.size(),donnees_sol,Vector2i(512,512),Image.FORMAT_L8,true)
  var sol=surfaces[3].duplicate()
  if sols.size()<2:
   sol.shader=sol_mat
   sol.set_shader_parameter("terre",load("res://art/ports/aden/dirt_floor_Diffuse.jpg"))
   sol.set_shader_parameter("bosses",load("res://art/ports/aden/dirt_floor_nor_gl.jpg"))
   sol.set_shader_parameter("sable",load("res://art/ports/aden/gravelly_sand_Diffuse.jpg"))
   sol.set_shader_parameter("stores",load("res://art/ports/aden/sol.res"))
   sol.set_shader_parameter("gres",load("res://art/ports/aden/dalles.webp"))
   sol.set_shader_parameter("contact",contacts)
   sol.set_shader_parameter("appuis_piste",load("res://art/ports/aden/contact_piste.res"))
   sol.set_shader_parameter("atlas",surfaces[3].get_shader_parameter("atlas"))
   sol.set_shader_parameter("grille",surfaces[3].get_shader_parameter("grille"))
  sol.set_shader_parameter("motif",image)
  sols.append(sol)
  if sol_plat and sols.size()<=2:
   var plat=sol.duplicate()
   plat.shader=sol_plat
   plat.set_shader_parameter("gres",load("res://art/ports/aden/dalles_relief.res"))
   plat.set_shader_parameter("gres_doux",load("res://art/ports/aden/dalles_relief.res"))
   plat.set_shader_parameter("jour_sol",load("res://art/ports/aden/jour_sol.res"))
   sol.set_meta("plat",plat)
 # Shamsan. UV.x contient l’ensoleillement et UV.y l’ouverture du ciel
 # calculés sur le relief. La roche est projetée sur les trois axes avec le même atlas.
 var roche=materiau("""shader_type spatial;
 render_mode unshaded,cull_disabled,fog_disabled;
 uniform sampler2D lave:filter_linear_mipmap,repeat_enable;
 varying vec2 uvp;
 varying float cote;
 varying vec3 voile_air;
 varying vec3 relief_local;
 varying vec3 poids_faces;
 void vertex(){
  relief_local=VERTEX*.069;
  poids_faces=NORMAL*NORMAL;
  uvp=vec2(atan(VERTEX.x,-VERTEX.z)*5.2+.004*VERTEX.y,.024*VERTEX.y+.008*length(VERTEX.xz));
  cote=dot(NORMAL,normalize(vec3(.88,.37,.07)));
  // Trois plans continus. Le creux des vallées garde plus de poussière.
  float d=distance(CAMERA_POSITION_WORLD,VERTEX);
  float val=1.-smoothstep(8.,61.,VERTEX.y);
  voile_air=vec3(smoothstep(62.,149.,d),smoothstep(133.,227.,d),smoothstep(215.,321.,d));
  voile_air.x*=.54+.46*val;
 }
 void fragment(){
  float strate=texture(lave,uvp).r-.5;
  vec3 uv=relief_local;
  float faille=dot(poids_faces,vec3(texture(lave,uv.zy).r,texture(lave,uv.xz).r,texture(lave,uv.xy).r))-.5;
  float jour=smoothstep(-.37,.88,cote+strate*.44+faille*.69);
  float soleil=UV.x;
  float ouverture=UV.y;
  float grain=clamp(.94+strate*.75+faille*1.14,.55,1.44);
  vec3 pierre=mix(vec3(.125,.086,.132),vec3(.387,.214,.165),jour)*grain;
  pierre*=mix(.62,1.15,ouverture)*mix(vec3(.82,.85,.99),vec3(1.22,1.12,1.),soleil);
  pierre+=soleil*jour*jour*vec3(.076,.035,.019);
  vec3 base=mix(pierre,vec3(.86,.653,.523),.16+.24*voile_air.x);
  vec3 fond=mix(base,vec3(.724,.67,.691),.43*voile_air.y);
  ALBEDO=mix(fond,vec3(.82,.731,.75),.46*voile_air.z);
  #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
  ALBEDO=pow(ALBEDO,vec3(1.97));
  #endif
 }
 """)
 var basalte=image_decor("basalte",load(DECORS).basalte,Vector2i(512,512),Image.FORMAT_L8,true)
 roche.set_shader_parameter("lave",basalte)
 cargaison.pont=Navire.greer(groupes[4],load("res://art/ports/aden/sambouk.glb"),
  preload("res://art/ports/aden/sambouk.gdshader"),
  {"fibres":load("res://art/ports/aden/t2.png"),"ombre":load("res://art/ports/aden/ombre_sambouk.png")},
  {"Toile":1,"Flamme":2,"Mat":3,"Pont":4},ultra,25.)
 # Éclats de lave sur le remblai. Même atlas que les montagnes, projeté
 # à l’échelle des blocs pour ne pas étirer le grain en bord de quai.
 var eboulis=materiau("""shader_type spatial;
 render_mode unshaded,cull_disabled;
 uniform sampler2D lave:filter_linear_mipmap,repeat_enable;
 varying vec3 ton;
 varying vec2 grain;
 void vertex(){
  grain=vec2(VERTEX.z*.21+VERTEX.x*.124,VERTEX.y*.24+VERTEX.x*.071);
  ton=COLOR.rgb*(.58+.63*abs(dot(NORMAL,normalize(vec3(.93,.47,.61)))))*(.68+.35*smoothstep(-.17,.56,VERTEX.y));
 }
 void fragment(){
  float g=texture(lave,grain).r;
  ALBEDO=ton*clamp(.015+1.68*g,.22,1.29)+vec3(.049,.029,.039);
 }""")
 eboulis.set_shader_parameter("lave",basalte)
 var terrasses=materiau("""shader_type spatial;
 render_mode unshaded,cull_disabled;
 varying vec3 ton;
 varying vec3 tour;
 uniform sampler2D pierre_tour:filter_linear_mipmap,repeat_enable;
 void vertex(){
  tour=vec3(0.);
  ton=COLOR.rgb*vec3(.94,.86,.86);
  // Les deux tours à créneaux prennent la lumière à l'ouest.
  if((VERTEX.y>16.8 && VERTEX.z< -94.) || (VERTEX.y>10.6 && abs(VERTEX.x+77.)<3. && abs(VERTEX.z+48.32)<2.6)){
   float pied=VERTEX.z< -94.?16.85:10.63;
   float jour=max(dot(NORMAL,normalize(vec3(.93,.38,-.17))),0.);
   ton*=mix(vec3(.67,.65,.73),vec3(1.2,1.12,.99),jour);
   tour=vec3(abs(NORMAL.x)>.65?VERTEX.z:VERTEX.x,VERTEX.y-pied,1.);
   ton*=.61+.39*smoothstep(0.,2.,VERTEX.y-pied);
  }
 }
 void fragment(){
  ALBEDO=ton;
  if(tour.z>.99){
   float eclat=texture(pierre_tour,tour.xy*.19).r;
   vec2 taille=tour.xy*vec2(1.32,3.1);
   taille.x+=.5*mod(floor(taille.y),2.);
   vec2 joint=abs(fract(taille)-.5);
   float ligne=smoothstep(.43,.5,max(joint.x,joint.y));
   float usure=1.-smoothstep(.4,4.3,tour.y+1.25*eclat);
   float proche=1.-smoothstep(.4,1.35,fwidth(taille.y));
   ALBEDO*=1.+(eclat-.48)*.46-usure*(.22+.27*ligne*proche);
  }
 }
 """)
 terrasses.set_shader_parameter("pierre_tour",basalte)
 # Les détails de proximité sont éclairés en fonction des normales.
 # Un seul matériau et une seule surface par personnage actif.
 var portrait=materiau("""shader_type spatial;
 render_mode unshaded,cull_disabled;
 varying vec3 teinte;
 void vertex(){
  vec3 n=normalize(mat3(MODEL_MATRIX)*NORMAL);
  float soleil=max(0.,dot(n,normalize(vec3(.93,.47,.61))));
  float ciel=clamp(n.y*.5+.5,0.,1.);
  teinte=COLOR.rgb*(vec3(.59,.54,.52)+vec3(.26,.26,.27)*ciel+vec3(.34,.27,.19)*soleil);
 }
 void fragment(){ ALBEDO=teinte; }
 """)
 # Lumière rasante des baies sur les travailleurs et la balance.
 # Calcul par sommet réservé aux deux maillages de l’entrepôt.
 var atelier=portrait.shader.code
 atelier=atelier.replace("teinte=COLOR.rgb", """
  vec3 ici=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
  float contre=max(0.,dot(n,normalize(vec3(.71,.49,-.85))));
  float voile=smoothstep(.04,1.37,ici.y);
  vec3 fenetre=vec3(.56,.55,.63)+vec3(.23,.21,.16)*voile;
  fenetre+=vec3(.51,.40,.23)*contre;
  fenetre+=vec3(.18,.11,.05)*soleil+vec3(.19,.18,.155)*smoothstep(5.7,6.6,ici.x);
  teinte=fenetre*COLOR.rgb""")
 travail=materiau(atelier.replace("void vertex(){","""
 uniform float geste;
 void vertex(){
  if(UV.x>.5 && UV.x<1.5){
   float part=smoothstep(.155,.275,VERTEX.z);
   VERTEX.x+=part*(.027*sin(geste*1.71)+.007*sin(geste*19.));
   VERTEX.z+=part*.005*cos(geste*17.);
  }else if(UV.x>1.5){
   float t=geste*(UV.x==2.?2.11:2.57)+VERTEX.x;
   VERTEX.y+=smoothstep(.02,.25,VERTEX.z+.21)*(.012+.012*sin(t));
   VERTEX.x+=.014*sin(t*1.46);
  }
 """))
 # Le comptoir et l'agent partagent une lumière de fin de journée.
 var agence=materiau("""shader_type spatial;
 render_mode unshaded,cull_disabled;
 uniform sampler2D fibre : repeat_enable, filter_linear_mipmap;
 varying vec3 base;
 varying vec2 grain;
 uniform bool port=false;
 varying vec3 local_quai;
 uniform vec4 replique=vec4(0.);
 mat2 rotation2(float a){return mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));}
 varying float texture_force;
 void vertex(){
  local_quai=VERTEX;
  if(port){
   float milieu=smoothstep(.174,.255,abs(VERTEX.x))*smoothstep(1.165,1.39,VERTEX.y);
   VERTEX.x-=sign(VERTEX.x)*milieu*.028;
   VERTEX.y-=milieu*.027;
  }
  if(UV.x>7.5){
   vec3 coude=vec3(-.394,1.17,.083);
   vec3 bras=VERTEX-coude;
   mat2 leve=rotation2(-replique.z);
   mat2 tend=rotation2(replique.w);
   bras.yz=leve*bras.yz;
   bras.xz=tend*bras.xz;
   VERTEX=coude+bras;
   NORMAL.yz=leve*NORMAL.yz;
   NORMAL.xz=tend*NORMAL.xz;
  }else if(UV.x>6.5){
   float a=.042*sin(TIME*1.38)+.034*sin(TIME*.75)+replique.y;
   vec3 cou=vec3(0.,1.49,.031);
   vec3 tete=VERTEX-cou;
   tete.yz=rotation2(replique.x)*tete.yz;
   tete.xz=rotation2(a)*tete.xz;
   NORMAL.yz=rotation2(replique.x)*NORMAL.yz;
   NORMAL.xz=rotation2(a)*NORMAL.xz;
   VERTEX=cou+tete;
  }
  vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
  vec3 n=normalize(mat3(MODEL_MATRIX)*NORMAL);
  float key=max(0.,dot(n,normalize(vec3(.86,.62,.37))));
  float ciel=max(0.,dot(n,normalize(vec3(-.47,.81,.26))));
  float rebond=max(0.,dot(n,normalize(vec3(-.08,.19,-.96))));
  float patine=.72+.28*smoothstep(.03,1.45,p.y);
  vec3 jour=vec3(.49,.48,.51)+vec3(.63,.48,.29)*key+vec3(.27,.29,.31)*ciel+vec3(.19,.124,.065)*rebond;
  if(UV.x>5.5)jour+=vec3(.22,.196,.156);
  float rive=smoothstep(0.,1.8,5.-abs(abs(p.x)-5.));
  float profondeur=mix(.78,1.,smoothstep(-7.6,-4.,p.z));
  base=COLOR.rgb*jour*patine*profondeur*(.76+.24*rive);
  if(UV.x>5.5)base*=1.09;
  bool toile=UV.x>1.5 && UV.x<2.5;
  grain=vec2(p.x+p.z*.68,p.y+p.z*.57)*vec2(.84,2.41);
  texture_force=.68;
  if(toile){
   grain*=vec2(4.,1.5);
   texture_force=1.32;
  }
  if(UV.x>4.5 && UV.x<5.5)base=COLOR.rgb*1.13;
  if(UV.x>4.5)texture_force=0.;
 }
 void fragment(){
  float fil=texture(fibre,grain).r;
  ALBEDO=base*clamp(1.+texture_force*(fil-.85),.63,1.22);
  if(port){
   vec3 q=local_quai;
   float ombre=smoothstep(.04,.31,q.y)*(1.-.49*smoothstep(1.33,1.53,q.y));
   float volume=abs(q.x);
   float epaule=smoothstep(.164,.27,volume)*(1.-smoothstep(.306,.396,volume));
   float manche=epaule*smoothstep(.918,1.22,q.y);
   float coude=1.-smoothstep(.03,.2,abs(q.y-1.071));
   float pli=sin(99.*q.y+4.*sin(24.*q.z)+13.*q.x);
   ALBEDO*=1.-.22*manche+.107*manche*pli-.12*epaule*coude;
   float a=atan(q.z,q.x);
   float plisse=cos(a*20.+3.*sin(4.*q.y+2.*a));
   ALBEDO*=.61+.28*ombre+.23*(fil-.80)+.054*plisse;
   if(q.y>1.0 && q.y<1.46 && q.z>.02 && ALBEDO.b>1.25*ALBEDO.r){
    float arabesque=abs(sin(q.x*112.+2.*cos(q.y*93.))*sin(q.y*80.+2.*cos(q.x*96.)));
    ALBEDO=mix(ALBEDO,vec3(.74,.489,.23),smoothstep(.72,.93,arabesque)*.75);
   }
  }
 }
 """)
 agence.set_shader_parameter("fibre",motifs[1])
 var tenture=materiau("""shader_type spatial;
 render_mode unshaded,cull_disabled;
 uniform sampler2D tissage : source_color,repeat_disable,filter_linear_mipmap;
 varying vec2 uv_tissu;
 varying vec2 sol;
 void vertex(){
  bool carte=VERTEX.y>.5;
  sol=VERTEX.xz;
  uv_tissu=carte ? vec2(.5+(VERTEX.x-5.)*.534/1.745,.792-(VERTEX.y-1.58)*.351/1.36)
                 : vec2(.5+(VERTEX.x-5.)/5.41,.293+(VERTEX.z+2.16)*.579/3.14);
 }
 void fragment(){
  vec3 c=texture(tissage,uv_tissu).rgb;
  if(uv_tissu.y<.59){
   // Usure de la laine dans le passage, entre la porte et le bureau.
   float passage=sol.x-5.+.13*sin(3.1*sol.y);
   float marche=1.-smoothstep(.14,1.39,abs(passage));
   float fil=sin(sol.y*291.+.65*sin(17.*sol.x));
   float laine=sin(21.*sol.x+8.*sol.y)*sin(34.*sol.y+fil);
   float voile=.41+.18*marche+.034*laine;
   float valeur=dot(c,vec3(.32,.54,.14));
   c=mix(c,vec3(1.07,.98,.89)*valeur,voile);
   c*=.82+.044*fil*(1.-smoothstep(.002,.009,fwidth(sol.y)));
   float fenetre=sol.x*.86-sol.y;
   float jour=smoothstep(5.75,5.84,fenetre)*(1.-smoothstep(7.42,7.53,fenetre));
   jour*=smoothstep(.02,.16,fract(3.2*sol.y+sol.x*.64));
   float ombre=smoothstep(-3.89,-2.47,sol.y);
   c*=vec3(.58,.52,.52)+vec3(.25,.23,.22)*ombre+vec3(.50,.38,.15)*jour;
  }else{c*=vec3(.88,.78,.68);}
  ALBEDO=c;
 }
 """)
 tenture.set_shader_parameter("tissage",load("res://art/ports/aden/etoffe.png"))
 # Tapis de Saïd : même laine, fond bleu nuit au lieu du rouge.
 var tapis_said=Objet.forme(PlaneMesh.new(),ShaderMaterial.new(),"TapisSaid")
 tapis_said.mesh.size=Vector2(5.4,3.14)
 tapis_said.position=Vector3(-5.,.025,-2.16)
 tapis_said.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 tapis_said.material_override=materiau(tenture.shader.code.replace("sol=VERTEX.xz;","sol=VERTEX.xz+vec2(5.,-2.16);")
  .replace("vec2(.5+(VERTEX.x-5.)/5.41,.293+(VERTEX.z+2.16)*.579/3.14)","vec2(.5+VERTEX.x/5.41,.293+VERTEX.z*.579/3.14)")
  .replace("vec3 c=texture(tissage,uv_tissu).rgb;","""vec3 c=texture(tissage,uv_tissu).rgb;
  float rouge=smoothstep(.06,.24,c.r-c.g);
  float sombre=1.-smoothstep(.10,.30,dot(c,vec3(.3,.6,.1)));
  c=mix(c,vec3(.17,.23,.36)*(.45+1.9*c.r),rouge);
  c=mix(c,vec3(.52,.15,.10)*(.7+1.6*c.g),sombre*(1.-rouge));"""))
 tapis_said.material_override.set_shader_parameter("tissage",tenture.get_shader_parameter("tissage"))
 fond[0].add_child(tapis_said)
 var massif=Objet.forme(load("res://art/ports/aden/shamsan.res"))
 massif.material_override=roche
 massif.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 groupes[3].add_child(massif)
 var exemplaires={}
 if _pieces.is_empty():lire_pieces()
 for piece in _pieces:
  var id:int=piece[0]
  var style:int=piece[1]
  var n:int=piece[2]
  var mesh:ArrayMesh=piece[4]
  if id in [22,23,24]:
   # Un seul maillage de loin par étal, poteries, rouleaux, paniers et tentures réunis.
   Etal.installer(arriere_rue,
    [load("res://art/ports/aden/etal_loin22.res"),load("res://art/ports/aden/etal_loin23.res"),load("res://art/ports/aden/etal_loin24.res")][id-22],
    [load("res://art/ports/aden/tenture22.res"),load("res://art/ports/aden/tenture23.res"),load("res://art/ports/aden/tenture24.res")][id-22],
    AABB(Vector3([-22.,20.,0.][id-22]-3.4,.9,-14.7),Vector3(6.8,1.93,2.08)),
    surfaces[style],20.,.77)
  var m=sols[style-4] if style>=4 else surfaces[style+4*int(id==4)]
  if style in [4,5] and m.has_meta("plat") and mesh.get_aabb().size.y<.02 and absf(mesh.get_aabb().position.y)<.05:m=m.get_meta("plat")
  var el=Objet.forme(mesh if id!=88 else null,m)
  el.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  if (id==3 or id==45) and mesh.get_aabb().position.z>55.:el.position=MOUILLAGE_VAPEUR
  if id==45 or (id>=50 and id<=54):
   if id==52:el.position=Vector3(-3,0,-3)
   if id==53:el.position=Vector3(-12,0,-15)
   groupes[3].add_child(el)
  elif id>=60 and id<=67:
   el.visibility_range_end=20.
   el.visibility_range_end_margin=.45
   groupes[3].add_child(el)
  elif id==58:
   el.material_override=terrasses
   groupes[3].add_child(el)
  elif id==57:
   el.material_override=terrasses
   groupes[3].add_child(el)
  elif id==46:
   capitaine=el
   habiller_capitaine()
   add_child(el)
  elif id in [74,75,76,77,78]:
   if style==3:el.material_override=eboulis
   if id in [76,77]:el.visibility_range_end=24.
   groupes[3].add_child(el)
  elif id==106:
   # Même centre de visibilité pour les deux maillages du ponton.
   el.name="AmarresLointaines"
   el.custom_aabb=get_node("Chanvre").custom_aabb
   el.material_override=get_node("Chanvre").material_override
   el.visibility_range_begin=15.
   el.visibility_range_end=40.
   add_child(el)
  elif id==102:
   el.name="Chanvre"
   el.custom_aabb=AABB(Vector3(-1.65,-.05,10.2),Vector3(3.3,.95,18.98))
   el.material_override=materiau("""shader_type spatial;
   render_mode unshaded,cull_disabled;
   varying vec3 chanvre;
   void vertex(){
    vec3 n=normalize(NORMAL);
    float soleil=dot(n,normalize(vec3(.93,.47,.61)));
    float contact=smoothstep(.007,.046,VERTEX.y);
    chanvre=COLOR.rgb*(vec3(.45,.42,.39)+vec3(.64,.57,.42)*max(0.,soleil)+.23*n.y)*(.65+.35*contact);
   }
   void fragment(){
    float phase=UV.x*3.-UV.y*15.;
    float t=6.283185*phase;
    float contraste=1.-smoothstep(.15,.61,fwidth(phase));
    float fibres=1.-smoothstep(.12,.49,fwidth(phase)*6.);
    float toron=cos(t)+.38*sin(t*2.);
    ALBEDO=chanvre*(1.+.224*toron*contraste+.079*sin(t*6.+sin(t))*fibres);
   }
   """)
   el.visibility_range_end=15.
   add_child(el)
  elif id==104:
   el.name="Parement"
   var pierre=materiau("""shader_type spatial;
   render_mode unshaded,cull_disabled;
   uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
   varying vec2 mur;
   void vertex(){mur=VERTEX.xy;}
   void fragment(){
    float stries=texture(grain,mur*vec2(.58,.87)).r;
    float fissures=texture(grain,mur*vec2(2.6,2.25)+vec2(.2,.4)).r;
    float eau=smoothstep(.68,1.24,-mur.y+.3*(stries-.48));
    float depot=smoothstep(.36,.74,stries)*smoothstep(.08,.39,-mur.y);
    float sel=smoothstep(.61,.73,fissures)*.13;
    float ton=clamp(1.+(stries-.45)*.48+(fissures-.48)*.39-.32*depot+sel,.57,1.27);
    ALBEDO=COLOR.rgb*vec3(.98,.91,.87)*ton*mix(vec3(1.),vec3(.36,.49,.53),eau);
   }
   """)
   pierre.set_shader_parameter("grain",basalte)
   el.material_override=pierre
   el.visibility_range_end=35.
   add_child(el)
  elif id in [103,105]:
   el.name="Cercles" if id==103 else "Anneaux"
   el.material_override=portrait
   el.visibility_range_end=20.
   add_child(el)
  elif id==101:
   el.name="OmbreQuai"
   el.material_override=materiau("""shader_type spatial;
   render_mode unshaded, cull_disabled, depth_draw_never;
   varying float densite;
   void vertex(){densite=mix(.59,.31,smoothstep(0.,4.6,length(VERTEX.xz)));}
   void fragment(){ALBEDO=vec3(.16,.09,.07); ALPHA=densite;}
   """)
   el.visibility_range_end=20.
   personnages["said_quai"].add_child(el)
  elif id==100:
   el.name="Proche"
   el.material_override=agence.duplicate()
   el.material_override.set_shader_parameter("port",true)
   personnages["said_quai"].add_child(el)
  elif id in [99,97]:
   var lieu="said" if id==99 else "bardey"
   var habit=agence.duplicate()
   habit.set_shader_parameter("replique",Vector4.ZERO)
   marchands[lieu]=habit
   preload("res://art/ports/aden/assis.gd").new().installer(el, id==99, habit)
   el.material_override=habit
   el.position=$Reperes.get_node("marchand_"+lieu).position
   el.name="SaidAssis" if id==99 else "BardeyAssis"
   if id==99:marchand_said=el
   fond[0 if id==99 else 1].add_child(el)
  elif id in [96,98]:
   el.material_override=tenture if id==98 else agence
   fond[1].add_child(el)
  elif id in [70,71]:
   fond[id-70].add_child(el)
  elif id in [72,73]:
   # L'ancienne boutique vide aux panneaux verts, remplacée par une image de la vraie.
   el.free()
   BoutiqueLoin.installer(fond_loin[id-72],id-72)
  elif id>=90 and id<=95:
   silhouettes[id]=mesh
   el.free()
  elif id>=80 and id<=86:
   exemplaires[id]=el
  elif id>=87 and id<=89:
   var nom=["rimbaud_entrepot","trieuses","said_quai"][id-87]
   var ancre=$Reperes.get_node("pnj_"+nom)
   var acteur=Node3D.new()
   acteur.name=nom
   acteur.visible=nom=="trieuses"
   ancre.add_child(acteur)
   personnages[nom]=acteur
   if id==89:el.name="Lointain"
   el.material_override=travail if id<89 else portrait
   el.visibility_range_end=20. if id!=89 else 36.
   acteur.add_child(el)
   if id==88:
    # Le nœud de visibilité reste le parent des trieuses. Les sacs sont dans la réserve.
    var duo=Objet.scene(load("res://art/ports/aden/trieuses.scn"))
    el.add_child(duo)
    for figure in duo.find_children("*","MeshInstance3D",true,false):
     figure.visibility_range_end=20.
     figure.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
     var mat_tri=ShaderMaterial.new()
     mat_tri.shader=preload("res://art/ports/aden/tri.gdshader")
     mat_tri.set_shader_parameter("phase",.2 if figure.name.begins_with("Indigo") else 2.6)
     mat_tri.set_shader_parameter("fibre",load("res://art/ports/aden/t2.png"))
     figure.material_override=mat_tri
     Objet.alleger_au_loin(figure,8.,.2)
   if id==87:
    Personnage.rimbaud(el,true)
  elif id>=30:
   var cle=NOMS[id%10]
   if not personnages.has(cle):
    var corps=Node3D.new()
    personnages[cle]=corps
    $Reperes.get_node("pnj_"+cle).add_child(corps)
    corps.hide()
   el.name="Proche" if id>=40 else "Lointain"
   if id>=40:el.material_override=portrait
   personnages[cle].add_child(el)
   if id==41:
    el.mesh=null
    Personnage.righas(el)
   if id==40:
    el.mesh=null
    Personnage.rimbaud(el)
  elif id==27:
   el.visibility_range_begin=20.
   add_child(el)
  elif id>=20:
   el.visibility_range_end=20.
   el.visibility_range_end_margin=0. if id==26 else 1.
   if id in [22,23,24]:
    # Conserver la table sous les marchandises lointaines.
    el.visibility_range_end=0.
    arriere_rue.add_child(el)
   else:add_child(el)
  elif id==9 and style==0:el.free() # Anciennes poteries de Saïd
  elif id>8:fond[id-9].add_child(el)
  elif id==0 and mesh.get_aabb().end.z< -9.:
   arriere_rue.add_child(el)
  else:groupes[id].add_child(el)
 amarrage.installer(self,groupes[4])
 var chanvre=surfaces[2].duplicate()
 chanvre.set_shader_parameter("motif",load("res://art/ports/aden/fil.res"))
 var jute=Objet.forme(load("res://art/ports/aden/jute.res"),chanvre,"ReserveJute")
 jute.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 fond[0].add_child(jute)
 preload("res://art/ports/aden/atelier.gd").new().installer(fond[0],load("res://art/ports/aden/echoppe_aden.scn"),"echoppe")
 preload("res://art/ports/aden/atelier.gd").new().installer(fond[1],load("res://art/ports/aden/maison_aden.scn"),"maison")
 # Les deux verreries partagent le même maillage sur les pieds existants.
 var verrerie=Objet.forme(load("res://art/ports/aden/lampes_bardey.res"))
 var opaline=ShaderMaterial.new()
 opaline.shader=preload("res://art/ports/aden/lampe.gdshader")
 verrerie.material_override=opaline
 verrerie.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 fond[1].add_child(verrerie)
 var reserve=Objet.scene(load("res://art/ports/aden/reserve.glb"))
 fond[1].add_child(reserve)
 var bois=ShaderMaterial.new()
 bois.shader=preload("res://art/ports/aden/reserve.gdshader")
 bois.set_shader_parameter("toile",load("res://art/ports/aden/dalles.webp"))
 for stock in reserve.find_children("*","MeshInstance3D",true,false):
  stock.material_override=bois
  stock.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  stock.visibility_range_end=20.
  Objet.alleger_au_loin(stock,7.,.16)
 groupes[4].add_child(cargaison)
 said_debout=Personnage.said_au_quai(personnages["said_quai"].get_node("Proche"),marchand_said.get_child(0))
 cargaison.installer(exemplaires,personnages,portrait)
 demarche_arthur.installer(personnages["rimbaud"].get_node("Proche").get_child(0))
 # Soubassement et chaînage des deux retours de façade du marché.
 for relief in [load("res://art/ports/aden/angle0.res"),load("res://art/ports/aden/angle1.res")]:
  var angle_mur=Objet.forme(relief)
  angle_mur.material_override=surfaces[0]
  angle_mur.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  angle_mur.visibility_range_end=27.
  arriere_rue.add_child(angle_mur)
 # Les petits reliefs de la piste reposent sur le plan du sol à -11 mm.
 var piste=Objet.forme(load("res://art/ports/aden/terre_marche.res"))
 var sable_mat=ShaderMaterial.new()
 sable_mat.shader=Programmes.obtenir("""shader_type spatial;
 render_mode cull_disabled,unshaded;
 void vertex(){
  float d=distance(CAMERA_POSITION_WORLD,VERTEX);
  VERTEX.y-=.038*smoothstep(10.,19.8,d);
 }
 void fragment(){
  vec3 c=COLOR.rgb*vec3(.88,.84,.81);
  if(!OUTPUT_IS_SRGB)c=pow(c,vec3(2.2));
  ALBEDO=c;
 }
 """)
 piste.material_override=sable_mat
 piste.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 piste.visibility_range_end=35.
 arriere_rue.add_child(piste)
 # Le mur arrière des deux commerces est plein. Conserver les bornes
 # des lots bas pour les masquer seulement si leur projection y tient.
 for lot in arriere_rue.get_children():
  var cadre=lot.mesh.get_aabb()
  if cadre.end.y<7.8:
   derriere_mur.append([lot, cadre.position.x, cadre.end.x, cadre.end.z])
 var tressage=ShaderMaterial.new()
 tressage.shader=preload("res://art/ports/aden/claies.gdshader")
 for x in [-22.,20.,0.]:
  var lots=Objet.ensemble(load("res://art/ports/aden/claies.glb"),tressage,20.,0.)
  lots.position=Vector3(x,.945,-13.48)
  for cl in lots.find_children("*","MeshInstance3D",true,false):
   claies.append(cl)
   cl.custom_aabb=AABB(Vector3(-3.4,-.045,-1.22),Vector3(6.8,1.93,2.08))
  arriere_rue.add_child(lots)
  derriere_mur.append([lots,x-2.45,x+2.45,-13.24])
 # Les quatre galeries mesurées dans decors.res partagent la même menuiserie.
 # Les deux galeries ouest ont déjà leur garde-corps.
 var finition=ShaderMaterial.new()
 finition.shader=preload("res://art/ports/aden/galerie.gdshader")
 finition.set_shader_parameter("grain",load("res://art/ports/aden/t1.png"))
 for centre in [-22.,-10.,10.,23.]:
  for niveau in (2 if centre>0. else 1):
   var ouvrage=Objet.forme(load("res://art/ports/aden/galerie_bois.res") if niveau==0 else load("res://art/ports/aden/galerie_rampe.res"))
   ouvrage.material_override=finition
   ouvrage.position.x=centre
   ouvrage.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   Objet.portee(ouvrage,20. if niveau==0 else 39.,.55)
   arriere_rue.add_child(ouvrage)
 # Les huit persiennes suivent les tableaux existants de la façade du marché.
 for cote in [-1.,1.]:
  var peinture=ShaderMaterial.new()
  peinture.shader=preload("res://art/ports/aden/persienne.gdshader")
  peinture.set_shader_parameter("vert",cote>0.)
  peinture.set_shader_parameter("fibre",load("res://art/ports/aden/t1.png"))
  for k in 4:
   var volet=Objet.ensemble(load("res://art/ports/aden/persienne.glb"),peinture,20.,.45)
   volet.position=Vector3(cote*(1.55+2.35*k),2.,-8.)
   arriere_rue.add_child(volet)
   derriere_mur.append([volet,volet.position.x-.98,volet.position.x+.98,-8.10])
 for s in load(DECORS).panneaux:
  var panneau=Label3D.new()
  panneau.font=font
  panneau.font_size=86
  panneau.pixel_size=.0047
  panneau.text=s[3]
  panneau.outline_size=3
  panneau.modulate=Color("ffe2aa")
  panneau.position=Vector3(s[0],s[1],s[2]+.01)
  if absf(s[0])<10.:
   panneau.text="Chez Saïd" if s[0]<0 else "BARDEY & CIE"
   panneau.position=Vector3(-5.41 if s[0]<0 else 5.,3.47,2.25)
   panneau.pixel_size=.0064 if s[0]<0 else .00555
   panneau.modulate=Color("f7ce87")
  add_child(panneau)
 var volets=Objet.forme(load("res://art/ports/aden/menuiserie.res"))
 volets.visibility_range_end=23.
 volets.visibility_range_end_margin=1.5
 volets.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 volets.material_override=materiau("""shader_type spatial;
 render_mode unshaded;
 uniform sampler2D patine:repeat_enable,filter_linear_mipmap;
 varying vec3 ton;
 varying vec2 grain;
 void vertex(){
  grain=VERTEX.xy*vec2(1.7,.34);
  // Poignées et rosettes en fer noirci, non en laiton neuf.
  vec3 teinte_bois=COLOR.r-COLOR.b>.3 && COLOR.g>.35?vec3(.20,.165,.135):COLOR.rgb;
  ton=teinte_bois*(.74+.46*max(0.,dot(NORMAL,normalize(vec3(.82,.54,.42)))))*(.68+.32*smoothstep(0.,.67,VERTEX.y));
 }
 void fragment(){
  ALBEDO=ton*(.68+.62*texture(patine,grain).b);
 }
 """)
 volets.material_override.set_shader_parameter("patine",load("res://art/ports/aden/dalles.webp"))
 add_child(volets)
 var galerie=Objet.scene(load("res://art/ports/aden/facade.scn"))
 add_child(galerie)
 # Trois programmes au lieu de réglages lus à chaque point : couleur unie, image peinte, café.
 var source_patine="""shader_type spatial;
 render_mode unshaded,cull_disabled;
 uniform sampler2D toile : source_color,filter_linear_mipmap_anisotropic,hint_default_white;
 uniform sampler2D stores : repeat_disable,filter_linear;
 uniform sampler2D soleil : repeat_disable,filter_nearest;
 uniform sampler2D chaux : repeat_enable,filter_linear_mipmap;
 varying flat int genre;
 varying flat vec3 teinte_sommet;
 varying vec3 pos;
 varying float shade;
 void vertex(){
  // Teinte et genre de la matière, portés par les sommets (docs/atelier/fusion).
  genre=int(round((1.-COLOR.a)*255.));
  teinte_sommet=COLOR.rgb;
  if(!OUTPUT_IS_SRGB)teinte_sommet=pow(teinte_sommet,vec3(2.2));
  pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
  vec3 n=mat3(MODEL_MATRIX)*NORMAL;
  shade=.66+.54*max(0.,dot(n,normalize(vec3(.79,.66,.48))))+.11*n.y;
 }
 void fragment(){
  bool peint=(genre&1)!=0,cafe_vert=(genre&2)!=0;
  vec3 tex=teinte_sommet;
  if(peint)tex*=texture(toile,UV).rgb;
  vec2 uvsoleil=(pos.xy-pos.z*vec2(1.42,.766)+vec2(14.,2.6))/vec2(25.,12.);
  vec2 taille=vec2(3072.,1536.);
  vec2 base=uvsoleil*taille-.5;
  vec2 pas=1./taille;
  vec2 u=(floor(base)+.5)*pas;
  vec2 f=fract(base);
  float hauteur=(pos.z+.029)/2.55;
  vec4 d=vec4(texture(soleil,u).r,texture(soleil,u+vec2(pas.x,0.)).r,texture(soleil,u+vec2(0.,pas.y)).r,texture(soleil,u+pas).r);
  vec4 marques_soleil=step(vec4(hauteur),d);
  float occ=mix(mix(marques_soleil.x,marques_soleil.y,f.x),mix(marques_soleil.z,marques_soleil.w,f.x),f.y);
  float bas=.48+.52*smoothstep(0.,.65,pos.y);
  float abri=1.-.24*(1.-smoothstep(.2,2.,pos.z))*(1.-smoothstep(.0,.84,min(abs(pos.y-3.98),abs(pos.y-7.6))));
  vec3 ombre=mix(vec3(1.13,1.076,1.),vec3(.69,.714,.804),occ);
  if(pos.z>.595 && pos.z<1.09 && abs(abs(pos.x)-.89)<.19 && pos.y>2.01 && pos.y<2.34 && !peint && tex.r>.88){
   tex=mix(vec3(.94,.56,.165),vec3(1.,.945,.649),1.-smoothstep(.0,.14,length(pos.xy-vec2(sign(pos.x)*.89,2.185))));
   ombre=vec3(1.26);
  }
  if(pos.y<.03){
   vec2 sol=pos.xz;
   vec2 d=abs(vec2(abs(sol.x-0.1)-7.95,sol.y-1.09));
   vec2 jarre=vec2(abs(sol.x)-2.34,sol.y-1.05);
   float marques=min(length(jarre*vec2(.75,1.)),length(max(d-vec2(.51,.21),vec2(0.))));
   marques=min(marques,length(vec2(abs(abs(sol.x)-5.)-4.56,sol.y-1.85))+.12);
   bas=(.71+.29*smoothstep(.35,2.4,sol.y))*(.45+.55*smoothstep(.13,.62,marques));
  }
  vec2 uvp=pos.xy+pos.z*vec2(.56,.91);
  vec3 grain=texture(chaux,uvp*.33).rgb;
  float matiere=.81+.38*grain.b;
  if(pos.z<.59 && pos.z>.417 && pos.y>.07 && peint && tex.b>tex.r*.62){
   float usure=smoothstep(.35,.76,grain.b);
   tex=mix(tex,vec3(.215,.337,.344)*(.62+grain.b),.29+.37*usure);
  }
  if(pos.y>1.8 && pos.y<3.64 && pos.z>.68 && peint){
   if(pos.x< -6.31 && pos.z>.79)tex*=vec3(1.13,.91,.83);
   if(pos.x>1.34 && pos.z>.85 && tex.r<.76)tex*=vec3(.885,1.04,.94);
  }
  if(pos.z<.406 && pos.y>.04){
   float usure=smoothstep(.49,.69,grain.b*.96-pos.y*.048);
   tex=mix(tex,vec3(.59,.401,.309)*(.5+grain.b),usure*.49);
   matiere*=.87+.25*grain.b;
  }
  if(pos.y<.03){
   matiere*=.88+.20*grain.r;
   bas*=1.-1.67*texture(stores,(pos.xz+vec2(12.,9.))/24.).r;
  }
  if(pos.y>.06){
   vec3 bois=texture(chaux,vec2(pos.x*.98+pos.z*.63,pos.y*.105)).rgb;
   float veine=(bois.b-.49)*.33;
   float sablage=1.-smoothstep(.05,.87,pos.y);
   if(tex.r>tex.b*1.36 && tex.r<.69)tex*=1.+veine;
   if(pos.z<.627){
    vec2 appui=vec2(abs(pos.x)-5.,pos.y);
    float haut=1.-smoothstep(.0,.55,abs(appui.y-3.89));
    matiere*=1.-.24*haut-.14*sablage;
   }
   float feu=length(vec2(abs(pos.x)-.89,pos.y-2.17));
   ombre+=vec3(.75,.32,.045)*exp(-4.9*feu)*(1.-smoothstep(.54,.91,pos.z));
  }
  // Raccord des deux atlas à la jonction des maisons.
  if(peint && abs(pos.x)<.54 && pos.y>.04){
   float raccord=1.-smoothstep(.015,.53,abs(pos.x));
   vec3 enduit=vec3(.68,.566,.494)*(.74+.52*grain.b);
   float fil=texture(chaux,vec2(pos.x*.29,pos.y*2.7+pos.z*.41)).b;
   vec3 teck=vec3(.571,.392,.263)*(.42+1.11*fil);
   tex=mix(tex,pos.z>.51 || abs(pos.y-4.)<.22?teck:enduit,raccord);
  }
  // Café vert sur les deux dômes du seuil. Une fève de 10 mm, lissée à distance.
  if(cafe_vert){
   vec2 grille=pos.xz*vec2(97.,128.);
   float loin=smoothstep(.32,1.1,length(fwidth(grille)));
   grille+=.33*sin(grille.yx*.72)+.29*cos(grille*vec2(.41,.58)+grille.yx*.26);
   grille.x+=.46*mod(floor(grille.y),2.);
   vec3 h=fract(vec3(floor(grille).xyx)*vec3(.1031,.1030,.0973));
   h+=dot(h,h.yxz+33.33);
   vec3 alea=fract((h.xxy+h.yzz)*h.zyx);
   vec2 q=fract(grille)-.5+.18*(alea.yz-.5);
   q.y+=q.x*(alea.x-.5)*.81;
   float forme=1.-smoothstep(.33,.55,length(q));
   float sillon=1.-smoothstep(.0,.088,abs(q.y+.05*sin(q.x*7.)));
   vec3 vert=mix(vec3(.47,.429,.241),vec3(.734,.584,.356),alea.y);
   vec3 feve=vert*(.45+forme*(.66-.33*sillon+.42*q.x+.33*q.y));
   tex=mix(feve,vec3(.515,.444,.267),loin);
   if(!OUTPUT_IS_SRGB)tex=pow(tex,vec3(2.2));
  }
  ALBEDO=tex*vec3(1.044,.95,.902)*shade*bas*abri*ombre*matiere;
 }
 """
 var patine=materiau(source_patine)
 patine.set_shader_parameter("stores",load("res://art/ports/aden/sol.res"))
 patine.set_shader_parameter("soleil",load("res://art/ports/aden/soleil_galerie.res"))
 patine.set_shader_parameter("chaux",load("res://art/ports/aden/dalles.webp"))
 var teintes={}
 for obj in galerie.find_children("*","MeshInstance3D",true,false):
  obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  if obj.get_parent().name=="Detail":obj.visibility_range_end=22.
  for i in obj.mesh.get_surface_count():
   var image=obj.mesh.surface_get_material(i).albedo_texture
   if not teintes.has(image):
    teintes[image]=patine.duplicate()
    if image:teintes[image].set_shader_parameter("toile",image)
   obj.set_surface_override_material(i,teintes[image])
  if obj.get_parent().name=="Detail":Objet.alleger_au_loin(obj,8.,.2)
 var env=Environment.new()
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 var ciel=materiau("""shader_type sky;
 uniform sampler2D toile : source_color,filter_linear,repeat_disable;
 void sky(){
 // Écarter le disque peint de la projection symétrique pour garder un seul soleil.
 float u=.177+.823*acos(clamp(dot(EYEDIR,normalize(vec3(.984,0.,-.132))),-1.,1.))/3.141593;
 vec3 c=texture(toile,vec2(u,clamp(1.-EYEDIR.y*1.65,0.,1.))).rgb;
 vec3 couchant=normalize(vec3(.984,.122,-.132));
 float l=dot(couchant,EYEDIR);
 float disque=smoothstep(.99973,.99981,l);
 vec3 halo=vec3(1.,.51,.115)*(pow(max(l,0.),66.)*.33+pow(max(l,0.),680.)*.46);
 COLOR=mix(mix(c,vec3(.16,.33,.51),smoothstep(.42,.85,EYEDIR.y))+halo,vec3(1.,.985,.813),disque);
 }""")
 ciel.set_shader_parameter("toile",load("res://art/ports/aden/ciel.png"))
 env.sky.sky_material=ciel
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("ffede0")
 env.ambient_light_energy=.506
 env.fog_enabled=true
 env.fog_density=Programmes.BRUME_DENSITE
 env.fog_light_color=Programmes.BRUME_COULEUR
 env.fog_sky_affect=.07
 cam.environment=env
 cam.fov=62
 cam.far=540
 cam.near=.045
 add_child(cam)
 soleil.shadow_enabled=false
 soleil.light_color=Color("ffda9d")
 soleil.light_energy=2.91
 soleil.directional_shadow_max_distance=39
 soleil.shadow_bias=.045
 soleil.shadow_normal_bias=1.1
 add_child(soleil)
 soleil.look_at(Vector3(-.93,-.47,-.61),Vector3.UP)
 var eau=Objet.forme(PlaneMesh.new())
 eau.mesh.size=Vector2(1200,1200)
 eau.position.y=-1.24
 eau.material_override=materiau("""shader_type spatial;
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 render_mode diffuse_burley,specular_schlick_ggx;
 #else
 render_mode unshaded;
 #endif
 uniform sampler2D grains:repeat_enable,filter_linear_mipmap;
 varying vec3 monde;
 void vertex(){monde=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
 void fragment(){
 vec2 uv=monde.xz*vec2(.023,.049);
 float a=texture(grains,uv+vec2(TIME*.02,TIME*.033)).r;
 float b=texture(grains,vec2(uv.x*1.47-uv.y*.61,uv.x*.83+uv.y*1.31)-vec2(TIME*.04,0.)).r;
 // Trois tailles de vagues qui se croisent. Une risée lisse ou creuse l'eau par plaques :
 // une seule vague régulière dessinait des rayures de velours vues du haut du mât.
 float c=texture(grains,monde.xz*vec2(.037,.021)+vec2(-TIME*.008,TIME*.011)).r;
 float risee=smoothstep(.55,.95,c+.35*(a-.8));
 float wave=sin(monde.z*5.1+sin(monde.x*1.1+TIME*.73)+TIME*1.3+9.*b+4.*a+7.*c);
 float longue=sin(monde.z*1.35+monde.x*.52+6.*a+5.*c+TIME*.8);
 float biaise=sin(monde.z*2.9-monde.x*1.9+8.*b+3.*c+TIME*1.1);
 wave=wave*mix(.2,.8,risee)+.3*longue+.5*biaise*(1.1-risee);
 // Les petites rides se perdent avant les grands reflets de la rade.
 vec3 ecart=monde-CAMERA_POSITION_WORLD;
 float proximite=1.-smoothstep(25.,361.,dot(ecart,ecart));
 proximite*=1.-smoothstep(.025,.096,fwidth(monde.z));
 float ride=0.;
 if(proximite>.001){
  float creux=texture(grains,monde.xz*vec2(.084,.38)+vec2(.025,-.13)*TIME).r;
  ride=proximite*sin(25.*monde.z+4.7*monde.x+15.*creux+2.*wave+6.*a-2.4*TIME);
  wave+=ride*.59;
 }
 float f=clamp((a+b-1.65)*2.25+.46+wave*.119,0.,1.);
 vec3 dir=normalize(monde-CAMERA_POSITION_WORLD);
 float brille=pow(max(0.,dot(dir,normalize(vec3(.984,-.122,-.132)))),28.);
 float lointain=smoothstep(.88,.985,1.+dir.y);
 float eclat=brille*brille*brille;
 ALBEDO=mix(vec3(.006,.065,.105),vec3(.095,.355,.415),f)+vec3(1.,.51,.18)*brille*(.28+f*f*f*1.38)+vec3(1.,.69,.27)*eclat*(.12+smoothstep(.60,.875,f))+vec3(.045,.055,.073)*lointain;
 // Le couchant se couche sur le dos des vagues dès que le regard rase l'eau.
 float rasant=1.+dir.y;
 rasant*=rasant;
 rasant*=rasant;
 ALBEDO=mix(ALBEDO,vec3(.82,.50,.36),.72*rasant*smoothstep(.36,.80,f)*(1.-.6*lointain));
 ALBEDO=mix(ALBEDO,vec3(.56,.415,.356)+vec3(.26,.196,.064)*brille,.56*lointain);
 vec2 dessous=max(abs(monde.xz-vec2(-1.22,19.1))-vec2(2.69,9.95),vec2(0.));
 ALBEDO*=1.-.54*(1.-smoothstep(.0,.62,length(dessous)+.11*wave));
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 vec2 houle=vec2(sin(12.*a+wave),cos(14.*b+wave)+ride*.54);
 NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(.043*houle.x,1.,.092*houle.y));
 ROUGHNESS=.22+.14*f;
 SPECULAR=.31;
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(1.86));
 EMISSION=ALBEDO*(.22+.42*brille);
 #endif
 }""")
 eau.material_override.set_shader_parameter("grains",load("res://art/ports/aden/t3.png"))
 eau.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(eau)
 sillages()
 peupler()
 # En mode compatible, la lumière des lampes est déjà écrite dans les matières. Des lampes en plus
 # n'éclairaient rien et faisaient fabriquer deux fois les mêmes programmes à l'approche des boutiques.
 for i in 2 if ultra else 0:
  var l=OmniLight3D.new()
  l.position=Vector3(-5+10*i,2.85,-3.45)
  l.light_color=Color("ffbf76")
  l.light_energy=2.0
  l.omni_range=6.
  l.omni_attenuation=1.3
  fond[i].add_child(l)
 ambiance.stream=load("res://art/ports/aden/aden_ambiance.ogg")
 ambiance.volume_db=-17
 ambiance.finished.connect(ambiance.play)
 add_child(ambiance)
 ambiance.play()
 var ui=CanvasLayer.new()
 add_child(ui)
 for label in [message,stats]:
  ui.add_child(label)
  label.add_theme_font_override("font",preload("res://art/ports/aden/texte.ttf"))
  label.add_theme_font_size_override("font_size",21)
  label.add_theme_color_override("font_color",Color("fff0d3"))
  var bg=StyleBoxFlat.new()
  bg.bg_color=Color("172528e8")
  bg.set_corner_radius_all(7)
  bg.content_margin_left=17
  bg.content_margin_right=17
  bg.content_margin_top=7
  bg.content_margin_bottom=7
  label.add_theme_stylebox_override("normal",bg)
 stats.position=Vector2(16,16)
 stats.hide()
 plan=preload("res://art/ports/aden/plan.gd").new()
 plan.port=self
 var carte=CanvasLayer.new()
 carte.layer=21
 add_child(carte)
 carte.add_child(plan)
 plan.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 plan.mouse_filter=Control.MOUSE_FILTER_IGNORE
 plan.hide()
 carte_graphique=RenderingServer.get_video_adapter_name()
 gpu_dedie=carte_dediee(carte_graphique,RenderingServer.get_video_adapter_type())
 profil(ancien(carte_graphique))
 if ultra:preload("res://art/ports/aden/ultra.gd").installer(env,soleil,fond)
 elif RenderingServer.get_current_rendering_method()=="gl_compatibility":oter_maillages_ombre()
 cam.make_current()
 aller_a("arrivee_bateau")

# Le soleil d'Aden est peint dans les matières en mode compatible : les copies de maillages
# que Godot garde pour les ombres portées occupaient 26 Mo de la carte graphique pour rien.
func oter_maillages_ombre():
 for objet in find_children("*","GeometryInstance3D",true,false):
  var forme=null
  if objet is MeshInstance3D:forme=objet.mesh
  elif objet is MultiMeshInstance3D and objet.multimesh:forme=objet.multimesh.mesh
  if forme is ArrayMesh:forme.shadow_mesh=null

# La trajectoire de caméra est commune aux deux traversées. Seule
# la progression s'inverse, les passants et les sternes avancent toujours.
func partir():
 if trajet!=null:fin_marche()
 if en_depart:return
 en_depart=true
 depart_ecoule=0.
 attente_rade=false
 vue_boutre=false
 arrive=false
 sur_le_quai=false
 zones_actives.clear()
 cible=Vector2.INF
 plan.hide()
 capitaine.hide()
 position_sol=Vector2($Reperes/arrivee_bateau.position.x,$Reperes/arrivee_bateau.position.z)
 angle=0.
 inclinaison=-.075
 souci=0.
 distance_mer=0.
 _process(0.)

func finir_depart():
 if not en_depart:return
 en_depart=false
 message.hide()
 set_process(false)
 set_process_unhandled_input(false)
 parti.emit()

func arriver():
 if trajet!=null:fin_marche()
 vue_boutre=false
 attente_rade=false
 zones_actives.clear()
 sur_le_quai=false
 cible=Vector2.INF
 position_sol=Vector2($Reperes/arrivee_bateau.position.x,$Reperes/arrivee_bateau.position.z)
 temps=0.
 delai=0.
 distance_mer=14.
 angle=0.
 inclinaison=-.075
 arrive=false
 amarrage.manoeuvre(groupes[4],0.,false)
 capitaine.hide()
 cam.transform=$Reperes/vue_panorama.transform
 cam.fov=62.

func accoster():
 attente_rade=false
 if arrive:return
 aller_a("arrivee_bateau")
 accoste.emit()


func personne(n,h,k):
 var g=Sprite3D.new()
 g.texture=load("res://art/ports/aden/"+n+".png")
 g.hframes=k
 g.pixel_size=h/g.texture.get_height()
 g.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
 g.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 g.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 g.modulate=Color("ffe6ce")
 add_child(g)
 return g
var cible=Vector2.INF
var plan
var souci=0.
var carte_graphique=""
func carte_dediee(nom:String,type_gpu:int)->bool:
 if ancien(nom):return false
 if type_gpu==RenderingDevice.DEVICE_TYPE_DISCRETE_GPU:return true
 # OpenGL peut renvoyer OTHER. Dans ce cas, ne reconnaître que des gammes dédiées.
 if type_gpu!=RenderingDevice.DEVICE_TYPE_OTHER:return false
 var n=nom.to_lower()
 for gamme in ["geforce rtx","geforce gtx 10","geforce gtx 16","radeon rx 5","radeon rx 6","radeon rx 7","radeon rx 9","arc a7","arc b5"]:
  if gamme in n:return true
 return false
func ancien(nom):
 var n=nom.to_lower()
 for k in ["nva8","nvs 3100","nvs3100","gt218","llvmpipe","softpipe","swiftshader"]:
  if k in n:return true
 return false
func rive(x):
 return 10.1+.0052*pow(maxf(absf(x)-9.,0.),2.)
# Monter progressivement le regard au passage du seuil. Le léger recul
# près des bureaux ne déplace ni le joueur ni les zones de dialogue.
func regard_commerce(sol:Vector2)->Vector3:
 var oeil=Vector3(sol.x,1.67,sol.y)
 if local(sol):
  oeil.y+=.15*smoothstep(0.,1.4,-sol.y)
  var axe=1.-smoothstep(.85,1.45,absf(absf(sol.x)-5.))
  if sol.x<0.:oeil.z+=.36*axe*smoothstep(1.25,2.95,-sol.y)
 return oeil

func cadrage_bardey():
 if epaule or vue_boutre or not local(position_sol) or position_sol.x<0.:return
 var poids=smoothstep(1.05,2.95,-position_sol.y)*(1.-smoothstep(.85,1.45,absf(position_sol.x-5.)))
 poids*=smoothstep(.55,.97,cos(angle))
 cam.fov=62.-13.*poids
 cam.rotation.x=clampf(inclinaison-.275*poids,-1.23,1.22)

func local(v):
 return abs(v.x)<9.99 and v.y<0. and v.y> -8.2
func libre(v,pour_vue=false):
 if not pour_vue:
  for c in CHEVRES:
   if v.distance_squared_to(Vector2(c.x,c.y))<.36:return false
 # Laisser sortir le joueur déjà sur place lors de la livraison.
 if not pour_vue and troupeau!=null and troupeau.barriere.visible and troupeau.EMPRISE.has_point(v) and not troupeau.EMPRISE.has_point(position_sol):return false
 var x=v.x
 var z=v.y
 # La caméra peut surplomber le garde-corps et l’eau, jamais les murs.
 if pour_vue and z>9.2:
  return z<34.
 # Le bord de promenade ne constitue pas un mur. L’œil peut le dépasser
 # de la longueur du bras de caméra, tout en testant les vrais obstacles.
 if not pour_vue and (abs(x)>59.5 or z< -20.95):return false
 if z>9.2:
  if absf(x)<1.04 and z<29.22:return true
  if amarrage.passerelle.visible and absf(z-Amarrage.AXE)<.355 and x>=0. and x<4.95:return true
  if absf(x-$Reperes/accostage.position.x)<1.36 and z>19.71 and z<25.85:return true
  if absf(x)<1.9:return false
 if z>rive(x)-.46:
  return false
 if abs(x)<10.75 and z<.88 and z> -8.91:
  var dx=abs(abs(x)-5)
  if z< -6.52 or dx>4.04:return false
  if z> -.71 and dx>1.43:return false
  if x<0. and z< -3.58 and dx<3.45:return false
  if x>0. and ((z< -3.78 and dx<1.88) or (z< -5.06 and dx<3.45)):return false
 for cle in personnages:
  var perso=personnages[cle]
  if cle=="rimbaud" and trajet!=null:continue
  if perso.visible:
   var pos=perso.get_parent().position
   if cle=="rimbaud_entrepot":
    # La petite table est solidaire de la pesée. L’allée centrale mène toujours au comptoir.
    if abs(x-pos.x-.67)<(.6 if pour_vue else .84) and abs(z-pos.z-.18)<(.43 if pour_vue else .66):return false
   if cle=="trieuses":
    if abs(x-pos.x)<1.11 and abs(z-pos.z)<.89:return false
   elif abs(x-pos.x)<.61 and abs(z-pos.z)<.72:return false
 for c in BETES:
  if abs(c.x-x)<2. and abs(c.y-z)<1.02:return false
 for m in murs:
  var extension=.86 if m[3]>5. else .43
  var marge=.51
  if pour_vue:
   # La caméra a une emprise plus fine que les épaules du marcheur.
   marge=.19
   extension=.52 if m[3]>5. else .2
  if abs(x-m[0])<m[2]*.5+marge and abs(z-m[1])<m[3]*.5+extension:return false
 return true
func avancer(v):
 var nb=maxi(1,ceili(v.length()/.12))
 var avant=position_sol
 for k in nb:
  var pas=v/nb
  if libre(position_sol+Vector2(pas.x,0)):position_sol.x+=pas.x
  if libre(position_sol+Vector2(0,pas.y)):position_sol.y+=pas.y
 return avant.distance_to(position_sol)
func viser(pixel):
 var ray=cam.project_ray_normal(pixel)
 if ray.y>=-.025:return
 var p=cam.global_position-ray*(cam.global_position.y/ray.y)
 var vers=Vector2(p.x,p.z)-position_sol
 var dernier=position_sol
 for j in range(1,ceili(minf(vers.length(),50.)/.12)+1):
  var q=position_sol+vers.limit_length(j*.12)
  if not libre(q):break
  dernier=q
 if dernier.distance_to(position_sol)>.14:cible=dernier
 else:souci=2.

# Limiter ces changements au rendu 3D de la scène sur carte dédiée.
func qualite_gpu(detail:bool):
 if not gpu_dedie:return
 get_viewport().msaa_3d=maxi(msaa_avant,Viewport.MSAA_4X) if detail else msaa_avant
 Engine.max_fps=60 if detail else 30

func adapter_resolution():
 qualite_gpu(false)
 auto_resolution=true
 indice=2
 intervalle=0.
 nb_images=0
 get_viewport().scaling_3d_scale=paliers[indice]
 stats.show()

func mesurer(dt):
 intervalle+=minf(dt,.25)
 nb_images+=1
 if intervalle<1.25:return
 var cadence=nb_images/intervalle
 var niveau=indice
 if cadence<25. and indice>0:indice-=1
 elif cadence>29.5 and indice<5 and intervalle>=4.:indice+=1
 elif cadence>29.5 and indice<5:return
 if niveau!=indice:
  get_viewport().scaling_3d_scale=paliers[indice]
 intervalle=0.
 nb_images=0

func profil(reduit):
 auto_resolution=false
 leger=reduit
 qualite_gpu(not reduit)
 get_viewport().scaling_3d_scale=(1./3. if leger else 1.)
 stats.visible=false
func _exit_tree():
 if gpu_dedie:get_viewport().msaa_3d=msaa_avant
 Engine.max_fps=fps_avant
 get_viewport().scaling_3d_scale=echelle_avant
 ambiance.stop()
 for s in sons:s.stop()
func _unhandled_input(e):
 if en_depart:
  var clic=e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed
  var passer=e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]
  if e is InputEventKey and e.keycode==KEY_ESCAPE:
   get_viewport().set_input_as_handled()
  if clic or passer:
   get_viewport().set_input_as_handled()
   finir_depart()
  return
 if bloque:return
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_M or (plan.visible and e.keycode==KEY_ESCAPE):
   cible=Vector2.INF
   plan.visible=not plan.visible
   plan.queue_redraw()
   get_viewport().set_input_as_handled()
   return
 if plan.visible:return
 if attente_rade:
  var clic=e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed
  var touche_debut=e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]
  if clic or touche_debut:
   attente_rade=false
   get_viewport().set_input_as_handled()
   return
  if e is InputEventMouseButton:return
 if not arrive and e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed and not e.double_click:
  accoster()
  get_viewport().set_input_as_handled()
  return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed and e.double_click and arrive:
  viser(e.position)
  return
 if e is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
  angle-=e.relative.x*.004
  inclinaison=clamp(inclinaison-e.relative.y*.003,-1.23,1.22)
 if e is InputEventKey and e.pressed and not e.echo:
  match e.keycode:
   KEY_ESCAPE:sortie_demandee.emit()
   KEY_F3,KEY_I:stats.visible=not stats.visible
   KEY_H:aide=not aide
   KEY_F4:profil(not leger)
   KEY_F5:adapter_resolution()
   KEY_F6:profil(true)
   KEY_F7:profil(false)
   KEY_V:
    vue_boutre=false
    epaule=not epaule
    direction_vue=angle
    recul=0.
    get_viewport().set_input_as_handled()
   KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:
    if not arrive:accoster()
    elif local(position_sol):info=5
    elif position_sol.y>10:
     position_sol=Vector2(0,8.4)
     angle=0.
     inclinaison=0.
   KEY_R:inclinaison=0.
func touche(a,b):
 return float(Input.is_key_pressed(a))-float(Input.is_key_pressed(b))
func _process(dt):
 if plan.visible or (bloque and not en_depart):return
 souci=maxf(0.,souci-dt)
 if auto_resolution:mesurer(dt)
 if attente_rade:dt=0.
 delai+=dt
 temps+=dt
 if troupeau!=null:troupeau.avancer(dt,temps)

 info=max(0.,info-dt)
 var d=min(dt,.10)
 if not arrive:
  if en_depart:depart_ecoule=minf(DUREE_DEPART,depart_ecoule+dt)
  amarrage.manoeuvre(groupes[4],depart_ecoule if en_depart else temps,en_depart)
  distance_mer=groupes[4].position.distance_to($Reperes/accostage.position)
  remous.set_shader_parameter("vitesse",smoothstep(0.,13.,distance_mer))
  if temps>=12. and not en_depart:accoster()
 var precedent=position_sol
 angle+=touche(KEY_LEFT,KEY_RIGHT)*d*1.56
 inclinaison=clamp(inclinaison+touche(KEY_PAGEUP,KEY_PAGEDOWN)*d,-1.23,1.22)
 if arrive:
  var v=Vector2(touche(KEY_D,KEY_Q),touche(KEY_DOWN,KEY_UP)+touche(KEY_S,KEY_Z)).limit_length().rotated(-angle)
  if v.length_squared()>.001 or touche(KEY_LEFT,KEY_RIGHT)!=0:cible=Vector2.INF
  var pas=d*(2.25 if local(position_sol) else 3.65)
  if cible!=Vector2.INF:
   var diff=cible-position_sol
   if diff.length()<.05 or avancer(diff.limit_length(pas))<.001:cible=Vector2.INF
  else:avancer(guider(v)*pas)
 cam.position=regard_commerce(position_sol) if arrive else Vector3(position_sol.x,1.67,position_sol.y+distance_mer)
 cam.rotation=Vector3(inclinaison,angle,0)
 if not arrive:
  var large=smoothstep(0.,2.8,depart_ecoule) if en_depart else 1.-smoothstep(8.,12.,temps)
  var centre=groupes[4].to_global(Amarrage.CENTRE)
  var oeil=groupes[4].to_global(Vector3(0,1.67,4.4))
  cam.position=oeil.lerp(centre+Vector3(-19,12,4),large)
  cam.position.y+=2.*sin(large*PI)
  cam.look_at(cam.position+Vector3(0,-.075,-1).lerp(Vector3(19,-10,-4).normalized(),large))
  cam.fov=62.
 else:
  # Vue de contrôle depuis le quai. Reprendre la marche au sol au premier mouvement.
  if vue_boutre and (position_sol!=precedent or angle!=$Reperes/vue_boutre.rotation.y or inclinaison!=$Reperes/vue_boutre.rotation.x):
   vue_boutre=false
  if vue_boutre:
   cam.position=$Reperes/vue_boutre.position
   cam.fov=23.
  else:
   cam.position.y+=Amarrage.hauteur(position_sol.x,position_sol.y)
   cam.fov=62.
   suivre(d,precedent)
   cadrage_bardey()
 avancer_arthur(dt)
 cargaison.posture(position_sol,dt,temps)
 vie()
 if en_depart and depart_ecoule>=DUREE_DEPART:
  finir_depart()
  return
 if arrive:verifier_zones()
 if bloque:return
 # La porte borne ce qui peut être vu depuis le quai. Une seule version
 # du mobilier est affichée, même pendant le survol ou en vue d’épaule.
 var plans=cam.get_frustum()
 var z=cam.position.z
 for j in 2:
  var cx=-5.+10.*j
  var x=cam.position.x-cx
  var possible=abs(x)<5. and z> -8.2 if z<=.1 else true
  if z>.1:
   for plane in plans:
    if plane.normal.dot(Vector3(cx,1.7,0))-plane.d > 2.02*abs(plane.normal.x)+1.78*abs(plane.normal.y)+.12:
     possible=false
     break
  var distance2=cam.position.distance_squared_to(Vector3(cx,1.6,-4.7))
  var detail=distance2<(441. if fond[j].visible else 400.)
  fond[j].visible=possible and detail
  fond_loin[j].visible=possible and not detail
 var dedans=local(position_sol)
 # No harbour meshes behind solid interior walls.
 var dehors=not local(Vector2(cam.position.x,z)) or cam.global_basis.z.z<.94
 arriere_rue.visible=dehors
 var central=z> -7.8 and absf(cam.position.x)<9.9 and cam.position.y<7.8
 for lot in derriere_mur:
  if not central:
   lot[0].visible=true
   continue
  # Si les deux extrémités les plus proches sont derrière le mur,
  # les autres se projettent encore plus près de l’axe de la caméra.
  var f=(z+7.98)/(z-lot[3])
  lot[0].visible=lerpf(cam.position.x,lot[1],f)< -9.9 or lerpf(cam.position.x,lot[2],f)>9.9
 for j in 2:
  groupes[j+1].visible=dehors or absf(cam.position.x-(-5.+10.*j))<5.
 for id in [3,4]:groupes[id].visible=dehors
 ambiance.volume_db=move_toward(ambiance.volume_db,-27. if dedans else -17.,dt*8)
 var txt="ADEN    ·    1880       ↑ ↓   Marcher      ← →   Tourner      V   Changer de vue      M   Plan"
 if attente_rade:txt="RADE D’ADEN    ·    1880        Espace ou clic   Commencer l’arrivée"
 elif en_depart:txt="Départ d’Aden       Espace   Passer"
 elif not arrive:txt="RADE D’ADEN    ·    1880        Approche du quai        Clic ou Entrée   Accoster"
 elif position_sol.y>10:txt="Passerelle arrière côté ponton         Entrée   Rejoindre le quai      V   Changer de vue"
 elif dedans:
  txt="Saïd    ·    Marchand de dattes" if position_sol.x<0 else "Bardey & Cie    ·    Agence d’Aden"
  txt+="          Entrée   Observer"
  if info>0:txt="Saïd attend derrière sa balance, ses paniers de dattes à portée de main." if position_sol.x<0 else "Le registre des expéditions est ouvert sur le bureau du comptoir."
 elif abs(position_sol.x)<2. and position_sol.y>2:txt="←   Échoppe de Saïd          ·          Comptoir Bardey   →       ↑   Avancer       M   Plan"
 if position_sol.y< -8.5:txt="Marché    ·    M   Plan      ↑ ↓   Marcher      ← →   Tourner"
 if position_sol.x>16 and position_sol.x<31 and position_sol.y>0:txt="Douane de Steamer Point    ·    M   Plan"
 if souci>0:txt="Passage bloqué    ·    Choisissez un point dégagé au sol"
 if abs(inclinaison)>.37:txt="R   Redresser le regard      Page ↑ ↓   Incliner la vue"
 message.text=txt
 message.visible=aide or attente_rade
 message.reset_size()
 message.position=Vector2((get_viewport().get_visible_rect().size.x-message.size.x)/2,get_viewport().get_visible_rect().size.y-92)
 stats.position.x=maxf(8.,get_viewport().get_visible_rect().size.x-stats.size.x-22.)
 var mode="3D au tiers" if leger else "pleine résolution"
 if auto_resolution:mode="auto %d %%"%roundi(get_viewport().scaling_3d_scale*100.)
 stats.text="%d i/s   ·   %s   ·   F5 Auto   F6 Léger   F7 Natif"%[Engine.get_frames_per_second(),mode]
# Une seule passe pour les ombres de contact. Les silhouettes projetées
# continuent à décrire le mouvement au soleil.
var appuis=MultiMesh.new()
var nombre_appuis=0
func creer_appuis():
 var support=PlaneMesh.new()
 support.size=Vector2(1,1)
 appuis.transform_format=MultiMesh.TRANSFORM_3D
 appuis.mesh=support
 appuis.instance_count=64
 appuis.visible_instance_count=0
 var ombres=Objet.serie(appuis)
 ombres.material_override=materiau("""shader_type spatial;
 render_mode unshaded, cull_disabled, depth_draw_never;
 void fragment(){
  vec2 p=UV*2.-1.;
  float q=max(0.,1.-dot(p,p));
  ALBEDO=vec3(.15,.078,.038);
  ALPHA=q*q*.46;
 }
 """)
 add_child(ombres)
 # Même support et même matière que les ombres du quai, sans mise à jour par image.
 var contacts_sacs=MultiMesh.new()
 contacts_sacs.transform_format=MultiMesh.TRANSFORM_3D
 contacts_sacs.mesh=support
 contacts_sacs.instance_count=10
 for k in 10:
  var centre=Vector3((-8.97 if k<5 else -1.03)+.042*sin(3.7*k),.018,-1.05-1.14*(k%5))
  contacts_sacs.set_instance_transform(k,Transform3D(Basis.from_scale(Vector3(1.32,1.,1.23)),centre))
 fond[0].add_child(Objet.serie(contacts_sacs,ombres.material_override))
 cargaison.contacts=Troupeau.contacts_lot(cargaison.objets["moutons"],support,ombres.material_override)

func appui(pos:Vector2,longueur:float,largeur:float,rotation_y:float,hauteur:float=.016):
 var repere=Basis(Vector3.UP,rotation_y)*Basis.from_scale(Vector3(longueur,1,largeur))
 appuis.set_instance_transform(nombre_appuis,Transform3D(repere,Vector3(pos.x,hauteur,pos.y)))
 nombre_appuis+=1

@onready var sternes=preload("res://art/ports/aden/sternes.gd").new()
var silhouettes={}
var tenue_base=[]
var travail:ShaderMaterial
var troupe=[]

var ombre_acteurs=[]
var vapeur=[]
# Le vapeur mouille plus au large : à l'arrivée il ne bouche plus la mer et reste entier à l'image.
const MOUILLAGE_VAPEUR=Vector3(34.,0.,23.)
var sons=[]
const BETES=[Vector2(7,-13),Vector2(10.2,-15.5)]
func peupler():
 groupes[3].add_child(sternes)
 creer_appuis()
 var f=load(DECORS).gens
 var taille=f.decode_u32(0)
 var tab=f.slice(4).decompress(taille,FileAccess.COMPRESSION_DEFLATE)
 var p=0
 var modeles=tenue_base
 for type in 4:
  var n=tab.decode_u32(p)
  p+=4
  var a=[]
  a.resize(Mesh.ARRAY_MAX)
  a[Mesh.ARRAY_VERTEX]=tab.slice(p,p+n*12).to_vector3_array()
  p+=12*n
  a[Mesh.ARRAY_NORMAL]=tab.slice(p,p+n*12).to_vector3_array()
  p+=12*n
  a[Mesh.ARRAY_COLOR]=tab.slice(p,p+n*16).to_color_array()
  p+=16*n
  a[Mesh.ARRAY_TEX_UV]=tab.slice(p,p+n*8).to_vector2_array()
  p+=8*n
  var mesh=ArrayMesh.new()
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
  modeles.append(mesh)
 var marcheurs=[load("res://art/ports/aden/flaneur0.res"),load("res://art/ports/aden/flaneur1.res"),load("res://art/ports/aden/flaneur2.res")]
 var reculs=[load("res://art/ports/aden/recul0.res"),load("res://art/ports/aden/recul1.res"),load("res://art/ports/aden/recul2.res")]
 for i in 3:
  silhouettes[90+i]=marcheurs[i]
  silhouettes[93+i]=reculs[i]
 var source_costume="""shader_type spatial;
 render_mode unshaded,cull_disabled;
 uniform float phase;
 uniform float allure;
 const bool ombre=false;
 uniform bool proche;
 uniform float nuance;
 uniform vec3 gabarit=vec3(1.);
 uniform vec3 chemise=vec3(1.);
 uniform vec3 pagne=vec3(1.);
 uniform vec3 coiffe=vec3(1.);
 varying vec2 sol_projete;
 uniform bool porteur;
 uniform sampler2D trame_lin:repeat_enable,filter_linear_mipmap;
 varying float piece;
 varying vec3 normale;
 varying vec3 ton;
 varying vec3 tissu;
 varying vec3 direction_vue;
 void vertex(){
  tissu=VERTEX;
  piece=UV.x;
  direction_vue=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
  normale=MODEL_NORMAL_MATRIX*NORMAL;
  float t=phase;
  float b=UV.x;
  vec3 v=VERTEX;
  if(proche){
   float pas=sin(t)*allure;
   float poids=porteur?.78:1.;
   float hanche=allure*(-.024*pas*pas+.003*cos(2.*t));
   float torsion=.079*sin(t+.22)*allure*poids;
   if(b>4.5 && b<5.5){
    float bas=1.-smoothstep(.15,.92,v.y);
    v.x+=.208*pas*bas*clamp(v.z*7.,-1.,1.)+.039*bas;
    v.x*=1.+.47*bas*abs(pas);
    v.y+=.018*abs(pas)*bas+hanche;
   }else if(b>.5 && b<2.5){
    float signe=b<1.5?1.:-1.;
    float u=fract(t/6.2831853+(signe>0.?.75:.25));
    float cycle=6.2831853*gabarit.z/5.7;
    float f=clamp((u-.56)/.44,0.,1.);
    float levage=sin(3.14159265*f);
    float pied=cycle*(.28-u+f*f*(3.-2.*f))*allure;
    float hauteur=.099*levage*levage*allure;
    float appui=1.-smoothstep(.15,.885,v.y);
    float genou=1.-abs(2.*appui-1.);
    v.x+=pied*appui+genou*(.018+.078*levage*allure);
    v.y+=mix(hanche,hauteur-.012,appui);
    v.y+=.145*(v.x-pied-.04)*levage*sin(3.14159*(f-.5))*appui*allure;
   }else{
    if(b>2.5 && b<4.5){
     float signe=b<3.5?1.:-1.;
     float angle=-.31*sin(t-.19)*signe*allure;
     float coude=smoothstep(.0,.32,1.08-v.y);
     v.x+=coude*(.042+.043*max(0.,-signe*pas));
     v.y-=1.32;
     v.xy=vec2(cos(angle)*v.x-sin(angle)*v.y,sin(angle)*v.x+cos(angle)*v.y);
     v.y+=1.32;
    }
    v.y+=hanche;
    float a=torsion*smoothstep(.89,1.37,v.y);
    if(!porteur)a+=.135*sin(.31*t+nuance)*smoothstep(1.43,1.54,v.y);
    v.xz=vec2(cos(a)*v.x-sin(a)*v.z,sin(a)*v.x+cos(a)*v.z);
    v.y+=.012*v.z*cos(t)*allure;
   }
   v.z+=.028*cos(t)*allure*smoothstep(.14,1.1,v.y);
  }else if(b>4.5){
   v.y+=.035*sin(t*.4);
   v.x+=.018*cos(t*.4);
  }else{
   if(b>.5){
    float angle=sin(t)*allure;
    if(b>2.5)angle*=-.82;
    if(b==2. || b==4.)angle=-angle;
    float base=b>2.5?1.31:.92;
    float a=angle*.38;
    v.y-=base;
    v.xy=vec2(cos(a)*v.x-sin(a)*v.y,sin(a)*v.x+cos(a)*v.y);
    v.y+=base;
   }
   if(v.y>.74)v.y+=.018*allure*cos(2.*t);
  }
  // Même stature sur le modèle proche, le lointain et son ombre.
  if(!porteur && b<.5){
   float sommet=smoothstep(1.608,1.692,v.y);
   v.y+=sommet*(gabarit.x-1.)*.32;
   v.xz*=1.+sommet*(gabarit.x-1.)*.72;
  }
  v.y*=gabarit.y;
  v.z*=gabarit.x;
  vec3 n=mat3(MODEL_MATRIX)*NORMAL;
  float k=abs(dot(n,normalize(vec3(.93,.47,.61))));
  ton=COLOR.rgb*(vec3(.54,.46,.41)+vec3(.65,.53,.37)*k)*(.86+.14*smoothstep(.04,1.3,v.y));
  if(proche){
   float cote=max(0.,dot(n,normalize(vec3(.86,.61,.41))));
   float plis=smoothstep(.043,.106,length(VERTEX.xz))*(1.-smoothstep(.15,.199,length(VERTEX.xz)));
   float fibre=1.-.058*plis*(1.+cos(70.*VERTEX.x+13.*VERTEX.y+3.*sin(19.*VERTEX.y)+34.*VERTEX.z));
   vec3 pigment=COLOR.rgb;
   bool lin=pigment.g>.33 && pigment.b>pigment.r*.53 && pigment.g>pigment.r*.73;
   bool indigo=pigment.b>pigment.r*1.14;
   if(!porteur && b<.5 && VERTEX.y>1.602 && pigment.b>pigment.r*.51 && pigment.g>pigment.r*.68 && pigment.g>.22){
    pigment*=coiffe;
   }else if(b>4.5 && b<5.5 && lin && !indigo){
    pigment*=pagne;
   }else if(VERTEX.y<1.46 && (b<.5 || ((b==3.||b==4.) && VERTEX.y>1.025))){
    if(indigo) pigment=mix(pigment,pigment.bgr*vec3(.76,.87,.94),min(nuance,.9));
    else if(lin) pigment*=chemise;
   }
   ton=fibre*pigment*(vec3(.765,.711,.695)+vec3(.55,.493,.385)*cote)*(.77+.23*smoothstep(.03,1.2,v.y));
  }
  if(ombre){
   vec3 dep=transpose(mat3(MODEL_MATRIX))*vec3(.93,.47,.61);
   v.xz-=dep.xz*(v.y/.47);
   sol_projete=(MODEL_MATRIX*vec4(v,1.)).xz;
   v.y=proche?.005:.022;
   if(MODEL_MATRIX[3].z< -8.)v.y=-.0095;
  }
  VERTEX=v;
 }
 void fragment(){
  vec3 col=ton;
  if(proche && !ombre){
   float a=atan(tissu.z,tissu.x);
   float y=tissu.y;
   float ourlet=smoothstep(.13,.21,y)*(1.-smoothstep(.88,.96,y));
   float drape=17.*a+1.6*sin(8.*y+3.*a)+1.4*cos(y*5.+a);
   float fil=sin(610.*(tissu.x+tissu.z))*sin(585.*y);
   col*=1.+.043*fil*(1.-smoothstep(.001,.005,fwidth(y)));
   col*=1.-ourlet*(.052+.075*cos(drape)+.048*sin(2.*drape));
   col*=1.-.185*exp(-abs(y-.853)*30.);
   col*=1.-.13*exp(-abs(y-1.446)*23.);
   vec3 N=normalize(normale);
   float cote=max(0.,dot(N,normalize(vec3(.83,.56,.45))));
   vec2 uv=tissu.xy+vec2(.65,.39)*tissu.z;
   float fibre=texture(trame_lin,uv*2.6).r;
   col*=1.+.42*(fibre-.81);
   if(y>1.607 && piece<.5 && abs(tissu.z)<.17){
    col*=.94+.08*cos(153.*y+3.*a)+.023*sin(307.*y);
   }
   if(y>1.435 && y<1.614 && piece<.5 && abs(tissu.z)<.17){
    vec3 origine=col;
    float rebond=max(0.,dot(N,normalize(vec3(-.72,.35,.47))));
    col*=.88+.12*cote;
    col+=rebond*vec3(.087,.077,.082);
    col+=vec3(.049,.039,.037)*(1.-cote);
    if(!porteur&&abs(y-1.57)<.0025 && abs(abs(tissu.z)-.031)<.0012 && tissu.x>.108)col+=vec3(.38,.34,.29);
    col*=1.-.20*smoothstep(1.575,1.616,y);
    col+=vec3(.11,.062,.032)*pow(cote,19.);
    col=mix(origine,col,smoothstep(1.435,1.486,y)*(1.-smoothstep(1.589,1.614,y)));
   }
   float liseret=pow(1.-clamp(abs(dot(N,normalize(direction_vue))),.0,1.),3.);
   col+=vec3(.34,.18,.063)*liseret*cote;
   if(piece>5.5){
    float arc=atan(y-1.833,tissu.x+.129);
    float v=abs(tissu.z);
    float motif=abs(sin(29.*arc)*cos(150.*v));
    if(v<.226 && v>.163)col=mix(vec3(.18,.24,.27),vec3(.89,.64,.31),smoothstep(.29,.62,motif))*(.62+.43*cote);
    col*=.95+.045*sin(163.*arc)+.046*sin(v*501.);
   }else if(piece>4.5 && y<.80){
    float lisiere=fract(y*18.);
    float broderie=abs(sin(57.*a)+cos(194.*y));
    col*=.88+.12*smoothstep(.2,.48,abs(sin(a*12.+.8*sin(y*8.))));
    if(y<.49 && lisiere<.21)col*=.765+.2*broderie;
   }
  }
  // Le décor stocke les couleurs des passants dans l’espace d’affichage.
  // Linéariser une seule fois dans Forward+, après les motifs et l’éclairage.
  vec3 couleur=col;
  if(!OUTPUT_IS_SRGB){
   vec3 ton_srgb=max(couleur,vec3(0.));
   couleur=mix(ton_srgb/12.92,pow((ton_srgb+.055)/1.055,vec3(2.4)),step(vec3(.04045),ton_srgb));
  }
  ALBEDO=couleur;
 }
 """
 var costume=Programmes.obtenir(source_costume)
 var costume_ombre=Programmes.obtenir(ombre_portee(source_costume))
 var dromadaire_ombre=Programmes.obtenir(ombre_portee(preload("res://art/ports/aden/dromadaire.gdshader").code))
 modeles[3]=Dromadaire.modele()
 # Les deux dromadaires gardent leurs indices. Les silhouettes du marché
 # partagent leurs maillages avec les trois marcheurs déjà sur le quai.
 for i in 12+DECALAGES_MARCHE.size()+CLIENTS_MARCHE.size():
  var type=3 if i==10 or i==11 else i%3
  for j in 2:
   var g=Objet.forme(silhouettes[93+type] if j==1 and type<3 else modeles[type])
   g.extra_cull_margin=6. if j==1 else .5
   g.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   g.material_override=Dromadaire.matiere(float(i-10)) if type==3 else ShaderMaterial.new()
   if type!=3:g.material_override.shader=costume
   if j==1:
    g.material_override.shader=dromadaire_ombre if type==3 else costume_ombre
    g.material_override.set_shader_parameter("jour_sol",load("res://art/ports/aden/jour_sol.res"))
   g.material_override.set_shader_parameter("proche",type!=3)
   g.material_override.set_shader_parameter("porteur",type==1)
   if type!=3:
    g.material_override.set_shader_parameter("trame_lin",load("res://art/ports/aden/t1.png"))
    var nuance=NUANCES_MARCHE[i-12] if i>=12 else float(i/3)*.51
    g.material_override.set_shader_parameter("nuance",nuance)
    var coupe=COUPES[i%COUPES.size()]
    var tons=ETOFFES[i%ETOFFES.size()]
    g.material_override.set_shader_parameter("gabarit",coupe)
    g.material_override.set_shader_parameter("chemise",tons[0])
    g.material_override.set_shader_parameter("pagne",tons[1])
    g.material_override.set_shader_parameter("coiffe",tons[2])
   add_child(g)
   if j==0:troupe.append(g)
   else:ombre_acteurs.append(g)
 var boule=SphereMesh.new()
 boule.radial_segments=7
 boule.rings=3
 for i in 7:
  var nuage=Objet.forme(boule)
  var mat=StandardMaterial3D.new()
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  nuage.material_override=mat
  add_child(nuage)
  vapeur.append(nuage)
 for r in [["vagues_coque",0,17,-23],["rames",-18,11,-14],["voile",0,27,-16]]:
  var son=AudioStreamPlayer3D.new()
  son.stream=load("res://art/ports/aden/"+r[0]+".ogg")
  son.position=Vector3(r[1],1,r[2])
  son.volume_db=r[3]
  son.max_distance=17.
  son.unit_size=4.
  son.finished.connect(son.play)
  add_child(son)
  sons.append(son)
  son.play()
# Deux files, à distance des poteaux, des volets et des bêtes.
# Les virages sont tangents aux deux lignes droites. La distance parcourue
# pilote aussi les pieds, y compris pendant les demi-tours.
# Largeur, taille et longueur du pas. Les trajets ne changent pas.
const COUPES=[
 Vector3(1.06,.96,.93),Vector3(.97,1.04,1.06),Vector3(1.,1.,1.),
 Vector3(.94,1.06,1.09),Vector3(1.08,.97,.96),Vector3(.95,.94,.91),
 Vector3(.99,1.02,1.04)]
# Teintes relatives au lin écru, dans l’ordre chemise, pagne et turban.
const ETOFFES=[
 [Vector3.ONE,Vector3(.51,.71,.84),Vector3(.91,.64,.46)],
 [Vector3(.43,.67,.75),Vector3.ONE,Vector3(.59,.42,.33)],
 [Vector3.ONE,Vector3(.89,.73,.55),Vector3(.61,.76,.85)],
 [Vector3(.92,.76,.56),Vector3(.42,.56,.68),Vector3(.63,.81,.89)],
 [Vector3(.83,.53,.39),Vector3(.93,.88,.83),Vector3(.69,.47,.36)],
 [Vector3(.88,.53,.33),Vector3(.57,.68,.72),Vector3(.97,.89,.78)],
 [Vector3.ONE,Vector3(.56,.66,.74),Vector3(.39,.57,.71)]]
const DECALAGES_MARCHE=[6.55,17.66,31.38,10.72,40.2]
const CLIENTS_MARCHE=[Vector3(2.82,-12.52,1.28),Vector3(14.52,-10.53,1.16)]
const NUANCES_MARCHE=[.14,.52,.90,.89,.50,.35,.70]
func passage_marche(distance:float)->Vector3:
 const X=10.38
 const Z=-10.48
 const R=.94
 const ALLER=2.*X+PI*R
 var u=fposmod(distance,2.*ALLER)
 var sens=1. if u<ALLER else -1.
 var a=0. if u<ALLER else -PI
 if u>=ALLER:u-=ALLER
 if u<=2.*X:return Vector3(sens*(u-X),Z-sens*R,a)
 var virage=(u-2.*X)/R
 return Vector3(sens*(X+R*sin(virage)),Z-sens*R*cos(virage),a-virage)

func vie():
 # Les grains et les joncs sont déjà réunis dans le modèle de chaque étal.
 for cl in claies:
  var bord=cl.global_position
  bord.x+=clampf(cam.global_position.x-bord.x,-2.41,2.41)
  cl.lod_bias=DetailVue.biais(cam,bord,.10,3.,7.)
 travail.set_shader_parameter("geste",temps)
 cargaison.actualiser(cam.global_position,temps)
 sternes.material_override.set_shader_parameter("instant",temps)
 nombre_appuis=0
 if capitaine.visible:appui(position_sol,1.08,.72,angle)
 for cle in personnages:
  if not personnages[cle].visible:continue
  var ancre=personnages[cle].global_position
  var ancrage=Vector2(ancre.x,ancre.z)
  var d2=ancre.distance_squared_to(cam.position)
  var proche=personnages[cle].get_node_or_null("Proche")
  if proche:
   # Seuil distinct en approche et au recul pour éviter les clignotements.
   var precis=d2<(81. if proche.visible else 64.)
   if cle in ["rimbaud","righas"]:precis=d2<(400. if proche.visible else 361.)
   if cle=="said_quai" and precis:
    said_debout.actualiser(cam,temps)
   proche.visible=precis
   personnages[cle].get_node("Lointain").visible=not precis
  if cle in ["rimbaud_entrepot","trieuses"]:
   personnages[cle].get_child(0).visible=cam.position.z<.2 or (cam.position.z<12. and absf(cam.position.x-5.)<5.)
  if d2<400.:
   # Le tapis est à 25 mm, au-dessus des ombres de la rue.
   if cle=="rimbaud_entrepot":
    appui(ancrage,1.24,.94,0.,.031)
    var table=ancrage+Vector2(.67,.18)
    appui(table,1.49,1.07,0.,.031)
    for x in [-.34,.34]:
     for z in [-.176,.176]:
      appui(table+Vector2(x,z),.27,.21,0.,.032)
    continue
   if cle=="trieuses":
    appui(ancrage+Vector2(-.33,.05),1.52,1.28,0.,.031)
    appui(ancrage+Vector2(.46,-.175),1.52,1.28,0.,.031)
    if fond[1].visible:
     for sac in [Vector2(1.944,-3.568),Vector2(1.394,-3.718),Vector2(1.634,-4.218),Vector2(7.904,-4.048),Vector2(7.264,-4.108),Vector2(7.714,-4.668),Vector2(6.644,-4.408)]:
      appui(sac,.99,.83,0.,.031)
    continue
   if cle=="rimbaud":
    # Les dalles devant les magasins montent à 24 mm.
    var corps_quai=personnages[cle]
    appui(ancrage+Vector2(-.105,-.051),1.11,.69,-.55,.029)
    for cote in [-.12,.12]:
     var semelle=corps_quai.to_global(Vector3(cote,0,.052+(demarche_arthur.pas_gauche if cote<0 else demarche_arthur.pas_droit)))
     appui(Vector2(semelle.x,semelle.z),.33,.58,corps_quai.rotation.y,.03)
    continue
   appui(ancrage,1.84 if cle=="righas" else 1.03,1.14 if cle=="righas" else .79,0.)
 for i in troupe.size():
  var bete=i==10 or i==11
  var g=troupe[i]
  var o=ombre_acteurs[i]
  var vitesse=.78+.13*(i%4)
  var tour=temps*vitesse+i*14.23+(5.6 if i==5 else 0.)
  var pos=Vector2.ZERO
  var rot=0.
  var marche=1.
  if i<8:
   var demi=40. if i<6 else 28.
   var h=fposmod(tour+demi,demi*4.)
   var x=demi-abs(h-2.*demi)
   pos=Vector2(x,4.1+(i%3)*1.3 if i<6 else -18.4-(i%2)*.75)
   rot=PI if h>2.*demi else 0.
   if i<6 and troupeau!=null:
    var voie:Curve2D=troupeau.passages[i%3]
    var rapport=voie.get_baked_length()/(2.*demi)
    var distance=(x+demi)*rapport
    var cible=voie.sample_baked(distance)
    var u=clampf(troupeau.degagement/Troupeau.DEGAGEMENT,0.,1.)
    var poids=smoothstep(0.,1.,u)
    var ecart=cible-pos
    pos=pos.lerp(cible,poids)
    var tangente=voie.sample_baked(minf(distance+.1,voie.get_baked_length()))-voie.sample_baked(maxf(distance-.1,0.))
    # Orienter aussi les épaules pendant le dégagement initial.
    var sens=-1. if h>2.*demi else 1.
    var direction=Vector2.RIGHT.lerp(tangente.normalized()*rapport,poids)*sens*vitesse
    direction+=ecart*(6.*u*(1.-u)/Troupeau.DEGAGEMENT)
    rot=-direction.angle()
    # Le cycle suit la longueur parcourue, y compris dans les courbes.
    if u<1.:
     var intervalle=troupeau.degagement-troupeau.dernier_pas[i]
     troupeau.surplus[i]+=(direction.length()-vitesse*rapport)*intervalle
     troupeau.dernier_pas[i]=troupeau.degagement
    tour+=vitesse*(temps-troupeau.debut)*(rapport-1.)+troupeau.surplus[i]
  elif i<10:
   pos=Vector2(-12.6 if i==8 else 13.,-4.+8.*sin(tour*.118))
   rot=-PI*.5 if cos(tour*.118)>0 else PI*.5
   marche=abs(cos(tour*.118))
  elif i>=12+DECALAGES_MARCHE.size():
   var client=CLIENTS_MARCHE[i-12-DECALAGES_MARCHE.size()]
   pos=Vector2(client.x,client.y)
   rot=client.z
   marche=0.
  elif i>=12:
   # Chaque allure fluctue légèrement autour du même rythme moyen.
   # L'écart maximal reste borné pour éviter tout rattrapage.
   var phase=temps*.152+2.1*(i-12)
   tour=temps*.91+DECALAGES_MARCHE[i-12]+.83*sin(phase)
   var trajet_marche=passage_marche(tour)
   pos=Vector2(trajet_marche.x,trajet_marche.y)
   rot=trajet_marche.z
  else:
   pos=BETES[i-10]
   rot=-.41 if i==10 else 2.8
   marche=0.
  var dist=pos.distance_to(position_sol)
  g.visible=dist>.61 and dist<43.
  if i>=12 and (not arriere_rue.visible):g.visible=false
  if local(position_sol) and cam.global_basis.z.z>.94:g.visible=false
  var distance_vue=cam.position.distance_squared_to(Vector3(pos.x,1.,pos.y))
  o.visible=g.visible and distance_vue<400. and (pos.y>2.8 or i>=10 or (pos.y< -10 and i<8))
  if not g.visible:continue
  if bete:
   Dromadaire.ajuster(cam,Vector3(pos.x,1.,pos.y),g,o)
  else:
   # Une seule silhouette par passant. Deux seuils distincts évitent
   # de remplacer sans cesse le maillage à la limite de chaque zone.
   var modele=i%3
   var fin=silhouettes[90+modele]
   var loin=silhouettes[93+modele]
   var detail=distance_vue<(441. if g.mesh==fin else 400.)
   var forme=fin if detail else loin
   if g.mesh!=forme:g.mesh=forme
   g.lod_bias=DetailVue.biais(cam,Vector3(pos.x,1.,pos.y),.60,4.,9.) if detail else 1.
  if distance_vue<400.:
   appui(pos,2.68 if bete else 1.,1.21 if bete else .72,rot)
  if not bete and o.visible and o.mesh!=silhouettes[93+i%3]:o.mesh=silhouettes[93+i%3]
  g.position=Vector3(pos.x,0,pos.y)
  g.rotation.y=rot
  o.transform=g.transform
  var pas=1. if bete else COUPES[i%COUPES.size()].z
  var cycle=tour*5.7/pas
  if i==8 or i==9:
   # Distance parcourue sur le trajet en aller-retour.
   var portion=fposmod(tour*.118+PI*.5,TAU)
   var chemin=floor((tour*.118+PI*.5)/TAU)*32.+(8.*(1.-cos(portion)) if portion<PI else 24.+8.*cos(portion))
   cycle=chemin*5.7/pas
   marche=smoothstep(.0,.32,marche)
  if not bete and distance_vue<100.:
   for pied in [-1.,1.]:
    var u=fposmod(cycle/TAU+(.75 if pied>0. else .25),1.)
    var f=smoothstep(.56,1.,u)
    if f>.07 and f<.93:continue
    var ancre=g.to_global(Vector3(.052+(TAU/5.7)*pas*(.28-u+f)*marche,0.,pied*.091*COUPES[i%COUPES.size()].x))
    appui(Vector2(ancre.x,ancre.z),.49,.222,rot,.009)
  for item in [g,o]:
   if item.visible:
    item.material_override.set_shader_parameter("phase",cycle)
    if bete:continue
    item.material_override.set_shader_parameter("allure",marche)
 appuis.visible_instance_count=nombre_appuis
 for i in vapeur.size():
  var q=fposmod(temps*.105+i/7.,1.)
  vapeur[i].position=MOUILLAGE_VAPEUR+Vector3(11.38-q*13.,9.85+6.6*sqrt(q),64.+sin(q*7.))
  vapeur[i].scale=Vector3(2.+5.*q,.94+q,2.+q)
  vapeur[i].material_override.albedo_color=Color(.22,.19,.2,.39*(1.-q))

# Empreintes locales, une seule pour le bateau mobile. Aucun calcul ajouté au large.
func sillages():
 var miroitement=materiau("""shader_type spatial;
 render_mode unshaded, cull_disabled, depth_draw_never;
 uniform float vitesse=0.;
 void fragment(){
  vec2 p=UV*2.-1.;
  float t=TIME;
  float vague=sin(p.y*68.+sin(p.x*19.+t*1.7)+t*2.7);
  float eclat=sin(p.y*165.+p.x*13.+vague*3.+t*3.);
  float r=abs(p.x+.045*vague+.025*eclat);
  float bord=.38-.37*pow(abs(p.y)*1.32,3.);
  float eau=1.-smoothstep(.0,.45,r-bord);
  float ecume=(1.-smoothstep(.02,.11,abs(r-bord)))*smoothstep(.05,.94,eclat)*smoothstep(-.05,.17,bord);
  float trace=(1.-smoothstep(.03,.17,abs(r-.33+.51*p.y)))*smoothstep(.0,.94,eclat)*smoothstep(.15,.55,-p.y)*(1.-smoothstep(.62,1.,abs(p.y)));
  float dent=.52+.48*sin(t*2.7+vague*1.5+eclat+p.y*24.);
  float sel=ecume*(.29+.69*vitesse)*dent+trace*vitesse;
  ALBEDO=mix(vec3(.012,.036,.048),vec3(.29,.145,.063),.37+.29*vague+.17*eclat);
  ALBEDO=mix(ALBEDO,vec3(.89,.94,.87),sel);
  ALPHA=clamp(.66*eau+sel,0.,.92);
 }""")
 var tapis=PlaneMesh.new()
 tapis.size=Vector2.ONE
 for bateau in [Vector4(0,5.5,11,20),Vector4(-27,35,10,26),Vector4(41,42,11,32),Vector4(-59,47,12,35),Vector4(-20,57,9,23),Vector4(60,72,13,38),Vector4(46,87,18,53)]:
  var nappe=Objet.forme(tapis)
  nappe.position=Vector3(bateau.x,-1.211,bateau.y)
  nappe.scale=Vector3(bateau.z,1.,bateau.w)
  nappe.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  if bateau.x==0:
   remous=miroitement.duplicate()
   nappe.material_override=remous
   groupes[4].add_child(nappe)
  else:
   nappe.rotation.y=PI/2.
   nappe.material_override=miroitement
   groupes[3].add_child(nappe)

var remous:ShaderMaterial

# La visée n'hérite jamais du cycle de marche. Seul le personnage oscille.
var capitaine:MeshInstance3D
var epaule=false
var direction_vue=0.
var recul=0.

func habiller_capitaine():
 capitaine.hide()
 capitaine.extra_cull_margin=.55
 capitaine.material_override=materiau("""shader_type spatial;
 render_mode unshaded,cull_disabled;
 uniform float pas;
 uniform float marche;
 uniform bool projeter=false;
 varying vec3 couleur;
 void vertex(){
  vec3 v=VERTEX;
  float membre=UV.x;
  float s=sin(pas)*marche;
  if(membre>.5){
   float sens=(membre==1. || membre==4.)?-1.:1.;
   bool bras=membre>3.5;
   float a=s*sens*(bras?-.32:.49);
   float axe=bras?1.36:.864;
   float genou=max(0.,-cos(pas)*sens)*marche;
   if(!bras && v.y<.46){
    float angle=.52*genou;
    v.yz=mat2(vec2(cos(angle),-sin(angle)),vec2(sin(angle),cos(angle)))*(v.yz-vec2(.46,0.))+vec2(.46,0.);
   }
   v.yz=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*(v.yz-vec2(axe,0.))+vec2(axe,0.);
  }
  v.y-=.088*s*s;
  v.x+=.018*cos(pas)*marche*smoothstep(.15,.83,v.y);
  if(projeter){
   vec3 dep=transpose(mat3(MODEL_MATRIX))*vec3(.93,.47,.61);
   v.xz-=dep.xz*(v.y/.47);
   v.y=.009;
  }
  VERTEX=v;
  float k=abs(dot(mat3(MODEL_MATRIX)*NORMAL,normalize(vec3(.93,.47,.61))));
  couleur=COLOR.rgb*(vec3(.57,.53,.49)+vec3(.52,.39,.27)*k)*(.82+.18*smoothstep(.15,1.5,v.y));
 }
 void fragment(){ALBEDO=projeter?vec3(.37,.23,.135):couleur;}""")
 # Ombre portée douce : une silhouette peinte, posée au sol dans l'axe du
 # soleil (même direction que les ombres peintes du quai). Elle s'éclaircit
 # en s'éloignant des pieds et laisse voir les pavés.
 var plan=PlaneMesh.new()
 plan.size=Vector2(1.,1.)
 plan.center_offset=Vector3(0.,0.,.5)
 ombre_capitaine.mesh=plan
 ombre_capitaine.top_level=true
 ombre_capitaine.extra_cull_margin=1.
 ombre_capitaine.material_override=materiau("""shader_type spatial;
 render_mode unshaded,cull_disabled,depth_draw_never;
 void fragment(){
  float u=UV.y;
  float v=abs(UV.x*2.-1.);
  // Demi-largeur relative : jambes, buste, épaules, cou, tête.
  float l=.30+.28*smoothstep(.04,.42,u)+.16*smoothstep(.42,.7,u)*(1.-smoothstep(.72,.8,u));
  l=mix(l,.24,smoothstep(.79,.83,u));
  l*=1.-smoothstep(.9,1.,u)*.85;
  float bord=1.-smoothstep(l-.22,l+.06,v);
  float pieds=smoothstep(.0,.035,u);
  float fondu=1.-.62*smoothstep(.0,1.,u);
  ALBEDO=vec3(.16,.09,.05);
  ALPHA=bord*pieds*fondu*.5;
 }""")
 ombre_capitaine.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 capitaine.add_child(ombre_capitaine)

@onready var ombre_capitaine=Objet.forme()

# Aide discrète à l'entrée d'un passage, sans dépasser la longueur du pas.
func guider(v:Vector2)->Vector2:
 if position_sol.x>.75 and position_sol.x<3.96 and absf(position_sol.y-Amarrage.AXE)<.52 and absf(v.x)>.7:
  return Vector2(v.x,clampf((Amarrage.AXE-position_sol.y)*3.,-.6,.6)).normalized()*v.length()
 if absf(v.y)<.81 or absf(v.x)>.52:return v
 var x=position_sol.x
 var z=position_sol.y
 var axe=0.
 if z>6.9 and absf(x)<1.64 and (z>=9.2 or v.y>0.):
  axe=0.
 elif z> -2.6 and z<3.1 and absf(absf(x)-5.)<1.92 and (absf(z)<.86 or z*v.y<0.):
  axe=signf(x)*5.
 else:return v
 var dx=x-axe
 if absf(dx)<.56:return v
 if dx*v.x<0. and absf(v.x)>.34:return v
 return Vector2(-signf(dx)*minf(.86,(absf(dx)-.54)*.98),v.y).normalized()*v.length()

func suivre(dt:float,avant:Vector2):
 if not epaule:
  capitaine.hide()
  return
 var delta=position_sol-avant
 var avance=minf(.4,delta.length())
 var sens=Vector2.UP.rotated(-angle)
 var arriere=delta.dot(sens)<0.
 if delta.length()>1. or absf(angle_difference(direction_vue,angle))>1.3:
  direction_vue=angle
  recul=0.
 direction_vue=lerp_angle(direction_vue,angle,1.-exp(-13.*dt))
 var cap=direction_vue
 # Au nord, glisser l’épaule vers l’ouverture avant d’atteindre
 # le coin de la maison, sans changer brutalement de côté ni de cap.
 var axe=absf(position_sol.x)
 var entree=smoothstep(15.,20.,-position_sol.y)*smoothstep(.62,.98,-cos(cap))
 var passage=1.-smoothstep(.32,2.6,absf(axe-28.))
 var lateral=lerpf(.59,-signf(position_sol.x)*1.32,entree*passage)
 var deplacement=Vector2(lateral,sqrt(10.8457-lateral*lateral)).rotated(-cap)
 var possible=recul_libre(deplacement)
 # Rentrer immédiatement devant une paroi et rétablir doucement le recul.
 recul=minf(possible,lerpf(recul,possible,1.-exp(-5.4*dt)))
 var horizontal=position_sol+deplacement*recul
 var hauteur=1.67+.55*recul+Amarrage.hauteur(position_sol.x,position_sol.y)
 cam.position=Vector3(horizontal.x,hauteur,horizontal.y)
 cam.rotation=Vector3(clampf(inclinaison-.128*recul,-1.23,1.22),cap,0.)
 capitaine.visible=recul>(.247 if capitaine.visible else .281)
 if not capitaine.visible:return
 capitaine.position=Vector3(position_sol.x,.012+Amarrage.hauteur(position_sol.x,position_sol.y),position_sol.y)
 var orientation=angle
 if avance>.001 and not arriere:orientation=atan2(-delta.x,-delta.y)
 capitaine.rotation.y=lerp_angle(capitaine.rotation.y,orientation,1.-exp(-12.*dt))
 if nakhoda==null:
  nakhoda=Personnage.capitaine(capitaine)
  capitaine.layers=0
 nakhoda.marcher(dt,avance if delta.length()<1. else 0.,arriere,cam)
 ombre_capitaine.visible=(position_sol.y>2.9 and position_sol.y<9.3) or position_sol.y< -11.
 if ombre_capitaine.visible:
  # Axe du soleil des ombres peintes (.93,.47,.61) : longueur = 1,8 m × 2,37.
  var sol=Vector3(-.93,0.,-.61).normalized()
  ombre_capitaine.global_transform=Transform3D(Basis(Vector3.UP.cross(sol),Vector3.UP,sol).scaled(Vector3(.52,1.,4.1)),capitaine.global_position+Vector3(0.,.006,0.))


func recul_libre(deplacement:Vector2)->float:
 var possible=1.
 for i in range(1,19):
  var p=position_sol+deplacement*(i/18.)
  if not libre(p,true):
   possible=(i-1)/18.
   var borne=i/18.
   for j in 4:
    var milieu=(possible+borne)*.5
    if libre(position_sol+deplacement*milieu,true):possible=milieu
    else:borne=milieu
   break
 return possible

func parler(nom:String,oui:bool):
 var acteur=personnages.get(nom)
 if is_instance_valid(acteur) and acteur.has_method("parler"):
  acteur.parler(oui)

func regarder(nom:String,cible:String):
 var acteur=personnages.get(nom)
 if not is_instance_valid(acteur) or not acteur.has_method("regarder"):return
 if cible=="joueur":
  acteur.regarder(to_global(Vector3(position_sol.x,0.,position_sol.y)))
 elif cible=="":
  acteur.regarder(null)
 elif cible.is_valid_identifier():
  var point=$Reperes.get_node_or_null(NodePath(cible))
  if point is Node3D:acteur.regarder(point.global_position)

func aller_vers(nom:String,repere:String):
 var acteur=personnages.get(nom)
 if not is_instance_valid(acteur) or not acteur.has_method("aller_vers"):return false
 if repere=="joueur":
  var ecart=to_global(Vector3(position_sol.x,0.,position_sol.y))-acteur.global_position
  ecart.y=0.
  if ecart.length()<=1.5:return false
  return acteur.aller_vers(acteur.global_position+ecart-1.5*ecart.normalized())
 if not repere.is_valid_identifier():return false
 var destination=$Reperes.get_node_or_null(NodePath(repere))
 if not destination is Node3D:return false
 if repere=="place_"+nom and acteur.has_method("regagner_place"):
  return acteur.regagner_place(destination.global_transform)
 return acteur.aller_vers(destination.global_position)

var nakhoda:Node3D

## Sol plat d'Aden, mode compatible. Même matière et même lumière que `sol_mat`, écrites
## dans fragment() : le soleil, l'ambiance et les deux lampes des boutiques. L'ombre portée
## vient de jour_sol.res, le relief des joints de la 4e couche de dalles_relief.res
## (préparés par docs/atelier/matieres-aden/cuire.py). Si une lampe ou le soleil change,
## changer aussi les valeurs ici.
static func sol_eclaire(source:String)->Shader:
 source=source.substr(0,source.find(" float lecture("))
 source=source.replace("render_mode cull_disabled, specular_disabled;","render_mode unshaded,cull_disabled;\n uniform sampler2D gres_doux : repeat_enable,filter_linear_mipmap;\n uniform sampler2D jour_sol : repeat_disable,filter_linear_mipmap;")
 source=source.replace("vec3 pave=texture(gres,uvp).rgb;","vec4 pave=texture(gres,uvp);\n  vec3 pente=vec3(0.,1.,0.);")
 source=source.replace("""   vec2 pas=vec2(.00153,.00106);
   float cote=texture(gres,uvp+pas).r;
   float revers=texture(gres,uvp-pas).r;
   relief_joint=clamp((cote-revers)*.47,-.22,.19)*voisin;""","   relief_joint=(pave.a*.41-.22)*voisin;")
 source=source.replace("texture(gres,point.zx","texture(gres_doux,point.zx").replace("texture(gres,lieu*.039","texture(gres_doux,lieu*.039")
 source=source.replace("NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*perturbation*.31*poids);","pente=normalize(pente+perturbation*.31*poids);")
 return Programmes.obtenir(eclairer(source,"""
  vec3 pente_monde=pente;
  float nl=max(dot(pente_monde,astre),0.);
  vec2 trace_jour=point.xz-point.y*vec2(1.97872,1.29787)+grille.xy;
  float direct=1.;
  if(all(greaterThanEqual(trace_jour,vec2(0.))) && all(lessThan(trace_jour,vec2(128.,64.))))
   direct=(1.+.18*clamp((.55-nl)*6.,0.,1.))*texture(jour_sol,(trace_jour*grille.z+.5)/vec2(4096.,2048.)).r;
"""))

## Murs, bois et mobilier du décor : même principe, avec la carte de hauteurs du soleil.
static func decor_eclaire(source:String)->Shader:
 var debut=source.find(" float lecture(")
 var lecture=source.substr(debut,source.find(" void light(){")-debut)
 source=source.substr(0,debut)
 source=source.replace("render_mode cull_disabled, specular_disabled;","render_mode unshaded,cull_disabled;")
 source=source.replace(" void fragment(){",lecture+" void fragment(){")
 return Programmes.obtenir(eclairer(source,"""
  vec3 pente_monde=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
  float nl=max(dot(pente_monde,astre),0.);
  float direct=1.;
  vec2 au_sol=point.xz-point.y*vec2(1.97872,1.29787);
  if(abs(au_sol.x)<1.76 && au_sol.y>21.0315 && au_sol.y<29.54)au_sol.y-=8.5;
  vec2 trace_jour=(au_sol+grille.xy)*grille.z;
  vec2 taille=vec2(textureSize(atlas,0));
  if(nl>0. && all(greaterThanEqual(trace_jour,vec2(0.))) && all(lessThan(trace_jour,taille))){
   // Une façade traverse plusieurs hauteurs dans un seul point de la carte : sans cette
   // marge, elle se faisait de l'ombre à elle-même et se couvrait de rayures.
   float h=4096.+point.y*2000.+min(110.,15./nl)+95.*(1.-abs(pente_monde.y));
   vec2 e=1./taille;
   vec2 coin=(floor(trace_jour)+.5)*e;
   vec2 f=fract(trace_jour);
   direct=(1.+.18*clamp((.55-nl)*6.,0.,1.))*mix(mix(lecture(coin,h),lecture(coin+vec2(e.x,0.),h),f.x),mix(lecture(coin+vec2(0.,e.y),h),lecture(coin+e,h),f.x),f.y);
  }
"""))

## Fin commune : soleil, ambiance et les deux lampes, mêmes réglages que dans _ready().
static func eclairer(source:String,soleil_direct:String)->String:
 var c=func(couleur:Color,force:float)->String:
  var l=couleur.srgb_to_linear()
  return "vec3(%.6f,%.6f,%.6f)"%[l.r*force,l.g*force,l.b*force]
 return source.strip_edges().trim_suffix("}")+"""
  const vec3 astre=vec3(.770183,.389232,.505174);
  vec3 oeil=normalize(CAMERA_POSITION_WORLD-point);
"""+soleil_direct+"""
  float a=1.-max(dot(pente_monde,oeil),0.);
  float b=1.-nl;
  float fd=.5+dot(astre,oeil);
  vec3 eclairage=AMBIANCE+SOLEIL*(nl*direct*(1.+fd*a*a*a*a*a)*(1.+fd*b*b*b*b*b));
  if(abs(point.x)<11. && point.z>-9.5 && point.z<2.6){
   vec3 lampe=vec3(point.x<0.?-5.:5.,2.85,-3.45)-point;
   float loin=length(lampe);
   float portee=loin/6.;
   portee*=portee;
   portee=max(1.-portee*portee,0.);
   lampe/=loin;
   float nl2=max(dot(pente_monde,lampe),0.);
   float fd2=.5+dot(lampe,oeil);
   float b2=1.-nl2;
   eclairage+=LAMPE*(nl2*portee*portee*pow(loin,-1.3)*(1.+fd2*a*a*a*a*a)*(1.+fd2*b2*b2*b2*b2*b2));
  }
  ALBEDO=max((ALBEDO+.055)*pow(eclairage,vec3(.41667))-.055,0.);
 }""".replace("AMBIANCE",c.call(Color("ffede0"),.506)).replace("SOLEIL",c.call(Color("ffda9d"),2.91)).replace("LAMPE",c.call(Color("ffbf76"),2.))

## Ombre portée d'un passant ou d'une bête, à partir de sa propre matière : même pose, mais
## une teinte transparente qui laisse voir les pavés. Le pochoir évite de foncer deux fois là où
## la silhouette se recouvre. L'ombre pâlit loin des pieds, s'efface avant sa limite de vingt
## mètres et reste à peine visible là où le sol est déjà à l’ombre des maisons.
static func ombre_portee(source:String)->String:
 for ligne in ["uniform bool ombre;","const bool ombre=false;"]:source=source.replace(ligne,"const bool ombre=true;")
 source=source.replace('#include "res://art/ports/aden/ombre_piste.gdshaderinc"',"varying vec2 sol_projete;")
 source=source.replace("render_mode unshaded,cull_disabled;","render_mode unshaded,cull_disabled,depth_draw_never,fog_disabled;\n stencil_mode read,write,compare_not_equal,1;\n uniform sampler2D jour_sol:repeat_disable,filter_linear_mipmap;\n varying vec2 force;")
 source=source.replace("  sol_projete=","  force=vec2(clamp(v.y/1.75,0.,1.),0.);\n  sol_projete=")
 source=source.replace("VERTEX=v;","force.y=1.-smoothstep(15.,19.5,distance(CAMERA_POSITION_WORLD,(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz));\n VERTEX=v;")
 return source.substr(0,source.find("void fragment()"))+"""void fragment(){
  float jour=texture(jour_sol,((sol_projete+vec2(64.,40.))*32.+.5)/vec2(4096.,2048.)).r;
  ALBEDO=vec3(.16,.09,.05);
  ALPHA=(.64-.34*force.x)*force.y*mix(.26,1.,jour);
 }"""
