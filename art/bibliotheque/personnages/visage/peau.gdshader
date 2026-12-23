shader_type spatial;
render_mode unshaded,cull_back;
// Peau des personnages nommés. COLOR : teinte sans lumière ; COLOR.a : luisant. UV.x : barbe rasée, UV.y : cuir chevelu. CUSTOM0 à 3 : ce que voit le point.
#include "lumiere.gdshaderinc"
uniform sampler2D grain:hint_default_white,repeat_enable,filter_linear_mipmap_anisotropic;
uniform float force_grain=1.;
uniform float rousseur=.55;   // taches de rousseur sur le nez et les pommettes
// teinte relevée sur le portrait, lumière retirée (docs/atelier/tetes/lumiere_photo.py) ; cadre : x0, y0, largeur, hauteur en mètres
uniform sampler2D teinte:hint_default_white,repeat_disable,filter_linear_mipmap;
uniform vec4 cadre=vec4(-.075,1.440,.150,.200);
uniform float force_teinte=0.;
// poils dessinés un à un (sourcils, duvet, barbe rasée) : blanc = poil ; même principe de cadre
uniform sampler2D duvet:hint_default_black,repeat_disable,filter_linear_mipmap_anisotropic;
uniform vec4 cadre_poil=vec4(-.075,1.415,.150,.200);
uniform vec3 poil_peint=vec3(.080,.045,.026);   // valeur linéaire
uniform vec3 poil_ras=vec3(.150,.082,.045);   // valeur linéaire
uniform vec3 fonce=vec3(.235,.145,.088);   // racine des cheveux, même valeur que la matière des cheveux
varying vec3 face;
varying vec3 direct;
varying vec3 diffus;
varying float vu;
varying float creux;
varying float taches;
varying vec3 vers;
varying vec2 trame;
varying vec3 pose;
void vertex(){
 mat3 m=mat3(normalize(MODEL_MATRIX[0].xyz),normalize(MODEL_MATRIX[1].xyz),normalize(MODEL_MATRIX[2].xyz));
 vec3 l=soleil_vers*m;
 vec4 b=bandes(CUSTOM0,CUSTOM1,CUSTOM2,CUSTOM3,l);
 // le rouge traverse la peau plus loin que le bleu : le bord de l'ombre rosit
 direct=max(vec3(dot(b,vec4(1.,.945,.83,.67))-.032,dot(b,vec4(1.,.97,.90,.78))-.045,dot(b,vec4(1.,.98,.92,.82))-.050),vec3(0.))*1.06*soleil; direct*=.90+.16*smoothstep(.0,.8,direct/max(soleil,vec3(.01)));
 vu=clamp(dot(b,vec4(1.,.93,.81,.66)),0.,1.);
 vec4 c=bandes(CUSTOM0,CUSTOM1,CUSTOM2,CUSTOM3,contre_vers*m);
 diffus=autour(CUSTOM0,vec3(0.,1.,0.)*m)+contre*max(dot(c,vec4(1.,.9,.72,.52)),0.);
 taches=rousseur*exp(-pow((VERTEX.y-1.520)/.024,2.))*smoothstep(.070,.105,VERTEX.z); creux=CUSTOM0.x*3.5449; vers=l; face=vec3((VERTEX.x-cadre.x)/cadre.z,1.-(VERTEX.y-cadre.y)/cadre.w,smoothstep(.025,.065,VERTEX.z)*force_teinte);
 trame=vec2(atan(VERTEX.x,VERTEX.z-.04)*3.7,VERTEX.y*41.7);
 pose=vec3((VERTEX.x-cadre_poil.x)/cadre_poil.z,1.-(VERTEX.y-cadre_poil.y)/cadre_poil.w,force_teinte*smoothstep(.34,.62,NORMAL.z)*smoothstep(.03,.05,VERTEX.z));
 COLOR.rgb=en_lineaire(COLOR.rgb);
}
void fragment(){
 vec3 g=texture(grain,trame).rgb;
 vec2 d=(g.rg-.5)*force_grain;
 vec3 N=normalize(NORMAL);
 vec3 T=normalize(cross((VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz,N)),B=cross(N,T);
 vec3 n=normalize(N-(T*d.x+B*d.y)*2.7);
 vec3 L=normalize((VIEW_MATRIX*vec4(soleil_vers,0.)).xyz);
 float relief=clamp(1.+1.1*(dot(n,L)-dot(N,L)),.6,1.4);
 vec3 c=COLOR.rgb*(1.+(g.b-.55)*.34*force_grain);
 float k=texture(teinte,face.xy).r; k=mix(1.,k*k*1.6,face.z);
 c*=pow(vec3(k),mix(vec3(mix(.86,.46,smoothstep(.30,.80,k)),mix(1.,.90,k),1.02),vec3(.80),smoothstep(.95,1.02,k)));   // la plaque du portrait ne voyait que le bleu : ce qui y est sombre est surtout roux ou rouge
 // le sang sous la peau : petites plages plus roses, plus pâles
 vec2 s=vec2(texture(grain,trame*.23).b,texture(grain,trame.yx*.41+.37).b)-.55; float rose=(s.x*1.2+s.y)*force_grain; rose=max(rose,rose*.30); c*=vec3(1.,1.-.22*rose,1.-.20*rose);
 float tr=smoothstep(.60,.40,texture(grain,trame*.83+.19).b)*smoothstep(.40,.62,texture(grain,trame*.17).b+.06); c*=mix(vec3(1.),vec3(.86,.70,.56),tr*taches);
 // poils ras sous la peau
 float p=texture(grain,trame*2.7).b; c=mix(c,poil_ras,UV.x*.30*smoothstep(.56,.28,p));
 c=mix(c,poil_peint,texture(duvet,pose.xy).r*pose.z*.92);
 c=mix(c,pow(fonce,vec3(2.2))*.85,UV.y);
 // un creux renvoie la lumière de la peau voisine : il rougit au lieu de noircir
 c*=mix(vec3(1.20,1.02,.93),vec3(1.),smoothstep(.10,.75,creux));
 vec3 r=c*(direct*relief+diffus*(1.+.25*(g.b-.55)*force_grain));
 // luisant : deux largeurs, plus le reflet du ciel au bord
 vec3 H=normalize(L+VIEW); float h=max(dot(n,H),0.); float f=pow(1.-max(dot(n,VIEW),0.),4.);
 float e=(pow(h,12.)*.060+pow(h,38.)*.27*COLOR.a*(.55+g.b))*(.30+COLOR.a)*(1.+6.*f);
 r+=soleil*vu*e+diffus*(.018+.16*f)*COLOR.a;
 ALBEDO=tirage(r,OUTPUT_IS_SRGB);
}
