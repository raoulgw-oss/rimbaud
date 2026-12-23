extends RefCounted
## Les instances gardent leurs propres paramètres. Seul le programme est commun.
static var _programmes: Dictionary[String, Shader] = {}

## Brume du port, même loi que le moteur (exponentielle avec la distance).
## Le moteur emballe puis déballe la brume à chaque point de l'image, ce qui coûte
## cher sur les vieilles cartes. En mode compatible, la matière la mélange elle-même,
## avec ces valeurs écrites en dur dans le programme.
const BRUME_COULEUR := Color("ffd4ac")
const BRUME_DENSITE := .0016
static var _brume_coupee := false

static func obtenir(source: String) -> Shader:
 if not _programmes.has(source):
  var programme := Shader.new()
  programme.code = brumer(source)
  _programmes[source] = programme
 return _programmes[source]

## Pour l'essai de fluidité F9/F10 seulement : refait les programmes sans brume.
static func couper_brume(coupee: bool) -> void:
 if coupee == _brume_coupee:return
 _brume_coupee = coupee
 for source in _programmes:_programmes[source].code = brumer(source)

## Ajoute le mélange à la fin de fragment(). Laisse la source intacte si elle a déjà
## sa brume, si elle la refuse, ou si son fragment peut finir avant la dernière ligne.
static func brumer(source: String) -> String:
 if RenderingServer.get_current_rendering_method() != "gl_compatibility":return source
 if not source.contains("shader_type spatial") or source.contains("brume_port") or source.contains("fog_disabled"):return source
 for mode in ["blend_mul", "blend_add", "blend_sub"]:
  if source.contains(mode):return source
 var debut := source.find("void fragment()")
 if debut < 0 or source.count("render_mode") != 1:return source
 var ouvre := source.find("{", debut)
 var profondeur := 0
 var fin := -1
 for i in range(ouvre, source.length()):
  var lettre := source[i]
  if lettre == "{":profondeur += 1
  elif lettre == "}":
   profondeur -= 1
   if profondeur == 0:
    fin = i
    break
 if fin < 0 or source.substr(ouvre, fin - ouvre).contains("return"):return source
 # Les matières écrivent en sRGB et le moteur mélange la brume en lumière linéaire.
 # Même mélange ici : racine carrée pour les matières peintes, courbe sRGB pour les autres.
 var melange := "" if _brume_coupee else "\n  float loin_port=length(VERTEX)*brume_port.a;\n"
 if _brume_coupee:pass
 elif source.contains("unshaded"):melange += "  ALBEDO=sqrt(mix(brume_port.rgb*brume_port.rgb,ALBEDO*ALBEDO,exp(-loin_port)));\n "
 else:melange += "  ALBEDO=max((ALBEDO+.055)*exp(-.41667*loin_port)-.055,0.);\n  EMISSION+=max((brume_port.rgb+.055)*pow(1.-exp(-loin_port),.41667)-.055,0.);\n "
 var texte := source.substr(0, fin) + melange + source.substr(fin)
 var modes := texte.find("render_mode")
 var point := texte.find(";", modes)
 var c := BRUME_COULEUR   # en mode compatible, les matières écrivent déjà en sRGB
 var constante := "const vec4 brume_port=vec4(%.6f,%.6f,%.6f,%.6f);" % [c.r, c.g, c.b, BRUME_DENSITE]
 return texte.substr(0, point) + ",fog_disabled;\n " + constante + texte.substr(point + 1)
