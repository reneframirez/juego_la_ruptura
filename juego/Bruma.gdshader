shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;
void fragment(){
 float d=UV.x+.41*(UV.y-.5)+sin(TIME*.24)*.012;
 float bands=.63+.24*sin(46.*d+TIME*.21)+.13*sin(86.*d-TIME*.16);
 float edge=1.-smoothstep(.025,.255,abs(d-.5));
 float fade=smoothstep(0.,.24,UV.y)*(1.-smoothstep(.58,1.,UV.y));
 ALBEDO=vec3(1.,.847,.51);
 ALPHA=.159*edge*bands*fade*smoothstep(1.4,7.,-VERTEX.z);
}
