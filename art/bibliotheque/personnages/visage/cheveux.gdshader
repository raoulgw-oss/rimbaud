shader_type spatial;
render_mode unshaded,cull_disabled;
// Le plein des mèches. La frange fondue vient ensuite (cheveux_frange.gdshader, en « next_pass »).
#include "cheveux.gdshaderinc"
