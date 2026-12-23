shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled;
uniform bool said=false;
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
	float ecarte=1.-smoothstep(.0,.48,geste.x);
 float zone=paume(gauche)+paume(droite)*ecarte;
 for(int i=0;i<4;i++){
  vec2 d=gauche-vec2(-.045+.023*float(i),.05);
  d.x+=d.y*.32;
  zone+=.16*(1.-smoothstep(.4,1.,length(d/vec2(.014,.049))));
 }
 {
  float levitation=1.-smoothstep(.0,.092,geste.x);
  for(int j=0;j<4;j++){
   float k=float(j);
   float longueur=(j==0 ? .078 : (j==1 ? .087 : (j==2 ? .08 : .063)));
   float depart=(j==0 ? .462 : (j==1 ? .465 : (j==2 ? .456 : .446)));
   float dx=(j==0 ? -.037 : (j==1 ? -.028 : (j==2 ? -.019 : -.011)));
   vec2 phalange=vec2(.161+.021*k,depart-.462);
   vec2 p=point-phalange-vec2(dx-.012+k*.002,longueur*.92);
   vec2 q=vec2(-point.x,point.y)-phalange-vec2(dx,longueur);
   if(!said){
    q=vec2(-point.x,point.y)-(j==2 ? vec2(.150,.139) : vec2(.175,.124));
    p=point-(j==0 ? vec2(.123,.069) : (j==1 ? vec2(.144,.081) : (j==2 ? vec2(.171,.069) : vec2(.196,.044))));
   }
   p.x-=p.y*(dx-.012+k*.002)/(.92*longueur);
   q.x-=q.y*dx/longueur;
   zone+=.55*(1.-smoothstep(.28,1.,length(p/vec2(.013,.025))));
   zone+=float(said || j>1)*.56*levitation*(1.-smoothstep(.28,1.,length(q/vec2(.013,.029))));
  }
 }
 ALPHA=min(said ? .82 : .74,zone);
}
