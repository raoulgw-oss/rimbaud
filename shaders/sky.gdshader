shader_type canvas_item;
#include "res://shaders/common.gdshaderinc"

uniform vec2 rect_size = vec2(1280.0, 450.0);
uniform vec2 moon_uv = vec2(0.72, 0.28);
uniform int detail = 2;

void fragment() {
	vec2 uv = UV;
	float aspect = rect_size.x / rect_size.y;
	// Dégradé du crépuscule
	vec3 top = vec3(0.020, 0.030, 0.095);
	vec3 mid = vec3(0.150, 0.085, 0.290);
	vec3 low = vec3(0.960, 0.470, 0.320);
	vec3 col = mix(top, mid, smoothstep(0.05, 0.75, uv.y));
	col = mix(col, low, pow(smoothstep(0.55, 1.0, uv.y), 1.6));

	// Aurore douce qui ondule (pas en qualité légère)
	if (detail >= 1) {
	vec2 ap = vec2(uv.x * aspect * 1.2, uv.y * 2.0);
	float band = detail >= 2 ? fbm(vec2(ap.x * 0.8 + TIME * 0.03, TIME * 0.05)) : vnoise(vec2(ap.x * 0.8 + TIME * 0.03, TIME * 0.05));
	float ay = 0.22 + band * 0.25;
	float aur = exp(-pow((uv.y - ay) * 9.0, 2.0));
	vec2 aq = vec2(ap.x * 2.5 - TIME * 0.08, uv.y * 3.0);
	aur *= smoothstep(0.25, 0.75, detail >= 2 ? fbm(aq) : vnoise(aq));
	col += vec3(0.10, 0.55, 0.45) * aur * 0.45 * (1.0 - uv.y);
	col += vec3(0.45, 0.20, 0.60) * aur * 0.18;
	}

	// Étoiles scintillantes
	vec2 sp = vec2(uv.x * aspect, uv.y) * 70.0;
	vec2 cell = floor(sp);
	vec2 f = fract(sp);
	float r = hash21(cell);
	if (r > 0.86) {
		vec2 pos = vec2(hash21(cell + 3.1), hash21(cell + 7.7)) * 0.7 + 0.15;
		float d = length(f - pos);
		float tw = 0.55 + 0.45 * sin(TIME * (1.5 + r * 4.0) + r * 60.0);
		float size = 0.04 + 0.06 * hash21(cell + 1.3);
		float s = smoothstep(size, 0.0, d) * tw;
		s += smoothstep(size * 4.0, 0.0, d) * 0.15 * tw;
		vec3 sc = mix(vec3(0.75, 0.85, 1.0), vec3(1.0, 0.9, 0.7), hash21(cell + 9.9));
		col += sc * s * (1.0 - smoothstep(0.45, 0.9, uv.y));
	}

	// Halo de la lune dans le ciel
	vec2 md = (uv - moon_uv) * vec2(aspect, 1.0);
	float ml = length(md);
	col += vec3(0.95, 0.85, 0.65) * exp(-ml * 5.0) * 0.22;

	COLOR = vec4(col, 1.0);
}
