extends RefCounted
## Les instances gardent leurs propres paramètres. Seul le programme est commun.
static var _programmes: Dictionary[String, Shader] = {}

static func obtenir(source: String) -> Shader:
 if not _programmes.has(source):
  var programme := Shader.new()
  programme.code = source
  _programmes[source] = programme
 return _programmes[source]
