extends RefCounted
const Objet=preload("res://art/bibliotheque/objets/objet.gd")

## Silhouette réservée à la passe d’ombre, sur les indices distants du même maillage.
## Réservé aux acteurs sans déformation ni transparence.
static func silhouette(figure:MeshInstance3D):
 var ombre=Objet.forme()
 ombre.name="Ombre"
 ombre.mesh=figure.mesh
 ombre.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
 ombre.lod_bias=.002
 ombre.visibility_range_end=figure.visibility_range_end
 figure.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 figure.add_child(ombre)
