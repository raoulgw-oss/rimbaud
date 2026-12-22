shader_type spatial;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
#else
render_mode cull_disabled,unshaded;
#endif
uniform sampler2D toile : repeat_enable,filter_linear_mipmap;
varying vec3 p;
varying vec3 n;
void vertex(){
 p=VERTEX;
 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
 vec3 c=COLOR.rgb;
 vec3 norm=normalize(n);
 if(dot(norm,normalize(mat3(INV_VIEW_MATRIX)*VIEW))<0.)norm=-norm;
 float soleil=max(0.,dot(norm,normalize(vec3(-.75,.63,.34))));
 float r=texture(toile,vec2(p.z+p.x*.72,p.y)*.85).r;
 if(p.x>8.31 && p.y<1.841){
  float fil=p.y*270.+sin(p.z*7.+sin(15.*p.y))*1.6+12.*r;
  c*=.79+.14*sin(fil)+.07*sin(fil*3.2)+.32*r;
 }else{
  c*=.73+.52*r;
  if(p.y<1.){
   vec2 chanvre=vec2(p.x+.74*p.z,p.y);
   float pli=sin(39.*chanvre.x+4.1*sin(chanvre.y*8.+chanvre.x*6.));
   float usure=texture(toile,chanvre*2.7).r;
   float fil=sin(820.*p.y+pli*2.)*sin(757.*chanvre.x+4.*usure);
   float proche=1.-smoothstep(.001,.005,fwidth(p.y));
   float tache=(1.-smoothstep(.04,.34,p.y+.07*pli))*smoothstep(.26,.73,usure);
   c*=.91+.41*(usure-.58)+.045*pli+.13*fil*proche;
   c*=mix(vec3(1.),vec3(.62,.54,.47),tache);
  }
 }
 c*=(.58+.54*soleil+.19*norm.y)*(.48+.52*smoothstep(0.,.24,p.y));
 if(OUTPUT_IS_SRGB)c=pow(max(c,vec3(.001)),vec3(.454545));
 ALBEDO=c;
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 EMISSION=c*.38;
 ROUGHNESS=.81;
 SPECULAR=.18;
 #endif
}
