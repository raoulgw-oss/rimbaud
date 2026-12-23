shader_type spatial;
render_mode unshaded,cull_disabled;
varying vec3 pigment;
void vertex(){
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
