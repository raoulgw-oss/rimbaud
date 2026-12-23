shader_type spatial;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
#else
render_mode cull_disabled,unshaded;
#endif
#include "res://art/bibliotheque/personnages/souple.gdshaderinc"
uniform sampler2D fibre : repeat_enable,filter_linear_mipmap;
varying flat int genre;
instance uniform vec2 pose_assise;
varying vec3 p;
varying vec3 ombre;
void vertex(){
 assouplir(VERTEX,NORMAL,BONE_INDICES,BONE_WEIGHTS);
 genre=int(round(UV.x));
 p=VERTEX;
 // Coordonnées de matière avant le mouvement du squelette V2.
 p.y-=pose_assise.y*smoothstep(.80,1.17,p.y);
 float a=pose_assise.x*smoothstep(1.15,1.205,p.y);
 mat2 rot=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
 p.xz=transpose(rot)*(p.xz-vec2(0.,.069))+vec2(0.,.069);
 // Alpha des sommets : iris 0.31, sclère 0.55, paupière et cils 0.86, reste 1.
 if(COLOR.a<.94){
  float ferme=1.-smoothstep(.015,.114,abs(mod(TIME,4.8)-2.3));
  if(COLOR.a>.75){
   float u=clamp((abs(p.x)-.030)/.015,-1.,1.);
   float ouverture=pow(max(0.,1.-u*u),.72);
   float bord=1.322+.00024*u+.004*ouverture;
   float poids=1.-smoothstep(.0008,.008,p.y-bord);
   VERTEX.y-=.0072*ferme*ouverture*poids;
   VERTEX.z+=.0013*sin(3.14159*ferme)*ouverture*poids;
  }else{
   VERTEX.z-=.026*smoothstep(.83,1.,ferme);
   if(COLOR.a<.45)VERTEX.x+=.0015*sin(.87*TIME);
  }
 }
 vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 float jour=smoothstep(-.46,.9,dot(n,normalize(vec3(-.76,.59,.50))));
 float contour=max(0.,dot(n,normalize(vec3(.7,.33,-.57))));
 ombre=vec3(.53,.50,.51)+jour*vec3(.64,.54,.42)+vec3(.64,.38,.18)*contour*contour;
}
void fragment(){
 bool peau=genre==1,cheveux=genre==2,metal=genre==4;
 vec3 c=COLOR.rgb;
 if(OUTPUT_IS_SRGB)c=pow(c,vec3(.454545));
 float lin=texture(fibre,vec2(p.x+.47*p.z,p.y-.62*p.z)*(peau?9.:4.)).r;
 c*=ombre*(1.+(lin-.72)*(peau?.16:.44))*(.60+.40*smoothstep(.01,.78,p.y));
 if(peau){
  // Le visage reste lisible quand il tourne le dos au soleil.
  c*=mix(1.24,1.,smoothstep(.52,.98,ombre.r));
  c*=1.-.34*exp(-abs(p.y-1.205)*32.);
  vec2 oeil=vec2(abs(p.x)-.030,p.y-1.323);
  float orbite=exp(-dot(oeil*vec2(48.,85.),oeil*vec2(48.,85.)));
  float barbe=(1.-smoothstep(1.234,1.28,p.y))*smoothstep(1.19,1.224,p.y);
  float joue=exp(-length(vec2(abs(p.x)-.042,p.y-1.288))*48.);
  c*=vec3(.97,.90,.87)*(1.-.35*orbite);
  c*=mix(vec3(1.),vec3(.76,.78,.81),barbe);
  c*=vec3(1.+.115*joue,1.,1.);
  if(p.y>1.117){
   vec2 uv=vec2(p.x+.56*p.z,p.y-.21*p.z);
   float fibre_fine=texture(fibre,uv*21.).r;
   float sel=texture(fibre,uv*3.2).r;
   float face=smoothstep(.113,.154,p.z);
   float angle=abs(p.x);
   float ombre_nez=exp(-length(vec2(p.x*68.,(p.y-1.276)*240.)));
   float sillon=abs(angle-(.016+.60*(1.281-p.y)));
   float sourire=(1.-smoothstep(.0003,.0032,sillon))*smoothstep(1.254,1.267,p.y)*(1.-smoothstep(1.276,1.284,p.y));
   float orbite_basse=abs(p.y-1.313-.004*sin(94.*angle+2.));
   float cerne=(1.-smoothstep(.0,.0036,orbite_basse))*smoothstep(.011,.022,angle)*(1.-smoothstep(.039,.053,angle));
   float menton=1.-smoothstep(.015,.048,abs(p.y-1.237));
   float duvet=menton*smoothstep(.045,.148,p.z);
   c*=1.+(.42+.45*duvet)*(fibre_fine-.69)+.33*(sel-.7);
   c*=1.-face*(.19*cerne+.18*sourire+.31*ombre_nez);
   c*=mix(vec3(1.),vec3(.74,.79,.83),duvet*.64);
   c*=mix(vec3(1.),vec3(.73,.62,.56),smoothstep(1.35,1.399,p.y));
   c*=1.-.38*exp(-abs(p.y-1.219)*35.)*smoothstep(.054,.145,p.z);
  }
  c*=1.-.20*smoothstep(1.346,1.378,p.y);
  c*=1.-.35*exp(-abs(p.y-1.17)*44.);
  c*=1.-.18*exp(-abs(p.y-.60)*37.);
 }
 if(cheveux){
  float fil=sin(960.*p.x+412.*p.y+4.*sin(p.z*98.));
  c*=1.+.17*fil+.39*(lin-.67);
  if(p.y<1.29)c*=vec3(.84,.8,.76);
 }
 if(!peau && !cheveux && !metal){
  if(COLOR.a>.45 && COLOR.a<.75)c*=vec3(.67,.74,.82);
  // Malle de voyage, planches entre les ferrures. Garder le pantalon et la serrure.
  if(p.y<.492 && abs(p.z)<.294){
   float u=p.x+.87*p.z;
   float bois=texture(fibre,vec2(u*.92,p.y*14.+.027*sin(u*18.))).r;
   float noeud=length(vec2((u+.19)*19.,(p.y-.24)*65.));
   float grain=sin(362.*p.y+5.*bois+2.*sin(14.*u)+4.*exp(-noeud));
   float patine=smoothstep(.15,.85,bois)*.34+.15;
   vec3 teinte=OUTPUT_IS_SRGB?vec3(.88,.96,1.):vec3(.64,.77,.86);
   c=mix(c,vec3(dot(c,vec3(.27,.56,.17))),patine)*teinte;
   c*=1.+.11*grain+.54*(bois-.7);
   c*=.71+.29*smoothstep(.0,.116,p.y);
  }
  // Poussière et usure aux bords du gilet.
  if(p.y>.57 && p.y<1.18){
   float toile=texture(fibre,vec2(p.x+p.z*.64,p.y)*2.7).r;
   float usure=1.-smoothstep(.60,.86,p.y);
   c*=vec3(.91,.92,.98)*(1.+.57*(toile-.7)+.19*(lin-.7));
   c+=vec3(.067,.048,.035)*usure*smoothstep(.51,.89,toile)*(OUTPUT_IS_SRGB?1.:.37);
  }
  c*=1.-.34*exp(-abs(p.y-.49)*38.)*(1.-smoothstep(.22,.36,abs(p.x)));
  c*=1.-.21*exp(-abs(p.y-1.102)*23.);
 }
 if(metal)c+=vec3(.35,.22,.11)*pow(max(0.,dot(NORMAL,normalize(vec3(.46,.59,.48)))),10.);
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 if(peau)c=mix(c,vec3(dot(c,vec3(.30,.56,.14))),.24)*vec3(.80,.91,1.03);
 else if(!cheveux && !metal)c*=.85;
 #endif
 ALBEDO=c;
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 ROUGHNESS=metal?.44:(peau?.59:.79);
 SPECULAR=metal?.46:.16;
 EMISSION=c*.23;
 #endif
}
