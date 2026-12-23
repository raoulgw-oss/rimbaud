shader_type spatial;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
#else
render_mode unshaded,cull_disabled;
#endif
uniform sampler2D toile : source_color,filter_linear_mipmap_anisotropic,hint_default_white;
uniform sampler2D fibre : repeat_enable,filter_linear_mipmap;
// Le corps commun n'a pas de teinte dans ses sommets : il la reçoit ici, et vaut alors « partie 5 ».
uniform vec4 couleur : source_color=vec4(0.);
// Tout ce qui est accroché à la tête : cheveux, et visage quand la matière est peinte.
uniform bool chevelure=false;
// Vrai pour le Rimbaud qui marche : ses surfaces suivent les os de la jambe, du bras ou du sac.
uniform bool articule=false;
varying flat int genre;
varying flat vec3 teinte_sommet;
uniform bool meuble=false;
uniform float regard=0.;
varying vec3 p;
varying vec3 n;
varying vec3 vue;
varying vec3 local;
instance uniform vec4 geste : instance_index(2);
instance uniform vec4 jambes : instance_index(0);
instance uniform vec4 allure : instance_index(1);
mat2 plier(float a){return mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));}
void articuler(inout vec3 v,inout vec3 normale_os,int partie){
 float sens=sign(v.x);
 vec2 hanche=vec2(.91,0.);
 float siege=allure.z;
 float inclinaison=allure.x;
 if(partie==1){
  vec2 angles=sens<0.?jambes.xy:jambes.zw;
  vec2 genou=vec2(.49,0.);
  vec2 pivot=hanche+plier(angles.x)*(genou-hanche);
  vec2 cheville=pivot+plier(angles.y)*vec2(-.38,0.);
  float pli=smoothstep(.422,.562,v.y);
  float botte=1.-smoothstep(.115,.18,v.y);
  vec2 haut=hanche+plier(angles.x)*(v.yz-hanche);
  vec2 bas=pivot+plier(angles.y)*(v.yz-genou);
  float bascule=sens<0.?geste.x:geste.y;
  vec2 pied=cheville+plier(bascule)*(v.yz-vec2(.11,0.));
  // La hauteur de la semelle est incluse dans la cible de cheville.
  float bassin=smoothstep(.84,.966,v.y);
  v.yz=mix(mix(mix(bas,haut,pli),pied,botte),v.yz,bassin);
  normale_os.yz=plier(mix(mix(angles.y,angles.x,pli),bascule,botte)*(1.-bassin))*normale_os.yz;
 }else{
  float bras=partie==2?1.:0.;
  if(partie==3)bras=smoothstep(.146,.204,abs(v.x))*(1.-smoothstep(1.33,1.43,v.y));
  if(bras>0.){
   vec2 coude=vec2(1.118,.009);
   float avant=(-.20-.59*siege-.13*allure.w-.16*geste.w+.27*sens*allure.y)*(1.-smoothstep(1.065,1.16,v.y));
   float epaule=sens*allure.y-.16*siege+.074+.16*geste.w;
   v.x-=sens*.076*siege*bras*(1.-smoothstep(.85,1.15,v.y));
   vec2 q=coude+plier(avant)*(v.yz-coude);
   vec2 axe=vec2(1.382,.003);
   v.yz=mix(v.yz,axe+plier(epaule)*(q-axe),bras);
   normale_os.yz=plier(bras*(epaule+avant))*normale_os.yz;
  }
  if(partie==4){
   float sac=siege*(1.-smoothstep(.88,1.18,v.y));
   v.x+=.152*sac;
   v.z-=.113*sac;
  }
  float torsion=geste.z*max(bras,smoothstep(.9,1.36,v.y));
  v.xz=plier(torsion)*v.xz;
  normale_os.xz=plier(torsion)*normale_os.xz;
  float angle=inclinaison*(bras>0.?1.-.75*siege:smoothstep(.93,1.19,v.y));
  v.yz=hanche+plier(angle)*(v.yz-hanche);
  normale_os.yz=plier(angle)*normale_os.yz;
 }
}

