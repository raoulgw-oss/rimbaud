shader_type spatial;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
#else
render_mode unshaded,cull_disabled;
#endif
uniform float phase;
varying flat int genre;
varying vec3 p;
varying float levee;
varying vec3 lumiere;
uniform sampler2D fibre : repeat_enable,filter_linear_mipmap;
void vertex(){
 genre=int(round(UV.x));
 bool peau=genre==1;
 p=VERTEX;
 float t=TIME+phase;
 // L'alpha du maillage code le grain, la sclérotique et l'iris.
 bool grain=COLOR.a<.30;
 bool oeil=COLOR.a>.30 && COLOR.a<.80;
 float cycle=fract(t*(phase<1.?.32:.273));
 float leve=smoothstep(.09,.37,cycle)*(1.-smoothstep(.56,.86,cycle));
 levee=leve;
 if(oeil){
  float fermeture=1.-smoothstep(.018,.116,abs(mod(t,4.71)-2.32));
  VERTEX.z-=fermeture*.018;
  if(COLOR.a>.56){
   VERTEX.x+=.0011*sin(t*1.24)+.0007*(1.-leve);
   VERTEX.y+=.0007*leve;
  }
 }
 if(grain || (peau && p.x<0. && p.y<.61)){
  // Même déplacement rigide pour les phalanges de contact et le grain.
  float emprise=smoothstep(.222,.355,p.z);
  vec3 centre=phase<1.?vec3(-.04424,.49205,.38586):vec3(-.04295,.48892,.41209);
  float prise=grain?1.:1.-smoothstep(.016,.043,length(p-centre));
  float ouverture=1.-smoothstep(.012,.08,min(cycle,1.-cycle));
  // Hauteur de repos mesurée sur les brins sous chacun des deux grains.
  float repos=phase<1.?.4673:.4653;
  float approche=(centre.y-repos)*(1.-leve);
  if(phase<1.)VERTEX+=emprise*vec3(-.046*leve,.043*leve,-.038*leve);
  VERTEX.y-=approche*prise;
  if(!grain){
   VERTEX.z+=prise*ouverture*.008*clamp((p.z-centre.z)*290.,-1.,1.);
   VERTEX.y+=prise*ouverture*.004;
   // La claie remonte sur les bords. Limiter le contact des pulpes au tressage.
   float r=length(vec2(VERTEX.x,VERTEX.z-.346))/.24;
   VERTEX.y=max(VERTEX.y,.463+.012*r*r*r);
  }
 }else{
  float tri=smoothstep(.215,.37,p.z)*(1.-smoothstep(.594,.64,p.y))*(peau?1.:smoothstep(.496,.515,p.y));
  if(phase>1. && p.x<0.)tri=0.;
  float pas=t*2.45+sign(p.x)*1.54;
  VERTEX.x+=.012*tri*sin(pas);
  VERTEX.y+=tri*.01*(.5+.5*cos(pas));
  VERTEX.z+=tri*.007*sin(pas*1.4);
 }
 // Garance examine le grain en fléchissant l'avant-bras autour du coude MPFB.
 // Ne pas entraîner les fibres du panier ni les grains posés sur le tamis.
 if(phase>1. && p.x<0. && p.y<.67 && p.z>.13){
  float bras=smoothstep(.14,.235,p.z)*(1.-smoothstep(.60,.67,p.y));
  if(!peau && !grain)bras*=smoothstep(.499,.514,p.y);
  if(grain)bras=1.;
  float angle=bras*leve*(.55+.021*sin(11.*cycle));
  mat2 flexion=mat2(vec2(cos(angle),-sin(angle)),vec2(sin(angle),cos(angle)));
  vec2 coude=vec2(.5732,.1369);
  VERTEX.yz=coude+flexion*(VERTEX.yz-coude);
  NORMAL.yz=flexion*NORMAL.yz;
 }
 // Rotation des épaules autour du buste, sans déplacer les claies ni les doigts.
 float epaule=smoothstep(.615,.78,p.y)*(1.-smoothstep(.80,.93,p.y));
 float torsion=epaule*(.028*sin(1.19*t)+.055*leve);
 VERTEX.z+=torsion*p.x;
 VERTEX.x-=torsion*(p.z-.08);
 VERTEX.y+=epaule*(.005*sin(1.19*t)-.029*p.x*leve);
 float haut=smoothstep(.62,.94,p.y);
 VERTEX.x+=haut*.008*sin(.93*t);
 VERTEX.y+=haut*.003*sin(1.86*t);
 vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 float soleil=dot(n,normalize(vec3(-.59,.63,.51)));
 float liseret=max(0.,dot(n,normalize(vec3(.65,.42,-.62))));
 lumiere=(vec3(.68,.62,.63)+vec3(.51,.43,.31)*smoothstep(-.4,.8,soleil)+vec3(.46,.32,.18)*liseret*liseret)*(.60+.4*smoothstep(.03,.68,p.y));
}
void fragment(){
 bool peau=genre==1,metal=genre==2;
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
  // L'ombre de la main droite quitte la claie avec la levée.
  if(p.x<0. && COLOR.a>.8){
   ombre*=1.-smoothstep(0.,.034,-p.x)*levee*(phase<1.?.33:.71);
   vec2 appui=phase<1.?vec2(-.04424,.38586):vec2(-.04295,.41209);
   float contact=1.-smoothstep(.003,.012,length((p.xz-appui)*vec2(.84,1.)));
   c*=1.-.54*contact*(1.-smoothstep(0.,.14,levee));
  }
  c*=1.-panier*(.12+.19*abri+.27*bord+.32*ombre);
 }
 if(peau)c*=vec3(.79,.77,.75);
 if(p.y>.61){
  if(COLOR.a>.30 && COLOR.a<.56)c*=vec3(.63,.66,.69);
  if(!peau && !metal && COLOR.a>.8){
   float fil=texture(fibre,uv*13.).r;
   c*=1.+.55*(fil-.71)+.33*(lin-.71);
   c*=1.-.13*exp(-abs(p.y-.826)*55.);
  }
  if(metal)c*=.72;
 }
 if(metal)c+=vec3(.18,.12,.055)*pow(max(0.,dot(NORMAL,normalize(vec3(.5,.63,.42)))),9.);
 ALBEDO=c;
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 ROUGHNESS=metal?.35:(peau?.52:.85);
 SPECULAR=metal?.54:.18;
 EMISSION=c*.32;
 #endif
}
