shader_type canvas_item;
#include "res://shaders/common.gdshaderinc"

uniform float strength = 0.35;

void fragment() {
	float n = fbm(vec2(UV.x * 6.0 + TIME * 0.04, UV.y * 2.0 + TIME * 0.02));
	float band = sin(UV.y * 3.14159);
	float a = smoothstep(0.35, 0.8, n) * band * strength;
	COLOR = vec4(vec3(0.85, 0.60, 0.70), a);
}
