extends RefCounted
const Objet=preload("res://art/bibliotheque/objets/objet.gd")

## Le port choisit les ressources. Aucun chargement de l'autre escale.
## Le pont animé appartient à ce navire et suit sa propre cargaison.
static func greer(parent:Node3D, source:PackedScene, shader:Shader, tissus:Dictionary,
                  roles:Dictionary, ultra:bool, portee_detail:float) -> ShaderMaterial:
 var coque=Objet.scene(source)
 parent.add_child(coque)
 var pont:ShaderMaterial
 for piece in coque.get_children():
  if not piece is MeshInstance3D:continue
  var surface=Objet.matiere(shader,tissus)
  surface.set_shader_parameter("piece",roles.get(str(piece.name),0))
  piece.material_override=surface
  if piece.name=="Detail":Objet.portee(piece,portee_detail)
  if piece.name=="Pont":pont=surface
  piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if ultra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return pont

## La coque et les rames suivent le même parent mobile que leur reflet.
static func reflet(parent:Node3D, piece:MeshInstance3D, surface:Material, portee:float):
 var miroir=Objet.forme(piece.mesh,surface,str(piece.name)+"Reflet")
 miroir.transform=piece.transform
 miroir.extra_cull_margin=2.
 Objet.portee(miroir,portee)
 miroir.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(miroir)
