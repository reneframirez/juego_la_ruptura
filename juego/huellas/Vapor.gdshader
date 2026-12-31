shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix,depth_draw_never,shadows_disabled;
uniform sampler2D turbulencia:filter_linear_mipmap,repeat_enable;
uniform vec3 tinta:source_color;
uniform float fuerza=.6;
uniform float fase=0.;
void vertex(){
 VERTEX.x+=(1.-UV.y)*(sin(TIME*.62+fase+UV.y*3.)*.83+2.26);
}
void fragment(){
 float t=TIME*.053+fase;
 float width=.10+.35*(1.-UV.y);
 float a=texture(turbulencia,UV*vec2(1.2,.7)+vec2(t*.23,t*.76)).r;
 float b=texture(turbulencia,UV*vec2(1.75,1.4)+vec2(0.,t*1.74)).r;
 float edge=1.-smoothstep(.03,width,abs(UV.x-.5+.21*(b-.5)));
 ALBEDO=tinta*(.66+a*.7);
 ALPHA=fuerza*edge*smoothstep(.18,.73,.62*a+.38*b)*smoothstep(.01,.5,UV.y)*(1.-smoothstep(.92,1.,UV.y));
}
