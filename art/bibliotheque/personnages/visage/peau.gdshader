shader_type spatial;
render_mode unshaded,cull_back;
// Peau des personnages nommés. COLOR : teinte sans lumière ; COLOR.a : luisant. CUSTOM0 à 3 : ce que voit le point.
#include "lumiere.gdshaderinc"
uniform sampler2D grain:hint_default_white,repeat_enable,filter_linear_mipmap_anisotropic;
uniform float force_grain=1.;
varying vec3 direct;
varying vec3 diffus;
varying float vu;
varying vec3 vers;
varying vec2 trame;
void vertex(){
 mat3 m=mat3(normalize(MODEL_MATRIX[0].xyz),normalize(MODEL_MATRIX[1].xyz),normalize(MODEL_MATRIX[2].xyz));
 vec3 l=soleil_vers*m;
 vec4 b=bandes(CUSTOM0,CUSTOM1,CUSTOM2,CUSTOM3,l);
 // le rouge traverse la peau plus loin que le bleu : le bord de l'ombre rosit
 direct=max(vec3(dot(b,vec4(1.,.86,.64,.42)),dot(b,vec4(1.,.915,.77,.60)),dot(b,vec4(1.,.93,.81,.66))),vec3(0.))*soleil;
 vu=clamp(dot(b,vec4(1.,.93,.81,.66)),0.,1.);
 vec4 c=bandes(CUSTOM0,CUSTOM1,CUSTOM2,CUSTOM3,contre_vers*m);
 diffus=autour(CUSTOM0,vec3(0.,1.,0.)*m)+contre*max(dot(c,vec4(1.,.9,.72,.52)),0.);
 vers=l;
 trame=vec2(atan(VERTEX.x,VERTEX.z+.02)*4.6,VERTEX.y*41.7);
 COLOR.rgb=en_lineaire(COLOR.rgb);
}
void fragment(){
 vec3 g=texture(grain,trame).rgb;
 vec2 d=(g.rg-.5)*force_grain;
 vec3 N=normalize(NORMAL);
 vec3 T=normalize(cross((VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz,N)),B=cross(N,T);
 vec3 n=normalize(N-(T*d.x+B*d.y)*1.15);
 vec3 L=normalize((VIEW_MATRIX*vec4(soleil_vers,0.)).xyz);
 float relief=clamp(1.+1.1*(dot(n,L)-dot(N,L)),.6,1.4);
 vec3 c=COLOR.rgb*(1.+(g.b-.55)*.26*force_grain);
 vec3 r=c*(direct*relief+diffus*(1.+.25*(g.b-.55)*force_grain));
 // luisant : deux largeurs, plus le reflet du ciel au bord
 vec3 H=normalize(L+VIEW); float h=max(dot(n,H),0.); float f=pow(1.-max(dot(n,VIEW),0.),4.);
 float e=(pow(h,14.)*.055+pow(h,52.)*.085*COLOR.a)*(.35+COLOR.a)*(1.+6.*f);
 r+=soleil*vu*e+diffus*(.018+.16*f)*COLOR.a;
 ALBEDO=tirage(r,OUTPUT_IS_SRGB);
}
