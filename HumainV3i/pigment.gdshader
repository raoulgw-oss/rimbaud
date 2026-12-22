shader_type spatial;
render_mode vertex_lighting, cull_disabled, specular_disabled;
varying vec3 ton;
void vertex(){
 ton=pow(COLOR.rgb,vec3(.4545))*vec3(.78,.89,.99);
}
void fragment(){ALBEDO=ton; ROUGHNESS=1.;}
