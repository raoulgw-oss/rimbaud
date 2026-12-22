shader_type spatial;
render_mode unshaded;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 monde;
varying vec3 ton;
void vertex(){
 monde=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 float face=max(dot(n,normalize(vec3(-.86,.55,-.32))),0.);
 float jour=smoothstep(-21.8,-20.1,monde.z);
 float abri=mix(.67+.25*jour,1.,smoothstep(3.5,3.88,monde.y));
 float variation=fract(MODEL_MATRIX[3].x*.312);
 vec3 bois=COLOR.rgb*mix(vec3(.93,.97,1.04),vec3(1.07,1.,.86),variation);
 ton=bois*(vec3(.75,.68,.62)+vec3(.63,.52,.35)*face+.21*n.y)*abri;
}
void fragment(){
 float fibre=texture(grain,UV*vec2(.48,3.1)).r;
 float usure=texture(grain,UV*.7+monde.xy*.11).r;
 vec3 c=ton*(1.+1.65*(fibre-.852)+.87*(usure-.851));
 if(!OUTPUT_IS_SRGB)c=pow(max(c,vec3(0.)),vec3(2.15));
 ALBEDO=c;
}
