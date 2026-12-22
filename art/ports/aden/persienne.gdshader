shader_type spatial;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
#else
render_mode cull_disabled,unshaded;
#endif
uniform sampler2D fibre : repeat_enable,filter_linear_mipmap;
uniform bool vert;
varying vec3 p;
varying vec3 n;
varying float variation;
void vertex(){
 p=VERTEX;
 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 variation=fract(MODEL_MATRIX[3].x*.471);
}
void fragment(){
 float k=round(COLOR.r*8.);
 vec3 norm=normalize(n);
 vec3 peinture=vert?vec3(.13,.327,.305):vec3(.49,.244,.128);
 vec3 bois=vec3(.42,.254,.15);
 float jour=max(0.,dot(norm,normalize(vec3(-.86,.55,-.32))));
 vec2 uv=vec2(p.x+p.z*.32,p.y+.4*p.z);
 if((k==2. && abs(p.y+.16)>.04 && abs(p.y)<.718)||k==1.)uv=uv.yx;
 float grain=texture(fibre,uv*vec2(1.3,6.1)+variation).r;
 float tache=texture(fibre,uv*.93+variation).r;
 float erode=smoothstep(.73,.99,grain+.27*(tache-.6)+.07*sin(23.*p.x));
 float veine=sin(386.*uv.y+6.*grain+.4*sin(28.*uv.x));
 float metal=0.;
 vec3 c=bois;
 if(k==0.)c=vec3(.093,.06,.05);
 if(k==2.||k==3.){
  float age=fract(variation*3.59+.17);
  float bas=1.-smoothstep(-.85,-.27,p.y+.36*(tache-.6));
  vec3 delave=vert?vec3(.34,.48,.435):vec3(.58,.38,.257);
  vec3 fond=mix(peinture,delave,.48*age);
  float usure=smoothstep(.89,1.09,grain+.47*(tache-.64)+.16*bas+.12*age);
  c=mix(fond*(.78+.36*variation),vec3(.59,.417,.247),max(erode*.45,usure*.64));
  c*=1.-.19*bas;
  if(k==3.)c*=.81+.25*smoothstep(.002,.015,fract((p.y+.13)*20.)*.05);
 }
 if(k==4.||k==5.){
  metal=1.;
  c=k==4.?vec3(.13,.095,.069):vec3(.69,.48,.235);
 }
 if(k==6.)c=vec3(.76,.61,.42);
 if(k==7.)c=vec3(.16,.107,.071);
 c*=clamp(.98+.6*(grain-.72)+.37*(tache-.65)+.051*veine,.4,1.3);
 c*=.68+.41*jour+.18*norm.y;
 c*=1.-.29*smoothstep(.57,.82,p.y)*(1.-step(.834,p.y));
 c*=1.-.31*exp(-abs(p.y+1.08)*9.);
 c+=vec3(.095,.061,.027)*smoothstep(.76,.985,norm.y);
 if(!OUTPUT_IS_SRGB)c=pow(max(c,vec3(.001)),vec3(2.12));
 ALBEDO=c;
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 EMISSION=c*.19;
 ROUGHNESS=mix(.81,.33,metal);
 SPECULAR=mix(.14,.38,metal);
 #endif
}
