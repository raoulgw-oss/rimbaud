shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D toile : source_color, filter_linear_mipmap_anisotropic, hint_default_white;
uniform vec4 couleur : source_color = vec4(1.);
uniform bool peint = false;
uniform bool tete = false;
uniform bool meuble = false;
uniform float regard = 0.;
varying vec3 lumiere;
varying vec3 point;
varying float bord;
void vertex(){
 point=VERTEX;
 if (tete && VERTEX.z>.07) {
  float h=VERTEX.y-.115;
  float zone=1.-smoothstep(.009,.021,abs(abs(VERTEX.x)-.034));
  VERTEX.y-=zone*regard*(h+.001)*(1.-smoothstep(.006,.016,abs(h)))*.90;
 }
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 if(meuble) point=p;
 vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 float cle=max(dot(n,normalize(vec3(-.72,.66,.54))),0.);
 float retour=max(dot(n,normalize(vec3(.58,.41,.58))),0.);
 float soleil=max(dot(n,normalize(vec3(-.88,.45,-.58))),0.);
 vec3 vue=normalize(CAMERA_POSITION_WORLD-p);
 bord=pow(1.-clamp(dot(n,vue),0.,1.),3.)*soleil;
 lumiere=vec3(.46,.395,.385)+cle*vec3(.65,.535,.41)+retour*vec3(.29,.295,.355)+soleil*vec3(.46,.28,.13);
 if(peint)lumiere=mix(lumiere,vec3(1.,.98,.95),meuble?.22:.52);
 lumiere*=.61+.39*smoothstep(.0,1.08,p.y);
}
void fragment(){
 vec3 c=couleur.rgb;
 if(peint)c*=texture(toile,UV).rgb;
 if(tete && point.z>.07){
  vec2 iris=vec2(abs(point.x+.002)-.034,point.y-.115);
  c+=vec3(.43,.39,.33)*(1.-smoothstep(.00045,.00135,length(iris)))*(1.-regard);
 }
 if(meuble){
  float bande=smoothstep(.15,.83,sin(30.*(point.y+.39*point.x-.23*point.z)));
  float jour=1.-smoothstep(.2,2.65,abs(point.x-(point.x>0.?3.45:-6.71)+.35*(point.z+6.)));
  c*=vec3(.872,.848,.83)+jour*bande*vec3(.41,.28,.14);
 }
 ALBEDO=c*lumiere+vec3(.15,.077,.034)*bord;
}
