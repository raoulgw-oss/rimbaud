shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 teinte = vec3(1.0);
instance uniform float portrait_b = 0.;
instance uniform vec4 bouche = vec4(0.);
varying vec3 ton;
void vertex(){
 if(bouche.w>0.){
  vec3 d=VERTEX-bouche.xyz;
  float bas=1.-smoothstep(-.005,.002,d.y);
  float force=1.-smoothstep(.022,.075,length(d));
  VERTEX.y-=.006*bouche.w*bas*force;
  COLOR.rgb*=1.-.94*bouche.w*force*(1.-smoothstep(.003,.006,abs(d.y)));
 }
 vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 float key=dot(n,normalize(vec3(-.68,.78,.62)));
 float rim=dot(n,normalize(vec3(.48,.62,-.69)));
 float f=.525+.263*smoothstep(-.45,.31,key)+.34*max(key,0.);
 ton=pow(COLOR.rgb,vec3(.4545))*mix(vec3(1.),teinte,step(.1,COLOR.a))*vec3(1.,.992,1.)*f+vec3(.14,.125,.095)*smoothstep(.59,.98,rim);
 if(portrait_b==4.0){float l=COLOR.g; ton=(COLOR.b>COLOR.r ? mix(vec3(.23,.135,.09),vec3(.99,.88,.68),smoothstep(.055,.175,l)) : ton*vec3(.8,.75,.69))*f;}
 if(portrait_b==1.0 && COLOR.a>0.1) ton*=mix(vec3(.48,.58,.68),vec3(1.),COLOR.a);
 if(portrait_b==2.0) ton*=vec3(.62,.67,.75);
 if(portrait_b==3.0 && COLOR.r<.19) ton*=vec3(.73,.80,.85);
 if (!OUTPUT_IS_SRGB) ton=mix(ton/12.92,pow((max(ton,vec3(0.))+.055)/1.055,vec3(2.4)),step(vec3(.04045),ton));
}
void fragment(){ALBEDO=ton;}
