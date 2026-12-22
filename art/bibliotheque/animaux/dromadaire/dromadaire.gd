extends RefCounted

static var debout:Mesh

static func modele() -> Mesh:
 if debout==null:
  var source=preload("res://art/ports/aden/dromadaire.glb").instantiate()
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
