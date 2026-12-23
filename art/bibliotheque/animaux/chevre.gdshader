shader_type spatial;
// Chèvres du jeu : Mawri (Tihama, ports et villes) ou montagne du Yémen. Même construction que le mouton.
// UV.x : poids du cou et de la tête. UV.y : poids des pattes. COLOR : plis, oeil, corne.
render_mode specular_disabled;
uniform bool montagne = false;
uniform sampler2D poil : repeat_enable, filter_linear_mipmap;
instance uniform float bete = .3;
varying vec3 lieu;
varying vec3 marque;
void vertex() {
	lieu = VERTEX;
	marque = COLOR.rgb;
	float t = TIME * (1.1 + .5 * bete) + bete * 40.;
	// La chèvre lève la tête, regarde, puis broute un moment.
	float broute = smoothstep(.35, .8, sin(.13 * t + bete * 6.));
	float bas = -UV.x * (.04 + 1.05 * broute + .10 * sin(.43 * t) + .05 * broute * sin(3.1 * t));
	float tour = UV.x * (.55 * sin(.31 * t + bete * 9.) + .14 * sin(.97 * t)) * (1. - .6 * broute);
	mat2 a = mat2(vec2(cos(bas), -sin(bas)), vec2(sin(bas), cos(bas)));
	mat2 b = mat2(vec2(cos(tour), -sin(tour)), vec2(sin(tour), cos(tour)));
	vec3 q = VERTEX - vec3(0., .52, .19);
	q.yz = a * q.yz;
	q.xz = b * q.xz;
	VERTEX = q + vec3(0., .52, .19);
	NORMAL.yz = a * NORMAL.yz;
	NORMAL.xz = b * NORMAL.xz;
	// Coup de queue bref.
	float queue = smoothstep(-.40, -.45, lieu.z) * smoothstep(.55, .60, lieu.y);
	VERTEX.x += queue * .025 * sin(19. * t) * smoothstep(.75, .95, sin(.9 * t));
	VERTEX *= .95 + .09 * bete;
}
void fragment() {
	vec2 uv = vec2(lieu.z * 1.3 + lieu.y * .5, (lieu.y + abs(lieu.x) * .7) * 2.7);
	float meche = texture(poil, montagne ? uv.yx * vec2(.9, 2.2) : uv + bete).r - .85;
	float pres = 1. - smoothstep(6., 15., length(VERTEX));
	vec3 c;
	if (montagne) {
		c = mix(vec3(.085, .072, .068), vec3(.19, .125, .085), clamp(.35 * bete + 3. * meche, 0., .7));
		c *= 1. + pres * 2.4 * meche;
	} else {
		// Robe blanche, taches noires sur la tête et l'avant-main, différentes à chaque bête.
		c = mix(vec3(.78, .73, .65), vec3(.72, .63, .51), bete) * (1. + pres * .95 * meche);
		vec3 g = lieu * vec3(5.2, 5.6, 5.1) + bete * vec3(13., 7., 29.);
		float n = sin(g.x + 1.7 * sin(g.y)) + sin(g.y * 1.13 + 1.4 * sin(g.z)) + sin(g.z * 1.27 + 1.9 * sin(g.x));
		float avant = smoothstep(-.16, .10, lieu.z);
		float crane = smoothstep(.62, .76, lieu.y) * smoothstep(.22, .34, lieu.z);
		float tache = smoothstep(-.05, .05, n + 1.9 * crane - .75 - 3. * (1. - avant) - .5 * smoothstep(.40, .25, lieu.y) + 2. * meche);
		c = mix(c, vec3(.115, .092, .085) * (1. + pres * 1.6 * meche), tache);
		float terre = (1. - smoothstep(.08, .38, lieu.y)) * .7;
		c = mix(c, c * vec3(.80, .66, .49), terre);
	}
	vec3 corne = mix(vec3(.13, .105, .09), vec3(.36, .29, .22) * (.8 + .3 * sin(lieu.y * 620.) * pres), step(.4, lieu.y));
	c = mix(c, corne, marque.b);
	c = mix(c, vec3(.16, .13, .125), .6 * smoothstep(.535, .565, lieu.z));
	c *= mix(.55, 1., marque.r);
	if (marque.g > .05) {
		vec2 o = (lieu.zy - vec2(.435, .7977)) / .0091;
		c = mix(vec3(.05, .035, .03), vec3(.70, .50, .18), 1. - smoothstep(.65, .82, length(o)));
		c = mix(c, vec3(.02), step(abs(o.y), .22) * step(abs(o.x), .55));
		c += .6 * (1. - smoothstep(.10, .22, length(o - vec2(.22, .38))));
	}
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(max(c, vec3(.001)), vec3(2.2));
	ROUGHNESS = .95;
}
