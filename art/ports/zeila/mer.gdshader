shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform float barque_z=7.6;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
varying vec3 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 float t=TIME;
 if(p.z < -20.)discard;
 float d=distance(CAMERA_POSITION_WORLD,p);
 float profondeur=p.z-.78*sin(p.x*.32)-.94*sin(p.x*.11);
 vec4 a=texture(grain,p.xz*vec2(.148,.36)+vec2(.004,.029)*t);
 vec4 b=texture(grain,p.xz*vec2(.152,.41)+vec2(-.008,.038)*t+a.r*.031);
 vec4 remous=texture(grain,mat2(vec2(.041,.032),vec2(-.028,.051))*p.xz+vec2(.003,-.002)*t);
 float pli=.43*a.a+.29*b.g+.28*remous.r;
 float cr=sin(14.*profondeur+4.4*pli+t*1.8);
 float eau=smoothstep(.0,19.,profondeur+2.*(a.r-.5));
 float loin=smoothstep(12.,90.,d);
 vec3 c=mix(vec3(.776,.807,.711),vec3(.158,.46,.527),eau);
 c=mix(c,vec3(.17,.425,.606),loin);
 float reflet=smoothstep(.43,.68,pli+.041*cr);
 c+=vec3(.098,.103,.096)*(reflet-.4)*(1.-loin);
 c=mix(c,vec3(.79,.88,.93),.52*smoothstep(.58,.8,pli));
 float ecume=1.-smoothstep(.0,.18,abs(profondeur+.16*sin(1.7*t)-.43*(a.g-.5)));
 c=mix(c,vec3(.98,.982,.93),max(ecume*.87,smoothstep(.768,.874,pli+.071*cr))*(1.-loin));
 vec2 q=p.xz-vec2(0.,barque_z);
 float creux=length((q+vec2(.08,.15)*(pli-.5))/vec2(2.65,1.05));
 c*=.43+.57*smoothstep(.6,1.29,creux);
 c=mix(c,vec3(.68,.804,.876),smoothstep(68.,610.,d));
 ALBEDO=OUTPUT_IS_SRGB?c:pow(max(c,vec3(.001)),vec3(2.2));
 ALPHA=mix(.47+.26*eau+.17*reflet,1.,smoothstep(12.,43.,d));
}
