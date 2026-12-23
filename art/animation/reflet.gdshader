shader_type canvas_item;
render_mode unshaded;

// Demi-texture repliée sous la flottaison. La houle brise surtout le haut des voiles.
void fragment() {
    float d = clamp(1.0 - 2.0 * UV.y, 0., 1.);
    float ride = sin(FRAGCOORD.y*1.7 + TIME*3.1 + FRAGCOORD.x*.034);
    float onde = sin(FRAGCOORD.y*.56 - TIME*2.4 + FRAGCOORD.x*.081);
    vec2 uv = UV + vec2(.042*ride + .055*onde, .032*onde) * smoothstep(0.,.45,d);
    vec4 reflet = texture(TEXTURE,uv);
    reflet.rgb *= vec3(.57,.53,.49);
    reflet.a *= (1.-smoothstep(.0,.96,d)) * (.64 + .21*ride + .14*onde);
    COLOR = reflet;
}
