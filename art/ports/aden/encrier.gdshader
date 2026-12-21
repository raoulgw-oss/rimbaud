shader_type spatial;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
#else
render_mode cull_disabled,unshaded;
#endif
uniform sampler2D fibre : filter_linear_mipmap,repeat_enable;
varying vec3 p;
varying vec3 n;
void vertex(){
 p=VERTEX*1000.;
 n=MODEL_NORMAL_MATRIX*NORMAL;
}
void fragment(){
 vec3 teinte=COLOR.rgb;
 float rugosite=COLOR.a;
 vec3 norm=normalize(n);
 vec3 regard=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz);
 vec3 jour=normalize(vec3(-.65,.69,.38));
 float face=max(dot(norm,jour),0.);
 float tour=sin(.86*p.y+.6*sin(.13*p.x+.17*p.z));
 float glacure=1.-smoothstep(.24,.37,rugosite);
 vec3 reflet=reflect(-regard,norm);
 float fenetre=smoothstep(.90,.98,dot(reflet,normalize(vec3(-.8,.35,.4))));
 float contre=smoothstep(.89,.995,dot(reflet,normalize(vec3(.86,.28,-.27))));
 float bois=sin(3.1*p.z+.44*sin(.17*p.x+.21*p.y));
 vec3 couleur=teinte*(.59+.64*face)*(.98+.035*tour+.053*bois*(1.-glacure));
 couleur+=(vec3(.19,.17,.13)*fenetre+vec3(.31,.16,.065)*contre)*(.18+.82*glacure);
 if(p.x>200.){
  // Les coordonnées suivent chaque reliure dans la pile.
  float h=p.y+18.72;
  bool haut=h>132.;
  bool bas=h<73.;
  float a=haut?-.061:(bas?-.022:.044);
  vec2 q=p.xz-(haut?vec2(482.,68.):(bas?vec2(470.,73.):vec2(459.,71.)));
  q=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*q;
  float y=h-(haut?132.:(bas?0.:73.));
  float taille=haut?56.:(bas?73.:59.);
  float cuir=texture(fibre,vec2(q.x+.54*q.y,y+q.y)*.038).r;
  float patine=texture(fibre,vec2(q.x-.62*y,q.y+y)*.009).r;
  couleur*=clamp(1.+.58*(cuir-.72)+.68*(patine-.76),.57,1.29);
  couleur*=.64+.36*smoothstep(0.,6.,y);
  if(!haut)couleur*=.70+.30*smoothstep(0.,6.,taille-y);
  float usure=1.-smoothstep(.5,4.,min(y,abs(taille-y)));
  couleur+=vec3(.085,.034,.011)*usure*smoothstep(.56,.91,cuir);
  vec2 motif=vec2(q.x,(y-.5*taille)*1.6);
  if(haut && y>55.8)motif=q*.60;
  if(q.y>101. || (haut && y>55.8)){
   float d=length(motif);
   float theta=atan(motif.y,motif.x+.0001);
   float distance_bord=abs(d-14.-3.*cos(theta*8.));
   float trace=min(distance_bord,abs(d-6.-3.*sin(theta*4.)));
   float e=max(.38,fwidth(d)*.6);
   couleur=mix(couleur,vec3(.51,.28,.079)*cuir,(1.-smoothstep(.25,.55+e,trace))*min(1.,1./e));
  }
 }else{
  couleur*=.55+.45*smoothstep(.0,9.,p.y);
  couleur*=1.+.12*(texture(fibre,p.xy*.044).r-.75);
 }
 if(OUTPUT_IS_SRGB)couleur=pow(couleur,vec3(.454545));
 ALBEDO=couleur;
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 SPECULAR=.32;
 ROUGHNESS=rugosite;
 EMISSION=.18*couleur;
 #endif
}
