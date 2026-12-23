shader_type spatial;
render_mode unshaded,cull_disabled;
// Une seule valeur par point (docs/atelier/registre/) : encre, réglure rouge puis papier.
uniform sampler2D feuille:filter_linear_mipmap_anisotropic;
uniform float leve=0.;
uniform float avance=0.;
varying vec2 p;
vec3 page(vec2 uv){
 float l=texture(feuille,uv).r;
 vec3 c=mix(vec3(.408,.224,.094),vec3(.663,.424,.322),clamp((l-.264)/.220,0.,1.));
 c=mix(c,vec3(.722,.584,.451),clamp((l-.484)/.120,0.,1.));
 c=mix(c,vec3(.922,.824,.659),clamp((l-.604)/.230,0.,1.));
 return OUTPUT_IS_SRGB?c:pow(c,vec3(2.2));
}
void vertex(){p=VERTEX.xz*1000.+vec2(0.,797.4);}
float zone(vec2 c,vec2 r){vec2 q=(p-c)/r;return exp(-dot(q,q));}
void fragment(){
 float ombre=.39*zone(vec2(-179.,637.),vec2(37.,27.))+.34*zone(vec2(-182.,650.),vec2(15.,10.))+.29*zone(vec2(-157.,646.),vec2(13.,12.))+.36*zone(vec2(-125.,665.),vec2(18.,9.))+.38*zone(vec2(-111.,681.),vec2(4.,1.8));
 float x=-p.x-111.;
 float y=p.y-681.+1.45*sin(x*1.52)+.62*sin(x*2.9);
 float trait=(1.-smoothstep(.15,.55+fwidth(p.y)*.45,abs(y)))*smoothstep(-8.,-6.,x)*(1.-smoothstep(-avance,.45-avance,x));
 vec3 papier=page(vec2(.5)-(p-vec2(0.,797.4))/vec2(759.6,371.2));
 float fibre=fract(52.982*fract(dot(floor(p*4.),vec2(.06711,.005837))));
 papier*=vec3(1.,.945,.84)*(.965+.07*fibre+.018*sin(p.x*3.1))*(1.-.39*exp(-abs(p.x)*.18));
 float pied=length(p-vec2(318.5,809.));
 vec2 sous=(p-vec2(329.,810.))/vec2(57.,44.);
 papier*=1.-.54*(1.-smoothstep(32.,42.,pied));
 papier*=1.-.24*(1.-smoothstep(.56,1.22,length(sous)));
 vec3 ton=mix(papier,vec3(.11,.054,.032),.92*trait);
 ALBEDO=ton*(1.-clamp(ombre*(1.-smoothstep(.0,.095,leve)),0.,.67));
}
