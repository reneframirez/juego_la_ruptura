shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never;
void fragment(){
 float bar=pow(max(0.,sin(UV.y*140.+TIME*2.)),8.);
 ALBEDO=vec3(.11,.62,.94);
 ALPHA=.13+.22*bar+.16*pow(abs(sin(UV.x*535.)),18.);
}
