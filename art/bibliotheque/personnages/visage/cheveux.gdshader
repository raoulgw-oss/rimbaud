shader_type spatial;
render_mode unshaded,cull_disabled;
// Cheveux, sourcils et cils : rubans rangés en mèches. COLOR.r : du foncé au clair, .g : ombre de la racine, .b : cil.
// COLOR.a : 1 = milieu d'une mèche, .55 = son bord, 0,1 = sourcils et cils.
#include "lumiere.gdshaderinc"
uniform vec3 fonce=vec3(.235,.145,.088);
uniform vec3 clair=vec3(.600,.400,.245);
uniform sampler2D brins:hint_default_white,repeat_enable,filter_linear_mipmap_anisotropic;
varying vec3 direct;
varying vec3 diffus;
varying float vu;
varying vec3 fil;
void vertex(){
 mat3 m=mat3(normalize(MODEL_MATRIX[0].xyz),normalize(MODEL_MATRIX[1].xyz),normalize(MODEL_MATRIX[2].xyz));
 vec4 b=bandes(CUSTOM0,CUSTOM1,CUSTOM2,CUSTOM3,soleil_vers*m);
 vu=clamp(dot(b,vec4(1.,.93,.81,.66)),0.,1.); direct=vu*soleil;
 vec4 c=bandes(CUSTOM0,CUSTOM1,CUSTOM2,CUSTOM3,contre_vers*m);
 diffus=autour(CUSTOM0,vec3(0.,1.,0.)*m)+contre*max(dot(c,vec4(1.,.9,.72,.52)),0.);
 fil=(MODELVIEW_MATRIX*vec4(TANGENT,0.)).xyz; COLOR.rgb=mix(en_lineaire(mix(fonce,clair,COLOR.r)),vec3(.030,.016,.010),COLOR.b)*COLOR.g*COLOR.g;
}
void fragment(){
 vec3 t=texture(brins,UV).rgb; float ch=step(.4,COLOR.a);
 // mèche effrangée : les brins du bord et de la pointe s'arrêtent chacun à son tour
 float milieu=clamp((COLOR.a-.55)/.45,0.,1.);
 if(ch>.5&&(UV.y>t.g+.03||milieu<(t.b-.12)*(.45+1.0*UV.y)))discard;
 vec3 L=normalize((VIEW_MATRIX*vec4(soleil_vers,0.)).xyz),N=normalize(NORMAL),H=normalize(L+VIEW);
 float b=mix(1.,.34+1.22*t.r,ch);
 vec3 c=COLOR.rgb*b*b;
 vec3 F=normalize(fil); float u=(t.b-.5)*.35;
 float a=dot(normalize(F+N*(u-.08)),H),e=dot(normalize(F+N*(u+.16)),H);
 vec3 r=c*(direct*1.15+diffus*1.05);
 r+=ch*soleil*vu*(vec3(.045,.041,.035)*pow(1.-a*a,60.)+sqrt(COLOR.rgb)*.095*pow(1.-e*e,22.)*b*b);
 ALBEDO=tirage(r,OUTPUT_IS_SRGB);
}
