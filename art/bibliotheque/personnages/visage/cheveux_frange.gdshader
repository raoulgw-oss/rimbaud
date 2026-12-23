shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
// Le bord des mèches et les poils fins, fondus sur ce qui est derrière.
#define FRANGE
#include "cheveux.gdshaderinc"
