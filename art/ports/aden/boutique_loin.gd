extends RefCounted
## Boutiques vues de loin : une image de l'intérieur réel, posée derrière la porte.
## Peinte depuis le ponton par docs/atelier/boutiques-loin/cuire.gd, à refaire si
## l'intérieur change. Même contenu que la boutique complète : rien n'apparaît à vingt mètres.
const Objet=preload("res://art/bibliotheque/objets/objet.gd")
const Programmes=preload("res://art/ports/aden/programmes.gd")
const OEIL=Vector3(0.,1.95,15.7)
const PLAN=-.3
const BAS=.02
const LARGEUR=5.2
const HAUTEUR=3.4

static func installer(parent:Node3D,j:int):
 var plan=QuadMesh.new()
 plan.size=Vector2(LARGEUR,HAUTEUR)
 var vue=Objet.forme(plan,ShaderMaterial.new(),"BoutiqueLoin")
 vue.position=Vector3(-5.+10.*j,BAS+HAUTEUR*.5,PLAN)
 vue.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 vue.material_override.shader=Programmes.obtenir("""shader_type spatial;
 render_mode unshaded;
 uniform sampler2D interieur : source_color,repeat_disable,filter_linear_mipmap;
 void fragment(){
  // Un cran plus net et plus dense : la réduction adoucit les bois sombres.
  ALBEDO=pow(texture(interieur,UV,-.8).rgb,vec3(1.14));
 }
 """)
 vue.material_override.set_shader_parameter("interieur",load("res://art/ports/aden/boutique_loin%d.webp"%j))
 parent.add_child(vue)
