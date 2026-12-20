shader_type canvas_item;
render_mode blend_add;
// Reflets du soleil sur une petite bande d'eau (zone limitée, peu coûteux)

uniform vec4 teinte : source_color = vec4(1.0, 0.78, 0.45, 1.0);
uniform vec2 grille = vec2(46.0, 70.0);

float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	vec2 g = UV * grille;
	vec2 cell = floor(g);
	float r = h(cell);
	float tw = pow(max(0.0, sin(TIME * (1.2 + r * 2.5) + r * 60.0)), 10.0);
	vec2 f = fract(g) - 0.5;
	float d = smoothstep(0.5, 0.0, length(f * vec2(1.0, 3.0)));
	float colonne = smoothstep(0.5, 0.05, abs(UV.x - 0.5)) * (1.0 - UV.y * 0.5);
	float a = tw * d * colonne * step(0.55, r);
	COLOR = vec4(teinte.rgb, a);
}
