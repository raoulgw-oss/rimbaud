shader_type spatial;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
#else
render_mode cull_disabled,unshaded;
#endif
varying vec3 p;
varying vec3 n;
void vertex(){
 p=VERTEX;
 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
 vec3 c=COLOR.rgb;
 vec3 norm=normalize(n);
 if(dot(norm,normalize(mat3(INV_VIEW_MATRIX)*VIEW))<0.)norm=-norm;
 float soleil=max(0.,dot(norm,normalize(vec3(-.75,.63,.34))));
 float tresse=sin(p.y*1340.+1.2*sin(98.*p.x+46.*p.z));
 c*=vec3(.73,.66,.62)*(.54+.59*soleil+.16*norm.y);
 c*=.68+.32*smoothstep(.0,.14,p.y);
 c*=1.+.145*tresse*(1.-smoothstep(.118,.155,p.y));
 if(OUTPUT_IS_SRGB)c=pow(max(c,vec3(.001)),vec3(.454545));
 ALBEDO=c;
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 EMISSION=c*.35;
 ROUGHNESS=.88;
 SPECULAR=.14;
 #endif
}
