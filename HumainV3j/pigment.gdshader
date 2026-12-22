shader_type spatial;
render_mode vertex_lighting, cull_disabled, specular_disabled;
uniform vec3 teinte = vec3(1.0);
varying vec3 ton;
void vertex(){
 ton=pow(COLOR.rgb,vec3(.4545))*vec3(.78,.89,.99)*mix(vec3(1.),teinte,COLOR.a);
}
void fragment(){ALBEDO=ton; ROUGHNESS=1.;}
