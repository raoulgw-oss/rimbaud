shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform sampler2D silhouette : filter_linear_mipmap,repeat_disable;
void fragment(){
 float u=UV.y;
 ALBEDO=vec3(.16,.09,.05);
 ALPHA=texture(silhouette,UV).r*(1.-.55*u)*.56;
}
