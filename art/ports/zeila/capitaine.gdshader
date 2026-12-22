shader_type spatial;
 render_mode unshaded,cull_disabled;
 uniform float pas;
 uniform float marche;
 uniform bool projeter=false;
 varying vec3 couleur;
 void vertex(){
  vec3 v=VERTEX;
  float membre=UV.x;
  float s=sin(pas)*marche;
  if(membre>.5){
   float sens=(membre==1. || membre==4.)?-1.:1.;
   bool bras=membre>3.5;
   float a=s*sens*(bras?-.32:.49);
   float axe=bras?1.36:.864;
   float genou=max(0.,-cos(pas)*sens)*marche;
   if(!bras && v.y<.46){
    float angle=.52*genou;
    v.yz=mat2(vec2(cos(angle),-sin(angle)),vec2(sin(angle),cos(angle)))*(v.yz-vec2(.46,0.))+vec2(.46,0.);
   }
   v.yz=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*(v.yz-vec2(axe,0.))+vec2(axe,0.);
  }
  v.y-=.088*s*s;
  v.x+=.018*cos(pas)*marche*smoothstep(.15,.83,v.y);
  if(projeter){
   vec3 dep=transpose(mat3(MODEL_MATRIX))*vec3(.93,.47,.61);
   v.xz-=dep.xz*(v.y/.47);
   v.y=.009;
  }
  VERTEX=v;
  float k=abs(dot(mat3(MODEL_MATRIX)*NORMAL,normalize(vec3(.93,.47,.61))));
  couleur=COLOR.rgb*(vec3(.57,.53,.49)+vec3(.52,.39,.27)*k)*(.82+.18*smoothstep(.15,1.5,v.y));
 }
 void fragment(){ALBEDO=OUTPUT_IS_SRGB?couleur:pow(max(couleur,vec3(.001)),vec3(2.2));}
