shader_type spatial;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
#else
render_mode unshaded,cull_disabled;
#endif
uniform float phase;
uniform bool peau;
uniform bool metal;
varying vec3 p;
varying vec3 lumiere;
uniform sampler2D fibre : repeat_enable,filter_linear_mipmap;
void vertex(){
 p=VERTEX;
 float t=TIME+phase;
 float tri=smoothstep(.215,.37,p.z)*(1.-smoothstep(.594,.64,p.y))*(peau?1.:smoothstep(.496,.515,p.y));
 float pas=t*2.45+sign(p.x)*1.54;
 VERTEX.x+=.012*tri*sin(pas);
 VERTEX.y+=tri*.01*(.5+.5*cos(pas));
 VERTEX.z+=tri*.007*sin(pas*1.4);
 float haut=smoothstep(.62,.94,p.y);
 VERTEX.x+=haut*.008*sin(.93*t);
 VERTEX.y+=haut*.003*sin(1.86*t);
 vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 float soleil=dot(n,normalize(vec3(-.59,.63,.51)));
 float liseret=max(0.,dot(n,normalize(vec3(.65,.42,-.62))));
 lumiere=(vec3(.68,.62,.63)+vec3(.51,.43,.31)*smoothstep(-.4,.8,soleil)+vec3(.46,.32,.18)*liseret*liseret)*(.60+.4*smoothstep(.03,.68,p.y));
}
void fragment(){
 vec2 uv=vec2(p.x+.37*p.z,p.y-.63*p.z);
 float lin=texture(fibre,uv*6.).r;
 vec3 pigment=COLOR.rgb;
 if(OUTPUT_IS_SRGB)pigment=pow(pigment,vec3(.454545));
 vec3 c=pigment*lumiere*(1.+(peau?.21:.39)*(lin-.77));
 // Ombre du rebord et des mains sur le café, en coordonnées locales.
 if(!peau && p.y<.50 && p.z>.09){
  float rayon=length(vec2(p.x,p.z-.346));
  float panier=1.-smoothstep(.244,.255,rayon);
  float bord=smoothstep(.16,.24,rayon)*(1.-smoothstep(.238,.245,rayon));
  float abri=1.-smoothstep(.01,.115,abs(p.y-.438));
  vec2 main_locale=vec2(abs(p.x)-.082,(p.z-.383)*.68);
  float ombre=(1.-smoothstep(.024,.098,length(main_locale)))*smoothstep(.445,.466,p.y);
  c*=1.-panier*(.12+.19*abri+.27*bord+.32*ombre);
 }
 if(peau)c*=vec3(.79,.77,.75);
 if(metal)c+=vec3(.28,.19,.09)*pow(max(0.,dot(NORMAL,normalize(vec3(.5,.63,.42)))),9.);
 ALBEDO=c;
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 ROUGHNESS=metal?.35:(peau?.52:.85);
 SPECULAR=metal?.54:.18;
 EMISSION=c*.32;
 #endif
}
