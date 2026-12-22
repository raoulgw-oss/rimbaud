shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 ton;
void vertex(){
 vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 float key=dot(n,normalize(vec3(-.68,.78,.62)));
 float rim=dot(n,normalize(vec3(.48,.62,-.69)));
 float f=.525+.263*smoothstep(-.45,.31,key)+.34*max(key,0.);
 ton=pow(COLOR.rgb,vec3(.4545))*vec3(1.,.992,1.)*f+vec3(.14,.125,.095)*smoothstep(.59,.98,rim);
 if (!OUTPUT_IS_SRGB) {
  ton=mix(ton/12.92,pow((ton+.055)/1.055,vec3(2.4)),step(vec3(.04045),ton));
 }
}
void fragment(){ALBEDO=ton;}
