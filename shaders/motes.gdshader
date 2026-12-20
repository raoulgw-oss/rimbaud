shader_type canvas_item;
render_mode blend_add;

varying vec4 tint;

void vertex() {
	vec4 c = INSTANCE_CUSTOM;
	float t = TIME * (0.25 + c.y * 0.6);
	vec2 off = vec2(
		sin(t + c.x * 6.2831) * 45.0 + sin(t * 2.3 + c.x * 20.0) * 12.0,
		cos(t * 0.8 + c.x * 12.0) * 28.0
	);
	VERTEX += off;
	float flick = 0.45 + 0.55 * pow(0.5 + 0.5 * sin(TIME * (1.5 + c.y * 3.0) + c.x * 40.0), 2.0);
	tint = vec4(mix(vec3(1.0, 0.82, 0.42), vec3(0.55, 0.95, 1.0), c.z), flick);
}

void fragment() {
	float a = texture(TEXTURE, UV).a;
	COLOR = vec4(tint.rgb, a * tint.a);
}
