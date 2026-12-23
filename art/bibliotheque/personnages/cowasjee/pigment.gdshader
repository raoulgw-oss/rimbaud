shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://art/bibliotheque/personnages/souple.gdshaderinc"
// Tout le personnage en un dessin. COLOR.rgb : la teinte. COLOR.a = 0,5 : la redingote, qui suit les genoux.
instance uniform vec2 plis = vec2(0.);
varying vec3 ton;
void vertex(){
 assouplir(VERTEX,NORMAL,BONE_INDICES,BONE_WEIGHTS);
 if(max(plis.x,plis.y)>0. && COLOR.a<.75 && VERTEX.y>.29 && VERTEX.y<.88 && VERTEX.z<.27){
  float bas=1.-smoothstep(.46,.86,VERTEX.y);
  float genou=mix(plis.y,plis.x,smoothstep(-.14,.14,VERTEX.x));
  VERTEX.z+=bas*genou*smoothstep(-.13,.09,VERTEX.z);
  VERTEX.x*=1.+bas*genou*.55;
 }
 vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 float key=dot(n,normalize(vec3(.93,.47,.61)));
 float rim=dot(n,normalize(vec3(-.38,.71,-.59)));
 float f=.544+.125*max(n.y,0.)+.181*smoothstep(-.24,.37,key)+.353*max(key,0.);
 ton=pow(COLOR.rgb,vec3(.4545))*mix(vec3(.905,.949,1.04),vec3(1.06,.989,.898),smoothstep(-.12,.76,key))*f+vec3(.108,.095,.082)*smoothstep(.59,.98,rim);
 if (!OUTPUT_IS_SRGB) ton=mix(ton/12.92,pow((max(ton,vec3(0.))+.055)/1.055,vec3(2.4)),step(vec3(.04045),ton));
}
void fragment(){ALBEDO=ton;}
