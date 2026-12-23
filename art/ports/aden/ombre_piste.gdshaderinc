// La projection suit la terre à -11 mm, juste sous le relief des cailloux.
uniform sampler2D poussiere : repeat_enable, filter_linear_mipmap;
uniform sampler2D traces_sol : repeat_disable, filter_linear_mipmap;
varying vec2 sol_projete;

vec3 ombre_terre(vec3 teinte) {
 float grain=texture(poussiere,sol_projete/2.07).g;
 float trace=texture(traces_sol,(sol_projete+vec2(16.,14.))/vec2(32.,6.)).r;
 // Ramener au même contraste les silhouettes sur le sol du marché.
 // Conserver la modulation des grains et des empreintes sous les pieds.
 #if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 teinte*=vec3(1.22,1.25,1.26);
 #elif CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 teinte*=vec3(.92,.92,.92);
 #endif
 return teinte*clamp(.98+1.29*(grain-.45),.65,1.35)*(1.-.64*trace);
}
