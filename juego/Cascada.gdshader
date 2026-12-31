shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform sampler2D water:repeat_enable,filter_linear_mipmap;
void fragment(){
 vec2 pos=UV;
 vec2 uv=vec2(1.57*pos.x,.82*pos.y-TIME*.25);
 float f=texture(water,uv).g+.48*texture(water,uv*vec2(2.9,1.8)+vec2(.13,TIME*.12)).b;
 float rim=smoothstep(.0,.15,min(pos.x,1.-pos.x))*(1.-smoothstep(.48,1.,pos.y));
 ALBEDO=mix(vec3(.33,.42,.59),vec3(1.,.87,.72),f*.73);
 ALPHA=rim*clamp(f*.92,.12,.79);
}
