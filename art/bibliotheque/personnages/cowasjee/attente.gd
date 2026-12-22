extends Node3D
# Le port reste responsable du placement et du repère de dialogue.
static var pigment: ShaderMaterial

func _ready() -> void:
 if pigment == null:
  pigment = ShaderMaterial.new()
  pigment.shader = preload("res://art/bibliotheque/personnages/cowasjee/pigment.gdshader")
 for morceau in $Humain.find_children("*", "MeshInstance3D", true, false):
  morceau.material_override = pigment
 var lecteur := $Humain.find_child("*AnimationPlayer*", true, false) as AnimationPlayer
 if not lecteur or not lecteur.has_animation(&"Attente"):
  push_error("Cowasjee — pose Attente introuvable")
  return
 lecteur.play(&"Attente")
 lecteur.advance(0.0)
 lecteur.pause()
