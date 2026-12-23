shader_type spatial;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
#else
render_mode cull_disabled,unshaded;
#endif
uniform sampler2D fibre : repeat_enable,filter_linear_mipmap;
uniform bool vert;
varying vec3 p;
varying vec3 n;
varying float variation;
varying flat float baie;
varying flat float rang;
void vertex(){
 p=VERTEX;
 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 variation=fract(MODEL_MATRIX[3].x*.471);
 baie=round((abs(MODEL_MATRIX[3].x)-1.55)/2.35);
 rang=0.;
 if(round(COLOR.r*8.)==3.){
  // Le haut et le bas des lames inclinées se recouvrent de face.
  // Le décalage en profondeur distingue leurs 17 rangs au pas de 50 mm.
  rang=round((p.y+.105-sign(p.z+.488)*.028)/.05);
  bool manque=vert?(baie==1. && p.x>.0 && rang==5.):(baie==2. && p.x<.0 && rang==12.);
  if(manque)VERTEX=vec3(0.,0.,-.462);
 }
}
void fragment(){
 float k=round(COLOR.r*8.);
 vec3 norm=normalize(n);
 vec3 peinture=vert?vec3(.23,.345,.294):vec3(.49,.244,.128);
 if(vert && baie==2.)peinture=vec3(.223,.282,.286);
 if(!vert && baie==0.)peinture=vec3(.42,.339,.214);
 vec3 bois=vec3(.42,.254,.15);
 float jour=max(0.,dot(norm,normalize(vec3(-.86,.55,-.32))));
 // Suivre le fil des montants, traverses, lames et panneaux de 102 mm.
 float x=abs(p.x);
 float panneau=round((x-.341)/.102);
 float lame=rang;
 bool montant=k==2. && abs(x-.341)>.263 && x<.75 && abs(p.y)<.816;
 bool basBois=k==1. && x<.61 && p.y<-.26 && p.y>-.66;
 bool vertical=montant || basBois || (k==1. && x>.67 && abs(p.y)<.80);
 vec2 uv=vertical?p.yx:p.xy;
 float id=k==3.?lame:(basBois?panneau:(vertical?step(.34,x):sign(p.y)));
 float lot=fract(variation*7.37+id*.61803+sign(p.x)*.176);
 float pli=k==3.?p.y+.105-.05*lame:0.;
 float rive=basBois?abs(x-.341-.102*panneau):0.;
 uv+=vec2(lot*.31,lot)+p.z*vec2(.12,.24);
 float grain=texture(fibre,uv*vec2(.48,2.2)+variation).r;
 float tache=texture(fibre,p.xy*vec2(.39,.37)+variation+vec2(.04*grain,.012*sin(27.*p.x)+.035*grain)).r;
 float eclat=texture(fibre,uv*vec2(1.8,4.7)).r;
 float roc=texture(fibre,vec2(uv.y+.077*grain,uv.x+.065*tache+.11*grain+.12*uv.y)*.91).r;
 float veine=sin(386.*uv.y+6.*grain+.4*sin(28.*uv.x));
 float pres=1.-smoothstep(.003,.013,fwidth(p.y)+fwidth(p.x));
 float metal=0.;
 vec3 c=bois;
 if(k==0.)c=vec3(.093,.06,.05);
 if(k==2.||k==3.){
  float age=fract(variation*3.59+.17);
  float bas=1.-smoothstep(-.85,-.27,p.y+.36*(tache-.82));
  float bord=k==3.?smoothstep(.012,.027,abs(pli)):1.-abs(norm.z);
  float touche=1.-smoothstep(.04,.23,length(vec2(x,p.y+.17)));
  vec3 delave=vert?vec3(.49,.535,.435):vec3(.64,.44,.29);
  if(vert && baie==2.)delave=vec3(.431,.473,.467);
  if(!vert && baie==0.)delave=vec3(.64,.535,.355);
  float soleil=clamp(.21+.39*age+.25*lot+.19*bas+1.25*(tache-.86),0.,.84);
  vec3 fond=mix(peinture,delave,soleil);
  float defaut=.52*(.86-grain)+.31*(.86-eclat)+.23*(.86-tache);
  float joint=1.-smoothstep(.002,.024,min(abs(x-.078),abs(x-.605)));
  float pied=1.-smoothstep(.002,.026,abs(p.y+.71));
  float use=smoothstep(.043,.079,defaut+.27*(.86-roc)+.037*bord+.018*bas+.041*touche+.018*age+.027*joint+.032*pied);
  vec3 nu=mix(vec3(.37,.206,.106),vec3(.75,.58,.37),smoothstep(.72,.94,grain));
  c=mix(fond,nu,use*pres);
  c*=.91+.16*lot-.13*bas;
  if(k==3.)c*=.71+.36*smoothstep(-.024,.016,-pli);
 }
 if(basBois){
  c*=.84+.32*lot;
  c*=1.-.37*smoothstep(.041,.051,rive);
  float poussiere=smoothstep(.025,.205,-p.y-.46+.85*(.86-tache)+.38*(.86-roc));
  c=mix(c,vec3(.64,.51,.39),.31*poussiere*pres);
  c*=.91+.12*smoothstep(.71,.90,grain);
  c*=.76+.24*smoothstep(-.66,-.62,p.y)*smoothstep(.26,.30,-p.y);
 }
 if(k==4.||k==5.){
  metal=1.;
  c=k==4.?vec3(.13,.095,.069):vec3(.69,.48,.235);
 }
 if(k==6.)c=vec3(.76,.61,.42);
 if(k==7.)c=vec3(.16,.107,.071);
 c*=clamp(.98+.6*(grain-.72)+.37*(tache-.65)+.051*veine,.4,1.3);
 c*=.68+.41*jour+.18*norm.y;
 c*=1.-.29*smoothstep(.57,.82,p.y)*(1.-step(.834,p.y));
 c*=1.-.31*exp(-abs(p.y+1.08)*9.);
 c+=vec3(.095,.061,.027)*smoothstep(.76,.985,norm.y);
 if(!OUTPUT_IS_SRGB)c=pow(max(c,vec3(.001)),vec3(2.12));
 ALBEDO=c;
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 EMISSION=c*.19;
 ROUGHNESS=mix(.81,.33,metal);
 SPECULAR=mix(.14,.38,metal);
 #endif
}
