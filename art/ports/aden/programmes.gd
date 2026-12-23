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

## Accolade qui ferme fragment(), ou -1 si on ne peut rien ajouter avant elle.
static func fin_fragment(source: String) -> int:
 var debut := source.find("void fragment()")
 if debut < 0 or source.count("render_mode") != 1:return -1
 var ouvre := source.find("{", debut)
 var profondeur := 0
 for i in range(ouvre, source.length()):
  var lettre := source[i]
  if lettre == "{":profondeur += 1
  elif lettre == "}":
   profondeur -= 1
   if profondeur == 0:return -1 if source.substr(ouvre, i - ouvre).contains("return") else i
 return -1

## Mode Ultra : les matières peintes sans éclairage écrivent des couleurs d'écran, le moteur attend
## de la lumière linéaire. Sans conversion, les cordes, les sacs et les costumes sortent délavés.
## Les images restent en couleurs d'écran pendant le calcul, comme en mode compatible.
static func lineariser(source: String) -> String:
 if not source.contains("shader_type spatial") or not source.contains("unshaded"):return source
 # Certaines matières repartent du texte d'une autre, déjà convertie.
 if source.contains("OUTPUT_IS_SRGB") or source.contains("CURRENT_RENDERER") or source.contains("couleurs d'écran converties"):return source
 for mode in ["blend_mul", "blend_add", "blend_sub"]:
  if source.contains(mode):return source
 var fin := fin_fragment(source)
 if fin < 0:return source
 var texte := source.substr(0, fin) + "\n  // couleurs d'écran converties\n  ALBEDO=mix(ALBEDO/12.92,pow((max(ALBEDO,vec3(0.))+.055)/1.055,vec3(2.4)),step(vec3(.04045),ALBEDO));\n " + source.substr(fin)
 return texte.replace("source_color,", "").replace(":source_color;", ";").replace(": source_color;", ";")

## Ajoute le mélange à la fin de fragment(). Laisse la source intacte si elle a déjà
## sa brume, si elle la refuse, ou si son fragment peut finir avant la dernière ligne.
static func brumer(source: String) -> String:
 if RenderingServer.get_current_rendering_method() != "gl_compatibility":return lineariser(source)
 if not source.contains("shader_type spatial") or source.contains("brume_port") or source.contains("fog_disabled"):return source
 for mode in ["blend_mul", "blend_add", "blend_sub"]:
  if source.contains(mode):return source
 var fin := fin_fragment(source)
 if fin < 0:return source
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

## Ombre au soleil d'un lot d'objets ou de bêtes posés sur le quai d'Aden, tirée de leur propre
## matière : même pose, aplatie au sol, transparente, une seule couche par pixel (pochoir).
## Rien au-dessus de l'eau ni sur le bateau, et presque rien là où le sol est déjà à l'ombre.
static func ombre_quai(source: String) -> Shader:
 var modes := source.find("render_mode")
 var texte := source.substr(0, modes) + """render_mode unshaded,cull_disabled,depth_draw_never,fog_disabled;
 stencil_mode read,write,compare_not_equal,1;
 uniform sampler2D jour_sol:repeat_disable,filter_linear_mipmap;
 varying vec2 sol_projete;
 varying float haut_projete;""" + source.substr(source.find(";", modes) + 1)
 var debut := texte.find("void fragment()")
 var fin := texte.rfind("}", debut)   # dernière accolade de vertex()
 return obtenir(texte.substr(0, fin) + """
  vec4 pose_sol=MODEL_MATRIX*vec4(VERTEX,1.);
  haut_projete=max(pose_sol.y,0.);
  pose_sol.xz-=haut_projete*vec2(1.97872,1.29787);
  pose_sol.y=.006;
  sol_projete=pose_sol.xz;
  POSITION=PROJECTION_MATRIX*VIEW_MATRIX*pose_sol;
 }
 void fragment(){
  if(sol_projete.y>10.05 && abs(sol_projete.x)>1.5)discard;
  float jour=clamp(texture(jour_sol,((sol_projete+vec2(64.,40.))*32.+.5)/vec2(4096.,2048.)).r*4.-1.5,0.,1.);
  ALBEDO=vec3(.16,.09,.05);
  ALPHA=(.62-.22*clamp(haut_projete/.9,0.,1.))*mix(.26,1.,jour);
 }""")

static func matiere_ombre_quai(origine: ShaderMaterial, source: String) -> ShaderMaterial:
 var matiere := origine.duplicate() as ShaderMaterial
 matiere.shader = ombre_quai(source)
 matiere.set_shader_parameter("jour_sol", load("res://art/ports/aden/jour_sol.res"))
 return matiere

## Texte d'origine d'un programme, avant l'ajout de la brume.
static func source_de(programme: Shader) -> String:
 for source in _programmes:
  if _programmes[source] == programme:return source
 return programme.code
