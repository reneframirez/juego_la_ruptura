shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;
uniform vec3 tint:source_color;
void fragment(){
 float dx=abs(UV.x-.5);
 float circle=length((UV-.5)*vec2(1.,1.27));
 float beam=exp(-dx*4./(.36+UV.y))*(1.-smoothstep(.41,1.,UV.y));
 float fade=smoothstep(0.,.24,UV.y)*smoothstep(.6,4.,-VERTEX.z);
 ALBEDO=tint;
 ALPHA=(.26*exp(-circle*9.)+.16*beam)*fade;
}
