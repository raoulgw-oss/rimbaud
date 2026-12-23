shader_type spatial;
render_mode unshaded,cull_disabled;
varying vec3 pigment;
instance uniform vec4 geste = vec4(0.0);
void vertex(){
 // Alpha du patron opaque : regard, sourcils, besace, pan du turban, futa.
 if(COLOR.a<.15){
  VERTEX.x+=.0011*geste.z;
  VERTEX.y+=.0004*geste.w;
 }else if(COLOR.a<.25){
  VERTEX.y+=.0011*geste.w*(VERTEX.x>0.?1.:-.4);
 }else if(COLOR.a<.35){
  VERTEX.z+=.145*max(.88-VERTEX.y,0.)*geste.x;
 }else if(COLOR.a<.45){
  float libre=1.-smoothstep(1.24,1.53,VERTEX.y);
  VERTEX.x+=.029*libre*geste.x;
  VERTEX.z-=.021*libre*(1.+geste.y);
 }else if(COLOR.a<.55){
  float ourlet=1.-smoothstep(.55,.84,VERTEX.y);
  VERTEX.z+=.058*VERTEX.x*geste.x*ourlet;
  VERTEX.y+=.007*ourlet*(.6*geste.y+2.*VERTEX.x*geste.w);
 }else if(COLOR.b>COLOR.r && VERTEX.y<.91){
  // Resserrer la partie du pantalon cachée par la futa.
  float interieur=smoothstep(.49,.61,VERTEX.y)*(1.-smoothstep(.81,.91,VERTEX.y));
  VERTEX.z*=1.-.24*interieur;
 }
 vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 float soleil=dot(n,normalize(vec3(.93,.47,.61)));
 float ciel=max(0.,n.y);
 float marque=smoothstep(-.28,.45,soleil);
 vec3 froid=vec3(.63,.675,.754)+.126*ciel;
 vec3 chaud=vec3(.943,.877,.79)+max(soleil,0.)*vec3(.27,.223,.184);
 pigment=COLOR.rgb*mix(froid,chaud,marque);
 pigment*=.8+.2*smoothstep(.04,1.33,VERTEX.y);
 if(!OUTPUT_IS_SRGB) pigment=mix(pigment/12.92,pow((pigment+.055)/1.055,vec3(2.4)),step(vec3(.04045),pigment));
}
void fragment(){ALBEDO=pigment;}
