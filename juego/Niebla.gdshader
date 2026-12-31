shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform float strength=1.;
varying vec3 w;
void vertex(){w=VERTEX;}
void fragment(){
 float g=sin(w.x*2.+TIME)+cos(1.5*w.z+1.5*w.y-TIME)+sin(w.y*2.4+w.x-TIME*.7);
 float edge=abs(dot(normalize(NORMAL),normalize(VIEW)));
 ALBEDO=vec3(.40,.46,.52)+.035*g+vec3(.045,.02,.0)*w.y;
 ALPHA=strength*smoothstep(.015,.49,edge+g*.022);
}
