// Un corps animé suit ses os pendant le dessin (souple.gd). Première ligne de vertex() :
//  assouplir(VERTEX,NORMAL,BONE_INDICES,BONE_WEIGHTS);
// Sans squelette, ou en Forward+, « souple » reste faux et rien ne change.
uniform bool souple=false;
uniform vec4 poses[180];   // 60 os au plus, 3 lignes de matrice chacun
void assouplir(inout vec3 point,inout vec3 normale,uvec4 os,vec4 poids){
 if(!souple)return;
 uvec4 k=os*3u;
 vec4 x=poses[k.x]*poids.x+poses[k.y]*poids.y+poses[k.z]*poids.z+poses[k.w]*poids.w;
 vec4 y=poses[k.x+1u]*poids.x+poses[k.y+1u]*poids.y+poses[k.z+1u]*poids.z+poses[k.w+1u]*poids.w;
 vec4 z=poses[k.x+2u]*poids.x+poses[k.y+2u]*poids.y+poses[k.z+2u]*poids.z+poses[k.w+2u]*poids.w;
 vec4 p=vec4(point,1.);
 point=vec3(dot(x,p),dot(y,p),dot(z,p));
 normale=normalize(vec3(dot(x.xyz,normale),dot(y.xyz,normale),dot(z.xyz,normale)));
}
