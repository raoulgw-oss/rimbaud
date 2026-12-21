shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D motif : source_color, hint_default_white, filter_linear_mipmap_anisotropic;
uniform vec4 teinte : source_color = vec4(1.);
uniform bool peint = false;
varying vec3 jour;
uniform sampler2D fibre : repeat_enable, filter_linear_mipmap;
uniform bool trame = false;
varying vec2 grain;

void vertex() {
	grain = vec2(VERTEX.x + VERTEX.z * .68, VERTEX.y + VERTEX.z * .57) * vec2(1.7, 2.8);
	vec3 n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	float soleil = max(0., dot(n, normalize(vec3(.86,.62,.37))));
	float ciel = max(0., dot(n, normalize(vec3(-.47,.81,.26))));
	float contre = max(0., dot(n, normalize(vec3(-.2,.25,-.97))));
	vec3 lumiere = vec3(.56,.48,.44) + vec3(.58,.47,.33)*soleil
		+ vec3(.29,.30,.34)*ciel + vec3(.27,.16,.08)*contre;
	float hauteur = (MODEL_MATRIX * vec4(VERTEX, 1.)).y;
	jour = mix(lumiere, vec3(1.05,.99,.92), peint ? .54 : .0)
		* (.56 + .44*smoothstep(.86,1.26,hauteur));
}

void fragment() {
	ALBEDO = teinte.rgb * jour;
	if (peint) { ALBEDO *= texture(motif, UV).rgb; }
	if (trame) { ALBEDO *= clamp(1. + .85 * (texture(fibre, grain).r - .85), .63, 1.16); }
}
