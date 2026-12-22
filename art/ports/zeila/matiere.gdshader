shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform int type;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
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
  float nappe=1.-smoothstep(-.33,.012,p.y);
  vec4 ride=texture(grain,p.xz*.37+TIME*vec2(.014,.019));
  float feu=1.-smoothstep(0.,.042,abs(ride.a+.31*a.g-.66));
  c=mix(c,vec3(.68,.81,.68)*(.59+.45*a.r+.42*feu),nappe);
  c*=1.-.24*(1.-smoothstep(0.,.075,p.y))*a.a;
 }else if(type==1){
  vec4 f=texture(grain,p.xz*.8+p.y*.46);
  c*=.47+f.b*.55+f.g*.56;
  c*=mix(vec3(.47,.59,.56),vec3(1.),smoothstep(-.10,.13,p.y));
 }else if(type==4){
  vec4 a=texture(grain,p.xy*1.52+p.z*.8);
  c*=.77+.22*a.g+.15*a.b;
  c*=.51+.49*smoothstep(.0,.28,p.y+.067*p.z);
 }else if(type==5){
  c*=1.24;
 }else if(type==2){
  vec2 uv=vec2(dot(p.xz,vec2(1.,.73)),p.y);
  vec4 q=texture(grain,uv*.19);
  vec2 briques=uv*vec2(2.4,4.6)+q.gb*.18;
  briques.x+=floor(briques.y)*.483;
  vec2 j=abs(fract(briques)-.5);
  float joints=smoothstep(.43,.5,max(j.x,j.y))*(1.-smoothstep(.23,.66,fwidth(briques.x)));
  float bas=1.-smoothstep(2.,6.5,p.y+q.r);
  c*=.84+.18*q.g+.19*q.b-.25*bas*joints-.19*bas*q.r;
  c*=1.-.28*(1.-smoothstep(1.3,1.94,p.y+.19*q.g));
 }else{
  vec4 f=texture(grain,UV*vec2(.43,3.8));
  vec4 b=texture(grain,UV*vec2(1.13,8.));
  c*=.58+.46*f.r+.36*b.g+.10*f.b;
  if(c.b>c.r*1.14)c=mix(c,vec3(.74,.52,.31),smoothstep(.64,.84,.64*f.g+.36*b.b));
  c*=.56+.44*smoothstep(-.05,.27,p.y);
  c=mix(c,vec3(.72,.86,.81),.63*(1.-smoothstep(.0,.017,abs(p.y+.006*sin(29.*p.x+TIME*2.)))));
 }
 c=mix(c,vec3(.76,.85,.904),.52*smoothstep(15.,115.,distance(CAMERA_POSITION_WORLD,(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz)));
 ALBEDO=OUTPUT_IS_SRGB?c*vec3(.73,.748,.78):pow(max(c,vec3(.001)),vec3(2.2));
 ROUGHNESS=.89;
}
