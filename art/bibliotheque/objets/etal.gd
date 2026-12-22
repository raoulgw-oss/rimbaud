extends RefCounted
const Objet=preload("res://art/bibliotheque/objets/objet.gd")

## Chaque étal fournit ses deux maillages et son emprise. Un seul seuil
## synchronise l'étal complet au loin et les tentures à portée du joueur.
static func installer(parent:Node3D, lointain:Mesh, tenture:Mesh, emprise:AABB,
                      tissu:Material, seuil:float, biais:float):
 var fond=Objet.forme(lointain,tissu)
 var detail=Objet.forme(tenture,tissu)
 Objet.portee(fond,0.,0.,seuil)
 Objet.portee(detail,seuil)
 detail.lod_bias=biais
 for piece in [fond,detail]:
  piece.custom_aabb=emprise
  piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  parent.add_child(piece)
