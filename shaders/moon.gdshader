shader_type canvas_item;
#include "res://shaders/common.gdshaderinc"

void fragment() {
	vec2 p = UV - 0.5;
	float d = length(p);
	float disc = smoothstep(0.205, 0.195, d);
	// Relief de la lune
	float n = fbm(p * 9.0 + 4.0);
	vec3 moon = mix(vec3(0.86, 0.80, 0.70), vec3(1.0, 0.97, 0.88), smoothstep(0.35, 0.7, n));
	// Ombre douce sur un bord
	moon *= 0.82 + 0.18 * smoothstep(0.2, -0.2, p.x + p.y);
	float halo = exp(-max(d - 0.19, 0.0) * 18.0) * 0.55;
	vec3 col = mix(vec3(1.0, 0.9, 0.7), moon, disc);
	float a = max(disc, halo);
	COLOR = vec4(col, a);
}
