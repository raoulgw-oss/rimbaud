shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform int type;
varying vec3 p;
varying vec3 lieu;
void vertex(){p=VERTEX;lieu=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
// Pièces fermées : 1 dedans, 0 dehors.
float piece(vec3 q,vec3 centre,vec3 demi){vec3 d=smoothstep(demi+.04,demi-.04,abs(q-centre));return d.x*d.y*d.z;}
#include "res://art/ports/zeila/lampes.gdshaderinc"
void fragment(){
 vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
 float abdi=piece(lieu,vec3(7.6,3.1,-34.),vec3(3.45,1.9,3.6));
 float pacha=piece(lieu,vec3(0.,3.6,-73.),vec3(6.2,2.1,5.2));
 vec3 c=COLOR.rgb;
 if(type==0){
  vec4 a=texture(grain,p.xz*.17);
  float plage=texture(grain,p.xz*.031).r;
  float stries=sin(p.z*58.+9.*a.a+2.*sin(p.x*4.))*.045*(1.-smoothstep(.0,.25,fwidth(p.z)*9.));
  float humide=1.-smoothstep(.0,.15,p.y+.052*(a.g-.5));
  c=mix(vec3(.915,.762,.566),vec3(.69,.526,.37),humide);
  c*=.62+.31*a.g+.16*a.b+.21*plage+stries;
  float chemin=1.-smoothstep(.2,2.4,abs(p.x+.21*p.z+.15*sin(p.z)));
  c*=1.-chemin*(.06+.19*a.r)*(1.-humide);
  // Sillons laissés par la quille et empreintes décalées sur le sable humide.
  float quille=abs(p.x+8.8+.28*p.z+.046*sin(p.z*3.)+.037*a.b);
  c*=1.-.24*(1.-smoothstep(.0,.087,quille))*(1.-smoothstep(3.,4.7,abs(p.z+.76)));
  float trajet=p.x+1.33+.13*p.z+.257*sin(p.z*.95);
  if(abs(trajet)<.67 && p.z<-.25 && p.z>-10.){
   float foulee=p.z*1.72+.1*sin(p.z*4.);
   float cote=mod(floor(foulee),2.)*2.-1.;
   vec2 pied=vec2(trajet-.106*cote-.024*sin(foulee*9.),(fract(foulee)-.5)*.57);
   float trace=min(length((pied-vec2(.01*cote,.052))/vec2(.056,.072)),length((pied+vec2(.0,.067))/vec2(.041,.058)));
   c*=1.-.31*(1.-smoothstep(.42,1.18,trace))*smoothstep(.16,.71,a.g);
  }
  float nappe=1.-smoothstep(-.33,.012,p.y);
  vec4 ride=texture(grain,p.xz*.37+TIME*vec2(.014,.019));
  float feu=.15*(1.-smoothstep(0.,.056,abs(ride.a+.26*a.g+.15*plage-.66)));
  c=mix(c,vec3(.86,.783,.611)*(.67+.34*a.r+.22*feu),nappe);
  c*=1.-.24*(1.-smoothstep(0.,.075,p.y))*a.a;
 }else if(type==1){
  vec4 f=texture(grain,p.xz*.8+p.y*.46);
  c*=.47+f.b*.55+f.g*.56;
  c*=mix(vec3(.47,.59,.56),vec3(1.),smoothstep(-.10,.13,p.y));
 }else if(type==4){
  vec4 a=texture(grain,p.xy*1.52+p.z*.8);
  c*=.77+.22*a.g+.15*a.b;
  c*=.51+.49*smoothstep(.0,.28,p.y+.067*p.z);
 }else if(type==6){
  vec4 a=texture(grain,UV*vec2(.73,5.1));
  if(c.r>.46&&c.b>.24&&c.r>c.g*1.11){
   vec2 fil=vec2(dot(p.xz,vec2(1.,.72)),p.y)*680.;
   c*=1.+.103*sin(fil.x)*sin(fil.y)*(1.-smoothstep(.7,3.,fwidth(fil.x)));
  }
  c*=.79+.31*a.r+.17*a.b;
  c*=.65+.35*smoothstep(1.34,1.56,p.y);
 }else if(type==5){
  c*=1.24;
 }else if(type==2){
  vec2 uv=abs(n.y)>.71?p.xz:vec2(dot(p.xz,vec2(1.,.73)),p.y);
  vec4 q=texture(grain,uv*.19);
  vec2 briques=uv*vec2(2.4,4.6)+q.gb*.18;
  briques.x+=floor(briques.y)*.483;
  vec2 j=abs(fract(briques)-.5);
  float joints=smoothstep(.43,.5,max(j.x,j.y))*(1.-smoothstep(.23,.66,fwidth(briques.x)));
  float bas=1.-smoothstep(2.,6.5,p.y+q.r);
  vec3 grain_fin=texture(grain,uv*vec2(1.47,1.98)).rgb;
  float perte=smoothstep(.535,.633,.43*q.r+.22*q.b+.19*grain_fin.g+.16*grain_fin.b+.127*bas);
  float expose=(1.-.8*abdi-.45*pacha)*perte*smoothstep(.45,.63,c.b)*step(.67,c.r)*(1.-smoothstep(.41,.78,abs(n.y)));
  vec3 corail=vec3(.733,.542,.364)*(.68+.46*grain_fin.r+.24*q.b-.36*joints);
  c=mix(c,corail,.78*expose);
  c*=.84+.18*q.g+.19*q.b-.11*bas*joints-.19*bas*q.r;
  c*=1.-.28*(1.-smoothstep(1.3,1.94,p.y+.19*q.g));
  // Terrasses vues du ciel : chaux jaunie, coulures et poussière au lieu de carrés blancs.
  float toit=smoothstep(.80,.95,n.y)*step(3.2,p.y);
  if(toit>0.){
   vec4 t=texture(grain,p.xz*.083);
   vec3 terre=mix(vec3(.74,.60,.43),vec3(.90,.82,.68),smoothstep(.30,.72,.6*t.r+.4*q.g));
   c=mix(c,terre*(.80+.26*grain_fin.g),.85*toit);
  }
  // Chez Abdi : chaux dorée, soubassement à l'ocre rouge passé à la main.
  float mur=max(abdi,.86*pacha)*(1.-smoothstep(.3,.6,abs(n.y)));
  if(mur>0.){
   float bord=2.62+.022*sin(3.1*(p.x+p.z))+.05*(q.g-.5);
   float ocre=step(.5,abdi)*(1.-smoothstep(bord-.012,bord+.012,p.y));
   float filet=step(.5,abdi)*(1.-smoothstep(.012,.020,abs(p.y-bord-.055)));
   vec3 chaux=mix(vec3(.93,.83,.66),vec3(.93,.76,.55),pacha)*(.80+.17*grain_fin.g+.13*q.r-.05*joints);
   vec3 rouge=vec3(.58,.285,.165)*(.70+.34*grain_fin.r+.16*q.b);
   c=mix(c,mix(chaux,rouge,max(ocre*(1.-.35*smoothstep(.62,.78,grain_fin.b)),.8*filet)),.92*mur);
  }
 }else{
  vec4 f=texture(grain,UV*vec2(.43,3.8));
  vec4 b=texture(grain,UV*vec2(1.13,8.));
  c*=.58+.46*f.r+.36*b.g+.10*f.b;
  vec3 usure=texture(grain,vec2(p.x+.27*p.z,p.y)*vec2(.85,3.8)).rgb;
  float rayure=.47*usure.r+.29*b.b+.24*f.g;
  if(c.b>c.r*1.14)c=mix(c,vec3(.585,.409,.269),smoothstep(.46,.606,rayure));
  float sel=(1.-smoothstep(.013,.113,abs(p.y-.127+.053*usure.g)))*smoothstep(.37,.72,rayure);
  c=mix(c,vec3(.834,.747,.592),.53*sel);
  c*=1.-.42*(1.-smoothstep(.026,.075,p.y+.033*usure.r));
  c*=.56+.44*smoothstep(-.05,.27,p.y);
  c=mix(c,vec3(.72,.86,.81),.63*(1.-smoothstep(.0,.017,abs(p.y+.006*sin(29.*p.x+TIME*2.)))));
 }
 c=mix(c,vec3(.76,.85,.904),.52*smoothstep(15.,115.,length((CAMERA_POSITION_WORLD-lieu)*vec3(1.,.15,1.))));
 ALBEDO=OUTPUT_IS_SRGB?c*vec3(.73,.748,.78):pow(max(c,vec3(.001)),vec3(2.2));
 // Jour renvoyé par la porte : il s'éteint vers le fond de la pièce.
 float porte=abdi*(.16+.34*exp(-.30*distance(lieu,vec3(4.3,2.2,-33.8))))+pacha*(.34+.34*exp(-.20*distance(lieu,vec3(0.,2.6,-68.))));
 EMISSION=lampes(lieu,n,ALBEDO,ALBEDO*vec3(1.,.86,.68)*porte);
 ROUGHNESS=.89;
}
