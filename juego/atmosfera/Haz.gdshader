shader_type spatial;
render_mode blend_add,unshaded,cull_disabled,depth_draw_never;
uniform sampler2D ruido:repeat_enable,filter_linear_mipmap;
void vertex(){
 mat4 camera=mat4(INV_VIEW_MATRIX[0],vec4(0.,1.,0.,0.),INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
 MODELVIEW_MATRIX=VIEW_MATRIX*camera;
}
void fragment(){
 float x=UV.x+.39*(UV.y-.5);
 float d=abs(x-.5);
 float v=texture(ruido,vec2(x*2.+TIME*.005,UV.y*.086)).r;
 float halo=1.-smoothstep(.012,.11+.14*UV.y,d);
 ALBEDO=vec3(1.,.89,.63);
 ALPHA=.19*halo*v*smoothstep(0.,.19,UV.y)*(1.-smoothstep(.64,1.,UV.y));
}
