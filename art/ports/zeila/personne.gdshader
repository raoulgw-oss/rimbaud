shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform sampler2D portraits : filter_linear_mipmap,repeat_disable;
uniform sampler2D grain : filter_linear_mipmap,repeat_enable;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 vec3 c=mix(COLOR.rgb,texture(portraits,UV).rgb,COLOR.a);
 vec2 f=p.xy+vec2(.73,.18)*p.z;
 vec3 tissu=texture(grain,f*vec2(4.,1.24)).rgb;
 float fibre=texture(grain,f*vec2(9.,19.)).g;
 c*=mix(.78+.18*tissu.r+.12*tissu.b+.17*fibre,1.,COLOR.a);
 c*=.77+.23*smoothstep(.0,.32,p.y);
 ALBEDO=OUTPUT_IS_SRGB?c*vec3(.75,.755,.77):pow(max(c,vec3(.001)),vec3(2.2));
 EMISSION=ALBEDO*(.135+.15*COLOR.a);
 ROUGHNESS=.95;
}
