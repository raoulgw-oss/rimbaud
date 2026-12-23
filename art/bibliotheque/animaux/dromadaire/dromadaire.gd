extends RefCounted
const Objet=preload("res://art/bibliotheque/objets/objet.gd")

static var debout:Mesh

static func modele() -> Mesh:
 if debout==null:
  var source=Objet.scene(preload("res://art/ports/aden/dromadaire.glb"))
  debout=source.find_children("*","MeshInstance3D",true,false)[0].mesh
  source.free()
 return debout

# La marche et la nuance sont propres à chaque bête.
static func matiere(nuance:float) -> ShaderMaterial:
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://art/ports/aden/dromadaire.gdshader")
 mat.set_shader_parameter("nuance",nuance)
 mat.set_shader_parameter("trame_lin",preload("res://art/ports/aden/t1.png"))
 return mat

const DetailVue=preload("res://art/bibliotheque/personnages/detail.gd")

# Garder les détails du bât à proximité et au zoom, y compris sur l’ombre.
static func ajuster(cam:Camera3D,centre:Vector3,corps:MeshInstance3D,ombre:MeshInstance3D):
 var biais=DetailVue.biais(cam,centre,.28,3.,6.5)
 corps.lod_bias=biais
 if ombre.visible:ombre.lod_bias=biais*biais
