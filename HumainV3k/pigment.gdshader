shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 teinte = vec3(1.0);
varying vec3 ton;
void vertex(){
 vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 float key=dot(n,normalize(vec3(-.68,.78,.62)));
 float rim=dot(n,normalize(vec3(.48,.62,-.69)));
 float f=.53+.28*smoothstep(-.27,.13,key)+.29*max(key,0.);
 ton=pow(COLOR.rgb,vec3(.4545))*mix(vec3(1.),teinte,COLOR.a)*vec3(.97,.98,1.02)*f+vec3(.14,.125,.095)*smoothstep(.59,.98,rim);
}
void fragment(){ALBEDO=ton;}
