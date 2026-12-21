shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D toile : source_color,filter_linear_mipmap_anisotropic,hint_default_white;
uniform sampler2D fibre : repeat_enable,filter_linear_mipmap;
uniform vec4 couleur : source_color=vec4(1.);
uniform bool tete=false;
uniform bool peint=false;
uniform bool chevelure=false;
uniform bool meuble=false;
uniform float regard=0.;
varying vec3 p;
varying vec3 n;
varying vec3 vue;
varying vec3 local;
void vertex(){
 p=VERTEX;
 if(tete && p.z>.07){
  float h=p.y-.115;
  float zone=1.-smoothstep(.009,.021,abs(abs(p.x)-.034));
  VERTEX.y-=zone*regard*(h+.001)*(1.-smoothstep(.006,.016,abs(h)))*.90;
 }
 n=MODEL_NORMAL_MATRIX*NORMAL;
 vue=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 local=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec3 N=normalize(n),V=normalize(vue);
 if(dot(V,N)<0.)N=-N;
 vec3 L=normalize(vec3(.79,.65,.56));
 float soleil=clamp(dot(N,L)*.82+.19,0.,1.);
 float ciel=clamp(dot(N,normalize(vec3(-.72,.59,.22))),0.,1.);
 float reflet=pow(max(0.,dot(N,normalize(V+L))),21.);
 float bord=pow(1.-max(0.,dot(N,V)),2.5)*smoothstep(-.25,.84,dot(N,normalize(vec3(-.76,.49,-.41))));
 vec3 lumiere=vec3(.51,.474,.501)+soleil*vec3(.71,.61,.475)+ciel*vec3(.205,.198,.236);
 vec3 c=couleur.rgb;
 if(peint)c*=texture(toile,UV).rgb;
 float k=1.;
 float eclat=.054;
 if(tete){
  vec3 mm=p*1000.;
  float y=381.-(mm.y-115.)/.525;
  float z=(mm.z-13.)/.525;
  float x=mm.x/.525;
  if(UV.x>1.){
   c=texture(toile,vec2(fract(UV.x),UV.y)).rgb;
   if(UV.x>2.)c*=vec3(.98,.95,.94);
  }else{
   float tx=258.+x*1.005-(z-155.)*.14;
   float ty=y;
   vec3 face=texture(toile,vec2(tx,ty)/vec2(1536.,1024.)).rgb;
   float largeur=1.-.49*smoothstep(446.,611.,y);
   float cote=smoothstep(.047*largeur,.069*largeur,abs(p.x));
   float transition=max(cote,1.-smoothstep(.046,.089,p.z));
   vec2 proj=vec2(1320.+.63*(z-42.),295.+(y-257.)*.651);
   proj.x-=26.*exp(-pow(abs(y-378.)/39.,2.));
   vec3 flanc=texture(toile,proj/vec2(1536.,1024.)).rgb;
   float sombre=1.-.255*smoothstep(.015,.056,-p.x);
   vec3 carnation=mix(vec3(.81,.567,.426),flanc,.68)*sombre;
   c=mix(face,carnation,transition);
   c=mix(c,vec3(.556,.348,.258)*sombre,smoothstep(576.,621.,y)*.8);
  }
  lumiere=mix(lumiere,vec3(1.02,1.,.98),.41);
  k=.78+.22*smoothstep(-.015,.026,p.y);
  float front=smoothstep(.066,.099,p.z);
  k*=1.-.19*smoothstep(.154,.187,p.y)*front;
  vec2 iris=vec2(abs(p.x+.002)-.034,p.y-.115);
  float oeil=(1.-smoothstep(.002,.006,length(iris)))*front*(1.-regard);
  c=mix(c,c*vec3(.87,1.10,1.24),oeil);
  c+=vec3(.68,.65,.54)*(1.-smoothstep(.00035,.0011,length(iris)))*oeil;
  eclat=.048+.12*oeil;
 }else if(chevelure){
  k=.8+.2*smoothstep(.148,.235,p.y);
  eclat=.045;
 }else{
  vec2 uv=vec2(p.x+.58*p.z,p.y+.32*p.z);
  float lin=texture(fibre,uv*3.1).r;
  k=(.9+.20*lin)*(.68+.32*smoothstep(.04,1.06,local.y));
  if(peint){
   c=mix(c,vec3(.77,.513,.38),.8);
   k*=.91-.33*smoothstep(1.512,1.573,local.y);
  }else{
   k*=.97+.052*sin(34.*p.y+21.*p.z+sin(64.*p.x));
   k*=1.-.24*(1.-smoothstep(.002,.021,abs(p.x)))*(1.-smoothstep(1.18,1.3,local.y));
   k*=1.-.23*(1.-smoothstep(.0,.046,abs(p.y-1.482)))*(1.-smoothstep(.02,.083,abs(p.x)));
   float plastron=1.-smoothstep(.02,.07,abs(p.x));
   k*=1.-plastron*.32*(1.-smoothstep(.0,.075,abs(local.y-1.445)));
   k*=1.-.31*(1.-smoothstep(.002,.047,abs(abs(p.x)-.17)))*(1.-smoothstep(1.27,1.4,local.y))*smoothstep(.83,1.18,local.y);
  }
  if(c.r>.6 && c.g<.62)k*=.9;
  if(c.r>.65 && c.g>.62)k*=.90;
 }
 float ao=clamp(UV2.x,.32,1.);
 if(tete)ao=mix(ao,1.,.32);
 if(!tete && !chevelure){
  vec2 lin=vec2(p.x+.41*p.z,p.y+.13*p.z);
  float trame=texture(fibre,lin*1.6).r;
  k*=.82+.31*trame;
  if(c.r>.61 && c.g>.59){
   float fil=sin(lin.x*1850.)*sin(lin.y*1550.);
   k*=.96+.047*fil*(1.-smoothstep(.00035,.002,fwidth(lin.y)));
  }
 }
 ALBEDO=c*k*lumiere*mix(vec3(ao),vec3(ao*ao,ao*ao*.91,ao),.24)+vec3(1.,.78,.52)*(eclat*reflet+bord*.28);
}
