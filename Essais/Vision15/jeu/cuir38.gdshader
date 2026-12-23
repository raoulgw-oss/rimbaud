shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 teinte = vec3(1.0);
instance uniform float portrait_b = 0.;
varying vec3 ton;
void vertex(){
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
instance uniform vec2 compression = vec2(0.);
uniform float force_pli=.75;
uniform float couture=.82;
uniform float pli=.55;
uniform float bout=.68;
float trait(float d,float largeur,float pixel){
 return 1.-smoothstep(max(0.,largeur-pixel*.55),largeur+pixel*.55,abs(d));
}
void fragment(){
 vec2 u=UV;
 float z=u.x;
 float h=abs(u.y);
 float c=(u.y>0.?compression.x:compression.y)*force_pli;
 float px=max(.25,length(fwidth(u))*.7);
 float visible=(1.-smoothstep(2.,6.,px))*smoothstep(10.,15.,h)*(1.-smoothstep(124.,130.,h));
 float rabat=z-25.-58.*smoothstep(29.,99.,h);
 float s=rabat*.78;
 float point=(1.-smoothstep(.85,1.75,px))*smoothstep(.15,.55,cos(h*1.30+z*.37));
 float bord=-.38*trait(s,1.,px)+.22*trait(s+1.6,.72,px);
 bord+=.34*trait(s+4.,.58,px)*point;
 float talon=h-45.+.004*(z+18.)*(z+18.);
 float arriere=1.-smoothstep(12.,32.,z);
 bord+=arriere*(-.32*trait(talon,.86,px)+.17*trait(talon+1.6,.7,px));
 float cap=z-143.+.22*(h-35.);
 float pointe=-.32*trait(cap,.84,px)+.24*trait(cap-1.6,.65,px)+.28*(1.-smoothstep(.85,1.75,px))*trait(cap-4.,.53,px)*smoothstep(.15,.55,cos(h*1.27));
 float d=z-111.+.007*(h-57.)*(h-57.);
 float plis=(-.15*trait(d,2.1,px)+.12*trait(d+4.,2.,px)-.1*trait(d-9.-(h-50.)*.135,1.7,px)+.09*trait(d-6.-(h-50.)*.135,1.8,px))*smoothstep(32.,64.,h)*(1.-smoothstep(70.,90.,h));
 float ligne=z-93.+.18*(h-70.)-.013*(h-70.)*(h-70.);
 float zone=smoothstep(43.,71.,h)*(1.-smoothstep(80.,101.,h))*smoothstep(2.,11.,rabat);
 float largeur=1.6+.75*c;
 float creux=(-.20*trait(ligne,largeur,px)+.14*trait(ligne+3.8,2.4,px)
             -.09*trait(ligne+8.-.16*(h-69.),1.4,px)*smoothstep(49.,66.,h))*zone;
 float f=1.+visible*(couture*bord+(pli+.13*c)*plis+bout*pointe+c*creux);
 ALBEDO=ton*(OUTPUT_IS_SRGB?f:pow(f,2.2));
}
