shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D toile : source_color, filter_linear_mipmap_anisotropic, hint_default_white;
uniform vec4 couleur : source_color = vec4(1.);
uniform sampler2D fibre : filter_linear_mipmap,repeat_enable;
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
float contact(vec2 centre,float rayon){
 vec2 d=(point.xz-centre-vec2(.014,.007))*vec2(.93,1.);
 return smoothstep(.68*rayon,1.28*rayon,length(d));
}
void fragment(){
 vec3 c=couleur.rgb;
 if(peint)c*=texture(toile,UV).rgb;
 if(tete && point.z>.07){
  vec2 iris=vec2(abs(point.x+.002)-.034,point.y-.115);
  c+=vec3(.43,.39,.33)*(1.-smoothstep(.00045,.00135,length(iris)))*(1.-regard);
 }
 if(meuble){
  if(peint && abs(point.y-(point.x>0.?.795:1.085))<.0008 && point.z< -4.04 && point.z> (point.x>0.?-5.33:-5.01)){
   float planche=floor((-point.z-4.05)/.189);
   vec2 bois=vec2(point.x*.71+planche*.235,point.z*1.63);
   float grain=texture(fibre,bois).r;
   c=vec3(.29,.118,.053)*clamp(.95+2.35*(grain-.78)+.07*sin(5.*planche),.46,1.5);
   float ombre=1.;
   if(point.x<0.){
    ombre*=contact(vec2(-6.34,-4.4175),.135)*contact(vec2(-5.89,-4.4204),.135);
    ombre*=contact(vec2(-5.43,-4.4779),.135)*contact(vec2(-4.38,-4.4174),.135);
    ombre*=contact(vec2(-3.93,-4.4291),.135)*contact(vec2(-3.50,-4.4252),.135);
    ombre*=contact(vec2(-4.658,-4.757),.172);
   }else{
    ombre*=contact(vec2(4.471,-4.793),.078)*contact(vec2(5.534,-4.738),.078);
   }
   c*=.34+.66*ombre;
   c*=.64+.36*smoothstep(0.,.019,fract((-point.z-4.05)/.189));
  }
  if(peint && point.x>0. && point.y>.796 && point.y<1.025 && (distance(point.xz,vec2(4.471,-4.793))<.079 || distance(point.xz,vec2(5.534,-4.738))<.079)){
   float ligne=sin(point.y*386.)*sin((point.x+point.z)*325.);
   c=vec3(.55,.35,.175)*(.83+.12*ligne+.3*c.r);
  }
  float bande=smoothstep(.15,.83,sin(30.*(point.y+.39*point.x-.23*point.z)));
  float jour=1.-smoothstep(.2,2.65,abs(point.x-(point.x>0.?3.45:-6.71)+.35*(point.z+6.)));
  c*=vec3(.872,.848,.83)+jour*bande*vec3(.41,.28,.14);
 }
 ALBEDO=c*lumiere+vec3(.15,.077,.034)*bord;
}
