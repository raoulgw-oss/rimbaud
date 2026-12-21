shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D motif : source_color, hint_default_white, filter_linear_mipmap_anisotropic;
uniform vec4 teinte : source_color = vec4(1.);
uniform bool peint = false;
varying vec3 jour;
uniform sampler2D fibre : repeat_enable, filter_linear_mipmap;
uniform float poignet = 0.;
uniform bool trame = false;
varying vec2 grain;
uniform float yeux = 0.;
uniform bool meches = false;
uniform bool habit = false;
uniform vec4 expression = vec4(0.);
uniform bool cheveux = false;
varying vec3 local;
varying float reflet;

uniform vec2 geste = vec2(0.);
uniform bool marchand = false;
mat2 rotation(float a) { return mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a))); }
void vertex() {
	local = VERTEX;
	if (trame && UV.x>1.5) {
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
		vec3 main=VERTEX-vec3(.09,-.03,.278);
		mat2 flexion=rotation(souplesse*port*(marchand ? .23 : .13));
		main.yz=flexion*main.yz;
		NORMAL.yz=flexion*NORMAL.yz;
		mat2 torsion=rotation(souplesse*port*(marchand ? .69 : -.11));
		main.xy=torsion*main.xy;
		NORMAL.xy=torsion*NORMAL.xy;
		VERTEX=main+vec3(.09,-.03,.278);
		if (marchand) {
			float doigt=clamp((.16-local.x)*14.,.0,1.);
			float plie=port*(.24+.64*doigt);
			vec2 phalange=VERTEX.yz-vec2(-.048,.356);
			mat2 joint=rotation(plie*smoothstep(.337,.389,local.z));
			VERTEX.yz=vec2(-.048,.356)+joint*phalange;
			NORMAL.yz=joint*NORMAL.yz;
		}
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
	float hauteur = (MODEL_MATRIX * vec4(VERTEX, 1.)).y;
	jour = mix(lumiere, vec3(1.05,.99,.92), peint ? .39 : .0)
		* (.56 + .44*smoothstep(.86,1.26,hauteur));
}

void fragment() {
	ALBEDO = teinte.rgb * jour;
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
			ALBEDO += (1.-expression.w)*vec3(.51,.43,.34)*(1.-smoothstep(.00045,.00145,length(ecart)));
		}
	}
	if (meches) {
		ALBEDO = teinte.rgb * mix(vec3(1.),jour,.23);
	} else {
		ALBEDO += vec3(.155,.089,.045)*reflet;
	}
	if (cheveux) {
		float m = UV.y + .016*sin(UV.x*38.+4.*UV.y) + .005*sin(77.*UV.x + 27.*UV.y);
		float fil = (.098*sin(860.*m)+.08*sin(519.*m+3.*sin(18.*UV.x)))*(1.-smoothstep(.001,.006,fwidth(m)));
		ALBEDO *= 1.+fil;
	}
	if (trame) { ALBEDO *= mix(.45,1.,smoothstep(.20,1.,UV.x>1.5 ? UV.x-2. : UV.x)) * clamp(1. + .85 * (texture(fibre, grain).r - .85), .63, 1.16); }
}
