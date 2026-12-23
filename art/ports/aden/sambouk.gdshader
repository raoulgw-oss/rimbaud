shader_type spatial;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
#else
render_mode unshaded,cull_disabled;
#endif
uniform int piece;
uniform float ris=0.;
uniform vec3 voyageur=vec3(0.);
uniform sampler2D ombre:filter_linear_mipmap;
uniform sampler2D fibres:repeat_enable,filter_linear_mipmap;
varying vec3 p;
varying vec2 laize;
varying vec3 ton;
varying float peinture;
void vertex(){
 p=VERTEX;
 laize=vec2(0.);
 vec3 n=NORMAL;
 float l=dot(n,normalize(vec3(.94,.58,.48)));
 vec3 c=COLOR.rgb;
 // Le rouge du pavois est une peinture couvrante, pas une teinte du bois.
 peinture=smoothstep(.12,.25,c.r-c.g*1.6);
 if(piece==1){
  float t=clamp((p.y-2.2)/10.01,0.,1.);
  float s=clamp((p.z+1.04+t*.68)/13.12,0.,1.);
  // Retrouver la coupe triangulaire du maître, depuis la vergue vers la bordure.
  float u=s;
  float v=0.;
  for(int j=0;j<4;j++){
   v=clamp((12.21-9.93*u-p.y)/max(.035,10.05*(1.-u)-.39*sin(3.141593*u)),0.,1.);
   u=clamp((p.z+1.72-.68*v-1.76*sin(3.141593*v)*pow(1.-u,3.))/(13.8-.68*v),0.,1.);
  }
  laize=vec2(u,v);
  float creux=sin(3.141593*v)*(1.-u);
  VERTEX.x+=creux*(.082*sin(50.2655*u)+.033*sin(27.*u+12.*v));
  VERTEX.x+=.12*sin(TIME*1.63+p.z*.55)*t*s*max(0.,1.-t-s)*27.;
  // Rassembler la toile contre la vergue pendant le pivot.
  VERTEX.y+=ris*.65*(12.21-9.93*u-p.y);
  VERTEX.x+=ris*(.08*sin(v*56.)-.56*VERTEX.x)*v*(1.-u);
  ton=c*vec3(1.05,.94,.81)*(.98-.23*abs(l)+.14*sin(p.y*.51+p.z*.32));
 }else{
  if(piece==2){VERTEX.x+=.13*min(1.,abs(6.1-p.z))*sin(TIME*3.+p.z*3.1);}
  ton=c*(vec3(.59,.53,.52)+vec3(.56,.49,.39)*max(0.,l)+.17*max(n.y,0.));
 }
}
void fragment(){
 vec2 uv=vec2(p.z*.22+p.y*.23,(p.x+p.y)*2.1);
 if(piece==1){uv=p.zy*.47;}
 if(piece==3){uv=vec2(p.y*.29,(p.x+p.z)*2.);}
 if(piece==4){uv=vec2(p.z*.23,p.x*1.35+floor(p.x/.196)*.47);}
 float grain=texture(fibres,uv).r;
 float fil=texture(fibres,uv*vec2(.48,2.1)+grain*.019).r;
 vec3 col=ton*(.68+.46*grain+.17*fil);
 if(piece==4 || piece==0 || piece==3){
  float t=uv.y*82.+fil*10.+2.6*sin(uv.x*6.4+uv.y*8.);
  float rayon=(1.-smoothstep(.3,2.9,fwidth(t)));
  col*=1.+rayon*(.083*sin(t)+.044*cos(t*2.));
 }
 if(piece==1){
  float filin=laize.x*16.;
  float pli=sin(filin*6.283185+.21*sin(laize.y*15.));
  float lisere=1.-smoothstep(.007,.037+fwidth(filin),abs(fract(filin+.5)-.5));
  // Point double, avec atténuation en dessous du pixel.
  float couture=abs(fract(filin+.5)-.5);
  float trame=laize.y*max(8.,149.*(1.-laize.x));
  float point=(1.-smoothstep(.007,.019,abs(couture-.038)))*smoothstep(.18,.34,fract(trame));
  col*=1.-.39*point*(1.-smoothstep(.17,.61,fwidth(trame)));
  float ourlet=min(laize.y,1.-laize.y);
  float poudre=texture(fibres,p.zy*.087).r;
  float use=(1.-smoothstep(.0,.225,ourlet))*(.36+.55*poudre);
  col*=1.+.117*pli-.27*lisere*(1.-smoothstep(.1,.45,fwidth(filin)));
  col*=vec3(1.,.992,.96)-use*vec3(.18,.235,.30)+.33*(poudre-.75);
 }
 if(piece==0 && p.y>-.08){
  float trace=texture(fibres,vec2(p.z*.73,p.y*1.83)).r;
  float montant=sin(floor((p.z+1.41)/.48)*23.71);
  float poli=smoothstep(.72,.93,trace)*(.40+.09*montant);
  // Sur la peinture : de rares éclats où le bois paraît, aucune bande.
  float eclat=smoothstep(.9,.955,texture(fibres,vec2(p.z*2.9,p.y*5.3)).r);
  poli=mix(poli*.64,eclat*.55,peinture);
  col=mix(col,vec3(.61,.465,.316),poli);
  col*=mix(.92+.035*montant+.12*(trace-.74),.97+.08*(trace-.74),peinture);
 }
 if(piece==0 && p.y<1.3){
  // Bordés cousus : un joint sombre tous les vingt centimètres, brai qui coule, sel au ras de l'eau.
  float virure=(p.y+.0042*p.z*p.z)/.205;
  float joint=1.-smoothstep(.02,.05+fwidth(virure),abs(fract(virure)-.5));
  float suie=texture(fibres,vec2(p.z*.83,p.y*.21)).r;
  float bois=1.-peinture;
  col*=1.-bois*(.34*joint*(1.-smoothstep(.2,.6,fwidth(virure)))+.30*(.88-suie));
  float ligne=1.-smoothstep(-1.12,-.62,p.y+.35*(suie-.85));
  col=mix(col,vec3(.42,.43,.36)*(.55+.5*grain),.45*ligne);
 }
 if(piece==4){
  float lame=floor(p.x/.196);
  float teinte=sin(lame*71.032+1.98);
  float tache=texture(fibres,vec2(p.x*.33,p.z*.18)).r;
  float passage=1.-smoothstep(.13,1.51,abs(p.x+.16*sin(p.z*1.25)));
  float sel=smoothstep(.72,.94,.52*tache+.48*grain+.082*abs(p.x));
  col*=vec3(.79,.86,.96)*(.95+.125*teinte+.29*(tache-.75));
  col=mix(col,vec3(.68,.58,.47)*(.55+.55*grain),.29*passage+.31*sel);
  col*=.77+.23*smoothstep(.0,.058,abs(fract(p.x/.196+.5)-.5));
  // Nœuds et cernes étirés dans le sens des fibres.
  float hasard=fract(sin(147.9*lame+1.6)*195.3);
  vec2 centre=vec2(fract(p.x/.196)-.31-.38*hasard,fract(p.z*.29+hasard)-.5);
  float rayon=length(centre*vec2(4.5,26.))+.086*(grain-.71);
  float proche=1.-smoothstep(.08,.38,fwidth(rayon));
  col*=1.-proche*((1.-smoothstep(.17,.45,rayon))*.45+.127*sin(22.*rayon)*(1.-smoothstep(.32,1.31,rayon)));
  vec2 d=p.xz-voyageur.xy;
  vec2 pied=vec2(dot(d,vec2(.967,-.256)),abs(dot(d,vec2(.256,.967)))-.112);
  float bottes=1.-smoothstep(.032,.128,length((pied-vec2(.055,0.))*vec2(.58,1.)));
  float coffre=1.-smoothstep(.0,.196,length(max(abs(pied+vec2(.49,.112))-vec2(.203,.31),vec2(0.))));
  col*=1.-voyageur.z*(.5*max(coffre,bottes)+.27*(1.-smoothstep(.0,.64,length(d+vec2(.22,-.06)))));
  float occlusion=texture(ombre,(p.xz+vec2(3.,2.))/vec2(6.,16.)).r;
  float seuil=length(max(abs(p.xz-vec2(-2.16,1.1))-vec2(.33,.56),vec2(0.)));
  occlusion*=.61+.39*smoothstep(.0,.14,seuil);
  col*=mix(vec3(.10,.092,.17),vec3(1.09,1.05,1.),occlusion);
  col*=1.-.24*smoothstep(1.24,2.1,abs(p.x));
 }
 ALBEDO=col;

#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 ALBEDO=pow(max(col,vec3(0.)),vec3(2.05));
 ROUGHNESS=piece==1?.91:.58+.22*fil;
 SPECULAR=piece==1?.09:.21;
 EMISSION=ALBEDO*(piece==1?.58:.19);
 if(piece!=1){
  float fibre=grain*.76+fil*.24;
  NORMAL=normalize(NORMAL+vec3(-dFdx(fibre),dFdy(fibre),0.)*.36);
 }
#endif
}
