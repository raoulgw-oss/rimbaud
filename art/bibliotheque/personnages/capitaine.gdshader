shader_type spatial;
render_mode unshaded,cull_disabled;
varying vec3 pigment;
instance uniform vec4 geste = vec4(0.0);
// 0 au soleil, 1 dans une pièce : la chemise blanche ne brille plus dans la pénombre.
uniform float penombre = 0.0;
// Cuisses gauche et droite dans le repère du corps : hanche, puis genou.
uniform vec3 hanches[2];
uniform vec3 genoux[2];

// Écart à donner à la futa pour que la cuisse la pousse au lieu de la traverser.
float pousser(vec3 v,vec3 dehors,vec3 hanche,vec3 genou){
 vec3 axe=genou-hanche;
 float l=length(axe);
 axe/=l;
 vec3 p=v-hanche;
 float t=dot(p,axe)/l;
 p-=axe*dot(p,axe);
 vec3 n=dehors-axe*dot(dehors,axe);
 float a=max(.05,dot(n,n));
 float avance=-dot(p,n)/a;
 float cote=length(p+n*avance);
 float rayon=mix(.125,.094,clamp(t,0.,1.));
 float s=avance+sqrt(max(0.,rayon*rayon-cote*cote)/a);
 return max(0.,s)*(1.-smoothstep(rayon,rayon+.13,cote))*smoothstep(-.05,.3,t);
}
// Le pantalon caché par la futa s'amincit : il ne ressort plus entre deux plis.
vec3 amincir(vec3 v,vec3 hanche,vec3 genou){
 vec3 axe=genou-hanche;
 float t=clamp(dot(v-hanche,axe)/dot(axe,axe),0.,1.);
 vec3 p=hanche+axe*t;
 return mix(v,p,.3*(1.-smoothstep(.62,.9,t))*(1.-smoothstep(.13,.19,distance(v,p))));
}
void vertex(){
 // Alpha du patron opaque : regard, sourcils, besace, pan du turban, futa.
 if(COLOR.a<.15){
  VERTEX.x+=.0011*geste.z;
  VERTEX.y+=.0004*geste.w;
 }else if(COLOR.a<.25){
  VERTEX.y+=.0011*geste.w*(VERTEX.x>0.?1.:-.4);
 }else if(COLOR.a<.35){
  VERTEX.z+=.145*max(.88-VERTEX.y,0.)*geste.x;
 }else if(COLOR.a<.45){
  float libre=1.-smoothstep(1.24,1.53,VERTEX.y);
  VERTEX.x+=.029*libre*geste.x;
  VERTEX.z-=.021*libre*(1.+geste.y);
 }else if(COLOR.a<.55){
  float ourlet=1.-smoothstep(.55,.84,VERTEX.y);
  VERTEX.z+=.058*VERTEX.x*geste.x*ourlet;
  VERTEX.y+=.007*ourlet*(.6*geste.y+2.*VERTEX.x*geste.w);
  if(genoux[0]!=hanches[0]){
   vec3 dehors=normalize(vec3(VERTEX.x*.35,0.,VERTEX.z-.5*(hanches[0].z+hanches[1].z)));
   VERTEX+=dehors*min(.34,max(pousser(VERTEX,dehors,hanches[0],genoux[0]),pousser(VERTEX,dehors,hanches[1],genoux[1])));
  }
 }else if(COLOR.b>COLOR.r && VERTEX.y<.91 && genoux[0]!=hanches[0]){
  VERTEX=distance(VERTEX.xz,hanches[0].xz)<distance(VERTEX.xz,hanches[1].xz)?amincir(VERTEX,hanches[0],genoux[0]):amincir(VERTEX,hanches[1],genoux[1]);
 }
 vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 float soleil=dot(n,normalize(vec3(.93,.47,.61)));
 float ciel=max(0.,n.y);
 float marque=smoothstep(-.28,.45,soleil);
 vec3 froid=vec3(.63,.675,.754)+.126*ciel;
 vec3 chaud=vec3(.943,.877,.79)+max(soleil,0.)*vec3(.27,.223,.184);
 pigment=COLOR.rgb*mix(froid,chaud,marque);
 pigment*=.8+.2*smoothstep(.04,1.33,VERTEX.y);
 pigment*=mix(vec3(1.),vec3(.63,.60,.58),penombre);
 if(!OUTPUT_IS_SRGB) pigment=mix(pigment/12.92,pow((pigment+.055)/1.055,vec3(2.4)),step(vec3(.04045),pigment));
}
void fragment(){ALBEDO=pigment;}
