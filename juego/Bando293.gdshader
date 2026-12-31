shader_type spatial;
render_mode unshaded,cull_disabled;
void vertex(){
 VERTEX.y+=pow(abs(VERTEX.x),1.45)*sin(TIME*6.7+float(INSTANCE_ID)*2.13)*.56;
}
void fragment(){ ALBEDO=vec3(.043,.054,.076); }
