shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled;
uniform vec2 geste = vec2(0.);
varying vec2 point;

void vertex() {
	point = VERTEX.xz;
}

float paume(vec2 p) {
	p.x += .4*p.y;
	vec2 large = p / vec2(.105,.13);
	vec2 net = (p - vec2(-.009,.022))/vec2(.068,.063);
	return .27 * (1.-smoothstep(.0,1.,dot(large,large)))
		+ .31 * (1.-smoothstep(.0,1.,dot(net,net)));
}

void fragment() {
	vec2 gauche = point - vec2(.187,.003);
	vec2 droite = vec2(-point.x,point.y)-vec2(.185+.14*geste.y,.002);
	ALBEDO = vec3(.115,.046,.023);
	ALPHA = paume(gauche) + paume(droite)*(1.-smoothstep(.0,.48,geste.x));
}
