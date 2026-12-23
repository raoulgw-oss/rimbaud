shader_type canvas_item;
render_mode unshaded;

// Déplacer uniquement les sommets du maillage, horizon et bords fixes.
void vertex() {
    float bord = min(min(UV.x,1.-UV.x),1.-UV.y);
    float amplitude = smoothstep(0.,.05,bord) * UV.y;
    float houle = sin(UV.y*42. + UV.x*11. - TIME*1.6);
    float clapot = sin(UV.x*23. - UV.y*66. + TIME*2.3);
    VERTEX.xy += amplitude * vec2(3.2*houle - 1.4*clapot, 1.9*houle + .92*clapot);
}
