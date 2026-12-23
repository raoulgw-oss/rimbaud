extends RefCounted
const Objet=preload("res://art/bibliotheque/objets/objet.gd")

# Une identité par modèle. Chaque apparition conserve sa propre pose.
const ATELIER=preload("res://art/ports/aden/atelier.gd")
const ARTHUR=preload("res://art/ports/aden/arthur_aden.glb")
const CONSTANTIN=preload("res://art/ports/aden/righas.glb")
const SAID = preload("res://art/ports/aden/said_assis.glb")
const BARDEY = preload("res://art/ports/aden/bardey_assis.glb")
static var tissus:Dictionary={}

static func rimbaud(parent:Node3D, aux_balances:=false) -> Node3D:
 var acteur=ATELIER.new()
 acteur.installer(parent,ARTHUR,"pesee" if aux_balances else "quai")
 return acteur

static func righas(parent:Node3D, ombres:=false, nom:="") -> Node3D:
 var acteur=Objet.scene(CONSTANTIN)
 acteur.set_script(preload("res://art/bibliotheque/personnages/righas.gd"))
 for figure in acteur.find_children("*","MeshInstance3D",true,false):
  if not ombres:figure.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  for k in figure.mesh.get_surface_count():
   var pigment=figure.mesh.surface_get_material(k).resource_name
   if not tissus.has(pigment):
    var mat=ShaderMaterial.new()
    mat.shader=preload("res://art/ports/aden/righas.gdshader")
    mat.set_shader_parameter("peau",pigment=="b87854")
    mat.set_shader_parameter("cheveux",pigment=="35231e")
    mat.set_shader_parameter("metal",pigment=="bd8545")
    mat.set_shader_parameter("fibre",preload("res://art/ports/aden/t1.png"))
    tissus[pigment]=mat
   figure.set_surface_override_material(k,tissus[pigment])
 if not nom.is_empty():acteur.name=nom
 parent.add_child(acteur)
 return acteur

static func au_comptoir(said:bool) -> Node3D:
 return Objet.scene((SAID if said else BARDEY))

static func said_au_quai(parent:Node3D, modele:Node3D) -> RefCounted:
 return preload("res://art/bibliotheque/personnages/said_quai.gd").new(parent,modele)

# Silhouette fixe. Le port conserve le choix de la pose, du tissu et de la portée.
static func figurant(parent:Node3D, nom:String, modele:Mesh, ancre:Vector3, cap:float,
                     matiere:Material, portee:float) -> MeshInstance3D:
 var acteur=Objet.placer(parent,nom,modele,ancre,cap,matiere,portee)
 preload("res://art/bibliotheque/personnages/ombres.gd").silhouette(acteur)
 return acteur

static func capitaine(parent:Node3D) -> Node3D:
 var acteur=load("res://art/bibliotheque/personnages/capitaine.gd").new()
 acteur.name="Nakhoda"
 parent.add_child(acteur)
 return acteur
