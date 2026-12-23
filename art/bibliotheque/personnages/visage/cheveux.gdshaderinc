// Cheveux, sourcils et cils : rubans rangés en mèches. COLOR.r : du foncé au clair, .g : ombre de la racine, .b : cil.
// COLOR.a : 1 = bande de cheveux ; 0,21 à 0,25 = bande de cils ; 0,1 et 0 = milieu et bord d'un poil fin.
#define SEUIL .72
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
 vec2 t=texture(brins,UV).rg; float ch=step(.4,COLOR.a),cil=step(.17,COLOR.a)*(1.-ch);
 // bande de cheveux : les vides entre les cheveux et les pointes viennent du dessin ; de loin ils se resserrent
 vec2 pas=fwidth(UV)*vec2(1024.,512.); float loin=max(log2(max(pas.x,pas.y)),0.);
 float plein=mix(clamp(COLOR.a*12.5,0.,1.),clamp(t.g*(1.+.22*loin),0.,1.),ch);
 // cils : un tous les demi-millimètres, effilés ; de loin, une ombre fine le long du bord
 float mil=UV.x*24.,ec=abs(fract(mil*2.+.22*sin(mil*2.3))-.5)*2.,serre=clamp(fwidth(mil)*3.-.25,0.,1.);
 plein=mix(plein,mix(smoothstep(0.,.35,(1.-UV.y)*.95-ec),(1.-UV.y)*.52,serre)*mix(.26,.95,step(.23,COLOR.a)),cil);
#ifdef FRANGE
 if(plein<.02||plein>=SEUIL)discard;
 ALPHA=plein;
#else
 if(plein<SEUIL)discard;
#endif
 vec3 L=normalize((VIEW_MATRIX*vec4(soleil_vers,0.)).xyz),N=normalize(NORMAL),H=normalize(L+VIEW);
 float b=mix(1.,.62+.76*t.r,ch);
 vec3 c=COLOR.rgb*b*b;
 vec3 F=normalize(fil); float u=(t.r-.5)*.45;
 float a=dot(normalize(F+N*(u-.08)),H),e=dot(normalize(F+N*(u+.16)),H);
 vec3 r=c*(direct*1.15+diffus*1.05);
 r+=ch*soleil*vu*(vec3(.045,.041,.035)*pow(1.-a*a,60.)+sqrt(COLOR.rgb)*.095*pow(1.-e*e,22.)*b*b);
 r=mix(r,vec3(.0055,.0035,.0026)*(direct+diffus*1.2),cil);
 ALBEDO=tirage(r,OUTPUT_IS_SRGB);
}
