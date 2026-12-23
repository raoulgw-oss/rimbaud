extends "res://art/bibliotheque/personnages/vivant.gd"
## Tolosa et l'interprète somali, au quai d'Aden avec l'officier de la Résidence.
const Officier:=preload("res://art/bibliotheque/personnages/officier_residence/officier.gd")
var ombre:MeshInstance3D

func _ready():
 material_override=Officier.etoffe()
 cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 ombre=Officier.nappe_ombre()
 add_child(ombre)

func _process(dt:float):
 super(dt)
 ombre.global_transform=Officier.place_ombre(global_position)
