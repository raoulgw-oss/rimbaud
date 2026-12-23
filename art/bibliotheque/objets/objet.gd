extends RefCounted
## Le modèle est partagé en lecture. Chaque placement possède ses propres
## transformée, portée, visibilité et éventuels paramètres animés.

static func forme(modele:Mesh=null, matiere:Material=null, nom:StringName=&"") -> MeshInstance3D:
 var piece=MeshInstance3D.new()
 if modele!=null:piece.mesh=modele
 if matiere!=null:piece.material_override=matiere
 if not nom.is_empty():piece.name=nom
 return piece

# Même modèle fixe, placement et visibilité indépendants pour chaque occurrence.
static func placer(parent:Node3D, nom:StringName, modele:Mesh, ancre:Vector3, cap:float,
                   surface:Material, distance_max:float) -> MeshInstance3D:
 var piece=forme(modele,surface,nom)
 portee(piece,distance_max)
 poser(parent,piece,ancre,cap)
 return piece

static func scene(modele:PackedScene) -> Node3D:
 # Godot conserve les ressources partagées et réinstancie les squelettes.
 return modele.instantiate() as Node3D

static func poser(parent:Node3D, piece:Node3D, ancre:Vector3, cap:float):
 piece.position=ancre
 piece.rotation.y=cap
 parent.add_child(piece)

static func portee(piece:GeometryInstance3D, fin:float, marge:=0., debut:=0.):
 piece.visibility_range_begin=debut
 piece.visibility_range_end=fin
 piece.visibility_range_end_margin=marge

## Le même modèle tracé avec moins de triangles au-delà d'un seuil (en mètres, depuis son centre).
## De près rien ne change. La copie partage le maillage et les matières : elle ne pèse rien.
static func alleger_au_loin(piece:MeshInstance3D, seuil:float, biais:float):
 var fin=piece.visibility_range_end
 if fin>0. and fin<=seuil:return
 var loin=MeshInstance3D.new()
 loin.name=String(piece.name)+"Loin"
 loin.mesh=piece.mesh
 loin.material_override=piece.material_override
 for i in piece.mesh.get_surface_count():loin.set_surface_override_material(i,piece.get_surface_override_material(i))
 loin.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 loin.lod_bias=piece.lod_bias*biais
 portee(loin,fin,piece.visibility_range_end_margin,seuil)
 portee(piece,seuil,0.)
 piece.add_child(loin)

static func matiere(source:Shader, parametres:Dictionary) -> ShaderMaterial:
 var m=ShaderMaterial.new()
 m.shader=source
 for cle in parametres:m.set_shader_parameter(cle,parametres[cle])
 return m

static func serie(instances:MultiMesh, surface:Material=null) -> MultiMeshInstance3D:
 var lot=MultiMeshInstance3D.new()
 lot.multimesh=instances
 lot.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 if surface!=null:lot.material_override=surface
 return lot

static func chargement(nom:String, modele:Mesh, capacite:int, surface:Material) -> MultiMeshInstance3D:
 # Les quantités et les matrices ne doivent jamais passer d'un lot à l'autre.
 var instances=MultiMesh.new()
 instances.transform_format=MultiMesh.TRANSFORM_3D
 instances.mesh=modele
 instances.instance_count=capacite
 instances.visible_instance_count=0
 var lot=serie(instances,surface)
 lot.name=nom
 return lot

# Cache limité à l'assemblage propriétaire. Aucun modèle de port gardé en mémoire
# après la destruction de l'assemblage. Les matières animées en sont exclues.
var _blocs:Dictionary={}
var _teintes:Dictionary={}

func bloc(taille:Vector3, couleur:Color, rugosite:float) -> MeshInstance3D:
 if not _blocs.has(taille):
  var volume=BoxMesh.new()
  volume.size=taille
  _blocs[taille]=volume
 var cle=[couleur,rugosite]
 if not _teintes.has(cle):
  var surface=StandardMaterial3D.new()
  surface.albedo_color=couleur
  surface.roughness=rugosite
  _teintes[cle]=surface
 return forme(_blocs[taille],_teintes[cle])

## Composants d'architecture ou d'étal. Les réglages portent sur les nœuds
## de cette occurrence. Aucun matériau du fichier maître n'est remplacé.
static func ensemble(modele:PackedScene, surface:Material, fin:float, marge:float) -> Node3D:
 var groupe=scene(modele)
 for piece in groupe.find_children("*","MeshInstance3D",true,false):
  piece.material_override=surface
  piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  portee(piece,fin,marge)
 return groupe
