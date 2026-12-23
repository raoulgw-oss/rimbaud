// Les deux lampes de Zeila (chez Abdi, chez le gouverneur), mêmes réglages que les anciennes
// OmniLight3D. Une vraie lampe double les programmes que la carte doit fabriquer pour chaque
// matière. Même calcul que Godot : lumière linéaire, diffusion simple.
// « propre » : lumière déjà émise par la matière, dans le même espace qu'ALBEDO.
vec3 lampes(vec3 ici,vec3 pente,vec3 teinte,vec3 propre){
 vec3 l=(ici.z>-53.?vec3(5.37,3.98,-33.16):vec3(1.3,4.2,-72.8))-ici;
 float loin=length(l);
 float nl=dot(pente,l)/max(loin,.001);
 if(loin>6.9||nl<=0.)return propre;
 float portee=loin/6.9;
 portee*=portee;
 portee=1.-portee*portee;
 vec3 force=vec3(2.25,1.5136,.8640)*(nl*portee*portee*pow(max(loin,.001),-1.04));
 if(!OUTPUT_IS_SRGB)return propre+teinte*force;
 vec3 somme=propre*(propre*(propre*.305306011+.682171111)+.012522878)+teinte*(teinte*(teinte*.305306011+.682171111)+.012522878)*force;
 return max(1.055*pow(somme,vec3(.416666667))-.055,0.);
}
