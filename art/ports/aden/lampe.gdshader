shader_type spatial;
render_mode unshaded,cull_disabled;
varying vec3 teinte;
varying vec3 regard;
varying vec3 normale;
varying vec2 cyl;
void vertex(){
 teinte=COLOR.rgb;
 regard=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 normale=MODEL_NORMAL_MATRIX*NORMAL;
 cyl=vec2(VERTEX.x-(VERTEX.x<5.?3.824:6.2005),VERTEX.z+4.6364);
}
void fragment(){
 vec3 n=normalize(normale);
 vec3 v=normalize(regard);
 float a=atan(cyl.y,cyl.x);
 float h=UV.y;
 float bord=pow(max(0.,1.-abs(dot(v,n))),3.);
 float reflet=pow(max(0.,dot(reflect(-v,n),normalize(vec3(-.55,.44,.69)))),19.);
 float rayon=dot(n,normalize(vec3(-.6,.8,.34)));
 vec3 c;
 if(teinte.r>.85){
  float stries=.5+.5*cos(a*32.+.44*sin(58.*h));
  float ventre=1.-smoothstep(.02,.158,abs(h-1.138));
  c=mix(vec3(.60,.325,.128),vec3(.922,.752,.464),ventre);
  c*=.82+.13*rayon+.09*stries+.056*cos(8.*a);
  c+=vec3(.22,.17,.11)*(reflet+bord*.71);
 }else if(teinte.b>.6){
  c=vec3(.22,.198,.169)+vec3(.37,.35,.28)*pow(max(0.,cos(a-1.84)),72.)+vec3(.41,.39,.32)*(bord+reflet)+vec3(.34,.21,.09)*(1.-smoothstep(1.29,1.38,h));
 }else{
  c=teinte*(.76+.54*rayon)+vec3(.67,.48,.22)*(reflet+.43*bord);
 }
 if(!OUTPUT_IS_SRGB)c=pow(max(c,vec3(0.)),vec3(2.15));
 ALBEDO=c;
}
