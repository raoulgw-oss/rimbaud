shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 teinte = vec3(1.0);
instance uniform float portrait_b = 0.;

instance uniform vec2 plis = vec2(0.);
varying vec3 ton;
void vertex(){
 if(max(plis.x,plis.y)>0. && VERTEX.y>.29 && VERTEX.y<.88 && VERTEX.z<.27){
  float bas=1.-smoothstep(.46,.86,VERTEX.y);
  float genou=mix(plis.y,plis.x,smoothstep(-.14,.14,VERTEX.x));
  VERTEX.z+=bas*genou*smoothstep(-.13,.09,VERTEX.z);
  VERTEX.x*=1.+bas*genou*.55;
 }
 vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 float key=dot(n,normalize(vec3(.93,.47,.61)));
 float rim=dot(n,normalize(vec3(-.38,.71,-.59)));
 float f=.544+.125*max(n.y,0.)+.181*smoothstep(-.24,.37,key)+.353*max(key,0.);
 ton=pow(COLOR.rgb,vec3(.4545))*mix(vec3(1.),teinte,step(.1,COLOR.a))*mix(vec3(.905,.949,1.04),vec3(1.06,.989,.898),smoothstep(-.12,.76,key))*f+vec3(.108,.095,.082)*smoothstep(.59,.98,rim);
 if(portrait_b==4.0){float l=COLOR.g; ton=(COLOR.b>COLOR.r ? mix(vec3(.23,.135,.09),vec3(.99,.88,.68),smoothstep(.055,.175,l)) : ton*vec3(.8,.75,.69))*f;}
 if(portrait_b==1.0 && COLOR.a>0.1) ton*=mix(vec3(.48,.58,.68),vec3(1.),COLOR.a);
 if(portrait_b==2.0) ton*=vec3(.62,.67,.75);
 if(portrait_b==3.0 && COLOR.r<.19) ton*=vec3(.73,.80,.85);
 if (!OUTPUT_IS_SRGB) ton=mix(ton/12.92,pow((max(ton,vec3(0.))+.055)/1.055,vec3(2.4)),step(vec3(.04045),ton));
}
void fragment(){ALBEDO=ton;}
