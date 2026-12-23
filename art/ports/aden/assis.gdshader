shader_type spatial;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
#else
render_mode unshaded, cull_disabled;
#endif
#include "res://art/bibliotheque/personnages/souple.gdshaderinc"
uniform sampler2D motif : source_color, hint_default_white, filter_linear_mipmap_anisotropic;
varying flat int genre;
varying flat vec3 teinte_sommet;
uniform bool peint = false;
varying vec3 jour;
varying vec3 nor;
varying vec3 angle_vue;
uniform sampler2D fibre : repeat_enable, filter_linear_mipmap;
uniform float poignet = 0.;
uniform bool articule = false;
uniform bool trame = false;
varying vec2 grain;
uniform float yeux = 0.;
uniform bool meches = false;
uniform bool habit = false;
uniform vec4 expression = vec4(0.);
uniform bool boucles=false;
uniform bool cheveux = false;
varying vec3 local;
varying float reflet;

uniform vec2 geste = vec2(0.);
uniform bool quai=false;
uniform vec2 paume=vec2(0.);
uniform vec2 pupille=vec2(0.);
uniform bool said=false;
uniform bool turban=false;
uniform vec3 trait_plume=vec3(0.);
uniform bool marchand = false;
mat2 rotation(float a) { return mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a))); }
void vertex() {
 assouplir(VERTEX,NORMAL,BONE_INDICES,BONE_WEIGHTS);
 // Teinte et genre de la matière, portés par les sommets (docs/atelier/fusion).
 genre=int(round((1.-COLOR.a)*255.));
 teinte_sommet=COLOR.rgb;
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 teinte_sommet=pow(teinte_sommet,vec3(2.2));
 #endif
 bool peau_main=(genre&1)!=0;
 bool porte_plume=(genre&16)!=0;
	local = VERTEX;
 if(quai && habit){
  float t=smoothstep(.0,.11,local.y);
  VERTEX.x-=.024*t;
  VERTEX.z-=t*(.049+.099*local.x);
  VERTEX.y=max(VERTEX.y,-.277);
  VERTEX.x*=.93;
 }
 if(trame && (said || !peau_main) && poignet<.01 && abs(local.x)>.17 && local.y>1.17 && local.z>-.03){
   float raccord=smoothstep(1.17,1.396,local.y)*smoothstep(.17,.232,abs(local.x));
   VERTEX.x-=sign(local.x)*raccord*.026;
   VERTEX.y+=raccord*(.014-.24*(abs(local.x)-.232));
   float coude=exp(-abs(local.y-1.235)*20.);
   VERTEX.z+=.007*coude*sin(113.*local.y+29.*local.x);
 }
	if (trame && !articule && UV.x>1.5) {
		// Champ de flexion stocké sur les anneaux de la manche par Blender.
		float poids=clamp(UV.y,0.,1.);
		vec3 coude=vec3(-.31,1.163,.118);
		vec3 bras=VERTEX-coude;
		mat2 leve=rotation(-geste.x*poids);
		mat2 ouvre=rotation(geste.y*poids);
		bras.yz=leve*bras.yz;
		bras.xz=ouvre*bras.xz;
		NORMAL.yz=leve*NORMAL.yz;
		NORMAL.xz=ouvre*NORMAL.xz;
		VERTEX=coude+bras;
	} else if (trame && poignet>.1) {
		// Rotation relative à la manchette, plume et doigts de Bardey solidaires.
		float port=clamp(geste.x,0.,1.);
		float souplesse=smoothstep(.246,.309,local.z);
		if(porte_plume){
			// Pivot commun dans la commissure, pulpes et hampe solidaires.
			vec3 p=local+vec3(-.31,.163,.118);
			vec3 axe=normalize(vec3(-.29,.68,-.68));
			vec3 centre=vec3(-.111,.10372,.681)+axe*.092;
			vec3 origine=-axe*.092;
			vec3 fin=origine+trait_plume;
			vec3 v=cross(normalize(origine),normalize(fin));
			vec3 q=p-centre;
			float gain=peau_main ? 1.-smoothstep(.019,.052,length(p-vec3(-.119,.122,.663))) : smoothstep(.50,.55,p.z);
			vec3 rot=q+cross(v,q)+cross(v,cross(v,q))/(1.+dot(normalize(origine),normalize(fin)));
			VERTEX+=gain*(rot-q+(length(fin)-.092)*normalize(fin));
		}
		vec3 main=VERTEX-vec3(.09,-.03,.278);
		if (marchand) {
			// Les quatre doigts conservent leurs longueurs et deux axes de flexion.
			int d=clamp(int(round(UV.y*5.)),0,4);
			if(peau_main && d>0){
				int k=d-1;
				float depart=(k==0 ? .462 : (k==1 ? .465 : (k==2 ? .456 : .446)))-.118;
				float taille=(k==0 ? .078 : (k==1 ? .087 : (k==2 ? .08 : .063)));
				float t=(local.z-depart)/taille;
				float curl=paume.y*(k==0 ? .21 : (k==1 ? .41 : (k==2 ? .69 : .97)));
				vec2 p1=vec2(-.044-.0017*float(k),depart);
				vec2 p2=p1+vec2(-.003,taille*.435);
				float poids=smoothstep(-.05,.27,t);
				mat2 a=rotation((curl*.52-.19*paume.x)*poids);
				mat2 b=rotation(curl*.94*smoothstep(.35,.52,t));
				VERTEX.yz=p1+a*(p2-p1+b*(VERTEX.yz-p2));
				NORMAL.yz=a*b*NORMAL.yz;
				VERTEX.x+=.004*(1.5-float(k))*poids*port;
			}else if(peau_main){
				float ecart=smoothstep(.175,.209,local.x);
				VERTEX.x-=.004*paume.x*ecart;
				VERTEX.y-=.016*paume.y*ecart;
				VERTEX.z+=.003*paume.x*ecart;
			}
			// Pronation du poignet autour de l'axe de l'avant-bras.
			main=VERTEX-vec3(.09,-.03,.278);
			vec3 axe=normalize(vec3(.402,-.142,1.));
			float a=paume.x*smoothstep(.0,.11,port)*smoothstep(.209,.334,local.z);
			main=main*cos(a)+cross(axe,main)*sin(a)+axe*dot(axe,main)*(1.-cos(a));
			NORMAL=NORMAL*cos(a)+cross(axe,NORMAL)*sin(a)+axe*dot(axe,NORMAL)*(1.-cos(a));
		}
		mat2 flexion=rotation(souplesse*port*(marchand ? .21 : .13));
		main.yz=flexion*main.yz;
		NORMAL.yz=flexion*NORMAL.yz;
		if(!marchand){
			mat2 torsion=rotation(-souplesse*port*.11);
			main.xy=torsion*main.xy;
			NORMAL.xy=torsion*NORMAL.xy;
		}
		VERTEX=main+vec3(.09,-.03,.278);
	}
	if(said && (yeux>0. || meches)){
		float face=smoothstep(.043,.079,local.z);
		float x=abs(local.x);
		float y=local.y-.29295;
		float joie=max(0.,expression.x);
		float coin=1.-smoothstep(.004,.024,length(vec2(x-.025,y+.0583)));
		float malaire=1.-smoothstep(.003,.031,length(vec2(x-.036,y+.021)));
		float machoire=(1.-smoothstep(-.069,-.051,y))*(1.-smoothstep(.024,.068,x));
		VERTEX.y+=face*(.0047*joie*malaire+.0022*expression.x*coin*(1.+.32*sign(local.x))-.0037*expression.y*machoire);
		VERTEX.z+=.0025*face*joie*malaire;
		VERTEX.x+=sign(local.x)*.0029*face*joie*coin;
		VERTEX.y+=.0024*face*(1.-smoothstep(.007,.03,abs(x-.017)))*expression.z*(1.-smoothstep(.004,.017,abs(y-.015)));
	}
	if(!said && (meches || yeux>0.) && local.z>.05){
		float x=abs(local.x);
		float y=local.y-.319725;
		float face=smoothstep(.05,.085,local.z);
		float joue=1.-smoothstep(.006,.032,length(vec2(x-.036,y+.032)));
		float coin=(1.-smoothstep(.004,.024,abs(x-.025)))*(1.-smoothstep(.003,.027,abs(y+.064)));
		VERTEX.y+=face*(.0042*max(0.,expression.x)*joue+.0018*expression.x*coin*(1.+.38*sign(local.x)));
		float sourire_b=max(0.,expression.x);
  float milieu=1.-smoothstep(.0,.017,x);
  VERTEX.y+=face*sourire_b*(.00055*coin-.00025*milieu*(1.-smoothstep(.008,.025,abs(y+.064))));
  if(meches) VERTEX.y+=face*.0031*expression.x*coin;
		float paup=(1.-smoothstep(.008,.017,abs(x-.031)))*face;
		float bas=1.-smoothstep(.002,.012,abs(y+.006));
		VERTEX.y+=paup*bas*.0021*max(0.,expression.x);
		float arcade=(1.-smoothstep(.005,.015,abs(y-.015)))*paup;
		VERTEX.y+=arcade*(.0022*expression.z*(.5-sign(local.x))+.0015*max(0.,-expression.x)*sign(x-.033));
		VERTEX.x+=sign(local.x)*.002*coin*expression.x*face;
		VERTEX.y-=face*.0039*expression.y*(1.-smoothstep(-.075,-.061,y));
		VERTEX.z+=.002*face*joue*max(0.,expression.x);
	}
	if (yeux > 0. && local.z > .04) {
		float x = abs(local.x);
		float y = local.y-yeux;
		float face = smoothstep(.04,.073,local.z);
		float paupiere = 1.-smoothstep(.009,.021,abs(x-.031));
		float cil = y + .0013 + .08*(x-.031);
		float clos = paupiere*expression.w*(1.-smoothstep(.005,.016,abs(cil)));
		VERTEX.y -= face*clos*(cil+.0018)*.9;
		VERTEX.z += face*clos*.0012;
		float sourcil = 1.-smoothstep(.002,.016,abs(y-.014));
		VERTEX.y += face*sourcil*(1.-smoothstep(.012,.029,abs(x-.03)))*expression.z*(.0038+.0016*sign(local.x));
		float bouche = y+(yeux>.31 ? .0651 : .0583);
		float joue = 1.-smoothstep(.0,.036,length(vec2(x-.028,bouche)));
		float levre = (1.-smoothstep(.016,.033,x))*(1.-smoothstep(.01,.058,abs(bouche)));
		VERTEX.y += face*(joue*expression.x*.0058 - .0058*expression.y*levre*(1.-smoothstep(-.006,.002,bouche)));
		VERTEX.x += face*joue*expression.x*.0018*sign(local.x);
		VERTEX.z += face*joue*expression.x*.0017;
	}

	grain = vec2(VERTEX.x + VERTEX.z * .68, VERTEX.y + VERTEX.z * .57) * vec2(1.7, 2.8);
	vec3 n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	float soleil = max(0., dot(n, normalize(vec3(.86,.62,.37))));
	float ciel = max(0., dot(n, normalize(vec3(-.47,.81,.26))));
	float contre = max(0., dot(n, normalize(vec3(-.2,.25,-.97))));
	vec3 lumiere = vec3(.405,.354,.341) + vec3(.82,.655,.46)*soleil
		+ vec3(.29,.30,.34)*ciel + vec3(.44,.26,.13)*contre;
	vec3 vue = normalize(CAMERA_POSITION_WORLD - (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz);
	reflet = pow(1.-clamp(dot(n,vue),0.,1.),3.)*max(0.,dot(n,normalize(vec3(.92,.44,-.15))));
	nor=n;angle_vue=vue;
 float hauteur = (MODEL_MATRIX * vec4(VERTEX, 1.)).y;
	jour = mix(lumiere, vec3(1.05,.99,.92), peint ? .285 : .0)
		* (.56 + .44*smoothstep(.86,1.26,hauteur));
}

void fragment() {
 bool peau_main=(genre&1)!=0,or_fin=(genre&2)!=0,ongle=(genre&4)!=0,acier=(genre&8)!=0;
	ALBEDO = teinte_sommet * jour;
	if (peint) {
		ALBEDO *= texture(motif, UV).rgb;
		if (habit) {
			float ombre = exp(-40.*abs(local.x)-20.*abs(local.y-.173));
			ALBEDO *= 1.-.39*ombre;
		}
		if (yeux > 0. && local.z > .052) {
			float bouche = local.y-yeux+(yeux>.31 ? .0651 : .0583);
			float ouverture = (1.-smoothstep(.001,.0035,abs(bouche+.001)))*(1.-smoothstep(.011,.026,abs(local.x)));
			ALBEDO *= 1. - ouverture*expression.y*.72;
			vec2 ecart = vec2(abs(local.x-.001)-.0308,local.y-yeux-.0006);
		}
	}
	if (yeux>0.){
    vec3 n=normalize(nor);
    vec3 h=normalize(normalize(angle_vue)+normalize(vec3(.86,.62,.37)));
    float eclat=pow(max(0.,dot(n,h)),28.);
    vec2 joue=vec2(abs(local.x)-.038,local.y-yeux+.027);
    float pommette=(1.-smoothstep(.008,.028,length(joue)))*smoothstep(.05,.085,local.z);
    ALBEDO*=1.+.20*(texture(fibre,grain*3.1).r-.8);
    ALBEDO*=mix(vec3(1.),vec3(1.1,.95,.93),pommette);
    ALBEDO+=vec3(.060,.041,.021)*eclat;
    ALBEDO*=1.-.15*exp(-abs(local.y-yeux-.024)*63.);
   }
   if(trame && (said || !peau_main) && poignet<.01 && abs(local.x)>.17 && local.y>1.10 && local.z>-.03){
    float pince=abs(local.x)-.245+.13*(local.y-1.31);
    float couture=exp(-abs(pince)*290.)*smoothstep(1.21,1.35,local.y);
    float fronce=sin(95.*local.y+19.*abs(local.x)+2.5*sin(33.*local.z));
    ALBEDO*=1.-.25*couture-.11*exp(-abs(local.y-1.222)*14.)*(1.+fronce);
   }
   if(trame && (said || !peau_main) && poignet<.01 && local.y>1.113 && abs(local.x)>.17 && local.z>-.03){
    float angle=atan(local.z-.078,abs(local.x)-.256);
    float plis=sin(59.*local.y+1.9*sin(angle)+.8*sin(5.*angle));
    float revers=exp(-abs(local.y-1.255)*12.);
    float ombre=exp(-abs(abs(local.x)-.183)*42.)*smoothstep(.07,.18,local.z);
    ALBEDO*=1.+.089*plis*revers-.32*ombre;
    ALBEDO*=1.-.21*smoothstep(1.33,1.468,local.y);
   }
   if(yeux>0.){
    vec2 delta=vec2(abs(local.x)-.031,local.y-yeux);
    float iris=(1.-smoothstep(.003,.006,length(delta)))*(1.-expression.w)*smoothstep(.06,.08,local.z);
    float racine=smoothstep(.021,.049,local.y-yeux+.19*abs(local.x));
    ALBEDO*=1.-.23*racine;
   }
   if(habit || (trame && (said || !peau_main))){
    float lin=texture(fibre,grain*1.6).r;
    float fil=sin(1610.*local.x)*cos(1390.*local.y);
    ALBEDO*=1.+.27*(lin-.8)+.059*fil*(1.-smoothstep(.00037,.0014,fwidth(local.y)));
    ALBEDO+=vec3(.141,.081,.036)*reflet;
   }
   if (meches) {
		ALBEDO = teinte_sommet * mix(vec3(1.),jour,.23);
	} else {
		ALBEDO += vec3(.155,.089,.045)*reflet;
	}
	if (cheveux) {
		float m = UV.y + .016*sin(UV.x*38.+4.*UV.y) + .005*sin(77.*UV.x + 27.*UV.y);
		float fil = (.098*sin(860.*m)+.08*sin(519.*m+3.*sin(18.*UV.x)))*(1.-smoothstep(.001,.006,fwidth(m)));
		ALBEDO *= 1.+fil;
	}
	if (trame) { ALBEDO *= mix((!said && peau_main && poignet>.1) ? .975 : .45,1.,smoothstep(.20,1.,UV.x>1.5 ? UV.x-2. : UV.x)) * clamp(1. + ((!said && peau_main) ? .13 : .85) * (texture(fibre, grain).r - .85), .63, 1.16); }

if(!said && !quai){
  vec3 n=normalize(nor);
  float eclat_b=pow(max(0.,dot(n,normalize(normalize(angle_vue)+normalize(vec3(.79,.52,.36))))),38.);
  float grain_b=texture(fibre,grain*3.3).r-.76;
  if(yeux>0.){
   vec2 orbite=vec2(abs(local.x)-.031,local.y-yeux-.0002);
   float face=smoothstep(.05,.085,local.z);
   float regard=face*(1.-expression.w)*(1.-smoothstep(.72,1.05,length(orbite/vec2(.014,.005))));
   float rire=max(0.,expression.x);
   float coin=abs(local.x)-.048;
   float ombre=local.y-yeux+.005+.29*coin;
   float rides=exp(-abs(ombre)*1290.)+.65*exp(-abs(ombre+.004+.19*coin)*1200.);
   ALBEDO*=1.-.33*rire*face*rides*(1.-smoothstep(.001,.015,abs(coin)));
   float pli=abs(local.x)-.023+.48*(local.y-yeux+.047);
   ALBEDO*=1.-.25*face*rire*exp(-abs(pli)*570.)*(1.-smoothstep(.004,.019,abs(local.y-yeux+.047)));
   orbite-=vec2(pupille.x*sign(local.x),pupille.y);
   float rayon=length(orbite);
   float oeil=1.-smoothstep(.0041,.0058,rayon);
   vec3 miel=mix(vec3(.071,.059,.042),vec3(.235,.226,.173),1.-smoothstep(-.004,.005,orbite.y));
   miel=mix(vec3(.033,.023,.02),miel,smoothstep(.0016,.0027,rayon));
   #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
   miel=pow(miel,vec3(2.2));
   ALBEDO=mix(ALBEDO,ALBEDO*vec3(1.12,1.16,1.27)+.013,regard);
   #else
   ALBEDO=mix(ALBEDO,ALBEDO*vec3(1.03,1.075,1.08)+.028,regard);
   #endif
   ALBEDO=mix(ALBEDO,miel,regard*oeil*.94);
   ALBEDO+=vec3(.38,.35,.29)*regard*(1.-smoothstep(.00035,.00116,length(orbite-vec2(.0013*sign(local.x),.0014))));
   ALBEDO*=vec3(1.05,1.035,1.01)*(1.+.13*grain_b);
   ALBEDO+=vec3(.071,.061,.055)*eclat_b;
   float pli_nez=face*(1.-smoothstep(.004,.028,abs(local.y-yeux-.013)))*(1.-smoothstep(.004,.02,abs(local.x)));
   ALBEDO+=vec3(.078,.049,.036)*pli_nez*rire;
   float bouche_b=abs(local.y-yeux+.066-.005*rire*smoothstep(.008,.026,abs(local.x)));
   ALBEDO*=1.-.33*face*exp(-bouche_b*910.)*(1.-smoothstep(.017,.026,abs(local.x)));
   float front=face*(1.-smoothstep(.017,.044,abs(local.x)));
   float ride=abs(local.y-yeux-.034+6.*local.x*local.x+.001*sin(local.x*243.));
   ALBEDO*=1.-front*max(0.,expression.z)*.36*exp(-ride*1010.);
  }
  if(peau_main){
   vec3 mm=(poignet>.1 ? vec3(.31-local.x,local.y+.163,local.z-.018) : vec3(local.x,local.y-1.,local.z))*1000.;
   vec2 p=mm.xz;
   vec2 uvp=vec2(p.x+.41*mm.y,p.y-.58*mm.y);
   float grain1=texture(fibre,uvp*.0131).r-.77;
   float grain2=texture(fibre,vec2(uvp.x-uvp.y,uvp.y+uvp.x)*.0032).r-.77;
   float zone=smoothstep(385.,431.,p.y);
   float bout=smoothstep(480.,532.,p.y);
   float jour_b=pow(max(0.,dot(n,normalize(vec3(.47,.86,.27)))),3.);
   float fin=1.-smoothstep(.24,1.1,fwidth(p.y));
   float tache=sin(dot(mm,vec3(.23,.18,.39)))*sin(dot(mm,vec3(.35,.48,-.42)));
   if(ongle){
    ALBEDO*=vec3(1.09,1.06,1.04)*(1.+.11*grain1);
    ALBEDO+=vec3(.20,.15,.12)*eclat_b;
   }else{
    ALBEDO*=vec3(1.059,.971,.947)*(1.+.5*grain1+.25*grain2+.035*tache);
    ALBEDO+=vec3(.105,.068,.041)*eclat_b+.033*jour_b;
    ALBEDO*=mix(vec3(1.),vec3(1.11,.947,.906),bout);
    float plis=0.;
    float rouge=0.;
    for(int k=0;k<5;k++){
     vec2 a;vec2 b;vec2 c;
     if(poignet>.1){
      a=k==0?vec2(156.,480.):k==1?vec2(171.,491.):k==2?vec2(187.,494.):k==3?vec2(201.,495.):vec2(155.,446.);
      b=k==0?vec2(148.,505.):k==1?vec2(158.,522.):k==2?vec2(179.,521.):k==3?vec2(196.,514.):vec2(131.,472.);
      c=k==0?vec2(135.,527.):k==1?vec2(144.,527.):k==2?vec2(162.,518.):k==3?vec2(184.,516.):vec2(103.,504.);
     }else{
      a=k==0?vec2(156.,464.):k==1?vec2(177.,469.):k==2?vec2(199.,463.):k==3?vec2(220.,452.):vec2(145.,445.);
      b=k==0?vec2(139.,495.):k==1?vec2(161.,503.):k==2?vec2(186.,494.):k==3?vec2(211.,476.):vec2(127.,459.);
      c=k==0?vec2(128.,515.):k==1?vec2(151.,526.):k==2?vec2(177.,515.):k==3?vec2(205.,491.):vec2(111.,475.);
     }
     vec2 axe=normalize(c-a);
     float travers=dot(p-b,vec2(-axe.y,axe.x));
     float d=dot(p-b,axe)+.047*travers*travers+.27*sin(p.x*1.33);
     float e=dot(p-c,axe)+.031*travers*travers;
     float f=dot(p-a,axe)+.03*travers*travers;
     float masque=1.-smoothstep(3.,9.,abs(travers));
     plis+=masque*(exp(-abs(d)*1.61)+.52*exp(-abs(d-2.1)*2.)+.67*exp(-abs(e)*1.6)+.5*exp(-abs(f)*1.22));
     rouge+=masque*(exp(-abs(d)*.18)+.78*exp(-abs(f)*.14));
    }
    ALBEDO*=1.-min(.46,plis*.24)*(.4+.6*fin);
    ALBEDO*=mix(vec3(1.),vec3(1.08,.91,.88),min(1.,rouge)*zone);
    float s=p.x+.44*(p.y-448.)+.9*sin(p.y*.14);
    float tendon=sin(.303*s)*.072+sin(.606*s+.8)*.04;
    float grain_fin=fract(52.982*fract(dot(floor(uvp*3.6),vec2(.06711,.005837))));
    ALBEDO*=1.+.129*(grain_fin-.5)*fin;
    ALBEDO*=1.+tendon*smoothstep(388.,424.,p.y)*(1.-smoothstep(437.,465.,p.y));
   }
  }
  if(peau_main && poignet>.1){ALBEDO*=vec3(.988,1.05,1.09); if(ongle)ALBEDO=mix(ALBEDO,vec3(.79,.48,.36)*jour,.42);}
  if(acier)ALBEDO=vec3(.24,.24,.25)+vec3(.26,.285,.32)*jour+vec3(.62,.67,.73)*(.35*reflet+eclat_b);
  if(or_fin)ALBEDO+=vec3(.65,.39,.146)*eclat_b+.13*reflet;
  if(habit || (trame && !peau_main && !or_fin)){
   ALBEDO*=vec3(1.12,1.115,1.09)*(1.+.27*grain_b);
  }
  if(cheveux || meches)ALBEDO+=vec3(.19,.109,.047)*reflet;
  if(cheveux){
   // La mèche de devant passe en biais sur la jonction des deux projections.
   float x=local.x;
   float t=local.y-.397-.006*sin(91.*x+.45)+.0018*sin(180.*x+.5);
   float epaisseur=1.-smoothstep(.00024,.0011,fwidth(t));
   float ligne=t*1720.+1.7*sin(135.*x+51.*t)+.4*sin(391.*x-100.*t);
   float fibres=.13*sin(ligne)+.085*sin(ligne*2.39)+.051*sin(4.6*ligne);
   float ton=.84+.165*sin(378.*t+.85*sin(163.*x))+.17*sin(645.*t)+fibres*epaisseur;
   float front=smoothstep(.04,.081,local.z)*(1.-smoothstep(.017,.046,abs(x)))*(1.-smoothstep(.01,.033,abs(local.y-.395)));
   vec3 base=vec3(.317,.178,.098)*(.73+.38*smoothstep(-.012,.013,t))*(ton+.26*grain_b);
   #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
   base=pow(max(base,vec3(.001)),vec3(2.2));
   #endif
   ALBEDO=mix(ALBEDO,base,.88*front);
   float tempe=smoothstep(.059,.09,abs(x))*smoothstep(.27,.355,local.y);
   ALBEDO*=1.+tempe*(fibres*epaisseur+.21*grain_b);
  }
  if(boucles){
   float m=UV.y+.032*sin(11.*UV.x)+.022*sin(17.*UV.x+6.*UV.y);
   float fil=(.19*cos(80.*m)+.08*sin(159.*m))*(1.-smoothstep(.009,.058,fwidth(m)));
   float ruban=smoothstep(.0,.32,UV.x)*(1.-smoothstep(.7,1.,UV.x));
   ALBEDO*=.77+.25*ruban+fil+.4*grain_b;
   ALBEDO+=vec3(.20,.109,.04)*reflet+vec3(.115,.083,.05)*eclat_b;
  }
 }
if(said){
  float lin=texture(fibre,grain*3.8).r;
  vec3 n=normalize(nor);
  vec3 v=normalize(angle_vue);
  vec3 h=normalize(v+normalize(vec3(.79,.52,.36)));
  float reflet_fin=pow(max(0.,dot(n,h)),41.);
  float liseret=pow(1.-clamp(abs(dot(n,v)),0.,1.),3.);
  if(yeux>0.){
   vec2 orbite=vec2(abs(local.x)-.031,local.y-yeux);
   float face=smoothstep(.05,.085,local.z);
   float regard=face*(1.-expression.w)*(1.-smoothstep(.72,1.05,length(orbite/vec2(.014,.005))));
   float rire=max(0.,expression.x);
   float coin=abs(local.x)-.048;
   float ombre=local.y-yeux+.005+.29*coin;
   float rides=exp(-abs(ombre)*1290.)+.65*exp(-abs(ombre+.004+.19*coin)*1200.);
   ALBEDO*=1.-.33*rire*face*rides*(1.-smoothstep(.001,.015,abs(coin)));
   float pli=abs(local.x)-.023+.48*(local.y-yeux+.047);
   ALBEDO*=1.-.25*face*rire*exp(-abs(pli)*570.)*(1.-smoothstep(.004,.019,abs(local.y-yeux+.047)));
   float barbe=face*(1.-smoothstep(.232,.271,local.y-.37*abs(local.x)));
   float meche=texture(fibre,vec2(local.x+.21*local.y+.004*lin,local.y)*vec2(23.,3.)).r;
   ALBEDO*=1.+.45*barbe*(meche-.75);
   ALBEDO+=vec3(.118,.086,.057)*liseret*(.25+.75*barbe);
   ALBEDO*=vec3(1.,1.029,1.055)*(.99+.12*(lin-.71));
   ALBEDO+=vec3(.095,.075,.062)*reflet_fin*(1.-barbe);
   // Iris ambré, pupille et reflet unique du jour sous la paupière.
   orbite-=vec2(pupille.x*sign(local.x),pupille.y);
   float rayon=length(orbite);
   float oeil=1.-smoothstep(.0041,.0058,rayon);
   vec3 miel=mix(vec3(.074,.042,.026),vec3(.35,.202,.093),1.-smoothstep(-.004,.005,orbite.y));
   miel=mix(vec3(.033,.023,.02),miel,smoothstep(.0016,.0027,rayon));
   #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
   miel=pow(miel,vec3(2.2));
   ALBEDO=mix(ALBEDO,ALBEDO*vec3(1.12,1.16,1.27)+.013,regard);
   #else
   ALBEDO=mix(ALBEDO,ALBEDO*vec3(1.12,1.21,1.29)+.052,regard);
   #endif
   ALBEDO=mix(ALBEDO,miel,regard*oeil*.94);
   ALBEDO+=vec3(.55,.53,.42)*regard*(1.-smoothstep(.00035,.00137,length(orbite-vec2(.0013*sign(local.x),.0014))));
   ALBEDO*=1.-.17*face*exp(-abs(orbite.y-.007)*480.)*exp(-abs(orbite.x)*62.);
  }
  if(turban||habit){
   float creux=texture(fibre,grain*1.26).r;
   float fil=sin((local.x-.33*local.y)*3070.+.76*lin);
   float proche=1.-smoothstep(.00036,.00116,fwidth(local.y));
   ALBEDO*=1.+.33*(creux-.76)+.19*(lin-.74)+.056*fil*proche;
   ALBEDO+=vec3(.109,.071,.043)*liseret;
   if(habit){
    float broderie=smoothstep(.08,.27,ALBEDO.r-ALBEDO.b);
    ALBEDO*=mix(vec3(.78,.89,1.04),vec3(1.09,1.04,.94),broderie);
    ALBEDO+=vec3(.14,.077,.017)*broderie*reflet_fin;
    ALBEDO*=1.-.38*(1.-smoothstep(.027,.088,abs(local.x)))*smoothstep(.068,.135,local.y);
   }
  }
  if(peau_main){
   ALBEDO*=vec3(.92,.887,.92)*(1.+.29*(lin-.76));
   ALBEDO+=vec3(.102,.067,.041)*reflet_fin;
   if(poignet>.1){
    // Creux du pouce et plis transversaux sur la face interne.
    vec2 p=local.xz-vec2(.11,.302);
    float creux=smoothstep(.043,.056,-local.y)*(1.-smoothstep(.032,.050,length(p)));
    float sillon=abs(p.x-.011-13.*p.y*p.y+.24*p.y);
    float traverse=abs(p.y-.011-.23*p.x+5.*p.x*p.x);
    float arc=abs(p.y-.027+.16*p.x+4.*p.x*p.x);
    float trait=exp(-min(sillon,min(traverse,arc))*990.);
    ALBEDO*=1.-creux*(.125+.31*trait);
   }
   if(poignet>.1 && UV.y>.09){
    int k=clamp(int(round(UV.y*5.))-1,0,3);
    float t=(local.z+.118-(k==0 ? .462 : (k==1 ? .465 : (k==2 ? .456 : .446))))/(k==0 ? .078 : (k==1 ? .087 : (k==2 ? .08 : .063)));
    float relief=abs(t-.426+.01*sin(local.x*388.));
    float extremite=abs(t-.744+.009*cos(local.x*279.));
    ALBEDO*=1.-.21*exp(-relief*86.)-.14*exp(-extremite*89.);
    ALBEDO*=mix(vec3(1.),vec3(1.16,.94,.88),smoothstep(.76,1.,t));
   }
  }
  if(or_fin)ALBEDO+=vec3(.55,.38,.16)*reflet_fin+.08*liseret;
 }
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 ROUGHNESS=(cheveux || boucles)?.69:(habit?.87:.65);
 SPECULAR=habit?.09:.16;
 if(said && yeux>0.)ALBEDO*=vec3(.86,.89,.92);
 if(acier){METALLIC=.79;ROUGHNESS=.25;}
 if(peau_main && !said && poignet>.1){ROUGHNESS=ongle?.33:.46;SPECULAR=.31;SSS_STRENGTH=.16;}
 if(or_fin){ROUGHNESS=.34;SPECULAR=.43;}
 EMISSION=ALBEDO*(yeux>0.?.288:.22);
#endif
}
