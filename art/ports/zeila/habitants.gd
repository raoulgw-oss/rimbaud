extends RefCounted
const Personnage=preload("res://art/bibliotheque/personnages/personnage.gd")

static func installer(port:Node3D):
 var mat := ShaderMaterial.new()
 mat.shader = preload("res://art/ports/zeila/personne.gdshader")
 mat.set_shader_parameter("grain",preload("res://art/ports/zeila/grain.res"))
 mat.set_shader_parameter("portraits",preload("res://art/ports/zeila/portraits.res"))
 var gens := {
  "Abdi":[preload("res://art/ports/zeila/abdi.res"),Vector3(8.54,1.42,-34),-1.57],
  "Houmed":[preload("res://art/ports/zeila/houmed.res"),Vector3(6.65,1.42,-32),2.45],
  "Abban":[preload("res://art/ports/zeila/abban.res"),Vector3(-26.55,1.34,-68.5),-0.28],
  "Tolosa":[preload("res://art/ports/zeila/tolosa.res"),Vector3(-21.6,1.34,-75.93),-1.57],
  "Gouverneur":[preload("res://art/ports/zeila/gouverneur.res"),Vector3(0,1.67,-75.30),0.12],
  "Agent":[preload("res://art/ports/zeila/agent.res"),Vector3(-3.38,1.67,-73.76),1.57],
  "Aine":[preload("res://art/ports/zeila/aine.res"),Vector3(-1.84,1.695,-74.85),0.39],
  "Cadet":[preload("res://art/ports/zeila/cadet.res"),Vector3(1.42,1.67,-75.21),-0.17],
  "Garde":[preload("res://art/ports/zeila/garde.res"),Vector3(1.26,1.335,-58.12),-0.3],
  "Indigo":[preload("res://art/ports/zeila/indigo.res"),Vector3(-2,1.333,-31),2.63],
  "Jarreiere":[preload("res://art/ports/zeila/jarreiere.res"),Vector3(-2,1.333,-32.5),0.65],
  "Chamelier":[preload("res://art/ports/zeila/chamelier.res"),Vector3(1.07,1.333,-36),3.04],
  "Enfant":[preload("res://art/ports/zeila/enfant.res"),Vector3(-2.7,1.333,-41),0.4],
  "Chevre":[preload("res://art/ports/zeila/chevre.res"),Vector3(-1.66,1.34,-40.7),2.95],
 }
 for nom in gens:
  var pose=gens[nom]
  var figure=Personnage.figurant(port,nom,pose[0],pose[1],pose[2],mat,38.)
  preload("res://art/bibliotheque/personnages/ombres.gd").silhouette(figure)
