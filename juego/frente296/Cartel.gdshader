shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D atlas:source_color,filter_linear_mipmap;
void fragment(){ ALBEDO=texture(atlas,UV).rgb*COLOR.a*1.2; }
