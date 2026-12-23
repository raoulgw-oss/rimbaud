shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float phase;
#include "res://art/ports/aden/ombre_piste.gdshaderinc"
uniform bool ombre;
uniform float nuance;
uniform sampler2D trame_lin:repeat_enable,filter_linear_mipmap;
varying vec3 motif;
varying vec3 teint;
varying vec3 direction;
varying vec3 norm;
// Alpha des sommets du GLB opaque, sans transparence à l’écran.
// 1 équipement, .75 robe, .50 sangles verticales, .25 lien transversal.
varying float matiere;
void vertex(){
 vec3 v=VERTEX;
 motif=v;
 // Décaler le carpe et le jarret suivant la jambe en charge.
 // Même pose sur la silhouette projetée. Coussinets et bât restent fixes.
 vec3 n=NORMAL;
 if(v.y>.115 && v.y<1.10 && abs(v.x)>.26 && (v.y<.67 || v.x> -.94)){
  float cote=sign(v.z)*(1.-2.*nuance);
  bool avant=v.x>0.;
  float pivot=avant?.55:.47;
  float longueur=v.y<pivot?pivot-.115:pivot-1.10;
  float u=(v.y-pivot)/longueur+1.;
  vec2 decalage=vec2(avant?.018-.023*cote:.029-.047*cote,sign(v.z)*(.011+.006*cote));
  v.xz+=decalage*smoothstep(0.,1.,u);
  // Incliner la normale avec la pente de la déformation.
  n.y-=dot(n.xz,decalage)*6.*u*(1.-u)/longueur;
  n=normalize(n);
 }
 float t=phase*.18;
 float cou=smoothstep(.72,1.32,v.x)*smoothstep(1.19,1.87,v.y);
 // Le bout des oreilles frémit, la lèvre suit le rythme de mastication.
 float oreille=smoothstep(2.404,2.52,v.y)*(1.-smoothstep(1.30,1.37,v.x));
 v.z+=sign(v.z)*oreille*.036*pow(max(0.,sin(t*2.08+v.z*9.)),12.);
 float levre=smoothstep(1.47,1.62,v.x)*(1.-smoothstep(2.15,2.188,v.y));
 v.y-=levre*.011*(.5+.5*sin(t*4.8));
 v.z+=levre*.008*sin(t*4.8+.6);
 float frange=(1.-smoothstep(2.054,2.138,v.y))*smoothstep(2.,2.05,v.y)*smoothstep(1.32,1.37,v.x);
 v.x+=.018*frange*sin(t*3.1+v.z*11.);
 v.z*=1.+.017*sin(t*1.47)*smoothstep(1.01,1.39,v.y)*(1.-smoothstep(.42,.85,abs(v.x)));
 float h=cou*(.064*sin(t*.71)+.088*sin(t*.33)-.28*pow(max(0.,sin(.37*t)),10.));
 float tour=cou*(.23*sin(.46*t)+.087*sin(t*1.67));
 // Au retour de l'encolure, bref regard de côté autour de la nuque.
 float regard=smoothstep(.22,.93,cos(.87*t+.39));
 float nuque=smoothstep(1.02,1.27,v.x)*smoothstep(1.93,2.19,v.y);
 float azimut=nuque*(.28*regard-.045);
 float salut=nuque*(.058*sin(1.24*t-.47)-.105*regard);
 mat2 axe=mat2(vec2(cos(azimut),sin(azimut)),vec2(-sin(azimut),cos(azimut)));
 mat2 flexion=mat2(vec2(cos(salut),sin(salut)),vec2(-sin(salut),cos(salut)));
 v.xy=vec2(1.235,2.27)+flexion*(v.xy-vec2(1.235,2.27));
 v.xz=vec2(1.235,0.)+axe*(v.xz-vec2(1.235,0.));
 n.xy=flexion*n.xy;
 n.xz=axe*n.xz;
 mat2 incl=mat2(vec2(cos(h),sin(h)),vec2(-sin(h),cos(h)));
 mat2 cap=mat2(vec2(cos(tour),sin(tour)),vec2(-sin(tour),cos(tour)));
 v.xy=vec2(.73,1.47)+incl*(v.xy-vec2(.73,1.47));
 v.xz=vec2(.91,0.)+cap*(v.xz-vec2(.91,0.));
 // Sous la croupe, le masque en X seul emportait aussi le jarret et le pied.
 // Deux pivots. La touffe suit le fouet avec un léger retard.
 if(motif.x<-.98 && motif.y>.67 && motif.y<1.31){
  float chasse=smoothstep(.26,.91,sin(t*1.18+.64));
  float fouet=.084+.092*sin(t*2.3)+.245*chasse*sin(t*5.1);
  float bout=(.081*sin(t*2.3-.54)+.28*chasse*sin(t*5.1-.87))*smoothstep(.0,.18,1.06-motif.y);
  mat2 crin=mat2(vec2(cos(bout),sin(bout)),vec2(-sin(bout),cos(bout)));
  mat2 base_queue=mat2(vec2(cos(fouet),sin(fouet)),vec2(-sin(fouet),cos(fouet)));
  v.yz=vec2(.99,.08)+crin*(v.yz-vec2(.99,.08));
  v.yz=vec2(1.41,.024)+base_queue*(v.yz-vec2(1.41,.024));
  n.yz=base_queue*(crin*n.yz);
 }
 v.y+=.009*sin(t*1.47)*smoothstep(.98,1.51,v.y);
 // Poser les quatre coussinets sur la terre à -11 mm avant de projeter la silhouette.
 v.y-=.010;
 n.xy=incl*n.xy;
 n.xz=cap*n.xz;
 norm=mat3(MODEL_MATRIX)*n;
 direction=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(v,1.)).xyz;
 matiere=COLOR.a;
 teint=COLOR.rgb;
 if(matiere>.62 && matiere<.88 && !ombre){
  // Robe sable et robe brune. La gorge et l'intérieur des membres restent clairs.
  float gorge=smoothstep(.68,1.15,motif.x)*(1.-smoothstep(.07,.17,abs(motif.z)))*(1.-smoothstep(2.10,2.25,motif.y));
  float bas=1.-smoothstep(.23,.52,motif.y);
  float poitrail=smoothstep(.28,.86,motif.x)*smoothstep(.52,1.2,motif.y);
  float clair=clamp(.8*gorge+.4*poitrail+.38*max(-n.y,0.),0.,1.);
  vec3 sable=mix(vec3(1.01,1.065,1.115),vec3(1.07,1.15,1.25),clair);
  vec3 brun=mix(vec3(.64,.57,.53),vec3(.84,.81,.77),clair);
  teint*=mix(sable,brun,nuance)*(1.-.20*bas);
 }
 if(ombre){
  vec3 dep=transpose(mat3(MODEL_MATRIX))*vec3(.93,.47,.61);
  v.xz-=dep.xz*(v.y/.47);
  sol_projete=(MODEL_MATRIX*vec4(v,1.)).xz;
  v.y=-.009;
 }
 VERTEX=v;
}
void fragment(){
 vec3 n=normalize(norm);
 vec3 vue=normalize(direction);
 if(dot(vue,n)<0.)n=-n;
 float soleil=dot(n,normalize(vec3(.86,.51,.51)));
 float bord=pow(1.-clamp(dot(n,vue),0.,1.),3.);
 float detail=texture(trame_lin,vec2(motif.x+motif.z*.83,motif.y+motif.z*.26)*2.8).r;
 float poil=texture(trame_lin,vec2(motif.x+motif.z*.83,motif.y+motif.z*.26)*vec2(8.,1.95)).r;
 float mod=1.+.52*(detail-.79)+.42*(poil-.77);
 float pres=1.-smoothstep(4.,15.,length(direction));
 if(pres>.001 && !ombre){
  vec2 uv=vec2(motif.x+motif.z*.81,motif.y+motif.z*.37);
  float lin=texture(trame_lin,uv*vec2(4.,15.)).r;
  float duvet=texture(trame_lin,vec2(uv.x+.28*uv.y+.006*lin,uv.y)*vec2(18.,4.)).r;
  float charge=step(abs(motif.x+.16),.65)*step(1.22,motif.y)*step(.30,abs(motif.z));
  mod+=pres*mix(.58*(duvet-.76),.68*(lin-.76),charge);
  if(matiere>.62 && matiere<.88){
   vec2 sens=vec2(uv.x-.32*uv.y,uv.y+.17*uv.x);
   float meche=texture(trame_lin,sens*vec2(2.3,.58)).r;
   mod+=pres*(.48*(meche-.77)+.36*(duvet-.76));
  }else if(matiere<.62){
   // Torsade des liens enroulés autour du ballot, filtrée à distance.
   vec2 corde=matiere>.375?vec2(motif.y,motif.x):motif.xy;
   float angle=corde.x*480.+corde.y*330.;
   float visible=1.-smoothstep(.6,2.8,fwidth(angle));
   mod+=pres*visible*(.19*cos(angle)+.055*cos(2.*angle));
  }
  // Le duvet suit le chanfrein et se raccourcit vers les lèvres.
  float tete=smoothstep(1.18,1.39,motif.x)*smoothstep(2.04,2.18,motif.y);
  float nuque=smoothstep(.51,1.1,motif.x)*(1.-tete);
  mod+=pres*nuque*.76*(duvet-.77);
  if(tete>.001){
   float nez=smoothstep(1.585,1.68,motif.x);
   float menton=1.-smoothstep(2.16,2.26,motif.y);
   float soie=texture(trame_lin,vec2(uv.x+.22*uv.y,uv.y-.53*uv.x)*vec2(12.,36.)).r;
   float grain=texture(trame_lin,vec2(motif.z+motif.x*.71,motif.y)*31.).r;
   mod+=pres*tete*mix(.77*(soie-.76),.99*(grain-.77),nez);
   mod*=1.-.055*nez*menton*pres;
   float fente=(1.-smoothstep(.0015,.007,abs(motif.z)))*smoothstep(1.72,1.752,motif.x)*smoothstep(2.17,2.19,motif.y)*(1.-smoothstep(2.214,2.25,motif.y));
   mod*=1.-.42*fente;
   float joue=smoothstep(1.619,1.7,motif.x)*(1.-smoothstep(2.197,2.224,motif.y));
   // Follicules irréguliers autour des deux lobes, filtrés à distance.
   vec2 peau=vec2(abs(motif.z)-.6*motif.x,motif.y+.13*motif.x)*vec2(132.,116.);
   vec2 alea=fract(vec2(.1031,.0973)*dot(floor(peau),vec2(31.13,17.51)));
   float pore=length(fract(peau)-.26-.48*alea);
   float fin=1.-smoothstep(.18,.68,fwidth(peau.x)+fwidth(peau.y));
   float boutons=(1.-smoothstep(.045,.163,pore))*fin;
   mod+=pres*joue*(.12+.74*(grain-.76)-.32*boutons);
   float pli=abs(motif.y-2.247+.22*(motif.x-1.70));
   mod-=pres*.18*nez*(1.-smoothstep(.002,.016,pli))*smoothstep(.04,.08,abs(motif.z));
   mod+=pres*.092*tete*smoothstep(2.31,2.36,motif.y);
  }

 }
 float ombrage=.56+.44*smoothstep(0.,.56,motif.y);
 vec3 c=teint*mod*ombrage*(vec3(.62,.54,.48)+vec3(.55,.49,.42)*max(0.,soleil)+.08*n.y);
 c+=vec3(.17,.089,.027)*bord*max(0.,soleil+.24);
 c*=1.-.36*bord;
 float poitrail=smoothstep(.15,.55,motif.x)*(1.-smoothstep(.76,1.18,motif.x));
 c+=vec3(.078,.049,.025)*poitrail*smoothstep(1.,1.4,motif.y)*max(0.,-n.y);
 c*=1.-.26*exp(-abs(motif.y-1.23)*12.)*(1.-smoothstep(.39,.73,abs(motif.x+.14)));
 if(ombre)c=ombre_terre(vec3(.297,.218,.157));
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 c=pow(max(c,vec3(0.)),vec3(2.15));
 #endif
 ALBEDO=c;
}
