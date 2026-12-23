// Lumière des visages. Chaque point du modèle sait ce qu'il voit autour de lui (16 nombres, docs/atelier/tetes/jeu.py) :
// le soleil, le ciel et le sol y sont posés ici. Les ombres douces suivent la tête quand elle tourne, sans carte d'ombre.
uniform vec3 soleil_vers=vec3(.7698,.3890,.5049);
uniform vec3 soleil=vec3(1.14,1.02,.83);
uniform vec3 ciel=vec3(.205,.222,.255);
uniform vec3 sol=vec3(.150,.125,.098);
uniform vec3 contre=vec3(0.);
uniform vec3 contre_vers=vec3(-.70,.35,-.62);

// part reçue d'une lumière large venue de d, en quatre finesses croissantes
vec4 bandes(vec4 a,vec4 b,vec4 c,vec4 e,vec3 d){
 float x=d.x,y=d.y,z=d.z,zz=5.*z*z;
 return 3.14159265*vec4(a.x*.282095,.488603*(a.y*y+a.z*z+a.w*x),
  1.092548*(b.x*x*y+b.y*y*z+b.w*x*z)+b.z*.315392*(3.*z*z-1.)+c.x*.546274*(x*x-y*y),
  c.y*.590044*y*(3.*x*x-y*y)+c.z*2.890611*x*y*z+c.w*.457046*y*(zz-1.)+e.x*.373176*z*(zz-3.)+e.y*.457046*x*(zz-1.)+e.z*1.445306*z*(x*x-y*y)+e.w*.590044*x*(x*x-3.*y*y));
}
// ciel au-dessus, sol en dessous, passage doux
vec3 autour(vec4 a,vec3 haut){
 return max((ciel+sol)*.5*a.x*3.5449+(ciel-sol)*.5*2.0467*dot(a.wyz,haut),vec3(0.));
}
vec3 en_lineaire(vec3 c){ return pow(c,vec3(2.2)); }
// épaule douce : les clairs ne brûlent pas ; puis sortie dans l'espace du moteur
vec3 tirage(vec3 c,bool ecran){ c=max(c,vec3(0.)); vec3 h=max(c-.62,vec3(0.)); c=min(c,vec3(.62))+.38*h/(h+.38); return ecran?pow(c,vec3(.4545)):c; }
