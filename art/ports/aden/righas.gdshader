shader_type spatial;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
#else
render_mode cull_disabled,unshaded;
#endif
uniform sampler2D fibre : repeat_enable,filter_linear_mipmap;
uniform bool peau;
uniform bool cheveux;
uniform bool metal;
varying vec3 p;
varying vec3 ombre;
void vertex(){
 p=VERTEX;
 float tete=smoothstep(1.15,1.205,p.y);
 if(COLOR.a<.75){
  float ferme=1.-smoothstep(.015,.114,abs(mod(TIME,4.8)-2.3));
  VERTEX.z-=.026*ferme;
  if(COLOR.a<.45)VERTEX.x+=.0015*sin(.87*TIME);
 }
 float a=tete*(-.09+.055*sin(.65*TIME));
 mat2 rot=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
 VERTEX.xz=rot*(VERTEX.xz-vec2(0.,.069))+vec2(0.,.069);
 NORMAL.xz=rot*NORMAL.xz;
 VERTEX.y+=.0029*smoothstep(.8,1.17,p.y)*sin(1.82*TIME);
 vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 float jour=smoothstep(-.46,.9,dot(n,normalize(vec3(-.76,.59,.50))));
 float contour=max(0.,dot(n,normalize(vec3(.7,.33,-.57))));
 ombre=vec3(.53,.50,.51)+jour*vec3(.64,.54,.42)+vec3(.64,.38,.18)*contour*contour;
}
void fragment(){
 vec3 c=COLOR.rgb;
 if(OUTPUT_IS_SRGB)c=pow(c,vec3(.454545));
 float lin=texture(fibre,vec2(p.x+.47*p.z,p.y-.62*p.z)*(peau?9.:4.)).r;
 c*=ombre*(1.+(lin-.72)*(peau?.16:.44))*(.60+.40*smoothstep(.01,.78,p.y));
 if(peau){
  c*=1.-.34*exp(-abs(p.y-1.205)*32.);
  vec2 oeil=vec2(abs(p.x)-.030,p.y-1.323);
  float orbite=exp(-dot(oeil*vec2(48.,85.),oeil*vec2(48.,85.)));
  float barbe=(1.-smoothstep(1.234,1.28,p.y))*smoothstep(1.19,1.224,p.y);
  float joue=exp(-length(vec2(abs(p.x)-.042,p.y-1.288))*48.);
  c*=vec3(.97,.90,.87)*(1.-.35*orbite);
  c*=mix(vec3(1.),vec3(.76,.78,.81),barbe);
  c*=vec3(1.+.115*joue,1.,1.);
  c*=1.-.20*smoothstep(1.346,1.378,p.y);
  c*=1.-.35*exp(-abs(p.y-1.17)*44.);
  c*=1.-.18*exp(-abs(p.y-.60)*37.);
 }
 if(cheveux)c*=1.+.10*sin(441.*p.x+310.*p.y+2.*sin(p.z*71.));
 if(!peau && !cheveux && !metal){
  float bois=(1.-smoothstep(.48,.50,p.y))*(1.-smoothstep(.294,.30,abs(p.z)));
  float nervure=sin(243.*p.y+4.*lin+sin(24.*p.x+36.*p.y));
  c*=1.+.095*nervure*bois;
  c*=1.-.34*exp(-abs(p.y-.49)*38.)*(1.-smoothstep(.22,.36,abs(p.x)));
  c*=1.-.21*exp(-abs(p.y-1.102)*23.);
 }
 if(metal)c+=vec3(.35,.22,.11)*pow(max(0.,dot(NORMAL,normalize(vec3(.46,.59,.48)))),10.);
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 if(peau)c=mix(c,vec3(dot(c,vec3(.30,.56,.14))),.19)*vec3(.88,.98,1.07);
 else if(!cheveux && !metal)c*=.85;
 #endif
 ALBEDO=c;
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 ROUGHNESS=metal?.44:(peau?.59:.79);
 SPECULAR=metal?.46:.16;
 EMISSION=c*.23;
 #endif
}
