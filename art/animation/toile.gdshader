shader_type canvas_item;
render_mode unshaded;
uniform float temps;
uniform float vent;
uniform int modele;

// Le relief lumineux reste à l'intérieur de la toile et épargne les mâts.
float toile(vec2 p, vec2 centre, vec2 rayon, float mat, float angle) {
    vec2 d = p - centre;
    d.y -= angle * d.x;
    d /= rayon;
    float masque = 1.0 - smoothstep(0.35, 1.0, dot(d,d));
    return masque * smoothstep(4.0, 10.0, abs(p.x - mat));
}

void fragment() {
    vec2 p = UV / TEXTURE_PIXEL_SIZE;
    float poids;
    if (modele == 0) {
        poids = toile(p, vec2(95.,66.), vec2(41.,15.),116.,0.27);
    } else if (modele == 1) {
        poids = toile(p, vec2(132.,124.), vec2(66.,41.),183.,0.43);
    } else {
        poids = toile(p, vec2(361.,210.), vec2(94.,62.),400.,0.46)
              + toile(p, vec2(158.,226.), vec2(56.,36.),190.,0.47);
        if (p.y < 48. && p.x > 351. && p.x < 399.) {
            float libre = smoothstep(0.,42.,399.-p.x);
            p.y += libre * vent * (4.*sin(temps*8.+p.x*.22)+1.5*sin(temps*13.+p.x*.4));
        }
    }
    float pli = sin(p.x*.095 + p.y*.052 + temps*3.1);
    float rafale = sin(temps*1.7 + p.x*.018);
    vec4 texel = texture(TEXTURE,p*TEXTURE_PIXEL_SIZE);
    texel.rgb *= 1. + poids*vent*(.13*pli+.11*rafale);
    // Lumière transmise par la toile, bois et cordages en contre-jour.
    float voile = smoothstep(.34,.85,texel.g) * (1. - smoothstep(.36,.45,UV.y));
    texel.rgb *= mix(vec3(.64,.58,.61), vec3(.89,.76,.68), voile);
    COLOR = texel;
}
