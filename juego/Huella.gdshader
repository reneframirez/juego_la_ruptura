shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled;
void fragment(){
 float v=length((UV-.5)*2.);
 ALBEDO=vec3(.009,.012,.01);
 ALPHA=(1.-smoothstep(.04,1.,v))*.56;
}
