shader_type spatial;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
#else
render_mode unshaded,cull_disabled;
#endif
uniform int piece;
uniform sampler2D ombre:filter_linear_mipmap;
uniform sampler2D fibres:repeat_enable,filter_linear_mipmap;
varying vec3 p;
varying vec3 ton;
void vertex(){
 p=VERTEX;
 vec3 n=NORMAL;
 float l=dot(n,normalize(vec3(.94,.58,.48)));
 vec3 c=COLOR.rgb;
 if(piece==1){
  float t=clamp((p.y-2.2)/10.01,0.,1.);
  float s=clamp((p.z+1.04+t*.68)/13.12,0.,1.);
  VERTEX.x+=.12*sin(TIME*1.63+p.z*.55)*t*s*max(0.,1.-t-s)*27.;
  ton=c*vec3(1.05,.94,.81)*(.98-.23*abs(l)+.14*sin(p.y*.51+p.z*.32));
 }else{
  if(piece==2){VERTEX.x+=.13*min(1.,abs(6.1-p.z))*sin(TIME*3.+p.z*3.1);}
  ton=c*(vec3(.59,.53,.52)+vec3(.56,.49,.39)*max(0.,l)+.17*max(n.y,0.));
 }
}
void fragment(){
 vec2 uv=vec2(p.z*.22+p.y*.23,(p.x+p.y)*2.1);
 if(piece==1){uv=p.zy*.47;}
 if(piece==3){uv=vec2(p.y*.29,(p.x+p.z)*2.);}
 if(piece==4){uv=vec2(p.z*.23,p.x*1.35+floor(p.x/.196)*.47);}
 float grain=texture(fibres,uv).r;
 float fil=texture(fibres,uv*vec2(.48,2.1)+grain*.019).r;
 vec3 col=ton*(.68+.46*grain+.17*fil);
 if(piece==4 || piece==0 || piece==3){
  float t=uv.y*82.+fil*10.+2.6*sin(uv.x*6.4+uv.y*8.);
  float rayon=(1.-smoothstep(.3,2.9,fwidth(t)));
  col*=1.+rayon*(.083*sin(t)+.044*cos(t*2.));
 }
 if(piece==4){
  float occlusion=texture(ombre,(p.xz+vec2(3.,2.))/vec2(6.,16.)).r;
  col*=mix(vec3(.10,.092,.17),vec3(1.09,1.05,1.),occlusion);
  col*=1.-.24*smoothstep(1.24,2.1,abs(p.x));
 }
 ALBEDO=col;

#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 ALBEDO=pow(max(col,vec3(0.)),vec3(2.05));
 ROUGHNESS=piece==1?.91:.58+.22*fil;
 SPECULAR=piece==1?.09:.21;
 EMISSION=ALBEDO*(piece==1?.58:.19);
 if(piece!=1){
  float fibre=grain*.76+fil*.24;
  NORMAL=normalize(NORMAL+vec3(-dFdx(fibre),dFdy(fibre),0.)*.36);
 }
#endif
}
