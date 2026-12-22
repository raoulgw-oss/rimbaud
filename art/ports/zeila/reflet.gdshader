shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D grain : repeat_enable,filter_linear;
varying vec3 p;
varying float h;
void vertex(){
 vec3 monde=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 h=monde.y;
 monde.y=-max(0.,monde.y);
 float t=clamp((CAMERA_POSITION_WORLD.y+.015)/max(.01,CAMERA_POSITION_WORLD.y-monde.y),0.,1.);
 p=mix(CAMERA_POSITION_WORLD,monde,t);
 p.y=-.015-.063*max(h,0.);
 p.xz+=vec2(.07,.04)*sin(monde.x*12.+monde.z*21.+TIME*2.7)*max(h,0.);
 VERTEX=(inverse(MODEL_MATRIX)*vec4(p,1.)).xyz;
}
void fragment(){
 vec4 vague=texture(grain,p.xz*vec2(.11,1.85)+vec2(0.,TIME*.063));
 if(h<.0 || vague.g<.31+h*.39)discard;
 vec3 c=mix(COLOR.rgb*vec3(.39,.48,.56),vec3(.051,.27,.32),.25+.54*vague.a);
 ALBEDO=OUTPUT_IS_SRGB?c:pow(c,vec3(2.2));
}
