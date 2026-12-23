shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://art/bibliotheque/personnages/souple.gdshaderinc"
// Lumière du port : soleil de l'est, ciel, renvoi du quai. Teintes portées par les sommets.
// Sans image (UV nulle), COLOR.a = 1 - métal : 1 le drap, 0,78 le cuir, 0 le sabre et les boutons.
// Avec image, COLOR.a = part du visage peint (Tolosa, l'interprète).
varying flat float metal;
varying vec3 peint;
uniform sampler2D visages : repeat_disable,filter_linear_mipmap;
// La tête et le cou tournent sur place, le torse respire (personnages sans squelette).
instance uniform float tete=0.;
instance uniform float souffle=0.;
uniform sampler2D fibre : repeat_enable,filter_linear_mipmap;
varying vec3 pigment;
varying vec2 fil;
varying vec3 n;
varying vec3 vue;
void vertex(){
 assouplir(VERTEX,NORMAL,BONE_INDICES,BONE_WEIGHTS);
 float image=step(.0005,UV.x);
 metal=(1.-COLOR.a)*(1.-image);
 peint=vec3(UV,COLOR.a*image);
 pigment=mix(pow(COLOR.rgb,vec3(.4545)),COLOR.rgb,image);
 fil=vec2(VERTEX.x+.71*VERTEX.z,VERTEX.y+.23*VERTEX.z);
 float a=tete*smoothstep(1.385,1.49,VERTEX.y)*(1.-smoothstep(.17,.22,length(VERTEX.xz-vec2(0.,.035))));
 VERTEX.yz+=vec2(.0016,.0030)*souffle*smoothstep(1.0,1.25,VERTEX.y);
 VERTEX.xz-=vec2(0.,.025);
 VERTEX.xz=vec2(cos(a)*VERTEX.x+sin(a)*VERTEX.z,cos(a)*VERTEX.z-sin(a)*VERTEX.x)+vec2(0.,.025);
 NORMAL.xz=vec2(cos(a)*NORMAL.x+sin(a)*NORMAL.z,cos(a)*NORMAL.z-sin(a)*NORMAL.x);
 n=MODEL_NORMAL_MATRIX*NORMAL;
 vue=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec3 N=normalize(n);
 if(!FRONT_FACING)N=-N;
 float s=dot(N,vec3(.7698,.3890,.5049));
 float jour=smoothstep(-.16,1.,s);
 vec3 lumiere=vec3(.505,.475,.485)+.10*N.y*vec3(.85,.93,1.05)+vec3(.075,.052,.03)*max(-N.y,0.)+jour*vec3(.62,.545,.44);
 vec3 V=normalize(vue);
 float contre=pow(1.-max(dot(N,V),0.),3.)*smoothstep(-.2,.7,dot(N,vec3(-.38,.71,-.59)));
 // Grain commun : serge, toile, cuir, peau. Il s'efface de lui-même avec la distance.
 float grain=texture(fibre,fil*9.).r+.6*texture(fibre,fil.yx*2.3).r-1.2;
 vec3 c=mix(pigment*(1.+.17*grain),texture(visages,peint.xy).rgb,peint.z)*lumiere+contre*vec3(.10,.09,.08);
 if(metal>.1){
  float r=max(dot(reflect(-V,N),vec3(.7698,.3890,.5049)),0.);
  c=c*.82+metal*(pigment*.35*smoothstep(-.2,.8,reflect(-V,N).y)+vec3(1.,.93,.78)*pow(r,24.)*.75);
 }
 ALBEDO=c;
 if(!OUTPUT_IS_SRGB)ALBEDO=mix(c/12.92,pow((max(c,vec3(0.))+.055)/1.055,vec3(2.4)),step(vec3(.04045),c));
}
