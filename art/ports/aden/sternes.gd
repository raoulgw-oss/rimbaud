extends MeshInstance3D
const Programmes=preload("res://art/ports/aden/programmes.gd")
## Sternes de la rade, corps effilé, queue fourchue et ailes en deux segments.
## Une seule surface pour le vol entier. Les cinq trajectoires suivent le temps de la scène.
const NOMBRE=5
var surface=SurfaceTool.new()

func _ready():
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in NOMBRE:
  surface.set_uv(Vector2(i,0))
  modele()
 mesh=surface.commit()
 surface=null
 cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 custom_aabb=AABB(Vector3(-41,11,24),Vector3(78,26,66))
 var effet=Programmes.obtenir("""shader_type spatial;
 render_mode unshaded,cull_disabled;
 uniform float instant;
 varying vec3 ton;
 void vertex(){
  float i=UV.x;
  vec3 p=VERTEX;
  float t=instant+i*1.77;
  float a=3.51+instant*(.236+i*.005)-i*.126;
  vec2 rayon=vec2(34.-i*.63,20.+i*1.02);
  vec2 route=normalize(vec2(-rayon.x*sin(a),-rayon.y*cos(a)));
  vec3 centre=vec3(-4.+rayon.x*cos(a),23.25-7.5*cos(a)+2.4*sin(t*.71)+i*.22,61.-rayon.y*sin(a));
  float envol=smoothstep(.15,.83,sin(t*1.24));
  float phase=t*19.4;
  float bras=.17+envol*.75*sin(phase);
  float main=-.15+envol*.79*sin(phase-.91);
  float portee=abs(p.z);
  float coude=min(.226,portee);
  float bout=max(0.,portee-.226);
  p.y+=coude*sin(bras)+bout*sin(main);
  p.z=sign(p.z)*(coude*cos(bras)+bout*cos(main));
  float roulis=.17+.27*sin(t*1.11);
  p.yz=mat2(vec2(cos(roulis),sin(roulis)),vec2(-sin(roulis),cos(roulis)))*p.yz;
  p.xz=mat2(route,vec2(-route.y,route.x))*p.xz;
  VERTEX=p+centre;
  ton=COLOR.rgb*vec3(.85,.76,.69)*(.75+.19*sin(bras+.43));
 }
 void fragment(){ ALBEDO=ton; }""")
 var mat=ShaderMaterial.new()
 mat.shader=effet
 material_override=mat

func modele():
 var dos=Color("dfdcd6")
 var ailes=Color("bfbab3")
 var encre=Color("33282a")
 # Le bec pointe selon +X dans le repère du corps.
 var bec=Vector3(.269,.012,0)
 var front=Vector3(.179,.053,0)
 var gorge=Vector3(.166,-.017,0)
 var cou=Vector3(.091,.041,0)
 var ventre=Vector3(.038,-.048,0)
 var croupion=Vector3(-.136,.008,0)
 for signe in [-1,1]:
  var joue=Vector3(.147,.012,.037*signe)
  var flanc=Vector3(.048,.011,.05*signe)
  triangle(bec,front,joue,Color("d99648"))
  triangle(bec,joue,gorge,Color("ac592d"))
  triangle(front,cou,joue,encre)
  triangle(joue,cou,flanc,dos)
  triangle(gorge,joue,ventre,dos)
  triangle(ventre,joue,flanc,dos)
  triangle(ventre,flanc,croupion,dos)
  triangle(flanc,cou,croupion,ailes)
  triangle(croupion,Vector3(-.265,.032,.085*signe),flanc,dos)
  var bord=Vector3(-.086,.008,.035*signe)
  var poignet=Vector3(.096,.018,.226*signe)
  var coude=Vector3(-.031,.0,.226*signe)
  var penne=Vector3(-.097,-.018,.486*signe)
  triangle(bord,flanc,poignet,dos)
  triangle(bord,poignet,coude,ailes)
  triangle(coude,poignet,penne,ailes)
  triangle(penne,poignet,Vector3(-.034,-.01,.429*signe),Color("645b58"))

func triangle(a,b,c,teinte):
 surface.set_color(teinte)
 surface.add_vertex(a)
 surface.add_vertex(b)
 surface.add_vertex(c)