void vertex(){
 p=VERTEX;
 // Teinte et genre de la matière, portés par les sommets (docs/atelier/fusion).
 genre=int(round((1.-COLOR.a)*255.));
 teinte_sommet=COLOR.rgb;
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 teinte_sommet=pow(teinte_sommet,vec3(2.2));
 #endif
 if(couleur.a>0.){genre=2;teinte_sommet=couleur.rgb;}
 bool tete=chevelure && (genre&1)!=0;
 if(!chevelure && couleur.a==0.)articuler(VERTEX,NORMAL,articule?genre>>2:0);
 if(tete && p.z>.07){
  float h=p.y-.115;
  float zone=1.-smoothstep(.009,.021,abs(abs(p.x)-.034));
  VERTEX.y-=zone*regard*(h+.001)*(1.-smoothstep(.006,.016,abs(h)))*.90;
 }
 n=MODEL_NORMAL_MATRIX*NORMAL;
 vue=CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 local=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 bool peint=(genre&1)!=0;
 bool peau_main=(genre&2)!=0;
 bool tete=chevelure && peint;
 int partie=couleur.a>0.?5:(articule?genre>>2:0);
 vec3 N=normalize(n),V=normalize(vue);
 if(dot(V,N)<0.)N=-N;
 vec3 L=normalize(vec3(.79,.65,.56));
 float soleil=clamp(dot(N,L)*.82+.19,0.,1.);
 float ciel=clamp(dot(N,normalize(vec3(-.72,.59,.22))),0.,1.);
 float reflet=pow(max(0.,dot(N,normalize(V+L))),21.);
 float bord=pow(1.-max(0.,dot(N,V)),2.5)*smoothstep(-.25,.84,dot(N,normalize(vec3(-.76,.49,-.41))));
 vec3 lumiere=vec3(.51,.474,.501)+soleil*vec3(.71,.61,.475)+ciel*vec3(.205,.198,.236);
 float bureau=1.-smoothstep(-1.,.04,local.z);
 vec3 blond=vec3(1.,.75,.4)*max(0.,dot(N,normalize(vec3(-.72,.39,-.61))));
 lumiere=mix(lumiere,lumiere*vec3(.895,.818,.785)+blond*.295,bureau);
 vec3 c=teinte_sommet;
 if(peint)c*=texture(toile,UV).rgb;
 float k=1.;
 float eclat=.054;
 if(tete){
  vec3 mm=p*1000.;
  float y=381.-(mm.y-115.)/.525;
  float z=(mm.z-13.)/.525;
  float x=mm.x/.525;
  if(UV.x>1.){
   c=texture(toile,vec2(fract(UV.x),UV.y)).rgb;
   if(UV.x>2.)c*=vec3(.98,.95,.94);
  }else{
   float tx=258.+x*1.005-(z-155.)*.14;
   float ty=y;
   // Morceaux de la planche morceaux_arthur.png (docs/atelier/memoire/morceaux.py).
   vec3 face=texture(toile,(vec2(tx,ty)-vec2(96.,112.))/vec2(896.,608.)).rgb;
   float largeur=1.-.49*smoothstep(446.,611.,y);
   float cote=smoothstep(.047*largeur,.069*largeur,abs(p.x));
   float transition=max(cote,1.-smoothstep(.046,.089,p.z));
   vec2 proj=vec2(1320.+.63*(z-42.),295.+(y-257.)*.651);
   proj.x-=17.*exp(-pow(abs(y-378.)/52.,2.));
   vec3 flanc=texture(toile,(proj-vec2(528.,192.))/vec2(896.,608.)).rgb;
   float sombre=1.-.255*smoothstep(.015,.056,-p.x);
   vec3 peau_cote=vec3(.82,.598,.475);
   if(!OUTPUT_IS_SRGB)peau_cote=pow(peau_cote,vec3(1.65));
   vec3 carnation=mix(peau_cote,flanc,.77)*sombre;
   c=mix(face,carnation,transition);
   c=mix(c,vec3(.556,.348,.258)*sombre,smoothstep(576.,621.,y)*.8);
  }
  lumiere=mix(lumiere,vec3(1.02,1.,.98),.255);
  float relief=texture(fibre,p.xy*15.+p.z*6.).r;
  float grain=texture(fibre,p.xy*4.5+p.z*2.).r;
  float joue=1.-smoothstep(.007,.032,length(vec2(abs(p.x)-.042,p.y-.086)));
  float orbital=1.-smoothstep(.005,.022,length((vec2(abs(p.x)-.033,p.y-.116))*vec2(.72,1.15)));
  // Le duvet remonte vers les oreilles et suit la mâchoire.
  float joue_basse=p.y-.033*smoothstep(.024,.076,abs(p.x))+.005*sin(p.z*70.);
  float duvet=smoothstep(-.01,.018,p.y)*(1.-smoothstep(.022,.061,joue_basse));
  c*=mix(vec3(1.),vec3(1.067,.947,.912),joue);
  // Joues légèrement creusées et teinte de la peau exposée au soleil.
  float creux=1.-smoothstep(.002,.030,length(vec2((abs(p.x)-.05)*1.13,p.y-.068-.57*(abs(p.x)-.043))));
  float pommette=1.-smoothstep(.002,.015,length(vec2((abs(p.x)-.049)*.68,p.y-.093)));
  float ride=1.-smoothstep(.0008,.0035,abs(p.y-.103+.0018*sin(24.*p.x)));
  float tempe=smoothstep(.032,.043,abs(p.x))*(1.-smoothstep(.052,.065,abs(p.x)));
  if(UV.x<1.){
   c*=vec3(.982,.925,.884)*(1.-.126*creux+.054*pommette-.09*tempe*ride);
   float zone_soleil=(1.-smoothstep(.126,.175,p.y))*(1.-orbital)*smoothstep(.027,.095,p.y);
   float hale=clamp(.36+.145*joue+.105*pommette+.31*zone_soleil,0.,1.);
   float pores=texture(fibre,vec2(p.x+.43*p.z,p.y-.23*p.z)*32.).r;
   float taches=texture(fibre,vec2(p.x-.81*p.z,p.y+.17*p.z)*8.).r;
   c*=mix(vec3(1.),vec3(.97,.927,.895),hale);
   // Irrégularités du hâle en coordonnées locales, sans scintillement au loin.
   vec2 plan_peau=vec2(p.x-.62*p.z,p.y+.31*p.z);
   float precision_peau=1.-smoothstep(.00037,.0016,length(fwidth(plan_peau)));
   float variation=texture(fibre,plan_peau*2.3).r;
   float marques=smoothstep(.72,.89,variation)*smoothstep(.53,.75,taches);
   float sec=texture(fibre,plan_peau*10.7).g;
   c*=1.+hale*(.27*(taches-.73)+.24*(pores-.73)+.28*(variation-.69));
   c*=1.+precision_peau*(.31*(sec-.7)-.16*marques*hale);
   vec2 peau=vec2(p.x-.85*p.z,p.y+.09*p.z);
   vec2 cellule=peau*545.;
   vec2 ident=floor(cellule);
   float densite=fract(sin(dot(ident,vec2(12.35,38.57)))*1734.147);
   float poil=1.-smoothstep(.02,.29,length(fract(cellule)-vec2(.3+.38*densite,.5)));
   c*=1.-duvet*(.047+.51*poil*precision_peau*densite);
   c*=1.+.17*(grain-.69)*precision_peau;
  }
  c*=1.-.188*orbital;
  c*=1.+.21*(grain-.78)+(.205+.145*duvet)*(relief-.78);
  c*=1.-.028*duvet;
  // La bande centrale de l’atlas porte le fond des cheveux.
  if(UV.x>1. && UV.x<2.){
   float frontiere=smoothstep(.134,.208,p.y+.21*abs(p.x));
   float nuque=1.-smoothstep(-.031,.052,p.z);
   float flux=p.x+.005*sin(p.y*42.+p.x*38.)+.27*p.y+.36*p.z;
   float fibre_nuque=texture(fibre,vec2(flux*2.6,p.y*.6)).r;
   float vague=mix(p.y*127.+p.x*46.+2.9*sin(42.*p.z+13.*p.x),flux*164.,nuque);
   float trait=sin(9.*vague+.9*sin(6.*vague));
   float lissage=1.-smoothstep(.07,.31,fwidth(vague));
   c=mix(c,vec3(.24,.118,.06),.22)*(.68+.39*frontiere);
   vec3 blond_fonce=mix(vec3(.29,.169,.082),vec3(.505,.357,.238),smoothstep(.014,.248,p.y));
   if(!OUTPUT_IS_SRGB)blond_fonce=pow(blond_fonce,vec3(2.2));
   c=mix(c,blond_fonce,.13+.63*nuque);
   c*=1.+.112*sin(vague)+.16*trait*lissage+.072*sin(2.78*vague);
   c*=vec3(1.24,1.29,1.16)*(1.+nuque*.7*(fibre_nuque-.7));
   // Châtain clair passé au soleil, le même que les mèches : plus de masse orange.
   float clair=dot(c,vec3(.3,.59,.11));
   c=mix(c,clair*vec3(1.25,.965,.62),.68);
   lumiere=mix(lumiere,vec3(.95,.90,.84),.30)+.12*vec3(1.,.74,.51)*reflet;
  }
  k=.78+.22*smoothstep(-.015,.026,p.y);
  float front=smoothstep(.066,.099,p.z);
  k*=1.-.19*smoothstep(.154,.187,p.y)*front;
  vec2 iris=vec2(abs(p.x+.002)-.034,p.y-.115);
  float oeil=(1.-smoothstep(.002,.006,length(iris)))*front*(1.-regard);
  c=mix(c,c*vec3(.87,1.10,1.24),oeil);
  c+=vec3(.68,.65,.54)*(1.-smoothstep(.00035,.0011,length(iris)))*oeil;
  float menton=1.-smoothstep(.006,.041,p.y);
  float arcade=smoothstep(.106,.13,p.y)*(1.-smoothstep(.13,.15,p.y));
  float racine=smoothstep(.158,.191,p.y+.53*abs(p.x)-.27*p.x);
  float tempes=smoothstep(.054,.078,abs(p.x));
  if(UV.x<1.){
   k*=1.-.23*racine*front-.09*arcade*tempes;
   k*=1.-.10*menton;
   c+=vec3(.12,.22,.32)*oeil*.26;
  }
  eclat=.025+.17*oeil;
 }else if(chevelure){
  k=.8+.2*smoothstep(.148,.235,p.y);
  float meche=smoothstep(.065,.24,p.y);
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 c=c*vec3(.83,1.34,1.73)+vec3(.315,.274,.174)*(.44+.56*meche);
 #else
 c=c*vec3(.73,.96,1.14)+vec3(.512,.464,.33)*(.46+.53*meche);
 #endif
  lumiere*=mix(vec3(1.),vec3(.86,1.,1.18),bureau);
  float zone=1.-smoothstep(.128,.212,p.y+.35*abs(p.x));
  float tempe=smoothstep(.045,.081,abs(p.x));
  float direction=p.x*.48+p.y*.83+.009*sin(p.z*77.+p.y*40.);
  float fil=sin(direction*1670.+2.*sin(280.*direction));
  float sous=1.-smoothstep(.48,.91,UV2.x);
  k*=(1.-.18*zone-.06*tempe)*(1.-.17*sous);
  c*=vec3(1.23,1.26,1.13);
  c=mix(c,c*vec3(.87,.765,.66),zone);

  k*=1.+.126*fil*(1.-smoothstep(.00037,.0017,fwidth(p.y)));

  // Les mèches ajoutées portent leur longueur dans U, décalée de deux pour la nuque.
  if(UV.y>.95){
   float pointe=smoothstep(.01,.87,UV.x);
   k*=.62+.39*pointe;
   if(UV.x>1.5){
    float hauteur=smoothstep(.012,.257,p.y);
    vec3 fil_dore=mix(vec3(.275,.174,.097),vec3(.605,.437,.28),hauteur);
    if(!OUTPUT_IS_SRGB)fil_dore=pow(fil_dore,vec3(2.2));
    c=fil_dore*(.91+.13*fil);
    k=.88+.12*sin(3.14159*UV.x);
    lumiere=mix(lumiere,vec3(.98,.91,.82),.43);
   }
  }
  eclat=.019;
  // La lumière du sommet suit les mèches au lieu de blanchir la masse.
  float ondulation=sin(172.*direction+1.8*sin(90.*p.z+34.*p.x));
  k*=(.89+.107*smoothstep(.155,.225,p.y))*(1.+.075*ondulation);
  // Les mèches libres prennent la teinte de la masse, sans virer au noir dans l'ombre.
  float clair=dot(c,vec3(.3,.59,.11));
  vec3 chatain=vec3(.565,.395,.235)*(.52+.95*clair);
  if(!OUTPUT_IS_SRGB)chatain=pow(chatain,vec3(2.2));
  c=mix(c,chatain,.78);
  k=max(k,.70);
  lumiere=mix(lumiere,vec3(.95,.90,.84),.48);
 }else{
  vec2 uv=vec2(p.x+.58*p.z,p.y+.32*p.z);
  float lin=texture(fibre,uv*3.1).r;
  k=(.9+.20*lin)*(.68+.32*smoothstep(.04,1.06,local.y));
  if(peint){
   c=mix(c,vec3(.77,.513,.38),.8);
   // Ombre progressive de la mâchoire, relief du cou et retour du foulard.
   float gorge=smoothstep(1.481,1.544,p.y);
   float tendon=abs(abs(p.x)-.025-.27*(p.y-1.48));
   k*=(.94-.39*gorge)*(1.+.068*exp(-tendon*115.));
   k*=1.-.13*exp(-abs(p.y-1.484)*82.);
   c*=vec3(.99,.962,.946);
   k*=.79+.21*smoothstep(.0,.048,abs(p.x));
   k*=1.-.21*smoothstep(1.495,1.535,p.y)*smoothstep(.015,.056,p.z);
   k*=1.-.11*exp(-abs(p.y-1.482)*80.);
  }else{
   float souplesse=partie==3 ? .019 : .052;
   k*=.97+souplesse*sin(34.*p.y+21.*p.z+sin(64.*p.x));
   k*=1.-.24*(1.-smoothstep(.002,.021,abs(p.x)))*(1.-smoothstep(1.18,1.3,local.y));
   k*=1.-.23*(1.-smoothstep(.0,.046,abs(p.y-1.482)))*(1.-smoothstep(.02,.083,abs(p.x)));
   float plastron=1.-smoothstep(.02,.07,abs(p.x));
   k*=1.-plastron*.32*(1.-smoothstep(.0,.075,abs(local.y-1.445)));
   k*=1.-.31*(1.-smoothstep(.002,.047,abs(abs(p.x)-.17)))*(1.-smoothstep(1.27,1.4,local.y))*smoothstep(.83,1.18,local.y);
  }
  if(c.r>.6 && c.g<.62)k*=.9;
  if(c.r>.65 && c.g>.62)k*=.90;
 }
 float ao=partie==5 ? .96-.15*smoothstep(1.05,1.15,p.y) : clamp(UV2.x,.32,1.);
 if(peau_main){
  vec2 grain=vec2(p.x+.68*p.z,p.y-.42*p.z);
  float detail=texture(fibre,grain*11.).r;
  c*=vec3(.986,.95,.92)*(.91+.17*detail);
  k*=.92+.08*soleil;
  eclat=.043;
 }
 if(chevelure)ao=mix(ao,1.,.34);
 if(tete)ao=mix(ao,1.,.32);
 if(!tete && !chevelure && !peau_main){
  vec2 lin=vec2(p.x+.41*p.z,p.y+.13*p.z);
  float trame=texture(fibre,lin*1.6).r;
  k*=(partie==3 ? .93+.14*trame : .82+.31*trame);
  if(c.r>.61 && c.g>.59){
   if(partie==3){
    float tension=sin(133.*lin.x+8.*sin(17.*lin.y)+2.*sin(51.*lin.x));
    k*=.946+.022*tension+.016*sin(390.*lin.x+27.*lin.y);
   }
   float fil=sin(lin.x*1850.)*sin(lin.y*1550.);
   k*=.96+.047*fil*(1.-smoothstep(.00035,.002,fwidth(lin.y)));
  }
 }
 ALBEDO=c*k*lumiere*mix(vec3(ao),vec3(ao*ao,ao*ao*.91,ao),.24)+vec3(1.,.78,.52)*(eclat*reflet+bord*(chevelure?.118:.28));

#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 // Comprimer les reflets du blond sur les mèches et leur fond peint.
 if(chevelure || (tete && UV.x>1. && UV.x<2.)){
  float sommet=smoothstep(.125,.212,p.y);
  float valeur=dot(ALBEDO,vec3(.28,.59,.13));
  float haut=max(0.,valeur-.16);
  ALBEDO*=mix(vec3(1.),vec3(.89,.93,1.),sommet)/(1.+1.55*haut);
 }
 ALBEDO*=mix(.91,.674,smoothstep(.0,.8,local.z));
 ROUGHNESS=.78;
 SPECULAR=.13;
 EMISSION=ALBEDO*.18;
#endif
}
