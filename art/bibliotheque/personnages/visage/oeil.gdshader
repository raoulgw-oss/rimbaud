shader_type spatial;
render_mode unshaded,cull_back;
// Œil : blanc, iris dessiné sous une cornée bombée. regard = où il regarde (gauche-droite, bas-haut), en radians.
#include "lumiere.gdshaderinc"
uniform sampler2D iris:repeat_disable,filter_linear_mipmap;
uniform vec2 regard=vec2(0.);
uniform float rayon=12.4;
varying vec3 direct;
varying vec3 diffus;
varying float vu;
varying vec3 boule;
varying vec3 oeil_vue;
varying vec3 vers;
varying float abri;
void vertex(){
 mat3 m=mat3(normalize(MODEL_MATRIX[0].xyz),normalize(MODEL_MATRIX[1].xyz),normalize(MODEL_MATRIX[2].xyz));
 vec3 l=soleil_vers*m; vec4 b=bandes(CUSTOM0,CUSTOM1,CUSTOM2,CUSTOM3,l);
 vu=clamp(dot(b,vec4(1.,.95,.86,.75)),0.,1.); direct=vu*soleil;
 vec4 c=bandes(CUSTOM0,CUSTOM1,CUSTOM2,CUSTOM3,contre_vers*m);
 diffus=autour(CUSTOM0,vec3(0.,1.,0.)*m)+contre*max(dot(c,vec4(1.,.9,.72,.52)),0.);
 abri=mix(.35,1.,smoothstep(.12,.72,CUSTOM0.x/.2821)); boule=NORMAL; vers=l; oeil_vue=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz-VERTEX;
}
void fragment(){
 vec3 n=normalize(boule),v=normalize(oeil_vue);
 vec2 s=sin(regard),k=cos(regard);
 vec3 axe=vec3(s.x*k.y,s.y,k.x*k.y),dx=vec3(k.x,0.,-s.x),dy=cross(axe,dx);
 vec2 p=vec2(dot(n,dx),dot(n,dy))*rayon; float r=length(p);
 // la cornée grossit l'iris et le décale quand on se penche
 vec2 q=p+vec2(dot(v,dx),dot(v,dy))*-.9*smoothstep(6.6,3.,r);
 float mm=length(fwidth(p)),loin=smoothstep(.35,1.6,mm),net=mm*18.3; q*=1.-.10*loin; vec4 i=textureLod(iris,q/14.*vec2(1.,-1.)+.5,max(log2(net),0.)); i.rgb=en_lineaire(i.rgb)*1.02;
 float bord=smoothstep(4.,12.,abs(n.x*rayon));
 vec3 blanc=mix(vec3(.41,.375,.345),vec3(.38,.27,.24),bord*.6);
 vec3 c=mix(blanc*(1.-.45*loin),i.rgb*(1.-.35*loin),i.a);   // de loin, un œil se lit comme une tache sombre, jamais blanche
 // la lumière traverse l'iris du côté opposé au soleil
 float creux=i.a*clamp(dot(p,vec2(dot(vers,dx),dot(vers,dy)))/-6.,-.5,1.);
 // sous la paupière et les cils, l'œil est plus sombre
 vec3 lum=(direct*(1.+.45*creux)+diffus)*abri*(1.-.80*smoothstep(-1.6,3.6,n.y*rayon));
 vec3 res=c*lum;
 vec3 m=normalize(n+(dx*p.x+dy*p.y)*.050*smoothstep(7.2,5.2,r));
 vec3 h=normalize(normalize(vers)+v); float e=max(dot(m,h),0.);
 res+=soleil*(pow(e,mix(620.,140.,loin))*mix(2.4,.12,loin)+pow(e,90.)*.05*(1.-loin))*smoothstep(-.01,.10,vu);
 vec3 rf=reflect(-v,m); res+=diffus*(.08+.45*pow(1.-max(dot(m,v),0.),4.))*smoothstep(-.1,.7,rf.y);
 ALBEDO=tirage(res,OUTPUT_IS_SRGB);
}
