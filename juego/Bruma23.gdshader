shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
void fragment(){
 vec2 p=UV*2.-1.;
 float w=sin(10.*p.x+TIME*.36+p.y*2.4)*.096+cos(21.*p.x+TIME*.2)*.033;
 float f=1.-smoothstep(.09,1.,length(vec2(p.x,p.y+w)));
 ALBEDO=vec3(.67,.74,.71);
 ALPHA=f*.19*smoothstep(3.,10.,-VERTEX.z);
}
