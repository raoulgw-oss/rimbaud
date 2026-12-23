shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
varying vec3 ton;
varying vec3 p;
void vertex(){
 p=VERTEX;
 ton=COLOR.rgb*(vec3(.59,.53,.49)+vec3(.56,.49,.39)*max(0.,dot(NORMAL,normalize(vec3(.94,.58,.48))))+.18*max(NORMAL.y,0.));
}
void fragment(){
 vec2 uv=UV.yx*vec2(.58,.42);
 float f=texture(grain,uv).r;
 float fil=sin(UV.y*540.+f*5.+sin(UV.x*14.));
 float poli=(1.-smoothstep(.06,.48,abs(p.z-21.4)))*smoothstep(.02,.06,p.y);
 vec3 c=ton*(.53+1.12*f+.023*fil+.13*poli);
 ALBEDO=OUTPUT_IS_SRGB?c:pow(c,vec3(2.2));
}
