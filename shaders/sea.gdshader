shader_type canvas_item;
#include "res://shaders/common.gdshaderinc"

uniform vec2 rect_size = vec2(1280.0, 270.0);
uniform float moon_x = 0.72;
uniform int detail = 2;

void fragment() {
	vec2 uv = UV;
	float aspect = rect_size.x / rect_size.y;
	float persp = 1.0 / (uv.y + 0.06);
	vec2 p = vec2((uv.x - 0.5) * aspect * persp * 0.35, persp);
	float w = vnoise(vec2(p.x * 3.0, p.y * 4.0 - TIME * 0.7));
	if (detail >= 1) {
		w += 0.5 * vnoise(vec2(p.x * 7.0 + TIME * 0.25, p.y * 9.0 - TIME * 1.3));
		w /= 1.5;
	}

	vec3 horizon_col = vec3(0.30, 0.15, 0.27);
	vec3 deep = vec3(0.015, 0.035, 0.090);
	vec3 col = mix(horizon_col, deep, smoothstep(0.0, 0.38, uv.y));
	// Reflet du ciel sur les vagues
	col += vec3(0.06, 0.09, 0.18) * smoothstep(0.45, 0.9, w) * smoothstep(0.0, 0.25, uv.y);
	col -= vec3(0.02, 0.02, 0.03) * smoothstep(0.5, 0.1, w);

	// Chemin de lune scintillant
	float dx = abs(uv.x - moon_x) * aspect;
	float width = 0.03 + uv.y * 0.32;
	float column = exp(-pow(dx / width, 2.0));
	float sp = detail >= 1 ? vnoise(vec2(p.x * 22.0, p.y * 18.0 - TIME * 2.2)) : fract(w * 7.0 + TIME * 0.5);
	float sparkle = smoothstep(0.62, 0.92, w * 0.55 + sp * 0.55);
	col += vec3(1.0, 0.88, 0.66) * column * (0.10 + sparkle * 1.1) * (1.0 - uv.y * 0.5);

	// Lueur au ras de l'horizon
	col += vec3(1.0, 0.55, 0.38) * exp(-uv.y * 35.0) * 0.45;
	COLOR = vec4(max(col, vec3(0.0)), 1.0);
}
