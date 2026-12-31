shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec3 tint:source_color;
uniform float opacity=.5;
void fragment(){
 float side=pow(abs(UV.x-.5)*2.,3.);
 float flow=fract(UV.y+TIME*.129);
 float sweep=.063/(.07+abs(flow-.5));
 float stripe=.5+.5*sin(UV.y*316.);
 ALBEDO=tint*(.115+.23*stripe+.77*side+.6*sweep);
 ALPHA=opacity+.21*side+.12*sweep;
}
