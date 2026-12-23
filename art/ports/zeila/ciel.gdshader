shader_type sky;
uniform sampler2D grain : repeat_enable,filter_linear;
void sky(){
 float h=max(.01,EYEDIR.y);
 vec3 c=mix(vec3(.87,.916,.93),vec3(.245,.575,.871),pow(smoothstep(-.06,.8,h),.56));
 vec2 p=EYEDIR.xz/(h+.03)*vec2(.067,.16);
 float voile=texture(grain,p).r+.32*texture(grain,p*2.7).g;
 c=mix(c,vec3(1.,.98,.93),.46*smoothstep(.78,1.08,voile)*smoothstep(.02,.21,h));
 COLOR=pow(c,vec3(2.2));
}
