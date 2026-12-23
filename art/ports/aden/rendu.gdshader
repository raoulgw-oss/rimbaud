shader_type spatial;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
#else
render_mode unshaded, cull_disabled;
#endif
uniform sampler2D toile : source_color, filter_linear_mipmap_anisotropic, hint_default_white;
uniform vec4 couleur : source_color = vec4(1.);
uniform sampler2D fibre : filter_linear_mipmap,repeat_enable;
uniform bool peint = false;
uniform bool tete = false;
uniform bool poudres = false;
uniform bool meuble = false;
uniform float regard = 0.;
uniform sampler2D projection : repeat_disable,filter_linear;
varying vec3 normale;
varying vec3 lumiere;
varying vec3 point;
varying float bord;
void vertex(){
 // Même déformation pour les grains et la poudre. Les bols et les manches restent fixes.
 if(poudres && VERTEX.y>1.179 && VERTEX.y<1.30 && VERTEX.z> -4.59 && VERTEX.z< -4.26 && VERTEX.x> -4.54 && VERTEX.x< -3.34){
  bool ocre=VERTEX.x< -4.16;
  bool indigo=VERTEX.x> -3.71;
  vec2 centre=ocre?vec2(-4.38,-4.4174):(indigo?vec2(-3.50,-4.4252):vec2(-3.93,-4.4291));
  vec2 d=VERTEX.xz-centre;
  float poids=1.-smoothstep(.018,.139,length(d));
  vec2 creux=d-(ocre?vec2(.033,-.037):(indigo?vec2(.048,.016):vec2(-.035,-.018)));
  VERTEX.y-=poids*((ocre?.011:(indigo?.006:.007))+.006*exp(-dot(creux,creux)*625.));
  VERTEX.xz+=poids*(ocre?vec2(-.017,.009):(indigo?vec2(-.006,-.004):vec2(.013,.004)));
 }
 point=VERTEX;
 if (tete && VERTEX.z>.07) {
  float h=VERTEX.y-.115;
  float zone=1.-smoothstep(.009,.021,abs(abs(VERTEX.x)-.034));
  VERTEX.y-=zone*regard*(h+.001)*(1.-smoothstep(.006,.016,abs(h)))*.90;
 }
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 if(meuble) point=p;
 vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 normale=n;
 float cle=max(dot(n,normalize(vec3(-.72,.66,.54))),0.);
 float retour=max(dot(n,normalize(vec3(.58,.41,.58))),0.);
 float soleil=max(dot(n,normalize(vec3(-.88,.45,-.58))),0.);
 vec3 vue=normalize(CAMERA_POSITION_WORLD-p);
 bord=pow(1.-clamp(dot(n,vue),0.,1.),3.)*soleil;
 lumiere=vec3(.46,.395,.385)+cle*vec3(.65,.535,.41)+retour*vec3(.29,.295,.355)+soleil*vec3(.46,.28,.13);
 if(peint)lumiere=mix(lumiere,vec3(1.,.98,.95),meuble?.22:.52);
 lumiere*=.61+.39*smoothstep(.0,1.08,p.y);
}
float contact(vec2 centre,float rayon){
 vec2 d=(point.xz-centre-vec2(.014,.007))*vec2(.93,1.);
 return smoothstep(.68*rayon,1.28*rayon,length(d));
}
void fragment(){
 vec3 c=couleur.rgb;
 if(peint)c*=texture(toile,UV).rgb;
 if(tete && point.z>.07){
  vec2 iris=vec2(abs(point.x+.002)-.034,point.y-.115);
  c+=vec3(.43,.39,.33)*(1.-smoothstep(.00045,.00135,length(iris)))*(1.-regard);
 }
 if(meuble){
  if(peint && abs(point.y-(point.x>0.?.795:1.085))<.0008 && point.z< -4.04 && point.z> (point.x>0.?-5.33:-5.01)){
   float planche=floor((-point.z-4.05)/.189);
   vec2 bois=vec2(point.x*.71+planche*.235,point.z*1.63);
   if(point.x>0.){
    float courbe=texture(fibre,point.xz*vec2(.43,1.04)).r;
    bois.y+=.084*courbe+.021*sin(point.x*5.7+planche);
    bois.x+=.06*courbe;
   }
   if(point.x<0.){
    // Le fil du plateau dévie au voisinage des nœuds.
    vec2 axe=point.xz-vec2(-5.338,-4.391);
    float veinage=exp(-dot(axe*vec2(6.,29.),axe*vec2(6.,29.)));
    bois.y+=.042*veinage+.012*sin(6.2*point.x+planche)+.003*sin(24.*point.x+2.*planche);
    bois.x*=.61;
   }
   float grain=texture(fibre,bois).r;
   c=vec3(.29,.118,.053)*clamp(.95+2.35*(grain-.78)+.07*sin(5.*planche),.46,1.5);
   #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
   c=pow(c,vec3(1.46));
   #endif
   if(point.x>0.){
    vec2 noeud=(point.xz-vec2(5.356,-4.329))*vec2(9.,32.);
    float rayon=length(noeud)+.31*(grain-.7);
    c*=1.-.29*exp(-rayon*rayon)*(.75+.25*cos(19.*rayon));
    c*=.86+.19*texture(fibre,bois*vec2(.44,3.3)).r;
   }
   float ombre=1.;
   if(point.x<0.){
    vec2 fibre_noeud=(point.xz-vec2(-5.338,-4.391))*vec2(16.,44.);
    float annee=length(fibre_noeud)+.64*(grain-.64);
    float bois_fin=texture(fibre,bois*vec2(1.4,6.8)).r;
    float joint=abs(fract((-point.z-4.05)/.189)-.5);
    float filtre=1.-smoothstep(.002,.009,fwidth(point.z));
    float creux=smoothstep(.484,.499,joint);
    float levre=smoothstep(.462,.484,joint)-creux;
    c*=1.+filtre*(.47*(bois_fin-.67)-.47*creux+.12*levre);
    c*=1.-.36*exp(-annee*annee)+.14*cos(13.*annee)*exp(-.69*annee);
    ombre*=contact(vec2(-6.64,-4.4175),.135)*contact(vec2(-6.25,-4.4204),.135);
    ombre*=contact(vec2(-5.87,-4.4779),.135)*contact(vec2(-4.38,-4.4174),.135);
    ombre*=contact(vec2(-3.93,-4.4291),.135)*contact(vec2(-3.50,-4.4252),.135);
    ombre*=contact(vec2(-4.658,-4.757),.172);
   }else{
    ombre*=contact(vec2(4.471,-4.793),.078)*contact(vec2(5.534,-4.738),.078);
   }
   c*=.34+.66*ombre;
   float bordbois=abs(point.z+4.126);
   if(bordbois<.013 || abs(bordbois-.021)<.002){
    float moire=cos(244.*point.x+4.*sin(181.*point.z));
    c=mix(c,vec3(.64,.39,.188),.55+.24*moire);
   }
   if(point.x>0.){
    vec2 archive=abs(point.xz-vec2(4.24,-4.58));
    c*=.51+.49*smoothstep(.0,.073,length(max(archive-vec2(.293,.116),vec2(0.))));
    vec2 relie=abs(point.xz-vec2(5.788,-4.674));
    c*=.37+.63*smoothstep(.0,.074,length(max(relie-vec2(.166,.137),vec2(0.))));
   }
   c*=.64+.36*smoothstep(0.,.019,fract((-point.z-4.05)/.189));
  }
  if(peint && point.x>0. && point.y>.796 && point.y<1.025 && (distance(point.xz,vec2(4.471,-4.793))<.079 || distance(point.xz,vec2(5.534,-4.738))<.079)){
   float ligne=sin(point.y*386.)*sin((point.x+point.z)*325.);
   c=vec3(.55,.35,.175)*(.83+.12*ligne+.3*c.r);
  }
  vec3 n=normalize(normale);
  vec3 v=normalize(CAMERA_POSITION_WORLD-point);
  if(dot(n,v)<0.)n=-n;
  vec2 champ=(point.xz-point.y*vec2(-.59,.66)+vec2(12.,9.))/24.;
  float profondeur=texture(projection,champ).r;
  float manque=smoothstep(.007,.032,profondeur-point.y*(70./255.));
  float reflet=pow(max(0.,dot(n,normalize(v+normalize(vec3(-.66,.77,.71))))),24.);
  float bordure=pow(1.-clamp(dot(n,v),0.,1.),3.);
  vec2 uv=point.xy+point.z*vec2(.45,.32);
  float relief=texture(fibre,uv*2.7).r;
  if(point.x>0. && point.z< -5.53 && abs(point.x-5.)>1.5 && point.y>.78 && point.y<1.38 && point.z> -6.68 && peint){
   float chanvre=sin(668.*uv.x+2.*sin(25.*uv.y))*cos(559.*uv.y);
   float cote=sin(148.*uv.x+6.*uv.y+sin(62.*uv.y));
   c=mix(c,vec3(.69,.49,.30)*(.62+.44*c.r),.82)*(.76+.30*relief+.064*chanvre+.044*cote);
  }
  if(point.x<0. && point.z< -7.02 && point.y<3.12){
   // Jarres et coupes de la réserve de Saïd. Filtrer les stries à distance.
   float etage=fract((point.y-.268)/.59);
   float grain=texture(fibre,uv*8.7).r;
   float email=texture(fibre,uv*.83).r;
   float tour=sin(point.y*433.+sin(uv.x*51.)*.65+1.4*relief)*(1.-smoothstep(.003,.009,fwidth(point.y)));
   float patine=smoothstep(.851,.911,.48*email+.32*relief+.20*grain+.021*abs(n.y));
   float terre=smoothstep(.55,.94,patine+.13*tour);
   // UV2 suit le tour et la hauteur des seules jarres peintes.
   if(peint && UV2.x>.5){
    float h=UV2.y+.024*(relief-.85);
    float famille=floor(UV2.x);
    float u=fract(UV2.x)*7.853982*(9.+3.*famille);
    float net=1.-smoothstep(.006,.024,fwidth(h));
    float frise=min(abs(h-.68),abs(h-.16));
    float filet=min(abs(frise-.045),abs(frise-.061));
    float vague=famille<1.5?0.:(famille<2.5?abs(cos(u))-.5:cos(u));
    float touche=abs(h-.68-.028*vague);
    float motif=1.-smoothstep(.004,.011,min(filet,touche));
    c=mix(c,vec3(.074,.118,.17),.52*net*(1.-smoothstep(.048,.065,frise)));
    c=mix(c,vec3(.78,.61,.38),motif*net*(.87-.49*patine));
   }
   c=mix(c,vec3(.45,.234,.107)*(.42+.65*grain),.38*terre);
   c*=.27+.59*grain+.26*relief+.046*tour;
   c*=.52+.48*smoothstep(0.,.22,etage)*(1.-smoothstep(.67,1.,etage));
   c+=vec3(.54,.44,.28)*((.18+.64*email)*(1.-.74*patine)*reflet+.14*bordure);
  }
  if(point.x<0. && point.y>1.178 && point.z> -4.65 && point.z< -4.19 && !peint && point.x< -5.25){
   float peau=texture(fibre,uv*9.3).r;
   c*=vec3(.92,.86,.89)*(.65+.4*peau);
   c+=vec3(.39,.21,.076)*reflet;
  }
  // Poudres du comptoir. Les trois tas partagent l'atlas des bols.
  if(poudres && point.x> -4.54 && point.x< -3.34 && point.y>1.178 && point.y<1.3 && point.z> -4.59 && point.z< -4.26){
   bool ocre=point.x< -4.16;
   bool indigo=point.x> -3.71;
   vec2 centre=ocre?vec2(-4.38,-4.4174):(indigo?vec2(-3.50,-4.4252):vec2(-3.93,-4.4291));
   vec2 d=point.xz-centre;
   float rayon=length(d);
   if(rayon<.152){
    vec3 pigment=ocre?vec3(.655,.448,.139):(indigo?vec3(.186,.21,.316):vec3(.505,.214,.161));
    #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
    pigment=pow(pigment,vec3(2.05));
    #endif
    vec2 poudre=point.xz+point.y*vec2(.22,-.16);
    float amas=texture(fibre,poudre*4.7).r;
    float largeur=max(length(dFdx(poudre)),length(dFdy(poudre)));
    vec3 seed=fract(floor(poudre.xyx*670.)*vec3(.1031,.1030,.0973));
    seed+=dot(seed,seed.yzx+33.33);
    float sable=fract((seed.x+seed.y)*seed.z)-.5;
    float grain=.9+.92*(amas-.72)+.31*sable*(1.-smoothstep(.0008,.003,largeur));
    if(!peint)grain*=.78;
    c=pigment*grain*(1.-.28*smoothstep(.125,.152,rayon));
   }
  }
  if(point.x>0. && !peint)c+=vec3(.41,.29,.12)*(reflet+.21*bordure);
  if(point.x>0. && point.z< -6.78 && abs(point.x-5.)>1.08 && peint){
   float tome=fract(sin(floor(point.x*9.564)+19.*floor(point.y*2.1))*371.);
   c*=mix(vec3(.35,.76,.92),vec3(.96,.72,.48),tome);
  }
  c*=mix(vec3(1.05,1.02,1.),vec3(.65,.68,.78),manque);
  // Six sacs de café de l'agence. Coordonnées de tissage dans l'atlas de Bardey.
  if(peint && point.x>0. && point.z< -5.77 && point.z> -6.24 && abs(point.x-5.)>1.87 && point.y>=.779 && point.y<1.30){
   vec2 sac=(UV-vec2(.07161459,.6113281))/vec2(.09635416,.05078125);
   float h=1.-sac.y;
   float u=fract(sac.x+.5)-.5;
   float axe=abs(point.x-.18*sin(6.283185*sac.x)-5.);
   float lot=floor((axe-1.96)/.367);
   float phase=lot*2.3+sign(point.x-5.);
   float fil=texture(fibre,vec2(u,h)*vec2(3.,1.7)).r;
   float usure=texture(fibre,point.xy*vec2(1.3,1.1)+point.z*.41).r;
   float net=1.-smoothstep(.0016,.005,fwidth(h));
   float trame=net*sin(1118.*u+fil*3.)*cos(527.*h+fil*2.);
   float pli=h-.19-.042*sin(9.*u+phase)-.19*abs(u);
   float tension=sin(61.*u+phase+3.*h);
   float tissage=.81+.81*(fil-.7)+.86*(usure-.7)+.13*trame;
   tissage*=1.-.36*exp(-970.*pli*pli)+.16*exp(-750.*(pli-.043)*(pli-.043));
   tissage*=1.+.26*tension*smoothstep(.53,.86,h);
   vec3 lin=mix(vec3(.63,.49,.335),vec3(.49,.355,.235),.5+.5*sin(phase));
   #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
   lin=pow(lin,vec3(1.85));
   #endif
   c=mix(lin,c,.22)*tissage;
   float couture=abs(abs(u)-.158-.005*sin(h*7.+phase));
   c*=1.-.48*(1.-smoothstep(.003,.008,couture));
   c+=lin*.64*(1.-smoothstep(.001,.004,couture))*smoothstep(-.5,.1,sin(h*186.+u*392.));
   float poussiere=1.-smoothstep(.09,.38,h+.38*(usure-.7)+.028*sin(62.*u));
   c*=mix(vec3(1.),vec3(.71,.61,.51),poussiere);
   c*=.49+.51*smoothstep(.0,.115,h);
  }
  // Ombre au pied des sacs sur les deux plateaux latéraux.
  if(peint && point.x>0. && abs(point.y-.777)<.0006 && point.z< -5.77 && point.z> -6.59 && abs(point.x-5.)>1.86){
   vec2 table=vec2(abs(point.x-5.),point.z);
   if(point.x<5.)table.x+=.02;
   table.y*=1.14;
   float distance_sacs=min(length(table-vec2(2.15,-5.98*1.14)),min(length(table-vec2(2.52,-6.05*1.14)),length(table-vec2(2.89,-6.*1.14))));
   c*=.36+.64*smoothstep(.128,.241,distance_sacs);
  }
  float bande=smoothstep(.15,.83,sin(30.*(point.y+.39*point.x-.23*point.z)));
  float jour=1.-smoothstep(.2,2.65,abs(point.x-(point.x>0.?3.45:-6.71)+.35*(point.z+6.)));
  c*=vec3(.89,.88,.90)+jour*bande*vec3(.47,.32,.16);
  if(abs(point.y-(point.x>0.?.795:1.085))<.002 && point.z< -4.01){
   float fenetre=point.x+.66*point.z;
   float tache=1.-smoothstep(.28,1.21,abs(fenetre-(point.x>0.?1.18:-8.98)));
   float store=smoothstep(-.4,.33,cos(fenetre*38.+point.z*12.));
   c+=vec3(.079,.045,.02)*store*tache*(1.-manque);
   if(point.x<0. && point.x> -4.985 && point.x< -4.45){
    vec2 dist=point.xz-vec2(-4.89,-4.25);
    dist.x-=clamp(round(dist.x/.107),0.,3.)*.107;
    c*=.42+.58*smoothstep(.026,.082,length(dist));
   }
  }
  if(point.x>0. && abs(point.y-.795)<.002){
   vec2 pli=abs(point.xz-vec2(5.,-4.76));
   float sous=length(max(pli-vec2(.42,.17),vec2(0.)));
   c*=.52+.48*smoothstep(.0,.055,sous);
  }
 }
 ALBEDO=c*lumiere+vec3(.15,.077,.034)*bord;

#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 ROUGHNESS=peint?.62:.77;
 SPECULAR=.19;
 EMISSION=ALBEDO*.16;
#endif
}
