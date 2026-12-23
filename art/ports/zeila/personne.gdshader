shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform sampler2D portraits : filter_linear_mipmap,repeat_disable;
uniform sampler2D grain : filter_linear_mipmap,repeat_enable;
varying vec3 p;
varying flat float dedans; // 1 chez Abdi et chez le gouverneur : le jour de la porte éclaire les visages.
// La tête et le cou tournent sur place ; mains, lance et châle ne suivent pas.
instance uniform float tete=0.;
instance uniform float souffle=0.;
varying vec3 lieu;
#include "res://art/ports/zeila/lampes.gdshaderinc"
void vertex(){
 p=VERTEX;
 vec3 ici=MODEL_MATRIX[3].xyz;
 dedans=max(step(abs(ici.x-7.6),3.4)*step(abs(ici.z+34.),3.6),step(abs(ici.x),6.2)*step(abs(ici.z+73.),5.2));
 float h=smoothstep(1.385,1.49,p.y)*(1.-smoothstep(.17,.22,length(p.xz-vec2(0.,.035))));
 float a=tete*h;
 vec2 q=VERTEX.xz-vec2(0.,.025);
 VERTEX.xz=vec2(cos(a)*q.x+sin(a)*q.y,cos(a)*q.y-sin(a)*q.x)+vec2(0.,.025);
 NORMAL.xz=vec2(cos(a)*NORMAL.x+sin(a)*NORMAL.z,cos(a)*NORMAL.z-sin(a)*NORMAL.x);
 VERTEX.yz+=vec2(.0016,.0030)*souffle*smoothstep(1.0,1.25,p.y);
 lieu=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec3 c=mix(COLOR.rgb,texture(portraits,UV).rgb,COLOR.a);
 vec2 f=p.xy+vec2(.73,.18)*p.z;
 vec3 tissu=texture(grain,f*vec2(4.,1.24)).rgb;
 float fibre=texture(grain,f*vec2(9.,19.)).g;
 c*=mix(.78+.18*tissu.r+.12*tissu.b+.17*fibre,1.,COLOR.a);
 c*=.77+.23*smoothstep(.0,.32,p.y);
 ALBEDO=OUTPUT_IS_SRGB?c*vec3(.75,.755,.77):pow(max(c,vec3(.001)),vec3(2.2));
 EMISSION=lampes(lieu,normalize(mat3(INV_VIEW_MATRIX)*NORMAL),ALBEDO,ALBEDO*mix(vec3(.32),vec3(.66,.60,.52)*(1.+.35*COLOR.a),dedans));
 ROUGHNESS=.95;
}
